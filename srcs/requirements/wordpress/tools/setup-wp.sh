Waits for MariaDB, then runs wp core download, wp config create, wp core install, and wp user create only if WordPress isn’t already installed. It ends with exec php-fpm -F.
