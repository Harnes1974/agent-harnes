#!/bin/bash
# Diagnostico: piloto-4 final + alias juez + modelos cargados en proxy
echo "=== 1. piloto-4 termino? resultados ==="
if [ -f /home/cruz_sanchez/runs/pilot-4/results.json ]; then
  python3 -c "
import json
d = json.load(open('/home/cruz_sanchez/runs/pilot-4/results.json'))
print('score:', d.get('score'), '| complete:', d.get('complete'))
for t in d.get('tasks', []):
    print('task:', t.get('id'), '| status:', str(t.get('status'))[:80], '| seconds:', t.get('seconds'), '| graded_by:', str(t.get('graded_by'))[:40])
"
else
  echo "sin results.json aun"
  tail -4 /home/cruz_sanchez/logs/pilot-4.log 2>/dev/null | grep -v Fetching | cut -c1-140
fi

echo "=== 2. modelos que el proxy cargo realmente ==="
curl -s -m 5 -H "Authorization: Bearer ple-local-test-key-7f3a9b1c" http://localhost:4000/v1/models 2>/dev/null | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    for m in d.get('data', []):
        print('modelo:', m.get('id'))
except Exception as e:
    print('error parseando:', str(e)[:80])
" 2>/dev/null

echo "=== 3. test directo del alias judge-hydrogen ==="
curl -s -m 30 -X POST http://localhost:4000/v1/chat/completions \
  -H "Authorization: Bearer ple-local-test-key-7f3a9b1c" \
  -H "Content-Type: application/json" \
  -d '{"model": "judge-hydrogen", "messages": [{"role": "user", "content": "responde OK"}], "max_tokens": 20}' 2>/dev/null | head -c 300

echo ""
echo "=== 4. contexto del error 400 en proxy log ==="
grep -n 'Invalid model' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | tail -3 | cut -c1-160
