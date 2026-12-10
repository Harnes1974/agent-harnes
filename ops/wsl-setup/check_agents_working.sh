#!/bin/bash
# Verificar que los agentes hacen trabajo real: tool calls, archivos, actividad
R=/home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev
echo "=== tareas activas y lineas de log de agente ==="
ls "$R" 2>/dev/null | grep '__' | while read j; do
  L="$R/$j/agent/agent-harnes.txt"
  WC=$(wc -l < "$L" 2>/dev/null || echo 0)
  A=$(find "$R/$j/artifacts" -type f 2>/dev/null | wc -l)
  echo "$j | harnes lines: $WC | artifact files: $A"
done
echo ""
echo "=== delta posts en 90s ==="
P1=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null)
sleep 90
P2=$(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null)
echo "posts: $P1 -> $P2 (delta $((P2-P1)))"
echo ""
echo "=== muestra actividad reciente del agente ==="
LATEST=$(ls -t "$R"/*/agent/agent-harnes.txt 2>/dev/null | head -1)
tail -6 "$LATEST" 2>/dev/null | cut -c1-140
echo ""
echo "=== errores recientes proxy ==="
grep -i 'error' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null | grep -vi 'cost\|spend\|register' | tail -3 | cut -c1-130
echo "AGENT_CHECK_DONE"
