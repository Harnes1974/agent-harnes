#!/bin/bash
# Checar rewards del experimento 1-paralelo devset-gemma-5-1p
cd /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev 2>/dev/null || { echo "sin dir de jobs"; exit 1; }

echo "=== REWARDS EXPERIMENTO 1-PARALELO ==="
for v in */verifier/reward.json; do
  python3 - "$v" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    task = sys.argv[1].split('/')[0].split('__')[0]
    print(f"task: {task}")
    print(f"  reward: {d.get('reward','?')}")
    cand = str(d.get('candidate',''))[:110]
    if cand and cand != 'None': print(f"  veredicto: {cand}")
except Exception as e:
    print(sys.argv[1][:45], 'err:', str(e)[:40])
PYEOF
done

echo ""
echo "=== grade.log detalle ==="
GL=$(find . -name 'grade.log' 2>/dev/null | head -1)
if [ -n "$GL" ]; then
  echo "($GL)"
  cat "$GL" 2>/dev/null | head -14 | cut -c1-125
fi

echo ""
echo "=== progreso actual ==="
ls -d */ 2>/dev/null | head -5
echo "CHECK_EXP_DONE"
