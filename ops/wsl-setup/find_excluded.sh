#!/bin/bash
# Derivar las 5 tareas excluidas comparando 29 totales vs 24 corridas
CACHE=~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks
TASKS24=$(grep "^TASKS=" '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/wsl-setup/launch_g4_nosolar.sh' | sed "s/TASKS='//;s/'//" | tr ',' '\n' | sort)
echo "=== las 24 corridas ==="
echo "$TASKS24" | wc -l
echo ""
echo "=== tasks en cache (29) que NO estan en las 24 = LAS EXCLUIDAS ==="
ls "$CACHE" | sort > /tmp/all29.txt
echo "$TASKS24" > /tmp/run24.txt
comm -23 /tmp/all29.txt /tmp/run24.txt
echo "EXCLUDED_DONE"
