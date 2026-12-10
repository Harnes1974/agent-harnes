#!/bin/bash
# Verificacion limpia y compacta: esta el agente local trabajando de verdad?
OUT=/tmp/agent_check.txt
{
echo "posts proxy total: $(grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_local.log 2>/dev/null)"
echo "posts ultimos 5min: $(find /home/cruz_sanchez/logs/proxy_local.log -mmin -5 2>/dev/null | wc -l | xargs -I{} sh -c 'test {} -gt 0 && grep -c POST /home/cruz_sanchez/logs/proxy_local.log || echo 0')"
echo ""
echo "--- jobs activos y tamano de logs ---"
for J in /home/cruz_sanchez/runs/devset-local-1/attempt1/jobs/dev/*__*/; do
  N=$(basename "$J" | cut -c1-40)
  AL="$J/agent/agent-harnes.txt"
  SL="$J/agent/serve.log"
  if [ -f "$AL" ]; then
    echo "$N | harnes.txt $(wc -l < "$AL") lineas, modificado hace $(( $(date +%s) - $(stat -c %Y "$AL") ))s"
  elif [ -f "$SL" ]; then
    echo "$N | serve.log $(wc -l < "$SL") lineas, mod hace $(( $(date +%s) - $(stat -c %Y "$SL") ))s"
    tail -3 "$SL" | cut -c1-130
  else
    echo "$N | SIN LOGS DE AGENTE - dirs: $(ls "$J" 2>/dev/null | tr '\n' ' ')"
  fi
done
echo ""
echo "--- gpu actividad ---"
nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv,noheader 2>/dev/null
echo ""
echo "--- docker ---"
docker ps --format '{{.Names}} | {{.Status}}' 2>/dev/null | head -6
} > "$OUT" 2>&1
cat "$OUT"
