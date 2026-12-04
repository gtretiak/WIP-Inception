# base image, pinned, no latest version
FROM debian:bookworm

# 1st layer - Installing necessary packages for WordPress and cleaning up apt cache to reduce image size
RUN apt-get update && apt-get install -y \
    ca-certificates \
    php8.2-fpm \
    php8.2-mysql \
    php8.2-cli \
    php8.2-curl \
    php8.2-gd \
    php8.2-mbstring \
    php8.2-xml \
    php8.2-soap \
    php8.2-intl \
    php8.2-zip \
    wget \
    unzip \
    && ln -s /usr/sbin/php-fpm8.2 /usr/local/bin/php-fpm \
    && mkdir -p /run/php \
    && rm -rf /var/lib/apt/lists/*
# fpm - PHP FastCGI Process Manager for handling PHP requests
# mysql - PHP extension to talk to the database
# cli - Command-line interface for PHP
# curl - PHP extension for making HTTP requests (API calls, etc.)
# gd - PHP extension for uploaded image processing (resizing, cropping, etc.)
# mbstring - PHP extension for multibyte string handling (UTF-8)
# xml - PHP extension for XML handling
# soap - PHP extension for SOAP support
# intl - PHP extension for internationalization
# zip - PHP extension for ZIP file handling
# wget - Utility for downloading files from the web
# unzip - Utility for extracting ZIP files
# ln - Convenience symlink

# Setting WP-CLI version as a build argument for flexibility in specifying the version during the build process
ARG WP_CLI_VERSION=2.12.0

# 2nd layer - Downloading WP-CLI (WordPress Command Line Interface) and making it executable
RUN wget -q "https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar" \
      -O /usr/local/bin/wp \
    && chmod +x /usr/local/bin/wp \
    && php /usr/local/bin/wp --info

# 3rd layer - Creating WordPress directory
WORKDIR /var/www/html

# 4th layer - Overrides the default WordPress configuration file for PHP-FPM
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/

# 5th layer - Copying the WordPress setup script into the container and making it executable
COPY tools/setup-wp.sh /usr/local/bin/setup-wp.sh

# 6th layer - Making the WordPress setup script executable
RUN chmod +x /usr/local/bin/setup-wp.sh

# Exposing the default port for PHP-FPM
EXPOSE 9000

# Setting the entrypoint to the WordPress setup script, which will run when the container starts
ENTRYPOINT ["setup-wp.sh"]