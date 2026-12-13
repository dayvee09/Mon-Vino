#!/usr/bin/env bash
# Named Docker volumes are created as root. Make the Mon Vino node_modules
# volume writable by the Dev Container user before npm install / npm start.
set -euo pipefail

NODE_MODULES="/workspaces/alpinecraft/apps/monvino/client/node_modules"

if [ ! -d "$NODE_MODULES" ]; then
  sudo mkdir -p "$NODE_MODULES"
fi

if [ ! -w "$NODE_MODULES" ] || [ "$(stat -c '%U' "$NODE_MODULES")" != "$(id -un)" ]; then
  sudo chown -R "$(id -u):$(id -g)" "$NODE_MODULES"
fi
