FROM debian:bullseye
 
# Installing Nginx and OpenSSL, then cleaning up apt cache to reduce image size
RUN apt-get update && apt-get install -y \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Ensuring nginx runs as the www-data user and group with the correct UID and GID for compatibility with other services
RUN usermod -u 33 www-data && groupmod -g 33 www-data

# Creating SSL directory
RUN mkdir -p /etc/nginx/ssl

# Copying the Nginx configuration file and SSL generation script into the container
COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY tools/generate_ssl.sh /usr/local/bin/

# Making the SSL generation script executable
RUN chmod +x /usr/local/bin/*.sh

EXPOSE 443
ENTRYPOINT ["generate_ssl.sh"]
