#!/bin/bash
set -e # Abort on errors
echo "Initializing MariaDB database..."

# Check if the database directory exists; if not, initialize the database
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    echo "Initializing database: ${MYSQL_DATABASE} with user: ${MYSQL_USER}"
    mkdir -p /var/lib/mysql /run/mysqld
    chown -R mysql:mysql /var/lib/mysql /run/mysqld
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
    
# Start the server (no networking for setup)
    echo "Starting temporary MariaDB server for setup..."
    mysqld --user=mysql --datadir=/var/lib/mysql --socket=/run/mysqld/mysqld.sock --skip-networking &
    pid="$!" # saving the PID
    
# Wait for MariaDB to be ready
    echo "Waiting for MariaDB to be ready..."
    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping --silent >/dev/null 2>&1; do
	    sleep 1
    done
    echo "MariaDB is ready!"
    
# Run setup SQL: create database and users
    echo "Running setup SQL..."
	mariadb --socket=/run/mysqld/mysqld.sock -u root << EOF
	ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
	CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
	CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
	GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
	FLUSH PRIVILEGES;
EOF

# Shut down temporary server
echo "Shutting down temporary MariaDB..."
mariadb_admin --socket=/run/mysqld/mysqld.sock -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown

# Wait for shutdown
wait "$pid" || true

fi

# Start MariaDB normally (with networking)
echo "Initialization complete. Starting MariaDB..."
exec mysqld --user=mysql --datadir=/var/lib/mysql --socket=/run/mysqld/mysqld.sock                        # becomes PID 1
