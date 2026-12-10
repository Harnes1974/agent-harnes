#!/bin/bash
# Verificar proceso hermes via /proc (ps no existe en la imagen)
SC=plebench-serve-27580ebc04b9
echo "=== procesos python/hermes en serve container via /proc ==="
docker exec "$SC" bash -c '
for pid in /proc/[0-9]*; do
  cmd=$(tr "\0" " " < "$pid/cmdline" 2>/dev/null | cut -c1-100)
  case "$cmd" in *hermes*|*python*|*run_agent*) echo "${pid#/proc/}: $cmd";; esac
done' 2>/dev/null | head -6
echo ""
echo "=== working dir del agente: archivos escritos ==="
docker exec "$SC" bash -c 'ls -lat /root/ 2>/dev/null | head -6; echo "---"; find / -maxdepth 3 -name "*.md" -newer /opt/harness/bin -type f 2>/dev/null | grep -v proc | head -5' 2>/dev/null | head -10
echo ""
echo "=== gpu: inferencia continua? 3 muestras 20s ==="
for i in 1 2 3; do nvidia-smi --query-gpu=utilization.gpu,power.draw --format=csv,noheader 2>/dev/null; sleep 20; done
echo ""
echo "=== posts delta 60s ==="
P1=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null)
sleep 60
P2=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null)
echo "posts: $P1 -> $P2 (delta $((P2-P1))/min)"
echo "VERIFY_DONE"
