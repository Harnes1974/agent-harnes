#!/bin/bash
# Diagnosticar HF token y opciones de tasks-dir
echo "=== token HF existente? ==="
ls -la /root/.cache/huggingface/token /home/cruz_sanchez/.cache/huggingface/token 2>/dev/null
env | grep -i HF_ | sed 's/=.*/=<set>/' | head -3
grep -rl 'HF_TOKEN' /root/setup/*.sh /home/cruz_sanchez/*.env 2>/dev/null | head -3

echo ""
echo "=== caches de tasks disponibles ==="
ls /root/.cache/plebench/tasks/ 2>/dev/null
ls /home/cruz_sanchez/.cache/plebench/tasks/ 2>/dev/null

echo ""
echo "=== commit con el que corrio el piloto ==="
python3 -c "
import json
d=json.load(open('/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev/engineers-estimate-check__gRxLqEp/agent/result.json'))
print('task_checksum:', str(d.get('task_checksum'))[:60])
print('source:', str(d.get('source'))[:80])
" 2>/dev/null

echo ""
echo "=== el cache viejo tiene las 29 completas + parche collabora ==="
ls /root/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks 2>/dev/null | wc -l
grep -c 'www.collaboraoffice' /root/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks/solar-supplemental-review/environment/tools/mcp_servers/nextcloud_browser/scripts/install.sh 2>/dev/null

echo ""
echo "=== como acepto el piloto el download? revisar si piloto uso cache o download ==="
grep -iE 'download|commit|cache' /home/cruz_sanchez/logs/neon_pilot.log 2>/dev/null | head -5 | cut -c1-130
echo "HF_DIAG_DONE"
