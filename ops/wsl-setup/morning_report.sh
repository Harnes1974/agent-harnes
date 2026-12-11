#!/bin/bash
# Reporte post-crash: que sobrevivio de devset-gemma-4
cd /home/cruz_sanchez/runs/devset-gemma-4/attempt1/jobs/dev 2>/dev/null || exit 1

echo "=== RESULTADOS (tareas con result.json) ==="
for r in */result.json; do
  python3 - "$r" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    task = sys.argv[1].split('/')[0].split('__')[0]
    rw = d.get('reward', d.get('rewards', 'sin-reward'))
    print(f"{task:45s} | {json.dumps(rw)[:90]}")
except Exception as e:
    print(sys.argv[1][:40], 'parse error:', str(e)[:50])
PYEOF
done | sort

echo ""
echo "=== TAREAS INCOMPLETAS (dir existe, sin result.json) ==="
for d in */; do
  [ -f "${d}result.json" ] || echo "${d%/}" | cut -c1-55
done | head -10

echo ""
echo "=== ULTIMA LINEA DEL LOG (cuando murio) ==="
ls -la /home/cruz_sanchez/logs/devset-gemma-4.log 2>/dev/null
tail -3 /home/cruz_sanchez/logs/devset-gemma-4.log 2>/dev/null | cut -c1-130

echo ""
echo "=== ARTIFACTS EXPORTADOS? ==="
ls /home/cruz_sanchez/runs/devset-gemma-4/attempt1/ 2>/dev/null | head -8
find /home/cruz_sanchez/runs/devset-gemma-4 -maxdepth 3 -name 'artifacts' -type d 2>/dev/null | head -3
echo "MORNING_REPORT_DONE"
