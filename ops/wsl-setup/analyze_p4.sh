#!/bin/bash
# Analisis de la corrida del agente en piloto-4: completo o colapso?
D=$(find /home/cruz_sanchez/runs/pilot-4/attempt1/jobs/dev -maxdepth 1 -type d -name 'les-mesh*' 2>/dev/null | head -1)
echo "dir: $D"
L="$D/agent/agent-harnes.txt"

if [ ! -f "$L" ]; then
  echo "no hay agent-harnes.txt"; ls "$D/agent/" 2>/dev/null | head -8
  exit 0
fi

echo "=== 1. mensajes del orchestrator ==="
grep -n 'harness:' "$L" 2>/dev/null | head -12 | cut -c1-150

echo "=== 2. errores API durante la corrida ==="
grep -ci '429\|RateLimit\|503\|ServiceUnavailable' "$L" 2>/dev/null | xargs -I{} echo "lineas error API: {}"
grep -ci 'model call failed' "$L" 2>/dev/null | xargs -I{} echo "model calls fallidas: {}"

echo "=== 3. archivos que el agente escribio ==="
grep -o 'write_file {"path": "[^"]*"' "$L" 2>/dev/null | sort -u | head -12

echo "=== 4. resultado final ==="
grep -n '"type": "result"' "$L" 2>/dev/null | tail -2 | cut -c1-200
grep -n 'stop condition' "$L" 2>/dev/null | tail -2 | cut -c1-140

echo "=== 5. cuantos requests hizo (lineas de actividad) ==="
wc -l "$L" 2>/dev/null | awk '{print "lineas totales log: " $1}'
grep -c 'exec {"command"' "$L" 2>/dev/null | xargs -I{} echo "comandos exec: {}"
