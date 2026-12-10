#!/bin/bash
# Reproducir manualmente el build fallido con output completo
T=/home/cruz_sanchez/runs/devset-gemma-1/tasks/solar-witness-test-package/environment
cd "$T" || exit 1
echo "=== build manual con log completo ==="
timeout 900 docker build --progress=plain -t test-solar-build . > /home/cruz_sanchez/logs/manual_build.log 2>&1
echo "exit: $?"
echo ""
echo "=== ultimas 40 lineas ==="
tail -40 /home/cruz_sanchez/logs/manual_build.log | cut -c1-150
echo "REPRO_DONE"
