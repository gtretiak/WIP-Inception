LOGIN ?= $(shell sed -n 's/^LOGIN=//p' srcs/.env 2>/dev/null)
ifeq ($(strip $(LOGIN)),)
$(error LOGIN is missing or empty in srcs/.env)
endif

COMPOSE_FILE = srcs/docker-compose.yml
DATA_DIR = /home/$(LOGIN)/data
COMPOSE = LOGIN=$(LOGIN) docker compose --env-file srcs/.env -f $(COMPOSE_FILE)

.PHONY: all build up down start stop clean fclean re

all: up

# Build the service images.
build:
	$(COMPOSE) build

# Create the host paths required by the named volumes, then build and start the stack.
up:
	mkdir -p "$(DATA_DIR)/mariadb" "$(DATA_DIR)/wordpress"
	$(COMPOSE) up -d --build

# Start containers without rebuilding.
start:
	$(COMPOSE) start

# Stop and remove containers and network while keeping data.
down:
	$(COMPOSE) down

# Stop containers without removing them.
stop:
	$(COMPOSE) stop

# Remove containers, networks, images, and named volumes.
clean:
	$(COMPOSE) down --rmi all --volumes

# Remove only this project's persisted data.
fclean: clean
	sudo rm -rf -- "$(DATA_DIR)/mariadb" "$(DATA_DIR)/wordpress"

# Rebuild the stack from scratch.
re: fclean all
