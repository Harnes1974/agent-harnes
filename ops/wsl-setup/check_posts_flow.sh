#!/bin/bash
# Señal de vida definitiva: posts incrementando? errores de ollama?
P1=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_local.log 2>/dev/null)
echo "posts t0: $P1"
sleep 90
P2=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_local.log 2>/dev/null)
echo "posts t+90s: $P2"
D=$((P2 - P1))
echo "delta en 90s: $D"
if [ "$D" -gt 0 ]; then echo "VEREDICTO: agente VIVO y llamando al modelo"; else echo "VEREDICTO: flujo detenido - investigar"; fi
echo ""
echo "--- errores recientes proxy ---"
grep -i 'error\|exception\|failed' /home/cruz_sanchez/logs/proxy_local.log 2>/dev/null | grep -v 'cost\|register_model' | tail -4 | cut -c1-140
echo ""
echo "--- respuestas con tool_calls? (sample de logs litellm) ---"
grep -i 'tool' /home/cruz_sanchez/logs/proxy_local.log 2>/dev/null | tail -2 | cut -c1-130
echo ""
echo "--- estado jobs: algun resultado ya? ---"
ls /home/cruz_sanchez/runs/devset-local-1/attempt1/jobs/dev/data-hall-mep-routing__Aeeikzp/agent/ 2>/dev/null | head -5
echo "--- gpu ---"
nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader 2>/dev/null
