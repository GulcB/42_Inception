# User Documentation

## Available Services

The Inception project provides three services running in separate Docker containers:

* **MariaDB:** Stores WordPress data, including users, posts, pages, and comments.
* **NGINX:** Provides secure access to the website over HTTPS on port 443.
* **WordPress:** Provides a content management system for creating and managing website content.

## Starting and Stopping the Project

Run the following commands from the repository root:

* **Start the project:** `make`
* **Stop the project:** `make down`
* **Check service status:** `make ps`
* **View service logs:** `make logs`

Stopping the project does not delete the data stored in the named volumes.

## Accessing the Website

* **Website:** https://gbodur.42.fr
* **Administration Panel:** https://gbodur.42.fr/wp-admin/

A browser warning is expected because the TLS certificate is self-signed. HTTP access is not supported.

### WordPress Accounts

* **Administrator (`site_owner`):** Manages website content, users, and settings.
* **Author (`site_author`):** Creates and manages their own posts and can leave comments.

## Managing Credentials

Credentials are stored locally in the `secrets/` directory.

| File | Purpose |
|---|---|
| `db_password.txt` | MariaDB application user password |
| `db_root_password.txt` | MariaDB root password |
| `wp_admin_password.txt` | WordPress administrator password |
| `wp_user_password.txt` | WordPress author password |

Account names and non-sensitive configuration values are defined in `srcs/.env`.

Credential files must remain private and must never be committed to Git. Keep the existing files when restarting the project or reusing existing volumes.

Changing a secret file alone does not update the password of an existing account.

## Checking the Services

Check the container status:

```bash
make ps
```

MariaDB and WordPress should be healthy, and NGINX should be running.

Check HTTPS access:

```bash
curl -kI https://gbodur.42.fr
```

The expected response is `200 OK`.

If a service is not working correctly, inspect its logs:

```bash
make logs
```

## Data Persistence

WordPress and MariaDB use separate Docker named volumes. Website content and database records are preserved when containers are stopped, recreated, or the virtual machine is rebooted.

Do not remove these volumes unless you intend to permanently delete the stored data.
