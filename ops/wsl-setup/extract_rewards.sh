#!/bin/bash
# Extraer rewards reales de verifier/reward.json de cada tarea completada
cd /home/cruz_sanchez/runs/devset-gemma-4/attempt1/jobs/dev 2>/dev/null || exit 1

echo "=== REWARDS REALES ==="
total=0; count=0
for v in */verifier/reward.json; do
  python3 - "$v" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    task = sys.argv[1].split('/')[0].split('__')[0]
    # probar claves comunes
    val = None
    if isinstance(d, dict):
        for k in ('reward', 'score', 'value'):
            if k in d: val = d[k]; break
        if val is None: val = json.dumps(d)[:80]
    else:
        val = d
    print(f"{task:45s} | {val}")
except Exception as e:
    print(sys.argv[1][:45], 'err:', str(e)[:40])
PYEOF
done | sort

echo ""
echo "=== reward.txt fallback para las que falten ==="
for t in */verifier/reward.txt; do
  echo "$(echo $t | cut -d/ -f1 | cut -d_ -f1-3 | head -c40): $(cat $t 2>/dev/null | head -c40)"
done 2>/dev/null | head -8
echo "REWARDS_DONE"
