#!/bin/bash
# Parada limpia: eval + contenedores + descargar gemma = GPU libre
echo "=== matando eval ==="
pkill -f 'run\.py' 2>/dev/null
pkill -f 'harbor' 2>/dev/null
tmux kill-session -t gemmaeval 2>/dev/null
tmux kill-session -t gemmarun 2>/dev/null
tmux ls 2>/dev/null | cut -c1-40
echo ""
echo "=== parando contenedores de la corrida ==="
docker ps --format '{{.Names}}' 2>/dev/null | grep -i 'plebench\|data-hall\|fire-test\|env-main\|verifier\|egress' | while read c; do
  docker stop "$c" >/dev/null 2>&1 && echo "stopped: $c"
done
docker ps --format '{{.Names}}' 2>/dev/null | grep -i 'plebench\|env-main\|verifier\|egress' | head -3
echo "(vacío arriba = limpio)"
echo ""
echo "=== descargando gemma de VRAM ==="
curl -s -X POST http://localhost:11434/api/generate -d '{"model":"gemma4-26b-32k","keep_alive":0}' >/dev/null 2>&1
sleep 3
ollama ps 2>/dev/null | head -4
echo ""
echo "=== GPU final ==="
nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader 2>/dev/null
echo "GPU_FREE_DONE"
