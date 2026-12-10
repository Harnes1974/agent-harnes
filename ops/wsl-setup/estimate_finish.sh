#!/bin/bash
# Estimar tiempo restante del devset-gemma-2
R=/home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev
TOTAL=$(ls /home/cruz_sanchez/runs/devset-gemma-2/tasks 2>/dev/null | wc -l)
DONE=0
ACTIVE=0
for j in $(ls "$R" 2>/dev/null | grep '__'); do
  if [ -f "$R/$j/result.json" ]; then DONE=$((DONE+1)); else ACTIVE=$((ACTIVE+1)); fi
done
echo "tareas totales en corrida: $TOTAL"
echo "completadas: $DONE"
echo "activas/en cola: $ACTIVE"
echo ""
echo "=== timestamps para calcular ritmo ==="
FIRST=$(ls -t "$R"/*/result.json 2>/dev/null | tail -1)
LATEST=$(ls -t "$R"/*/result.json 2>/dev/null | head -1)
echo "primera completada: $(stat -c %y "$FIRST" 2>/dev/null | cut -c1-19)"
echo "ultima completada: $(stat -c %y "$LATEST" 2>/dev/null | cut -c1-19)"
echo "inicio corrida: $(stat -c %y /home/cruz_sanchez/runs/devset-gemma-2/attempt1 2>/dev/null | cut -c1-19)"
echo "ahora: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""
echo "=== gpu actual ==="
nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv,noheader 2>/dev/null
echo "ESTIMATE_DONE"
