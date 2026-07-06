# Inception — User Documentation

## What this stack provides

| Service       | Description                                            | Access                         |
|---------------|--------------------------------------------------------|--------------------------------|
| **NGINX**     | HTTPS front-end, routes traffic to WordPress           | https://mivogel.42.fr          |
| **WordPress** | CMS — website + admin panel                            | https://mivogel.42.fr/wp-admin |
| **MariaDB**   | Database backend (internal only, not directly exposed) | —                              |

---

## Starting and stopping the project

```bash
# Start the full stack
make

# Stop containers (data is preserved)
make down

# Full cleanup (removes containers, images, and all local data)
make fclean
```

---

## Accessing the website

1. Open your browser and go to **https://mivogel.42.fr**
2. Accept the self-signed certificate warning.
3. The WordPress site is now visible.

### Administration panel

Go to **https://mivogel.42.fr/wp-admin** and log in with the admin credentials defined in `srcs/.env`:

```
WP_ADMIN=<your admin username>
WP_ADMIN_PASSWORD=<your admin password>
```

---

## Credentials

All credentials are stored in `srcs/.env` (never committed to git). Key variables:

| Variable              | Purpose                      |
|-----------------------|------------------------------|
| `WP_ADMIN`            | WordPress admin username     |
| `WP_ADMIN_PASSWORD`   | WordPress admin password     |
| `WP_USER`             | WordPress editor username    |
| `WP_USER_PASSWORD`    | WordPress editor password    |
| `MYSQL_USER`          | MariaDB application user     |
| `MYSQL_PASSWORD`      | MariaDB application password |
| `MYSQL_ROOT_PASSWORD` | MariaDB root password        |

---

## Checking that services are running

```bash
# List running containers and their status
docker compose -f srcs/docker-compose.yml ps

# View logs for a specific service (nginx / wordpress / mariadb)
docker compose -f srcs/docker-compose.yml logs nginx
docker compose -f srcs/docker-compose.yml logs wordpress
docker compose -f srcs/docker-compose.yml logs mariadb

# Follow logs in real time
docker compose -f srcs/docker-compose.yml logs -f
```

All three containers should show `running` status. If a container is restarting repeatedly, check its logs for errors.
