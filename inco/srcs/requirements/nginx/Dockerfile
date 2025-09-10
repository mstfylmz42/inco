FROM alpine:3.19

# Gerekli paketleri yükle
RUN apk update && apk add --no-cache \
    nginx \
    openssl \
    bash

# NGINX için gerekli klasörleri oluştur
RUN mkdir -p /etc/nginx/ssl /var/www/html

# NGINX yapılandırma dosyalarını kopyala
COPY ./conf/default.conf /etc/nginx/http.d/default.conf

# Sertifika ve NGINX başlatma scripti
COPY ./tools/setup.sh /setup.sh
RUN chmod +x /setup.sh
RUN getent group nginx || addgroup -S nginx && \
    getent passwd nginx || adduser -S nginx -G nginx

# HTTPS portu
EXPOSE 443

# Başlangıçta setup.sh çalıştır
ENTRYPOINT ["/setup.sh"]

CMD [ "nginx" , "-g", "daemon off;" ]
