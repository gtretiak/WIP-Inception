#!/bin/bash
set -e

WP_PATH=/var/www/html

# Require the non-secret settings and secret file paths provided by Compose.
: "${WORDPRESS_DB_NAME:?WORDPRESS_DB_NAME is required}"
: "${WORDPRESS_DB_USER:?WORDPRESS_DB_USER is required}"
: "${WORDPRESS_DB_HOST:?WORDPRESS_DB_HOST is required}"
: "${WORDPRESS_DB_PASSWORD_FILE:?WORDPRESS_DB_PASSWORD_FILE is required}"
: "${WP_TITLE:?WP_TITLE is required}"
: "${WP_URL:?WP_URL is required}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is required}"
: "${WP_ADMIN_PASSWORD_FILE:?WP_ADMIN_PASSWORD_FILE is required}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL is required}"
: "${WP_USER:?WP_USER is required}"
: "${WP_USER_PASSWORD_FILE:?WP_USER_PASSWORD_FILE is required}"
: "${WP_USER_EMAIL:?WP_USER_EMAIL is required}"

read_secret() {
    if [ ! -s "$1" ]; then
        echo "Missing or empty secret file: $1" >&2
        exit 1
    fi
    cat "$1"
}

# Read credentials from Docker secret mounts; never place passwords in the image.
DB_PASSWORD=$(read_secret "$WORDPRESS_DB_PASSWORD_FILE")
ADMIN_PASSWORD=$(read_secret "$WP_ADMIN_PASSWORD_FILE")
USER_PASSWORD=$(read_secret "$WP_USER_PASSWORD_FILE")

case "${WP_ADMIN_USER,,}" in
    *admin*)
        echo "WP_ADMIN_USER must not contain 'admin' or 'administrator'." >&2
        exit 1
        ;;
esac

mkdir -p "$WP_PATH"

# Download WordPress only when the persistent web volume does not contain its core files.
if [ ! -f "$WP_PATH/wp-includes/version.php" ]; then
    wp core download --path="$WP_PATH" --allow-root
fi

# Keep an existing config and installation intact across container restarts.
if [ ! -f "$WP_PATH/wp-config.php" ]; then
    wp config create \
        --dbname="$WORDPRESS_DB_NAME" \
        --dbuser="$WORDPRESS_DB_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost="$WORDPRESS_DB_HOST" \
        --dbprefix="${WORDPRESS_TABLE_PREFIX:-wp_}" \
        --skip-check \
        --path="$WP_PATH" \
        --allow-root
fi

# Install the site once, then add the regular account only if it is missing.
if ! wp core is-installed --path="$WP_PATH" --allow-root >/dev/null 2>&1; then
    wp core install \
        --url="$WP_URL" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --path="$WP_PATH" \
        --allow-root
fi

if ! wp user get "$WP_USER" --field=ID --path="$WP_PATH" --allow-root >/dev/null 2>&1; then
    wp user create "$WP_USER" "$WP_USER_EMAIL" \
        --role=author \
        --user_pass="$USER_PASSWORD" \
        --path="$WP_PATH" \
        --allow-root
fi

# PHP-FPM runs in the foreground as PID 1 so the container receives stop signals.
chown -R www-data:www-data "$WP_PATH"
exec php-fpm8.2 -F
