#!/bin/bash
# Probar suites del repo CODE-deb
for s in trixie bookworm debian12 latest stable; do
  R=$(curl -sL -o /dev/null -w '%{http_code}' -m 10 "https://www.collaboraoffice.com/repos/CollaboraOnline/CODE-deb/dists/$s/InRelease")
  echo "$s: $R"
done
echo "--- listado raiz del repo ---"
curl -sL -m 10 'https://www.collaboraoffice.com/repos/CollaboraOnline/CODE-deb/' 2>/dev/null | grep -oE 'href="[^"]+"' | head -10
echo "--- que dice el sources del script original ---"
sed -n '70,90p' ~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks/solar-supplemental-review/environment/tools/mcp_servers/nextcloud_browser/scripts/install.sh | cut -c1-130
echo "PROBE_DONE"
