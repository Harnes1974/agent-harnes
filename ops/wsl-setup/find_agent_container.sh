#!/bin/bash
# Localizar el contenedor del agente harness y su estado
echo "=== TODOS los contenedores ==="
docker ps -a --format '{{.Names}} | {{.Status}}' 2>/dev/null | head -12
echo ""
echo "=== cual tiene proceso hermes/python de agente ==="
for c in $(docker ps --format '{{.Names}}' 2>/dev/null); do
  P=$(docker exec "$c" ps aux 2>/dev/null | grep -i 'hermes\|agent-harness\|run_agent' | grep -v grep | head -1 | cut -c1-90)
  [ -n "$P" ] && echo "$c: $P"
done
echo ""
echo "=== install del agente completado? buscar en serve container ==="
SC=$(docker ps --format '{{.Names}}' 2>/dev/null | grep 'serve' | head -1)
echo "serve container: $SC"
docker exec "$SC" bash -c 'ls /opt/harness/ 2>/dev/null | head -5; echo "---venv---"; ls /opt/harness/venv/bin/hermes 2>/dev/null && echo "hermes instalado" || echo "hermes NO instalado"' 2>/dev/null
echo ""
echo "=== logs internos del contenedor de entorno ==="
docker exec data-hall-mep-routing__jycmzyp__env-main-1 bash -c 'ls -la /logs/agent/ /logs/artifacts/ 2>/dev/null' 2>/dev/null | head -12
echo ""
echo "=== posts recientes: siguen fluyendo? ==="
grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null
echo ""
echo "=== procesos docker serve: que hace ==="
docker exec "$SC" ps aux 2>/dev/null | grep -v 'ps aux' | head -8 | cut -c1-125
echo "FIND_AGENT_DONE"
