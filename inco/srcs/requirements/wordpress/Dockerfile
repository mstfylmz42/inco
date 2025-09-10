FROM alpine:3.19

# 1. Gerekli paketleri yükle
RUN apk update && apk add --no-cache \
    curl \
    wget \
    netcat-openbsd \
    php82 \
    php82-fpm \
    php82-cli \
    php82-common \
    php82-mysqli \
    php82-curl \
    php82-mbstring \
    php82-dom \
    php82-xml \
    php82-phar \
    php82-pdo \
    php82-pdo_mysql \
    php82-exif \
    php82-gd \
    php82-zip \
    php82-opcache \
    su-exec \
    bash \
    shadow \
    mariadb-client

# 2. PHP-FPM ayarlarını yap (9000 portuna dinle)
RUN sed -i 's|listen = 127.0.0.1:9000|listen = 0.0.0.0:9000|' /etc/php82/php-fpm.d/www.conf && \
    sed -i 's|user = nobody|user = www-data|' /etc/php82/php-fpm.d/www.conf && \
    sed -i 's|group = nobody|group = www-data|' /etc/php82/php-fpm.d/www.conf


RUN addgroup -g 82 -S www-data || true && \
    adduser -u 82 -D -S -G www-data www-data || true && \
    mkdir -p /run/php /var/www/html && \
    chown -R www-data:www-data /run/php /var/www/html

# 4. PHP ayarları
RUN sed -i 's/memory_limit = .*/memory_limit = 256M/' /etc/php82/php.ini && \
    sed -i 's/upload_max_filesize = .*/upload_max_filesize = 64M/' /etc/php82/php.ini && \
    sed -i 's/post_max_size = .*/post_max_size = 64M/' /etc/php82/php.ini

# 5. WP-CLI yükle
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    php82 wp-cli.phar --info && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

# 6. Setup scriptini kopyala
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

WORKDIR /var/www/html
EXPOSE 9000

# 7. Başlangıç komutu
ENTRYPOINT ["/setup.sh"]
CMD ["php-fpm82", "-F"]
