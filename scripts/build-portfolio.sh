#!/usr/bin/env bash
# Package the AlpineCraft static portfolio into dist/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SITE="$ROOT/apps/portfolio"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$ROOT/dist/portfolio-release-$STAMP"
ARCHIVE="$ROOT/dist/portfolio-release-$STAMP.tar.gz"

echo "==> Packaging AlpineCraft portfolio"
rm -rf "$SITE/dist"
mkdir -p "$SITE/dist" "$OUT" "$ROOT/dist"
rsync -a --exclude dist --exclude target --exclude Cargo.toml --exclude Cargo.lock --exclude Trunk.toml --exclude src "$SITE"/ "$SITE/dist/"

rsync -a "$SITE/dist/" "$OUT/"
tar -czf "$ARCHIVE" -C "$ROOT/dist" "portfolio-release-$STAMP"

echo ""
echo "Portfolio release ready:"
echo "  Folder:  $OUT"
echo "  Archive: $ARCHIVE"
echo ""
echo "Upload to the server as /var/www/html/alpinecraft/"
echo "Or: ./scripts/deploy.sh portfolio"
