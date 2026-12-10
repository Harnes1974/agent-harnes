#!/bin/bash
# Pulso de la corrida gemma: posts, gpu, contenedores, primeras senales de trabajo
P1=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null || echo 0)
sleep 120
P2=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null || echo 0)
echo "posts: $P1 -> $P2 (delta $((P2-P1)) en 120s)"
echo ""
echo "--- gpu ---"
nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader 2>/dev/null
echo ""
echo "--- contenedores ---"
docker ps --format '{{.Names}} | {{.Status}}' 2>/dev/null | head -6
echo ""
echo "--- errores proxy ---"
grep -i 'error\|exception' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null | grep -v 'cost\|register' | tail -3 | cut -c1-140
echo ""
echo "--- tareas en marcha ---"
ls /home/cruz_sanchez/runs/devset-gemma-1/attempt1/jobs/dev/ 2>/dev/null | grep '__' | head -4
echo ""
echo "--- eval log tail ---"
grep -vi 'fetching' /home/cruz_sanchez/logs/devset-gemma-1.log 2>/dev/null | tail -3 | cut -c1-135
