#!/bin/bash
# Pulso devset-gemma-2: verificar que el modelo correcto fluye sin errores
P=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null)
echo "posts proxy acumulados: $P"
echo ""
echo "--- errores model not found (deben ser cero post-relaunch) ---"
grep -i 'ModelNotFound\|Invalid model' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null | tail -2 | cut -c1-130
echo "(fin errores)"
echo ""
echo "--- modelos pedidos recientemente ---"
grep -o 'model=[a-z0-9.-]*' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null | sort | uniq -c | sort -rn | head -5
echo ""
echo "--- gpu ---"
nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader 2>/dev/null
echo ""
echo "--- contenedores ---"
docker ps --format '{{.Names}}' 2>/dev/null | head -5
echo ""
echo "--- eval tail ---"
grep -vi 'fetching' /home/cruz_sanchez/logs/devset-gemma-2.log 2>/dev/null | tail -5 | cut -c1-135
