#!/bin/bash
set -e

MYSQL_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(grep WP_ADMIN_PASSWORD /run/secrets/credentials | cut -d '=' -f2)
WP_USER_PASSWORD=$(grep WP_USER_PASSWORD /run/secrets/credentials | cut -d '=' -f2)

while ! mysqladmin ping -h mariadb -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent 2>/dev/null; do
    echo "Waiting for MariaDB connection..."
    sleep 2
done

echo "MariaDB connection successful!"

if ! wp core is-installed --allow-root --path='/var/www/wordpress' 2>/dev/null; then
    echo "WordPress is not installed. Installing..."

    if [ ! -f /var/www/wordpress/wp-config.php ]; then
        echo "Creating WordPress configuration..."

        wp config create --allow-root \
            --dbname="$MYSQL_DATABASE" \
            --dbuser="$MYSQL_USER" \
            --dbpass="$MYSQL_PASSWORD" \
            --dbhost=mariadb \
            --path='/var/www/wordpress'
    else
        echo "wp-config.php already exists, skipping config creation."
    fi

    echo "Installing WordPress core..."

    wp core install --allow-root \
        --url="$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_NAME" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_MAIL" \
        --skip-email \
        --path='/var/www/wordpress'

    echo "Creating secondary user..."

    if ! wp user get "$WP_USER_NAME" --allow-root --path='/var/www/wordpress' >/dev/null 2>&1; then
        wp user create --allow-root \
            "$WP_USER_NAME" "$WP_USER_MAIL" \
            --user_pass="$WP_USER_PASSWORD" \
            --role=author \
            --path='/var/www/wordpress'
    fi

    echo "WordPress configuration completed!"
else
    echo "WordPress already installed, skipping setup."
fi

echo "Starting PHP-FPM..."

exec php-fpm7.4 -F
