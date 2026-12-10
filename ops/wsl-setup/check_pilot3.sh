#!/bin/bash
# Verificacion limpia del estado real del piloto-3
echo "=== 1. procesos eval vivos ==="
ps aux 2>/dev/null | grep 'eval/run.py' | grep -v grep | head -3 | cut -c1-140
echo "(fin lista)"

echo "=== 2. sesion tmux ==="
tmux ls 2>/dev/null || echo "sin sesiones tmux"

echo "=== 3. contenedores docker ==="
docker ps --format '{{.Names}} | {{.Status}}' 2>/dev/null | head -5
echo "(fin contenedores)"

echo "=== 4. final de pilot3.log ==="
tail -8 /home/cruz_sanchez/logs/pilot3.log 2>/dev/null | grep -v Fetching | cut -c1-150

echo "=== 5. results.json de pilot-3 si existe ==="
if [ -f /home/cruz_sanchez/runs/pilot-3/results.json ]; then
  python3 -c "
import json
d = json.load(open('/home/cruz_sanchez/runs/pilot-3/results.json'))
print('score:', d.get('score'), '| complete:', d.get('complete'))
for t in d.get('tasks', []):
    print('task:', t.get('id'), '| status:', t.get('status'), '| seconds:', t.get('seconds'))
"
else
  echo "no hay results.json - corrida no termino"
fi

echo "=== 6. evidencia fallback en proxy ==="
grep -c '429' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | xargs -I{} echo "total 429s acumulados: {}"
tail -3 /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | cut -c1-130
