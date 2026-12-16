*This project has been created as part of the 42 curriculum by gbodur.*

# Inception

## Description

**Inception** is a system administration project designed to introduce the fundamentals of virtualization, containerization, and service orchestration using Docker. The main goal is to build a small infrastructure consisting of NGINX, WordPress, and MariaDB inside a virtual machine, using custom Docker images.

Throughout the project, I learned how to configure communication between containers, manage persistent data, securely handle credentials, and provide HTTPS access using SSL/TLS. One of the main challenges was storing named volumes under `/home/gbodur/data/` without using bind mounts. I addressed this by configuring Docker's `data-root` through the Makefile setup process.

### Project Architecture and Design Choices

* **NGINX:** The only public entry point, serving WordPress over HTTPS on port 443 using TLS 1.2 and 1.3.
* **WordPress:** Runs with PHP-FPM 8.2 and uses WP-CLI for automatic installation and user creation.
* **MariaDB:** Stores WordPress data and initializes the database without a temporary background server in the entrypoint.
* **Docker Compose:** Manages the three services, their health checks, startup dependencies, network, and named volumes.
* **Project Structure:** The root Makefile manages the infrastructure. `srcs/` contains Docker Compose, custom Dockerfiles based on `debian:bookworm-slim`, service configuration files, entrypoint scripts, and `tools/setup-docker.sh`. The `secrets/` directory stores local credentials excluded from Git.

### Technical Comparisons

* **Virtual Machines vs Docker:** VMs run a complete guest operating system with its own kernel, while containers share the host kernel. I use a Debian VM to host the isolated Docker services.
* **Secrets vs Environment Variables:** Environment variables configure non-sensitive settings, while Docker Compose secrets provide passwords through files under `/run/secrets/`. Local secret files and `.env` are excluded from Git.
* **Docker Network vs Host Network:** A custom bridge network provides separate container networking and service-name resolution. Host networking shares the host's network namespace. Only NGINX publishes a port in this project.
* **Docker Volumes vs Bind Mounts:** Volumes are managed by Docker, while bind mounts directly map host paths. I use two standard named volumes for WordPress and MariaDB, stored under `/home/gbodur/data/docker/` through Docker's `data-root` configuration.

## Instructions

### Installation and Execution

1. **Prepare the Environment:** Use a dedicated Debian VM with Docker Engine, Docker Compose, Git, Make, OpenSSL, Python 3, and sudo access. Ensure Docker is running and port 443 is available.
2. **Clone the Repository:**
   ```bash
   git clone <repository-url> Inception
   cd Inception
   ```
3. **Configure the Environment:**
   Create a local `.env` file inside the `srcs/` directory:
   ```bash
   nano srcs/.env
   ```
   Define the required environment variables according to `DEV_DOC.md`. Ensure `HOST_LOGIN` matches the VM user and the domain resolves to the VM. For browser access inside the VM, add `127.0.0.1 gbodur.42.fr` to `/etc/hosts` if needed.

4. **Create Local Secrets (first installation only):**
   ```bash
   umask 077
   openssl rand -hex 32 > secrets/db_password.txt
   openssl rand -hex 32 > secrets/db_root_password.txt
   openssl rand -hex 32 > secrets/wp_admin_password.txt
   openssl rand -hex 32 > secrets/wp_user_password.txt
   ```
   Keep these files when reusing existing volumes. Never commit them to Git.
5. **Build and Run:** `make`

### How to Use

* **Website:** https://gbodur.42.fr
* **Administration Panel:** https://gbodur.42.fr/wp-admin/
* **Service Status:** `make ps`
* **Logs:** `make logs`
* **Stop:** `make down` (preserves named volumes).
* **Restart:** `make down && make`

A browser warning is expected because the TLS certificate is self-signed.

### Submission Details

* Each service is built from its own Dockerfile. No ready-made service images are used.
* Services run in the foreground and use health checks to manage startup dependencies.
* Evaluation tests covered HTTPS, TLS versions, database access, volume locations, WordPress users, VM reboot persistence, and changing the HTTPS port from 443 to 8443 and back.

For more details, see [USER_DOC.md](USER_DOC.md) and [DEV_DOC.md](DEV_DOC.md).

## Resources

### System Administration and Docker Concepts Studied

* **Containerization:** Dockerfiles, images, containers, PID 1, and foreground processes.
* **Networking:** Bridge networks, service-name resolution, port publishing, SSL/TLS, and FastCGI.
* **Persistent Storage:** Named volumes, bind mounts, and Docker daemon storage configuration.
* **Security and Initialization:** Docker secrets, file permissions, MariaDB initialization, and WordPress user management.

### AI Usage

* **Conceptual Research:** AI was used to understand Docker, virtualization, networking, TLS, and persistent storage.
* **Development Support:** AI was used for architectural suggestions, and evaluation preparation.

### References

* 42 Inception Subject PDF
* [Docker Documentation](https://docs.docker.com/)
* [Docker Compose](https://docs.docker.com/compose/)
* [Docker Volumes](https://docs.docker.com/engine/storage/volumes/)
* [Docker Daemon Configuration](https://docs.docker.com/engine/daemon/)
* [NGINX Documentation](https://nginx.org/en/docs/)
* [PHP-FPM Documentation](https://www.php.net/manual/en/install.fpm.php)
* [WP-CLI Handbook](https://make.wordpress.org/cli/handbook/)
* [MariaDB Documentation](https://mariadb.com/docs/)
* [kablosuzkedi Docker Tutorial](https://github.com/gkandemi/docker)
* [kablosuzkedi Docker Video Tutorial](https://www.youtube.com/playlist?list=PL_f2F0Oyaj4_xkCDqnRWp4p5ypjDeC0kO)
* [What is Docker?](https://gokhansengun.com/docker-nedir-nasil-calisir-nerede-kullanilir/)
* [WordPress Deployment with NGINX, PHP-FPM and MariaDB using Docker Compose](https://medium.com/swlh/wordpress-deployment-with-nginx-php-fpm-and-mariadb-using-docker-compose-55f59e5c1a)


## Acknowledgements
I would like to thank all 42 Istanbul students who shared their knowledge with me during my Inception learning process.
