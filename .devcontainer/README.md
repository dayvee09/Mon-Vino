# Dev container

Shared defaults (versioned): `Dockerfile`, `devcontainer.json`, scripts, Apache config, and `docker-compose.example.yml`.

Local-only (gitignored): `docker-compose.yml` — your credentials and overrides.

Base image uses **Node 22**; `post-create.sh` then installs the version from the repo `.nvmrc`.

## Nested URLs

Apache on port **80**:

| URL (in container / forwarded) | Serves |
|--------------------------------|--------|
| `http://localhost/` | Small landing page |
| `http://localhost/monvino/` | Mon Vino React (proxied to CRA on `:3000`) |
| `http://localhost/api-php/` | PHP API (`apps/monvino/api-php`) |

Direct CRA (hot reload): `http://localhost:3000/monvino/`

## First-time setup (forks)

On WSL, copy this repo onto the Linux filesystem first (from a WSL shell, not from inside the container):

```bash
./scripts/use-wsl-workspace.sh
```

Open `~/alpinecraft` (or the path the script prints), then:

```bash
./scripts/dev-setup.sh
# or manually:
cp .devcontainer/docker-compose.example.yml .devcontainer/docker-compose.yml
# then set DB_PASSWORD / MYSQL_ROOT_PASSWORD in the gitignored compose file
```

Then **F1 → Dev Containers: Reopen in Container**.

`apps/monvino/client/node_modules` is a named Docker volume (`monvino-client-node-modules`). After changing Compose volumes, rebuild or recreate the Dev Container so the volume is attached. Startup makes that volume writable by the `node` user, then `npm install` can run. If `npm install` reports `EACCES` on `node_modules`, run `bash .devcontainer/ensure-node-modules.sh` and install again.

`DB_PASSWORD` comes from your local Compose file (not from `devcontainer.json`).

Apache starts automatically in two places:
1. when the `app` container starts (`docker-compose` `command`)
2. again when the IDE attaches (`postStartCommand` → `post-start.sh`)

Ports: React `3000`, Apache nested sites `80`, MariaDB `3306`.

On attach, `.devcontainer/configure-client-env.sh` writes `apps/monvino/client/.env.development.local`. Windows `9p`/`drvfs` mounts keep CRA polling so saves still hot-reload. A workspace on the WSL Linux filesystem uses native file events. Restart `npm start` after the first attach if the watcher mode just changed.

IDE file watching and search skip `node_modules`, `build`, `dist`, and leftover `target` trees.

After attach, start Mon Vino:

```bash
cd apps/monvino/client && npm start
# open http://localhost:3000/monvino/  or  http://localhost/monvino/
```

If the API ever returns HTTP 504: `sudo service apache2 restart`

If you change `apache-monvino.conf` or the Dockerfile, rebuild the container image (**Dev Containers: Rebuild Container**).

## Reopen locally + tear down

**F1 → Dev Containers: Reopen Folder Locally** stops the Compose stack (`shutdownAction: stopCompose`) but does **not** remove containers/networks.

To fully remove them (keep the DB volume):

```bash
docker compose -f .devcontainer/docker-compose.yml down
```

To also wipe MariaDB data and the `node_modules` volume:

```bash
docker compose -f .devcontainer/docker-compose.yml down -v
```

The Compose project name is fixed as `alpinecraft_devcontainer` so these commands match what Dev Containers started (workspace folder name on disk).

Database seed on first start: `apps/monvino/database/monvino-starter.sql`.
