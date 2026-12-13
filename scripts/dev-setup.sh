#!/usr/bin/env bash
# First-time local setup (dev container or workstation).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API="$ROOT/apps/monvino/api-php"
CLIENT="$ROOT/apps/monvino/client"
DEVCONTAINER="$ROOT/.devcontainer"

# Local Docker Compose (gitignored) — default for forks / Dev Containers.
# Edit passwords in that copy only; the example keeps non-secret placeholders.
if [ ! -f "$DEVCONTAINER/docker-compose.yml" ] && [ -f "$DEVCONTAINER/docker-compose.example.yml" ]; then
  cp "$DEVCONTAINER/docker-compose.example.yml" "$DEVCONTAINER/docker-compose.yml"
  echo "Created .devcontainer/docker-compose.yml from example (local-only, not committed)."
fi

if [ ! -f "$API/config.local.php" ]; then
  cp "$API/config.local.example.php" "$API/config.local.php"
  # Dev container defaults (docker-compose db service)
  if [ "${DB_HOST:-}" = "db" ] || [ -f "$ROOT/.devcontainer/docker-compose.yml" ]; then
    cat > "$API/config.local.php" <<'PHP'
<?php
return [
    'db_host' => getenv('DB_HOST') ?: 'db',
    'db_name' => getenv('DB_NAME') ?: 'pw2',
    'db_user' => getenv('DB_USER') ?: 'monvino',
    'db_pass' => getenv('DB_PASSWORD') ?: 'change-me',
];
PHP
    echo "Created api-php/config.local.php (dev container DB settings)"
  else
    echo "Created api-php/config.local.php — edit credentials before running the API."
  fi
fi

if [ ! -f "$API/modeles/AccesBd.cls.php" ]; then
  cp "$API/modeles/AccesBd-template.cls.php" "$API/modeles/AccesBd.cls.php"
  echo "Created api-php/modeles/AccesBd.cls.php from template"
fi

if [ ! -f "$CLIENT/src/aws-exports.js" ]; then
  if [ -f "$CLIENT/src/aws-exports.example.js" ]; then
    cp "$CLIENT/src/aws-exports.example.js" "$CLIENT/src/aws-exports.js"
    echo "Created client/src/aws-exports.js from example — configure Cognito before auth works."
  fi
fi

"$ROOT/scripts/setup-git-hooks.sh"

echo "Dev setup complete."
if grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null && [ ! -f /.dockerenv ]; then
  src_fs="$(findmnt -n -o FSTYPE -T "$ROOT" 2>/dev/null || true)"
  case "$src_fs" in
    9p|v9fs|drvfs|fuse.drvfs)
      echo "This checkout is on a Windows drive (${src_fs}). For faster Docker I/O, run:"
      echo "  $ROOT/scripts/use-wsl-workspace.sh"
      ;;
  esac
fi
