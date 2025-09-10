#!/bin/sh
set -e

# --- 1. SECRETS ve ENV YÜKLEME ---
if [ -f /run/secrets/credentials ]; then
    set -o allexport
    . /run/secrets/credentials
    set +o allexport
else
    echo "❌ /run/secrets/credentials bulunamadı!"
    exit 1
fi


if [ -f /run/secrets/db_password ]; then
    MYSQL_PASSWORD=$(cat /run/secrets/db_password)
else
    echo "❌ /run/secrets/db_password bulunamadı!"
    exit 1
fi

if [ -f /run/secrets/db_root_password ]; then
    MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
else
    echo "❌ /run/secrets/db_root_password bulunamadı!"
    exit 1
fi

# --- 2. İLK KURULUM ---
if [ ! -d /var/lib/mysql/mysql ]; then
    echo "🔧 MariaDB ilk başlatılıyor, system tabloları kuruluyor..."
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql

    echo "🚀 Geçici olarak mariadbd başlatılıyor..."
    mariadbd --user=mysql \
             --datadir=/var/lib/mysql \
             --socket=/run/mysqld/mysql.sock \
             --pid-file=/run/mysqld/mysql.pid \
             --skip-networking &

    MARIA_PID=$!

    echo "🔎 MariaDB socket’in oluşması bekleniyor..."
    while [ ! -S /run/mysqld/mysql.sock ]; do
        sleep 1
    done
    sleep 2

    echo "🔧 İlk kullanıcı ve yetkiler ayarlanıyor..."
    mysql -u root --socket=/run/mysqld/mysql.sock <<EOSQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}' WITH GRANT OPTION;
FLUSH PRIVILEGES;
EOSQL

    echo "🛑 Geçici mariadbd kapatılıyor..."
    sleep 3
    mysqladmin -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown --socket=/run/mysqld/mysql.sock
fi

# --- 3. HER BAŞLATMADA GÜNCELLEME VE TEMİZLİK ---
echo "🔧 Kullanıcı kayıtları ve izinler her başlatmada güncelleniyor..."
(
    sleep 3
    for i in $(seq 1 20); do
        if mariadb --user=root --password="${MYSQL_ROOT_PASSWORD}" -e "SELECT 1" >/dev/null 2>&1; then
            mariadb --user=root --password="${MYSQL_ROOT_PASSWORD}" <<EOSQL
DROP USER IF EXISTS '${MYSQL_USER}'@'localhost';
DROP USER IF EXISTS '${MYSQL_USER}'@'127.0.0.1';
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOSQL
            echo "🔐 Kullanıcı izinleri güncellendi."
            break
        fi
        sleep 2
    done
) &

echo "MYSQL_ROOT_PASSWORD =  $MYSQL_ROOT_PASSWORD    MYSQL_DATABASE = $MYSQL_DATABASE   MYSQL_USER = $MYSQL_USER      MYSQL_PASSWORD = $MYSQL_PASSWORD  "

echo "🚀 MariaDB başlatılıyor..."
exec "$@"
