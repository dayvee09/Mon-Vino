#!/usr/bin/env bash
# Copy this AlpineCraft working tree onto the WSL Linux filesystem.
# Run from a WSL shell, not from Windows and not from inside the Dev Container.
#
# Usage:
#   ./scripts/use-wsl-workspace.sh
#   ./scripts/use-wsl-workspace.sh ~/src/alpinecraft
set -euo pipefail

if [ -f /.dockerenv ]; then
  echo "Run this script from a WSL shell on the host, then reopen that folder in the Dev Container." >&2
  exit 1
fi

if ! grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null; then
  echo "This script is for WSL. Clone or copy the repo onto the Linux filesystem, then open that folder." >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-$HOME/alpinecraft}"

if [ "$ROOT" = "$DEST" ]; then
  echo "Already working from $DEST"
  exit 0
fi

src_fs="$(findmnt -n -o FSTYPE -T "$ROOT" 2>/dev/null || true)"
case "$src_fs" in
  9p|v9fs|drvfs|fuse.drvfs)
    ;;
  *)
    echo "Current tree is already on ${src_fs:-a native filesystem}: $ROOT"
    echo "Open this folder in Cursor and reopen it in the Dev Container."
    exit 0
    ;;
esac

mkdir -p "$(dirname "$DEST")"
echo "Copying $ROOT → $DEST (excluding generated dependency and build trees)"
rsync -a \
  --exclude node_modules \
  --exclude '**/node_modules' \
  --exclude dist \
  --exclude '**/dist' \
  --exclude build \
  --exclude '**/build' \
  --exclude target \
  --exclude '**/target' \
  "$ROOT"/ "$DEST"/

echo
echo "Working copy is now on the WSL filesystem:"
echo "  $DEST"
echo "Open that folder in Cursor, then: Dev Containers: Reopen in Container"
echo "The original Windows path can stay as a backup; Docker should bind-mount the WSL copy."
