#!/bin/sh

# Sertifika dosyalarını oluştur
mkdir -p /etc/nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/nginx.key \
    -out /etc/nginx/ssl/nginx.crt \
    -subj "/C=TR/ST=42/L=Kocaeli/O=Inception/CN=localhost"

# WordPress dosyaları için dizin oluştur
mkdir -p /var/www/html

# NGINX'i başlat
exec "$@"

