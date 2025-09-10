FROM alpine:3.19

# Gerekli paketlerin kurulumu
RUN apk update && apk add --no-cache \
    mariadb mariadb-client \
    tzdata \
    bash \
    su-exec

# MariaDB'nin soket dosyasını oluşturacağı dizini hazırla
RUN mkdir -p /run/mysqld && chown -R mysql:mysql /run/mysqld

# MariaDB data dizinini oluştur ve yetki ver
RUN mkdir -p /run/mysqld /var/lib/mysql && chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Kurulum script'ini kopyala ve çalıştırılabilir yap
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh
RUN sed -i 's/^skip-networking/#skip-networking/' /etc/my.cnf.d/mariadb-server.cnf && \
    sed -i '/\[mysqld\]/a bind-address = 0.0.0.0' /etc/my.cnf.d/mariadb-server.cnf && \
    sed -i '/\[mysqld\]/a port = 3306' /etc/my.cnf.d/mariadb-server.cnf && \
    sed -i '/\[mysqld\]/a skip-networking = 0' /etc/my.cnf.d/mariadb-server.cnf
# MariaDB portu
EXPOSE 3306

# Container başlatıldığında çalışacak komut
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh
ENTRYPOINT ["/setup.sh"]
CMD [ "mariadbd", "--user=mysql", "--datadir=/var/lib/mysql", "--socket=/run/mysqld/mysql.sock", "--pid-file=/run/mysqld/mysql.pid", "--port=3306", "--bind-address=0.0.0.0" ]

