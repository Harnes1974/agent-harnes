#!/bin/bash
# Monitor detallado del kit check
echo "--- docker ps -a (ultimos) ---"
docker ps -a --format '{{.Names}} | {{.Status}}' 2>&1 | head -8

echo "--- imagenes plebench ---"
docker images 2>/dev/null | grep -i ple | head -4

echo "--- logs kit check recientes ---"
find /home/cruz_sanchez/.cache/plebench -type f -mmin -10 2>/dev/null | head -10

echo "--- contenido dir trabajo agent-harnes ---"
ls -la /home/cruz_sanchez/.cache/plebench/agent-harnes/ 2>/dev/null | head -12

echo "--- ultimas lineas de cualquier log ---"
for f in $(find /home/cruz_sanchez/.cache/plebench -name '*.log' -mmin -15 2>/dev/null | head -3); do
  echo ">>> $f"
  tail -4 "$f" 2>/dev/null | cut -c1-140
done

echo "--- ollama ---"
curl -s -m 2 http://localhost:11434/api/ps 2>/dev/null | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    ms = d.get('models', [])
    print('cargado:', ms[0]['name'][:30] if ms else 'no')
except Exception:
    print('sin respuesta')
"
echo "--- kit check corre? ---"
pgrep -f 'kit check' >/dev/null && echo SI || echo NO
