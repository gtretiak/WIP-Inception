FROM debian:bookworm

# Installing necessary packages for WordPress and cleaning up apt cache to reduce image size
RUN apt-get update && apt-get install -y \
    php8.2-fpm \
    php8.2-mysql \
    php8.2-cli \
    php8.2-curl \
    php8.2-gd \
    php8.2-mbstring \
    php8.2-xml \
    php8.2-xmlrpc \
    php8.2-soap \
    php8.2-intl \
    php8.2-zip \
    wget \
    unzip \
    && ln -s /usr/sbin/php-fpm8.2 /usr/local/bin/php-fpm
    && rm -rf /var/lib/apt/lists/*

# Creating WordPress directory
WORKDIR /var/www/html

# Copying the WordPress configuration file for PHP-FPM
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/

# Copying the WordPress setup script into the container and making it executable
COPY tools/setup_wordpress.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/setup_wordpress.sh

EXPOSE 9000
ENTRYPOINT ["setup_wordpress.sh"]