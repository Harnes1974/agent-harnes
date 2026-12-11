#!/bin/bash
# Parchear keyring URL en las 5 tareas rotas y verificar flat repo
CACHE=~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks

echo "=== verificar flat repo InRelease valido ==="
curl -sL -m 10 'https://www.collaboraoffice.com/repos/CollaboraOnline/CODE-deb/InRelease' 2>/dev/null | head -4 | cut -c1-100

echo ""
echo "=== verificar keyring directo www ==="
cd /tmp && rm -f ktest.gpg
curl -sL -m 12 'https://www.collaboraoffice.com/downloads/gpg/collaboraonline-release-keyring.gpg' -o ktest.gpg
ls -la ktest.gpg | awk '{print $5" bytes"}'
file ktest.gpg | cut -c1-70

echo ""
echo "=== aplicando parche a las 5 tareas ==="
for T in backfeed-energization-reply permission-to-operate-memo pre-application-capacity-response solar-supplemental-review solar-witness-test-package; do
  S="$CACHE/$T/environment/tools/mcp_servers/nextcloud_browser/scripts/install.sh"
  if [ -f "$S" ]; then
    cp "$S" "$S.bak"
    sed -i 's|wget -q https://collaboraoffice.com/downloads/gpg/|wget -q https://www.collaboraoffice.com/downloads/gpg/|' "$S"
    grep -c 'www.collaboraoffice.com/downloads/gpg' "$S" | xargs echo "$T parcheado, lineas con fix:"
  else
    echo "$T: install.sh NO encontrado"
  fi
done
echo "PATCH_DONE"
