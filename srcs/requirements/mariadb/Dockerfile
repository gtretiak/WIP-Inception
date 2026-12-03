# base image, pinned no latest version
FROM debian:bookworm

# 1st layer - Refreshing the package, installing MariaDB server and cleaning up apt cache to reduce image size
RUN apt-get update && apt-get install -y mariadb-server && rm -rf /var/lib/apt/lists/*

# creating the directory for MariaDB to store its socket and PID file + changing ownership + setting permissions
RUN mkdir -p /var/run/mysqld && chown -R mysql:mysql /var/run/mysqld && chmod 755 /var/run/mysqld

# replacing the configuration file
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/

# initialization script into the container
COPY tools/init-db.sh /usr/local/bin/

# making the script executable
RUN chmod +x /usr/local/bin/init-db.sh

# setting the entrypoint in an exec form to the MariaDB server (always runs on start)
ENTRYPOINT ["init-db.sh"]

# exposing the default port
EXPOSE 3306
