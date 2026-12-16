# Developer Documentation

## Environment Setup

### Prerequisites

* Debian virtual machine
* Docker Engine and Docker Compose
* Git
* GNU Make
* OpenSSL
* Python 3
* sudo access

Ensure Docker is running and port 443 is available.

### Configuration

Create a local `.env` file inside the `srcs/` directory:

```bash
nano srcs/.env
```

Define the following environment variables:

```ini
HOST_LOGIN=gbodur
DOMAIN_NAME=gbodur.42.fr
HTTPS_PORT=443

MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user

WP_SITE_TITLE=Inception
WP_ADMIN_USER=site_owner
WP_ADMIN_EMAIL=owner@gbodur.42.fr

WP_USER=site_author
WP_USER_EMAIL=author@gbodur.42.fr
```

Ensure `HOST_LOGIN` matches the VM user. For local domain resolution inside the VM, add the following entry to `/etc/hosts` if needed:

```text
127.0.0.1 gbodur.42.fr
```

### Secrets

Generate the required credentials before the first installation:

```bash
mkdir -p secrets
umask 077

openssl rand -hex 32 > secrets/db_password.txt
openssl rand -hex 32 > secrets/db_root_password.txt
openssl rand -hex 32 > secrets/wp_admin_password.txt
openssl rand -hex 32 > secrets/wp_user_password.txt

chmod 600 secrets/*.txt
```

MariaDB passwords must contain 64 lowercase hexadecimal characters and must be different from each other.

The `.env` and credential files must remain local and must never be committed to Git. Keep the existing credentials when reusing existing volumes.

## Building and Running the Project

Run the following command from the repository root:

```bash
make
```

### Makefile Commands

| Command | Description |
|---|---|
| `make` | Configures Docker storage if necessary, builds images, and starts services. |
| `make setup` | Checks and configures Docker storage. |
| `make config` | Validates the Docker Compose configuration. |
| `make build` | Builds Docker images. |
| `make up` | Builds and starts services. |
| `make down` | Removes containers and the network while preserving volumes. |
| `make ps` | Displays service status. |
| `make logs` | Displays service logs. |

The `srcs/tools/setup-docker.sh` script manages Docker's `data-root` configuration. Automatic storage migration is prevented when existing Docker resources are detected.

## Managing Docker Resources

### Docker Compose Commands

Run these commands from the `srcs/` directory:

```bash
cd srcs

docker compose build
docker compose up -d
docker compose ps
docker compose logs
docker compose down
```

Docker storage must already be configured before launching the project directly through Docker Compose.

### Docker Inspection Commands

```bash
docker ps -a
docker images
docker network ls
docker network inspect inception_internal
docker volume ls
```

### Accessing MariaDB

From the `srcs/` directory:

```bash
docker compose exec mariadb mariadb -u root -p
```

Use the password stored in `secrets/db_root_password.txt`.

```sql
SHOW DATABASES;
USE wordpress;
SHOW TABLES;
SELECT ID, user_login FROM wp_users;
```

### Modifying the Configuration

To change the public HTTPS port, update `HTTPS_PORT` in `srcs/.env`.

Rebuild and restart the project from the repository root:

```bash
make down
make
```

For example, when using port 8443:

```bash
curl -kI https://gbodur.42.fr:8443
```

Restore port 443 after testing.

## Data Persistence

The project uses two Docker named volumes:

| Volume | Container Path |
|---|---|
| `inception_mariadb_data` | `/var/lib/mysql` |
| `inception_wordpress_data` | `/var/www/html` |

Docker's `data-root` is configured as `/home/gbodur/data/docker`.

The volume data is stored at the following host paths:

```text
/home/gbodur/data/docker/volumes/inception_mariadb_data/_data
/home/gbodur/data/docker/volumes/inception_wordpress_data/_data
```

Verify the volume locations using:

```bash
docker volume inspect inception_mariadb_data
docker volume inspect inception_wordpress_data
```

Named volumes preserve data when containers are stopped, removed, recreated, or the virtual machine is rebooted.

**Warning:** Running `docker compose down -v` or manually removing the named volumes permanently deletes the stored data.
