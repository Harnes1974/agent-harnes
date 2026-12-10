#!/bin/bash
# Monitor robusto del piloto dev-set
echo "=== $(date +%H:%M:%S) ==="

echo "--- proceso eval/run.py ---"
PID=$(pgrep -f 'eval/run.py' | head -1)
if [ -n "$PID" ]; then
  ps -o etime= -p "$PID" | tr -d ' ' | xargs -I{} echo "corriendo hace {}"
else
  echo "NO corre (termino o murio)"
fi

echo "--- ultimas lineas pilot.log (sin fetching) ---"
tail -25 /home/cruz_sanchez/logs/pilot.log 2>/dev/null | grep -v '^Fetching' | tail -8 | cut -c1-150

echo "--- contenedores ---"
docker ps --format '{{.Names}} | {{.Status}}' 2>/dev/null | head -6

echo "--- agente activo? (logs del run) ---"
RUN=/home/cruz_sanchez/runs/pilot-1
if [ -d "$RUN" ]; then
  find "$RUN" -name 'serve.log' -mmin -5 2>/dev/null | head -1 | while read f; do
    echo "serve.log activo: $f"
    tail -3 "$f" 2>/dev/null | cut -c1-140
  done
  find "$RUN" -name '*.json' -path '*verifier*' 2>/dev/null | head -2
  ls "$RUN" 2>/dev/null | head -10
else
  echo "run dir no existe aun"
fi

echo "--- proxy/juez vivo ---"
curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && echo "proxy UP" || echo "proxy DOWN"
