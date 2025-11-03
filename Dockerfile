FROM php:8.1-apache

LABEL maintainer="Prof. Eduardo Santos <edusantos33>"
LABEL description="DVWA Hardened Edition - Aula de Defesa em Aplicações Web"
LABEL org.opencontainers.image.description="DVWA pre-built image. - adapted"
LABEL org.opencontainers.image.licenses="gpl-3.0"


# 1. Atualização e instalação no mesmo comando
RUN apt-get update && \ 
    apt-get upgrade -y \
 && export DEBIAN_FRONTEND=noninteractive \
 && apt-get install -y vim-tiny curl apache2-utils libapache2-mod-security2 zlib1g-dev libpng-dev libjpeg-dev libfreetype6-dev iputils-ping git \
 && apt-get clean -y && rm -rf /var/lib/apt/lists/* \
 && docker-php-ext-configure gd --with-jpeg --with-freetype \
 && a2enmod headers rewrite ssl security2 \
 && docker-php-ext-install gd mysqli pdo pdo_mysql

# 2. Hardening do Apache
RUN echo "ServerSignature Off" >> /etc/apache2/apache2.conf && \
    echo "ServerTokens Full" >> /etc/apache2/apache2.conf && \
    echo "SecServerSignature Eduardo" >> /etc/apache2/apache2.conf && \
    echo "FileETag None" >> /etc/apache2/apache2.conf && \
    echo "Header always set X-Content-Type-Options \"nosniff\"" >> /etc/apache2/apache2.conf && \
    echo "Header always set X-Frame-Options \"SAMEORIGIN\"" >> /etc/apache2/apache2.conf && \
    echo "Header always set X-XSS-Protection \"1; mode=block\"" >> /etc/apache2/apache2.conf && \
    echo "Header always set Referrer-Policy \"strict-origin\"" >> /etc/apache2/apache2.conf && \
    echo "Header always set Content-Security-Policy \"default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self'\"" >> /etc/apache2/apache2.conf && \
    echo "Header always set Permissions-Policy \"geolocation=(self), microphone=(), camera=(), fullscreen=()\"" >> /etc/apache2/apache2.conf

# 3. Usuário não root
RUN useradd -r -s /bin/false appuser

WORKDIR /var/www/html

# Copia o código da aplicação
COPY --chown=appuser:appuser . .

# Garante que a pasta config existe e copia o arquivo de configuração
RUN mkdir -p /var/www/html/config && \
    if [ -f config/config.inc.php.dist ]; then \
        cp config/config.inc.php.dist config/config.inc.php; \
    else \
        echo "⚠  Aviso: config.inc.php.dist não encontrado no contexto"; \
    fi && \
    sed -i "s/127.0.0.1/db/g" config/config.inc.php && \
    chown -R appuser:appuser /var/www/html && \
    chmod -R 750 /var/www/html/config && \
    chmod 640 /var/www/html/config/config.inc.php

USER appuser
EXPOSE 8080
CMD ["apache2-foreground"]
