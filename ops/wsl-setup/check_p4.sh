#!/bin/bash
# Estado limpio del piloto-4
echo "=== contenedores ==="
docker ps --format '{{.Names}} | {{.Status}}' 2>/dev/null | head -5

echo "=== actividad del agente (serve) ==="
SERVE=$(docker ps --format '{{.Names}}' 2>/dev/null | grep serve | head -1)
if [ -n "$SERVE" ]; then
  docker logs "$SERVE" 2>&1 | tail -6 | cut -c1-140
else
  echo "serve aun no levanta"
fi

echo "=== 429s despues del tier pagado? ==="
# los 130 acumulados son de la era gratis; compara si sube
grep -c '429' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | xargs -I{} echo "total 429: {} (era 130 al activar tier)"

echo "=== trafico reciente del proxy (ultimas 5 lineas no-vacias) ==="
grep -v '^$' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | tail -5 | cut -c1-130

echo "=== tiempo del proceso eval ==="
ps -o etime= -p $(pgrep -f 'eval/run.py' | head -1) 2>/dev/null || echo "eval no corre"
