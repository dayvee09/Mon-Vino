# AlpineCraft

Local Docker development uses this one project for both apps: the AlpineCraft portfolio site and Mon Vino (React + PHP API + Cognito).

## Layout

| Path | Role |
|------|------|
| [`apps/portfolio/`](./apps/portfolio/) | AlpineCraft landing site |
| [PDF to EPUB converter](https://github.com/dayvee09/pdftoepubconverter) | Browser PDF to EPUB converter |
| [`apps/monvino/client/`](./apps/monvino/client/) | React frontend (`homepage`: `/monvino`) |
| [`apps/monvino/api-php/`](./apps/monvino/api-php/) | REST API |
| [`apps/monvino/database/`](./apps/monvino/database/) | Starter SQL |
| [`scripts/`](./scripts/) | Setup, build, deploy |
| [`.devcontainer/`](./.devcontainer/) | Docker / Apache local URLs |
| [`DEPLOYMENT.md`](./DEPLOYMENT.md) | Production / LAN deploy |

## Development

Requires **Node.js 20+** (see `.nvmrc`), or the **Dev Container**.

On WSL, keep this working copy on the Linux filesystem (`~/alpinecraft`), not on a Windows drive such as `D:\`. From a WSL shell:

```bash
./scripts/use-wsl-workspace.sh
```

Then open that WSL folder and **Reopen in Container**. Inside the container, `node_modules` lives on a Docker volume so npm and CRA read Linux storage.

```bash
./scripts/dev-setup.sh
cd apps/monvino/client && npm install && npm start
# → http://localhost:3000/monvino/
```

Preview commands for both apps: [`PREVIEW.md`](./PREVIEW.md).

In the container, Apache on port **80** mirrors a nested deploy:

| Local | Serves |
|-------|--------|
| `http://localhost/monvino/` | Mon Vino (proxied to CRA `:3000`) |
| `http://localhost/api-php/` | PHP API |

Database seed: `apps/monvino/database/monvino-starter.sql` (see its README).

### Local admin (no Cognito)

On the login screen, open **Connexion admin**:

| Field | Value |
|-------|--------|
| Email | `admin@example.com` |
| Password | `Admin123!` |

Change the password after first login via **Profil**. Cognito (Google / email) remains available for other users. Details: [`apps/monvino/database/README.md`](./apps/monvino/database/README.md).

## Build & deploy

```bash
./scripts/build-monvino.sh   # → dist/monvino-release-*
```

LAN deploy (SSH agent; no secrets in Git):

```bash
cp deploy.env.example deploy.env   # set DEPLOY_USER
ssh-copy-id youruser@192.168.0.105 # once
./scripts/build-monvino.sh
./scripts/deploy.sh
```

See **[DEPLOYMENT.md](./DEPLOYMENT.md)**.

## Scripts

| Script | Description |
|--------|-------------|
| `scripts/dev-setup.sh` | Local config (DB template, Git hooks) |
| `scripts/use-wsl-workspace.sh` | Copy the working tree onto the WSL Linux filesystem |
| `scripts/build-monvino.sh` | Build React + tarball |
| `scripts/deploy.sh` | rsync to server via SSH agent |
| `scripts/setup-git-hooks.sh` | Secret-blocking pre-commit hook |
| `scripts/untrack-sensitive.sh` | Untrack sensitive files from the index |
