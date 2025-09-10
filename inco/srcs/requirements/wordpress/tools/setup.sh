#!/bin/sh
set -e

# 📥 Credential bilgilerini env'e aktar
if [ -f /run/secrets/credentials ]; then
    set -o allexport
    . /run/secrets/credentials
    set +o allexport
else
    echo "❌ /run/secrets/credentials bulunamadı!"
    exit 1
fi

# 📥 DB şifresi ayrı bir secrets dosyasından alınıyorsa
[ -f /run/secrets/db_password ] && MYSQL_PASSWORD=$(cat /run/secrets/db_password)
# ✅ Gerekli değişkenleri kontrol et
REQUIRED_VARS="MYSQL_DATABASE MYSQL_USER MYSQL_PASSWORD WP_ADMIN_LOGIN WP_ADMIN_PASSWORD WP_ADMIN_EMAIL WP_USER_LOGIN WP_USER_PASSWORD WP_USER_EMAIL DOMAIN_NAME WP_TITLE"
for var in $REQUIRED_VARS; do
    if [ -z "$(eval echo \$$var)" ]; then
        echo "❌ Gerekli değişken eksik: $var"
        exit 1
    fi
done

# 📦 WordPress kurulumu yapılmamışsa başlat
if [ ! -f /var/www/html/wp-config.php ]; then
    echo "📦 WordPress kurulumu başlatılıyor..."

    if [ ! -f /var/www/html/wp-load.php ]; then
        echo "📁 Dizin temizleniyor..."
        find /var/www/html -mindepth 1 -delete

        echo "📦 WordPress indiriliyor..."
        wp core download --allow-root
    else
        echo "✅ WordPress zaten mevcut, indirme atlandı."
    fi

    # ⏳ MariaDB'nin hazır olmasını bekle
    echo "⏳ MariaDB bağlantısı bekleniyor..."
    until nc -z mariadb 3306; do
        echo "❌ MariaDB henüz hazır değil, yeniden deneniyor..."
        sleep 3
    done
    echo "✅ MariaDB hazır!"

    # ⚙️ wp-config.php oluştur
    echo "⚙️ wp-config.php oluşturuluyor..."
    wp config create --allow-root \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$MYSQL_PASSWORD" \
        --dbhost="mariadb:3306"

    # 🧱 WordPress'i kur
    echo "🧱 WordPress kuruluyor..."
    wp core install --allow-root \
        --url="${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_LOGIN}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}"

    # 👤 Kullanıcı ekle
    echo "👤 Kullanıcı ekleniyor..."
    wp user create "${WP_USER_LOGIN}" "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --allow-root
else
    echo "✅ WordPress zaten kurulmuş, işlem atlandı."
fi

# PHP-FPM foreground'da çalıştır
exec "$@"
