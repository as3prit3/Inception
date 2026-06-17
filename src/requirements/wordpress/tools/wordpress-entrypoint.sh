#!/bin/sh
cd /var/www/html
set -e

if [ ! -e /etc/.firstrun ]; then
    sed -i 's/listen = 127.0.0.1:9000/listen = 9000/g' /etc/php82/php-fpm.d/www.conf
    touch /etc/.firstrun
fi


echo "Starting PHP-FPM..."
sleep 10
# WordPress installation
if [ ! -f wp-config.php ]; then
    echo "Wordpress in not installed. Installing..."
    
    wp core download --allow-root
    # Configure WordPress
    wp config create \
        --dbname=$WORDPRESS_DB_NAME \
        --dbuser=$WORDPRESS_DB_USER \
        --dbpass=$WORDPRESS_DB_PASSWORD \
        --dbhost=$WORDPRESS_DB_HOST \
        --allow-root
    
    
    echo "➡️ Running WordPress core install..."
    # Install WordPress
    wp core install \
        --url=$WORDPRESS_URL \
        --title=$WORDPRESS_TITLE \
        --admin_user=$WORDPRESS_ADMIN_USER \
        --admin_password=$WORDPRESS_ADMIN_PASSWORD \
        --admin_email=$WORDPRESS_ADMIN_EMAIL \
        --allow-root
    
    echo "➡️ Configuring Redis settings in wp-config.php..."
    wp config set WP_REDIS_HOST redis
    wp config set WP_REDIS_PORT 6379 --raw
    wp config set WP_CACHE true --raw
    wp config set FS_METHOD direct

    wp plugin install redis-cache --activate --allow-root
    wp redis enable --allow-root

    echo "✅ WordPress + Redis installation finished!"

    if [ -n "$WORDPRESS_USER2_LOGIN" ] && [ -n "$WORDPRESS_USER2_EMAIL" ] && [ -n "$WORDPRESS_USER2_PASSWORD" ]; then
        echo "Creating second WordPress user..."
        wp user create \
            "$WORDPRESS_USER2_LOGIN" \
            "$WORDPRESS_USER2_EMAIL" \
            --role="${WORDPRESS_USER2_ROLE:-author}" \
            --user_pass="$WORDPRESS_USER2_PASSWORD" \
            --allow-root
        echo "Second user created successfully!"
     else
        echo "Second user environment variables not set. Skipping user creation."
     fi


fi

exec /usr/sbin/php-fpm82 -F
