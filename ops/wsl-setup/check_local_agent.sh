#!/bin/bash
# Verifica si el agente local ejecuta tool calls reales o solo blabla
D=$(ls -d /home/cruz_sanchez/runs/devset-local-1/attempt1/jobs/dev/*/ 2>/dev/null | head -1)
echo "job: $D"
L="$D/agent/agent-harnes.txt"
if [ -f "$L" ]; then
  echo "=== actividad (ultimas lineas) ==="
  tail -8 "$L" | cut -c1-150
  echo "=== tool calls detectados ==="
  grep -c 'exec {' "$L" 2>/dev/null | xargs -I{} echo "exec calls: {}"
  grep -c 'write_file' "$L" 2>/dev/null | xargs -I{} echo "write_file calls: {}"
else
  echo "sin log aun - contenido del dir:"
  ls "$D/agent/" 2>/dev/null | head -5
fi
echo "=== builds fallidos: cuantas tareas perdidas ==="
grep -i 'failed to build\|ERROR: failed' /home/cruz_sanchez/logs/devset-local-1.log 2>/dev/null | wc -l
grep -B2 'ERROR: failed' /home/cruz_sanchez/logs/devset-local-1.log 2>/dev/null | grep -o "building [a-z0-9-]*" | tail -3
