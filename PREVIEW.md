# Preview commands

Run these from `/workspaces/alpinecraft`, inside the Dev Container unless noted. After `cd apps/monvino/client`, do not run the same `cd` again.

Apache on port **80** starts with the container. MariaDB starts with Compose.

## Portfolio homepage

```bash
cd apps/portfolio && python3 -m http.server 8080
```

Open [http://localhost:8080/](http://localhost:8080/).

The site links to `/monvino/`. Those links work when the portfolio is served from Apache on port 80. On port 8080 they stay on the static server.

Packaged static copy:

```bash
./scripts/build-portfolio.sh
cd apps/portfolio/dist && python3 -m http.server 8080
```

## Mon Vino (React)

Install once after a fresh container or empty `node_modules` volume:

```bash
cd apps/monvino/client && npm install
```

Start the CRA dev server:

```bash
cd apps/monvino/client && npm start
```

Open:

| URL | What it is |
|-----|------------|
| [http://localhost:3000/monvino/](http://localhost:3000/monvino/) | CRA directly (hot reload) |
| [http://localhost/monvino/](http://localhost/monvino/) | Same app through Apache |

Login uses the API at `/api-php/`. Apache must be running for that.

## Mon Vino API

Apache serves the PHP API. No extra start command in the Dev Container.

```bash
curl -sI http://localhost/api-php/
```

Open [http://localhost/api-php/](http://localhost/api-php/).

If the API returns HTTP 504:

```bash
sudo service apache2 restart
```

## Local Apache landing page

```bash
curl -sI http://localhost/
```

Open [http://localhost/](http://localhost/). This is the Dev Container stub page, not the portfolio site.

## Static Mon Vino build

When you want the production bundle instead of CRA:

```bash
cd apps/monvino/client && npm run build
```

Open [http://localhost/monvino-static/](http://localhost/monvino-static/).

## Stop preview servers

- Portfolio static server: `Ctrl+C` in that terminal
- CRA: `Ctrl+C` in the `npm start` terminal
