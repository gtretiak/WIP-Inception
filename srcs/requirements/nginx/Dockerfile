# Base image, pinned to Debian Bookworm.
FROM debian:bookworm

# Installing Nginx and OpenSSL, then cleaning up apt cache to reduce image size
RUN apt-get update && apt-get install -y \
    nginx \
    openssl \
    gettext-base \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Ensuring nginx runs as the www-data user and group with the correct UID and GID for compatibility with other services
RUN usermod -u 33 www-data && groupmod -g 33 www-data

# Creating SSL certificate folder
RUN mkdir -p /etc/nginx/ssl

# Replacing the Nginx configuration file into the container
COPY conf/nginx.conf /etc/nginx/nginx.conf.template
# SSL script generation 
COPY tools/generate_ssl.sh /usr/local/bin/

# Making the SSL generation script executable
RUN chmod +x /usr/local/bin/*.sh

# Documents the port, runs the script
EXPOSE 443
ENTRYPOINT ["generate_ssl.sh"]
