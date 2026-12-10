#!/bin/bash
# Inspeccion profunda de job dirs: que existe realmente
R=/home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev
J=$(ls "$R" 2>/dev/null | grep '__' | head -1)
echo "=== job: $J ==="
find "$R/$J" -maxdepth 2 2>/dev/null | head -25
echo ""
echo "=== archivos modificados recientemente (actividad real) ==="
find "$R/$J" -type f -mmin -10 2>/dev/null | head -8
echo ""
echo "=== contenido del log de agente si existe con otro nombre ==="
ALOG=$(find "$R/$J" -name '*.txt' -o -name '*.log' -o -name '*.jsonl' 2>/dev/null | grep -i 'agent\|harnes\|hermes' | head -1)
echo "log: $ALOG"
if [ -n "$ALOG" ]; then
  wc -l "$ALOG" 2>/dev/null
  tail -5 "$ALOG" 2>/dev/null | cut -c1-140
fi
echo ""
echo "=== harbor log: que reporta ==="
tail -8 /home/cruz_sanchez/runs/devset-gemma-2/attempt1/harbor.log 2>/dev/null | cut -c1-140
