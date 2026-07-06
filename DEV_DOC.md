# Inception — Developer Documentation

## Prerequisites

- Docker ≥ 20.10 with the Compose plugin v2 (`docker compose`)
- `sudo` access (needed for `make fclean` to remove host data directories)
- Add the dev domain to `/etc/hosts`:
  ```bash
  echo "127.0.0.1 mivogel.42.fr" | sudo tee -a /etc/hosts
  ```

---

## Environment setup

Create `srcs/.env` (never commit this file):

```env
DOMAIN_NAME=mivogel.42.fr

MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_PASSWORD=<password>
MYSQL_ROOT_PASSWORD=<root_password>

WP_TITLE=Inception
WP_ADMIN=admin
WP_ADMIN_PASSWORD=<admin_password>
WP_ADMIN_EMAIL=admin@mivogel.42.fr
WP_USER=editor
WP_USER_PASSWORD=<editor_password>
WP_USER_EMAIL=editor@mivogel.42.fr
```

---

## Build and launch

```bash
make          # create ~/data/ dirs, build images, start stack
make build    # build only (no start)
make up       # start pre-built containers
make down     # stop and remove containers (volumes kept)
make clean    # down + prune images and networks
make fclean   # clean + remove Docker volumes and ~/data/
make re       # fclean then full rebuild
```

Internally `make` runs:
```bash
docker compose -f srcs/docker-compose.yml build
docker compose -f srcs/docker-compose.yml up -d
```

---

## Useful Docker commands

```bash
# Container status
docker compose -f srcs/docker-compose.yml ps

# Live logs
docker compose -f srcs/docker-compose.yml logs -f [nginx|wordpress|mariadb]

# Open a shell inside a container
docker exec -it nginx bash
docker exec -it wordpress bash
docker exec -it mariadb bash

# Rebuild a single service without restarting others
docker compose -f srcs/docker-compose.yml build wordpress
docker compose -f srcs/docker-compose.yml up -d --no-deps wordpress

# Inspect a volume
docker volume inspect inception_wordpress_data
docker volume inspect inception_mariadb_data

# List all volumes
docker volume ls
```

---

## Data persistence

All persistent data lives on the host under `~/data/`:

| Path                  | Volume name               | Content                |
|-----------------------|---------------------------|------------------------|
| `~/data/mariadb/`     | `inception_mariadb_data`  | MariaDB database files |
| `~/data/wordpress/`   | `inception_wordpress_data`| WordPress site files   |

Volumes are declared as `driver: local` with `type: none, o: bind` in `docker-compose.yml`, meaning they are bind mounts registered as named volumes. Data survives `make down` and `make clean` — only `make fclean` deletes it.

To back up:
```bash
tar czf backup-mariadb.tar.gz ~/data/mariadb
tar czf backup-wordpress.tar.gz ~/data/wordpress
```

---

## Project structure

```
srcs/
├── docker-compose.yml
├── .env                          # secrets (gitignored)
└── requirements/
    ├── nginx/
    │   ├── Dockerfile            # installs nginx + openssl, generates TLS cert
    │   └── conf/nginx.conf       # HTTPS server block, FastCGI proxy to wordpress:9000
    ├── wordpress/
    │   ├── Dockerfile            # installs php-fpm, wp-cli
    │   ├── conf/www.conf         # PHP-FPM pool config (listen = 0.0.0.0:9000)
    │   └── tools/setup.sh        # downloads WordPress, runs wp-cli install on first start
    └── mariadb/
        ├── Dockerfile            # installs mariadb-server
        ├── conf/50-server.cnf    # binds MariaDB to 0.0.0.0
        └── tools/setup.sh        # creates DB, user, sets root password on first start
```
