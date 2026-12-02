#!/bin/bash
set -e
echo "Initializing MariaDB database..."

# Check if the database directory exists; if not, initialize the database
if [ ! -d "/var/lib/mariadb/${MYSQL_DATABASE}" ]; then
    echo "Initializing database: ${MYSQL_DATABASE} with user: ${MYSQL_USER}"
    mariadb-install-db --user=mysql --datadir=/var/lib/mariadb chown -R mysql:mysql /var/lib/mariadb
    
# Start the server (no networking for setup)
    echo "Starting temporary MariaDB server for setup..."
    mariadb --skip-networking --socket=/run/mysqld/mysqld.sock --user=mysql &
    pid="$!" # saving the PID
    
# Wait for MariaDB to be ready
    echo "Waiting for MariaDB to be ready..."
    until mariadb_admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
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
exec mysqld --user=mysql --datadir=/var/lib/mariadb --socket=/run/mysqld/mysqld.sock                        # becomes PID 1
