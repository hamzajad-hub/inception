# Inception — Developer Documentation

## 1. Project Overview

This project implements a Docker-based web infrastructure composed of three services:

```text
                 HTTPS :443
                     |
                   NGINX
                     |
                 WordPress
                     |
                  MariaDB
```

The services run in separate Docker containers and communicate through a Docker network.

The main services are:

* **NGINX** — HTTPS reverse proxy/web server.
* **WordPress + PHP-FPM** — Website and PHP application.
* **MariaDB** — Relational database used by WordPress.

---

## 2. Prerequisites

Before building the project, install:

* Docker
* Docker Compose
* Make
* Git

Verify Docker:

```bash
docker --version
```

Verify Docker Compose:

```bash
docker compose version
```

Verify Make:

```bash
make --version
```

Docker must be running before launching the project.

---

## 3. Repository Structure

The repository is organized approximately as follows:

```text
inception/
├── Makefile
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/
│   ├── db_password.txt
│   ├── db_root_password.txt
│   └── credentials.txt
└── srcs/
    ├── docker-compose.yml
    ├── .env
    └── requirements/
        ├── nginx/
        ├── wordpress/
        └── mariadb/
```

The exact structure may contain additional source and configuration files.

---

## 4. Configuration

### Environment File

The Docker Compose configuration uses:

```text
srcs/.env
```

It contains non-secret configuration values such as:

```env
DOMAIN_NAME=hajadid.42.fr

MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser

WP_TITLE=Inception
WP_ADMIN_NAME=boss_hajadid
WP_ADMIN_MAIL=hajadid@student.42.fr

WP_USER_NAME=editor_hajadid
WP_USER_MAIL=editor@hajadid.42.fr
```

Passwords should be stored in the secrets directory rather than directly in the Compose file.

---

## 5. Secrets

The project uses Docker secrets.

The secrets are stored outside the `srcs` directory:

```text
secrets/
├── db_password.txt
├── db_root_password.txt
└── credentials.txt
```

The MariaDB service uses:

```text
db_password
db_root_password
```

The WordPress service uses:

```text
db_password
credentials
```

The database password is used by WordPress to connect to MariaDB.

The root database password is used for administrative access to MariaDB.

The credentials file contains the WordPress administrator and secondary-user credentials.

---

## 6. Building and Launching

From the repository root:

```bash
make
```

The Makefile normally invokes Docker Compose to build the images and start the infrastructure.

The project can also be started directly from the `srcs` directory:

```bash
docker compose up -d --build
```

To rebuild without using the Docker build cache:

```bash
docker compose build --no-cache
```

Then launch:

```bash
docker compose up -d
```

---

## 7. Makefile Commands

The Makefile provides shortcuts for common Docker operations.

Typical commands include:

```bash
make
```

Build and start the project.

```bash
make up
```

Start the infrastructure.

```bash
make down
```

Stop and remove the containers.

Check the Makefile itself to see all available targets:

```bash
cat Makefile
```

---

## 8. Docker Container Management

List running containers:

```bash
docker ps
```

List all containers, including stopped containers:

```bash
docker ps -a
```

View logs:

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

Follow logs in real time:

```bash
docker logs -f wordpress
```

Open a shell inside a container:

```bash
docker exec -it wordpress bash
```

Open a MariaDB client session:

```bash
docker exec -it mariadb mariadb -u root -p
```

Restart a service:

```bash
docker restart wordpress
```

Restart all Compose services:

```bash
docker compose restart
```

---

## 9. Docker Network

The services communicate through the Docker network created by Docker Compose.

List Docker networks:

```bash
docker network ls
```

Inspect the project network:

```bash
docker network inspect inception
```

The containers should be connected to the same network so that WordPress can reach MariaDB using:

```text
mariadb
```

and NGINX can communicate with WordPress through the configured PHP-FPM service.

---

## 10. Persistent Data

The project uses Docker volumes for persistent data.

Typical volumes are:

```text
mariadb_data
wordpress_data
```

MariaDB data is stored in:

```text
/var/lib/mysql
```

inside the MariaDB container.

WordPress files are stored in:

```text
/var/www/wordpress
```

inside the WordPress container.

The Docker volumes ensure that data survives container recreation.

List volumes:

```bash
docker volume ls
```

Inspect a volume:

```bash
docker volume inspect mariadb_data
```

or:

```bash
docker volume inspect wordpress_data
```

---

## 11. Important Warning About Volumes

Do not use:

```bash
docker compose down -v
```

unless you intentionally want to remove the project's persistent volumes.

The `-v` option removes the Compose volumes and can delete the MariaDB database and WordPress persistent data.

For a normal shutdown, use:

```bash
docker compose down
```

This removes the containers but keeps the persistent volumes.

---

## 12. Database Administration

Connect to MariaDB:

```bash
docker exec -it mariadb mariadb -u root -p
```

Inside MariaDB:

```sql
SHOW DATABASES;
```

Select the WordPress database:

```sql
USE wordpress;
```

List its tables:

```sql
SHOW TABLES;
```

Check WordPress users:

```sql
SELECT ID, user_login, user_email FROM wp_users;
```

Check the MariaDB version:

```sql
SELECT VERSION();
```

Exit:

```sql
EXIT;
```

---

## 13. Checking the Infrastructure

Check all containers:

```bash
docker ps
```

The expected services are:

```text
nginx
wordpress
mariadb
```

Check WordPress:

```bash
docker logs wordpress
```

Check MariaDB:

```bash
docker logs mariadb
```

Check NGINX:

```bash
docker logs nginx
```

If a service is restarting, use:

```bash
docker ps -a
```

and inspect its logs:

```bash
docker logs <container_name>
```

---

## 14. Rebuilding After Configuration Changes

After changing a Dockerfile:

```bash
docker compose build <service>
```

For example:

```bash
docker compose build wordpress
```

After changing Compose configuration or secrets, recreate the services:

```bash
docker compose down
docker compose up -d --build
```

Do not add `-v` unless the database and persistent data are intentionally being reset.

---

## 15. Data Persistence

The important persistent information includes:

### MariaDB

The MariaDB volume contains:

* WordPress database
* WordPress posts
* WordPress users
* WordPress settings
* Other database tables

### WordPress

The WordPress volume contains the WordPress application files and configuration generated during installation.

Because these directories are mounted through Docker volumes, recreating containers does not normally remove the stored data.

---

## 16. Useful Diagnostic Commands

Show container status:

```bash
docker ps -a
```

Show images:

```bash
docker images
```

Show volumes:

```bash
docker volume ls
```

Show networks:

```bash
docker network ls
```

Show Compose configuration:

```bash
docker compose config
```

View service logs:

```bash
docker compose logs
```

Follow logs:

```bash
docker compose logs -f
```

Inspect a container:

```bash
docker inspect <container_name>
```

Check resource usage:

```bash
docker stats
```

---

## 17. Development Workflow

A typical development workflow is:

```bash
# 1. Enter the project
cd inception

# 2. Check configuration
cat srcs/.env

# 3. Check secrets
ls secrets/

# 4. Build and start
make

# 5. Check containers
docker ps

# 6. Check logs if necessary
docker logs wordpress
docker logs mariadb
docker logs nginx

# 7. Make code/configuration changes

# 8. Rebuild the affected service
docker compose build <service>

# 9. Restart the infrastructure
docker compose up -d
```

When debugging, inspect logs before removing containers or volumes.
