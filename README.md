*This project has been created as part of the 42 curriculum by mivogel.*

# Inception

## Description

Inception is a 42 school system administration project. The goal is to deploy a small web infrastructure using **Docker Compose**, where each service runs in a dedicated container built from a custom `Dockerfile` on **Debian Bookworm** — no pre-built service images.

The stack exposes a **WordPress** site over **HTTPS** (TLSv1.2/TLSv1.3) via **NGINX**, backed by **MariaDB**. Containers communicate over an isolated bridge network; data is persisted via volumes bound to the host.

```
[Browser] ──HTTPS:443──▶ [nginx] ──FastCGI:9000──▶ [wordpress/PHP-FPM] ──▶ [mariadb:3306]
```

| Container   | Port                   | Role                                |
|-------------|------------------------|-------------------------------------|
| `nginx`     | 443 (host)             | HTTPS reverse proxy,TLS termination |
| `wordpress` | 9000 (internal)        | WordPress + PHP-FPM 8.2             |
| `mariadb`   | 3306 (internal)        | MySQL-compatible database           |

**Main design choices:**
- All images built from `debian:bookworm`; no official service images used.
- Self-signed TLS certificate generated at build time with OpenSSL.
- WordPress configured via WP-CLI at first start (no web installer).
- Credentials injected via `.env` at compose time; never baked into images.
- `restart: always` on all containers.

---

## Concepts

### Docker & Docker Compose

**Docker** packages applications into isolated **containers** that share the host kernel but have their own filesystem and processes. A **Dockerfile** defines an **image** (read-only template); `docker run` creates a **container** (running instance).

**Docker Compose** orchestrates multi-container apps via a single `docker-compose.yml` file. Instead of multiple `docker run` commands, you declare all services, networks, and volumes, then `docker compose up` starts everything. Containers communicate by service name automatically.

**Image with vs without Compose:**  
The image itself is identical. The difference is **orchestration**—Compose manages multiple containers, networking, and dependencies declaratively; standalone Docker requires manual coordination via CLI flags.

### Directory Structure

```
srcs/
├── docker-compose.yml        # Orchestrates all services
├── .env                      # Secrets (gitignored)
└── requirements/
    ├── mariadb/              # Each service has its own:
    │   ├── Dockerfile        # - Build instructions
    │   ├── conf/             # - Config files
    │   └── tools/            # - Setup scripts
    ├── nginx/
    └── wordpress/
```

**Why?** Service isolation (each has its own context), config separation (easy to modify without rebuilds), and security (secrets in `.env`, not hardcoded). Scalable and maintainable.

### Virtual Machines vs Docker

| Aspect     | Virtual Machine                        | Docker Container                 |
|------------|----------------------------------------|----------------------------------|
| Isolation  | Full OS via hypervisor                 | Kernel namespaces & cgroups      |
| Boot time  | Minutes                                | Milliseconds                     |
| Footprint  | Several GB (full OS)                   | Tens of MB (shared kernel)       |
| Use case   | Multiple OS families, strict isolation | Microservices, reproducible envs |

Docker is the right fit here: lightweight, fast, and sufficient for three Linux services on the same host.

### Secrets vs Environment Variables

| Aspect     | Environment Variables        | Docker Secrets                         |
|------------|------------------------------|----------------------------------------|
| Storage    | `.env` file / shell env      | `tmpfs` in container (`/run/secrets/`) |
| Visibility | Visible in `docker inspect`  | Never in env or process list           |
| Use case   | Non-sensitive config         | Passwords, tokens, keys                |

This project uses a `.env` file (gitignored). In production, **Docker Secrets** would be preferred as they are memory-only and invisible to inspection.

### Docker Network vs Host Network

| Aspect       | Bridge Network                   | Host Network                          |
|--------------|----------------------------------|---------------------------------------|
| Isolation    | Each container has its own NIC   | Shares host network stack             |
| Port mapping | Explicit `ports:` declaration    | Binds directly to host ports          |
| Security     | Inter-container traffic isolated | Container can reach all host services |

A custom bridge network (`inception`) is used. Only `nginx` is exposed externally; `wordpress` and `mariadb` are reachable only by service name inside the network.

### Docker Volumes vs Bind Mounts

| Aspect      | Docker Volumes               | Bind Mounts      |
|-------------|------------------------------|------------------|
| Managed by  | Docker daemon                | Host path        |
| Portability | Portable                     | Host-dependent   |
| Host access | Via `docker volume` commands | Direct path      |

Named volumes with `driver: local` + `driver_opts: type: none, o: bind` are used — bind mounts registered as Docker volumes, keeping data directly accessible under `~/data/`.

---

## Instructions

### Prerequisites

- Docker ≥ 20.10 and Docker Compose plugin v2
- Add to `/etc/hosts`: `127.0.0.1 mivogel.42.fr`
- Create `srcs/.env`:

### Makefile

| Target        | Action                           |
|---------------|----------------------------------|
| `make`        | Build images + start stack       |
| `make build`  | Build images only                |
| `make up`     | Start containers only            |
| `make down`   | Stop containers                  |
| `make clean`  | Stop + prune images/networks     |
| `make fclean` | Full cleanup including host data |
| `make re`     | Full rebuild                     |

Open **https://mivogel.42.fr** after `make` (accept the self-signed certificate warning).

---

## Resources

- [Docker docs](https://docs.docker.com/) · [Compose reference](https://docs.docker.com/compose/compose-file/) · [Networking](https://docs.docker.com/network/) · [Volumes](https://docs.docker.com/storage/volumes/) · [Secrets](https://docs.docker.com/engine/swarm/secrets/)
- [NGINX docs](https://nginx.org/en/docs/) · [MariaDB KB](https://mariadb.com/kb/en/documentation/) · [WP-CLI](https://developer.wordpress.org/cli/commands/) · [PHP-FPM](https://www.php.net/manual/en/install.fpm.configuration.php)
- [Containers vs VMs](https://www.docker.com/resources/what-container/) · [FastCGI + NGINX](https://nginx.org/en/docs/http/ngx_http_fastcgi_module.html) · [WP-CLI quick start](https://make.wordpress.org/cli/handbook/quick-start/)

### AI Usage

**GitHub Copilot** was used for: Drafting this README. Debugging `setup.sh` scripts (MariaDB init, WordPress WP-CLI config), NGINX configuration, debugging compose networking and volume permission issues. All suggestions were reviewed and tested before use.