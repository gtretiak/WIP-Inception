FROM debian:bookworm

# installing MariaDB server and cleaning up apt cache to reduce image size
RUN apt-get update && apt-get install -y mariadb-server && rm -rf /var/lib/apt/lists/*

# creating directories and setting permissions for MariaDB
RUN mkdir -p /var/run/mysqld && chown -R mysql:mysql /var/run/mysqld && chmod 755 /var/run/mysqld

# copying configuration files and initialization script into the container
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/
COPY tools/init-db.sh /usr/local/bin/

# setting the entrypoint to the MariaDB server and exposing the default port
RUN chmod +x /usr/local/bin/init-db.sh

# Environment variables for MariaDB configuration (can be overridden at runtime)
ENV MYSQL_ROOT_PASSWORD=root \
    MYSQL_DATABASE=app_db \
    MYSQL_USER=app_user \
    MYSQL_PASSWORD=app_pass

ENTRYPOINT ["init-db.sh"]
EXPOSE 3306
