#!/bin/bash
# Medir costo real del piloto neon — tokens por tarea
R=/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev

echo "=== tokens por tarea (de result/trajectory) ==="
for D in "$R"/*/; do
  T=$(basename "$D" | sed 's/__.*//')
  echo "--- $T ---"
  # buscar usage en result.json del trial
  RES=$(find "$D" -name 'result.json' 2>/dev/null | grep -v verifier | head -1)
  if [ -n "$RES" ]; then
    python3 -c "
import json,sys
try:
    d=json.load(open('$RES'))
    u=d.get('usage') or d.get('token_usage') or {}
    print('usage keys:', list(d.keys())[:12])
    if u: print('usage:', u)
except Exception as e: print('err', e)
" 2>/dev/null | head -4
  fi
done

echo ""
echo "=== tokens desde proxy log (litellm registra usage) ==="
grep -o 'prompt_tokens=[0-9]*' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | tail -3
grep -oE '"prompt_tokens":[0-9]+|"completion_tokens":[0-9]+' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | tail -4

echo ""
echo "=== alternativa: trajectory con usage ==="
for D in "$R"/*/; do
  T=$(basename "$D" | sed 's/__.*//')
  TR=$(find "$D" -name 'trajectory*.json' 2>/dev/null | head -1)
  [ -z "$TR" ] && TR=$(find "$D" -name '*.jsonl' 2>/dev/null | head -1)
  echo "--- $T: $(basename $TR 2>/dev/null) ---"
done
echo "COST_MEASURE_DONE"
