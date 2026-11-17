*This project has been created as part of the 42 curriculum by gtretiak*
# Inception

## The problem we solve
Each application requires installation of multiple third-party software and packages. In order to collaborate and work together, every user (developer) should configure their local development environment. However, setting up the environment is a tedious process. The installation steps can be potentially different depending on the operating system and system configuration. Different applications also require multiple versions of a specific software, so managing dependencies across applications becomes difficult. A container holds everything required to run an app.

## Description
The Inception project is about orchestrating multiple services using Docker and Docker Compose. Each service runs in its own container, with a single responsibility.

The goal is to create a LEMP stack:
    L stands for Linux as the operating system
    E for Nginx (pronounced as “Engine X”) as the web server
    M for Mariadb as the database
    P for PHP as a server-side scripting language that communicates with server and database Every component of the stack communicates with each other.

The required architecture is a three-tier web system:
User Browser
     |
     | HTTPS (public port 443)
     v
1) NGINX - edge layer - traffic router (entry point; HTTP request parsing; TLS termination (HTTPS decryption); static file serving (if any); reverse proxy)
     |
     | FastCGI (private port 9000)
     v
2) WordPress - application layer (PHP-FastCGI Process Manager; handles application logic, executing PHP scripts via its interpreter; it contains WP source files)
     |
     | SQL protocol (private port 3306)
     v
3) MariaDB - data layer (database, storage and SQL parsing)

NGINX handles external communication and TLS
WordPress handles application logic
MariaDB handles persistent data
Docker network handles internal communication
Volumes handle persistence
PID 1 defines container lifecycle

## Instructions
General Guidelines

    Virtual Machine: Complete the project within a Virtual Machine.
    Source Files: Place all configuration files in the srcs folder.
    Makefile: Create a Makefile at the root directory to build Docker images using docker-compose.yml.
    Documentation: Familiarize yourself with Docker and related technologies through available documentation.

Mandatory Part
Infrastructure Setup:

    NGINX: Container with TLSv1.2 or TLSv1.3 only.
    WordPress + PHP-FPM: Container with WordPress and PHP-FPM installed and configured.
    MariaDB: Container with MariaDB only. ### Volumes:
    Volume for WordPress database.
    Volume for WordPress website files.
    Docker Network: Create a network to connect your containers.
    Restart Policy: Ensure containers restart on crash.

Restrictions:

    No host network, --link, or links: Use a dedicated network defined in docker-compose.yml.
    No Infinite Loops: Avoid commands like tail -f, sleep infinity, or while true.
    No Latest Tag: Do not use the latest tag for Docker images.
    No Passwords in Dockerfiles: Use environment variables for configuration.

Configuration:

    WordPress: Create two users in the database; avoid using usernames like admin or administrator.
    Volumes Path: Available in /home/login/data on the host machine.
    Domain Configuration: Configure your domain to point to your local IP address (e.g., login.42.fr).

How to Run the Project

- Clone the Repository
- Configure Environment Variables: edit the .env file in the srcs directory to set up your environment variables
- Build and Start Containers: run make to build Docker images and start the containers

## Resources (including how you used AI).
https://www.freecodecamp.org/news/docker-vs-vm-key-differences-you-should-know/
https://en.wikipedia.org/wiki/Copy-on-write?ref=devopscube.com
https://araq.notion.site/Docker-Fundamentals-266a28f6376749b1935e3c2c91bf0333
https://ostechnix.com/getting-started-with-docker/
https://ostechnix.com/a-brief-introduction-to-dockerfile/
https://tomd.xyz/why-containers-wont-talk/

## Comparisons 

- VM vs Docker.
Both simulate isolated environments to run applications while managing dependencies and configurations.
However:
1) VM boots its own guest OS virtualizing hardware, whereas Docker virtualizes only the application layer with OS, being compatible with Linux Kernel. Because of that, Docker containers are more vulnerable if the host OS gets insecure.
2) Docker image is lightweight (Kb), whereas VM might be Gb or even Tb is size. Therefore, starting a VM is equivalent to setting up a standalone machine whereas Docker provides near-native performance. 
3) For VMs - the hypervisor isolates the OS's guests. For containers - Docker Daemon isolates the containers

- Secrets vs Env Vars.

- Docker Network vs Host Network.
Containers communicate through a private virtual network created by Docker. They don't use localhost, nor physical IPs. Instead they communicate using their names and built-in DNS system handles the resolution automatically; such network is called bridge - every container that starts gets automatically added to this network. Also, they might be separated between custom networks (with --net NAME flag on creating a container; they are superior to the default bridge network), so that they are not mixed up and the containers can use names instead of IP addresses which might change over time, so that is more practical. 
On the contrary, host network is not isolated for containers, it's host machine's network with its IP address.
With "None" network containers are not attached to any network and therefore don't have access to the external network or other containers.
With "Overlay" network standalone containers can communicate with each other or with a docker swarm service.
With "Macvlan" network containers related to legacy applications requiring to be directly connected to the physical network, assigned with MAC addresses making their virtual network interfaces appear to be a physical one.

- Volumes vs Bind Mounts.
Containers are stateless, so on container restart or shut down - filesystem and environment start fresh too. Volumes exist to store data (installation files, themes, uploads, configuration, database state, etc.) beyond container lifecycle in an abstract physical location. Each service has the respective volume which is basically a virtual disk that can be shared with other containers.
We can:
1) attach or detach volume to the containers
2) share volumes among different containers
3) decouple containers from storage
4) store volume on remote host or cloud

For the assignment, we need volumes for the database and for the WordPress files.

Bind Mounts expose host filesystem directly, meaning we specify the directory on the host machine to store data, which breaks portability and introduces host dependency.
