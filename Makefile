LOGIN = $(shell whoami)
COMPOSE_FILE = srcs/docker-compose.yml
DATA_DIR = /home/$(LOGIN)/data

.PHONY: all build up down start stop clean fclean re

all: build

# Build images and start containers
build:	
	mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress \
 	docker compose -f $(COMPOSE_FILE) up -d --build

# Start containers in detached mode
up:
	docker compose -f $(COMPOSE_FILE) up -d

# Start containers without building
start:
	docker compose -f $(COMPOSE_FILE) start

# Stop and remove containers, networks, and volumes
down:
	docker compose -f $(COMPOSE_FILE) down

# Stop containers without removing them
stop:
	docker compose -f $(COMPOSE_FILE) stop

# Remove containers, networks, images, and volumes
clean:
	docker compose -f $(COMPOSE_FILE) down --rmi all --volumes	

# Remove all data and prune Docker system
fclean: clean
	sudo rm -rf $(DATA_DIR)/*
	docker system prune -af

re: fclean all
