FROM debian:bookworm

# Installing necessary packages for WordPress and cleaning up apt cache to reduce image size
RUN apt-get update && apt-get install -y \
    php8.2-fpm \ # PHP FastCGI Process Manager for handling PHP requests
    php8.2-mysql \ # PHP extension for MySQL database interaction
    php8.2-cli \ # Command-line interface for PHP
    php8.2-curl \ # PHP extension for making HTTP requests
    php8.2-gd \ # PHP extension for image processing
    php8.2-mbstring \ # PHP extension for multibyte string handling
    php8.2-xml \ # PHP extension for XML handling
    php8.2-xmlrpc \ # PHP extension for XML-RPC support
    php8.2-soap \ # PHP extension for SOAP support
    php8.2-intl \ # PHP extension for internationalization
    php8.2-zip \ # PHP extension for ZIP file handling
    wget \ # Utility for downloading files from the web
    unzip \ # Utility for extracting ZIP files
    && ln -s /usr/sbin/php-fpm8.2 /usr/local/bin/php-fpm #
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