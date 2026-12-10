#!/bin/bash
# Apagar pipeline nanbeige completo + arrancar descarga gemma4:26b
echo "=== 1. matar eval y contenedores ==="
pkill -f 'eval/run.py' 2>/dev/null || true
sleep 1
for pat in plebench data-hall fire-test eor-review solar; do
  docker ps -q --filter "name=$pat" 2>/dev/null | xargs -r docker kill 2>/dev/null | head -3
done
echo "contenedores limpiados"

echo "=== 2. descargar nanbeige de GPU ==="
ollama stop ple-nanbeige 2>/dev/null || true
sleep 2
nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader 2>/dev/null

echo "=== 3. descarga gemma4:26b en tmux ==="
tmux kill-session -t gemmapull 2>/dev/null || true
tmux new-session -d -s gemmapull 'ollama pull gemma4:26b 2>&1 | tee /home/cruz_sanchez/logs/gemma_pull.log'
sleep 18
echo "--- progreso ---"
tail -1 /home/cruz_sanchez/logs/gemma_pull.log 2>/dev/null | tr '\r' '\n' | tail -1 | cut -c1-110
tmux ls 2>/dev/null | grep gemmapull && echo "sesion viva"
