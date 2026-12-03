#!/bin/bash
set -e

: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
: "${MYSQL_PASSWORD_FILE:?MYSQL_PASSWORD_FILE is required}"
: "${MYSQL_ROOT_PASSWORD_FILE:?MYSQL_ROOT_PASSWORD_FILE is required}"

read_secret() {
    if [ ! -s "$1" ]; then
        echo "Missing or empty secret file: $1" >&2
        exit 1
    fi
    cat "$1"
}

# Read Docker secrets from their mounted files.
MYSQL_PASSWORD=$(read_secret "$MYSQL_PASSWORD_FILE")
MYSQL_ROOT_PASSWORD=$(read_secret "$MYSQL_ROOT_PASSWORD_FILE")

for identifier in "$MYSQL_DATABASE" "$MYSQL_USER"; do
    case "$identifier" in
        *[!A-Za-z0-9_]*|'')
            echo "MYSQL_DATABASE and MYSQL_USER may contain only letters, digits, and underscores." >&2
            exit 1
            ;;
    esac
done

MYSQL_PASSWORD_SQL=$(printf '%s' "$MYSQL_PASSWORD" | sed "s/'/''/g")
MYSQL_ROOT_PASSWORD_SQL=$(printf '%s' "$MYSQL_ROOT_PASSWORD" | sed "s/'/''/g")

DATADIR=/var/lib/mysql
SOCKET=/run/mysqld/mysqld.sock

mkdir -p "$DATADIR" /run/mysqld
# Initialize system tables only when this data directory has not been initialized.
if [ ! -d "$DATADIR/mysql" ]; then
    chown -R mysql:mysql "$DATADIR" /run/mysqld
    mariadb-install-db --user=mysql --datadir="$DATADIR"
fi
chown mysql:mysql "$DATADIR" /run/mysqld

# Use a temporary server with networking disabled for first-time database provisioning.
mariadbd --user=mysql --datadir="$DATADIR" --socket="$SOCKET" --skip-networking &
server_pid=$!

attempt=0
# Wait for the temporary server's local socket to respond before provisioning.
until mariadb-admin --socket="$SOCKET" ping --silent >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 60 ] || ! kill -0 "$server_pid" 2>/dev/null; then
        echo "Temporary MariaDB server failed to start." >&2
        exit 1
    fi
    sleep 1
done

if mariadb --socket="$SOCKET" --user=root --execute='SELECT 1' >/dev/null 2>&1; then
    mariadb_args=(--socket="$SOCKET" --user=root)
else
    mariadb_args=(--socket="$SOCKET" --user=root --password="$MYSQL_ROOT_PASSWORD")
fi

mariadb "${mariadb_args[@]}" <<EOF
# Escape password quotes above and disable backslash escapes for predictable SQL literals.
SET SESSION sql_mode = 'NO_BACKSLASH_ESCAPES';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD_SQL}';
ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD_SQL}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD_SQL}';
FLUSH PRIVILEGES;
EOF

mariadb-admin --socket="$SOCKET" --user=root --password="$MYSQL_ROOT_PASSWORD" shutdown
wait "$server_pid"

# Replace the temporary server with MariaDB listening on the configured network port.
exec mariadbd --user=mysql --datadir="$DATADIR" --socket="$SOCKET"
