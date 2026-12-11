#!/bin/bash
# Inspeccionar el script install.sh de nextcloud_browser que falla
CACHE=~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks
S="$CACHE/solar-supplemental-review/environment/tools/mcp_servers/nextcloud_browser/scripts/install.sh"
echo "=== install.sh existe? ==="
ls -la "$S" 2>/dev/null | head -2

echo ""
echo "=== seccion postgres/collabora del script ==="
grep -n -iE 'postgres|collabora|sqv|gpg|apt-key|keyring' "$S" 2>/dev/null | head -20 | cut -c1-135

echo ""
echo "=== contexto lineas postgres ==="
LN=$(grep -n -i 'postgresql' "$S" 2>/dev/null | head -1 | cut -d: -f1)
if [ -n "$LN" ]; then
  sed -n "$((LN-8)),$((LN+20))p" "$S" | cut -c1-135
fi
echo "INSTALL_INSPECT_DONE"
