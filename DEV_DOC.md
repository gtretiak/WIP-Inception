# Developer Documentation

## 1. Set up the environment from scratch

### Prerequisites

- A Linux virtual machine (Debian recommended)
- Docker Engine and the Docker Compose plugin (`docker compose version` must work)
- `make` and `git`
- Your user in the `docker` group (or use `sudo`)

### Repository layout

```
.
├── Makefile
├── README.md / USER_DOC.md / DEV_DOC.md
├── .gitignore # must list srcs/.env and secrets/
├── secrets/ # git-ignored
│   ├── wp_credentials_admin.txt # WordPress administrator password
│   |── wp_credentials_user.txt # password of the WordPress user
│   ├── db_password.txt # MariaDB password of the WordPress DB user
│   └── db_root_password.txt # MariaDB root password
└── srcs/
    ├── docker-compose.yml
    ├── .env # git-ignored
    └── requirements/
        ├── mariadb/   (Dockerfile, .dockerignore, conf/, tools/)
        ├── nginx/     (Dockerfile, .dockerignore, conf/, tools/)
        └── wordpress/ (Dockerfile, .dockerignore, conf/, tools/)
```

### Configuration files

1. **Hosts entry** (root): `127.0.0.1 gtretiak.42.fr` in `/etc/hosts`.
2. **`srcs/.env`** (non-sensitive variables), for example:
   ```
   DOMAIN_NAME=gtretiak.42.fr

   # MariaDB
   MYSQL_DATABASE=wordpress
   MYSQL_USER=wp_user

   # WordPress
   WP_TITLE=Inception
   WP_ADMIN_USER=gtretiak_boss # must NOT contain admin/administrator
   WP_ADMIN_EMAIL=gtretiak@student.42.fr
   WP_USER=gtretiak
   WP_USER_EMAIL=gtretiak@student.42.fr
   ```
3. **`secrets/*.txt`**: one password per file, value only, no trailing spaces. Create them manually; they are never committed.
4. Make sure `.gitignore` contains `srcs/.env` and `secrets/` **before the first commit**.

Secrets are declared in `docker-compose.yml` and appear in containers as files under `/run/secrets/<secret_name>`. Scripts read them, e.g. `DB_PASS=$(cat /run/secrets/db_password)`.

## 2. Build and launch
Run Make commands from the repository root. The Makefile reads `LOGIN` from `srcs/.env` and passes it to Docker Compose. It determines the host data directory `/home/<login>/data`.

### Makefile targets

1) `make` / `make all` / `make up` - Creates the host data directories (`/home/<login>/data/mariadb` and `/home/<login>/data/wordpress`), builds the images, starts the stack in the background (detached mode). Underlying command: `mkdir -p /home/<login>/data/{mariadb,wordpress}` then `docker compose --env-file srcs/.env -f srcs/docker-compose.yml up -d --build`
2) `make build` - Builds the service images without starting the containers. Underlying command: `docker compose --env-file srcs/.env -f srcs/docker-compose.yml build`
3) `make stop` - Stops containers without removing them. Underlying command: `docker compose --env-file srcs/.env -f srcs/docker-compose.yml stop`
4) `make start` - Restarts existing stopped containers without rebuilding. Underlying command: `docker compose --env-file srcs/.env -f srcs/docker-compose.yml start`
5) `make down` - Stops and removes containers and network; volumes and persistent data are kept. Underlying command: `docker compose --env-file srcs/.env -f srcs/docker-compose.yml down`
6) `make clean` - Removes containers, network, volumes, and the project's images. The host data directories are kept. Underlying command: `docker compose --env-file srcs/.env -f srcs/docker-compose.yml down --rmi all --volumes`
7) `make fclean` - `clean` plus irreversibly deletes the persisted data on the host (`/home/<login>/data/mariadb` and `/home/<login>/data/wordpress`). Underlying command: `clean`, then `sudo rm -rf /home/<login>/data/*`
8) `make re` - Full rebuild from zero. Underlying command: `fclean` then `all`

## 3. Useful commands

**Containers**
```
docker compose -f srcs/docker-compose.yml ps          # status
docker compose -f srcs/docker-compose.yml logs -f     # follow logs
docker logs <container>                               # logs of one container
docker exec -it mariadb bash                          # shell inside a container
docker exec -it wordpress wp --info --allow-root      # example: run WP-CLI
docker restart <container>
docker kill <container>                               # test the restart policy
```

**Images, volumes, networks**
```
docker images
docker volume ls
docker volume inspect <volume>                        # shows driver_opts and device path
docker network ls
docker network inspect inception
```

**Checks**
```
docker exec -it mariadb mariadb -u root -p            # open the DB shell
> SHOW DATABASES;
> SELECT user, host FROM mysql.user;
openssl s_client -connect gtretiak.42.fr:443 -tls1_2  # works
openssl s_client -connect gtretiak.42.fr:443 -tls1_1  # must fail
docker exec wordpress ps -o pid,cmd 1                 # PID 1 must be php-fpm
```

## 4. Where data is stored and how it persists

1) WordPress database (`mariadb_data`) is stored in `/home/gtretiak/data/mariadb` and mounted in mariadb: `/var/lib/mysql`
2) Website files (WP core, themes, uploads) (`wordpress_data`) are stored in `/home/gtretiak/data/wordpress` and mounted in wordpress and nginx: `/var/www/html`

- The volumes are **Docker named volumes** using the `local` driver with `driver_opts` (`type: none`, `o: bind`, `device: /home/gtretiak/data/...`). They are not bind mounts declared in the services. The host directories must exist before `up` (the Makefile creates them).
- Data survives `make down`, `make stop`, container crashes, and rebuilds of images. It is removed only by `make fclean` (or by manually deleting the directories).
- Initialization scripts (`tools/*.sh`) are written to be idempotent: MariaDB initializes the data directory only if it is empty, and the WordPress script runs `wp core install` only if WordPress is not yet installed. That is why restarts do not wipe or duplicate anything.

## 5. Development rules to keep in mind

- Pin base image versions (`debian:bookworm`, never `latest`).
- Each service runs in the foreground as PID 1: entrypoint scripts end with `exec`. No `tail -f`, `sleep infinity`, `while true`, or `bash` as main process.
- No passwords in Dockerfiles, scripts, or Git. Use `.env` for settings and secrets for passwords.
- No `network_mode: host`, `links:`, or `--link`; the `networks:` section is mandatory.
- Only NGINX publishes a port: `443:443`, where the first one is the host port, and the second one is the container port
- After editing a Dockerfile or script, rebuild with `docker compose -f srcs/docker-compose.yml up -d --build <service>`. After editing config copied into the image, a rebuild is required too.