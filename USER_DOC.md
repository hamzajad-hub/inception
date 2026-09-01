# Inception — User Documentation

## 1. Overview

This project is a small web stack built with Docker. It provides three main services:

* **NGINX** — Web server and HTTPS entry point.
* **WordPress** — Content management system used to create and manage the website.
* **MariaDB** — Database server used by WordPress to store website data.

The services communicate through a private Docker network.

The website is accessed through HTTPS on port **443**.

---

## 2. Starting the Project

Make sure Docker and Docker Compose are installed and running.

From the root of the repository, run:

```bash
make
```

The Makefile builds the Docker images and starts the containers.

You can also use:

```bash
make up
```

To check that the containers are running:

```bash
docker ps
```

You should see the following services:

```text
nginx
wordpress
mariadb
```

Their status should be `Up`.

---

## 3. Stopping the Project

To stop the project, run:

```bash
make down
```

or, depending on the Makefile configuration:

```bash
docker compose down
```

This stops and removes the containers while keeping the persistent volumes.

To stop the containers without removing them:

```bash
docker compose stop
```

To start stopped containers again:

```bash
docker compose start
```

---

## 4. Accessing the Website

The website is available through HTTPS:

```text
https://hajadid.42.fr
```

If the domain is configured locally, make sure it resolves to the machine running Docker.

The website is served by NGINX on port **443**.

Because the project uses a self-signed TLS certificate, the browser may display a security warning. This is expected for a local development environment.

---

## 5. Accessing the WordPress Administration Panel

The WordPress administration panel is available at:

```text
https://hajadid.42.fr/wp-admin
```

Log in using the WordPress administrator credentials stored in the project's secrets/configuration.

The administrator can use this panel to:

* Create and edit posts.
* Manage pages.
* Manage users.
* Change WordPress settings.
* Manage the website content.

---

## 6. Credentials

Credentials are not hard-coded into the Docker Compose configuration.

The project uses:

```text
.env
```

for configuration variables and:

```text
secrets/
```

for sensitive passwords.

Important files include:

```text
.env
secrets/db_password.txt
secrets/db_root_password.txt
secrets/credentials.txt
```

The database credentials include:

```text
MYSQL_DATABASE
MYSQL_USER
MYSQL_PASSWORD
MYSQL_ROOT_PASSWORD
```

WordPress credentials include the administrator and secondary user credentials.

Do not commit real passwords or other sensitive credentials to a public repository.

---

## 7. Checking That the Services Are Running

### Check running containers

```bash
docker ps
```

The three main containers should be running:

```text
nginx
wordpress
mariadb
```

### Check NGINX logs

```bash
docker logs nginx
```

### Check WordPress logs

```bash
docker logs wordpress
```

A successful WordPress startup should include messages such as:

```text
MariaDB connection successful!
WordPress installed successfully.
Starting PHP-FPM...
```

### Check MariaDB logs

```bash
docker logs mariadb
```

MariaDB should report:

```text
mysqld: ready for connections.
```

---

## 8. Checking the Database

To connect to MariaDB:

```bash
docker exec -it mariadb mariadb -u root -p
```

Enter the MariaDB root password.

Then:

```sql
SHOW DATABASES;
```

Select the WordPress database:

```sql
USE wordpress;
```

Check that it contains tables:

```sql
SHOW TABLES;
```

For example, WordPress should contain tables such as:

```text
wp_posts
wp_users
wp_options
wp_usermeta
```

You can also check the WordPress users:

```sql
SELECT ID, user_login, user_email FROM wp_users;
```

Exit MariaDB with:

```sql
EXIT;
```

---

## 9. Basic Troubleshooting

If a container is restarting, check its logs:

```bash
docker logs <container_name>
```

For example:

```bash
docker logs wordpress
docker logs mariadb
docker logs nginx
```

Check all containers:

```bash
docker ps -a
```

If a container has stopped, inspect its status and logs before removing volumes or rebuilding the project.

Persistent data should not be deleted unless you intentionally want to reset the project.
