#!/bin/bash
set -e
DB_ROOT_PASS=$(cat /run/secrets/db_root_password)
DB_PASS=$(cat /run/secrets/db_password)

if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
    mariadbd --user=mysql --skip-networking &      # temporary server
    until mariadb-admin ping --silent; do sleep 1; done
    mariadb -e "CREATE DATABASE ${MYSQL_DATABASE};
                CREATE USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
                GRANT ALL ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
                ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASS}';
                FLUSH PRIVILEGES;"
    mariadb-admin -uroot -p"${DB_ROOT_PASS}" shutdown
fi
exec mariadbd --user=mysql                          # becomes PID 1