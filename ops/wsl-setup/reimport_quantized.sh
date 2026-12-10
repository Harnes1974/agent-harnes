#!/bin/bash
# Reimport cuantizado q4_K_M + test decisivo de tool-calling con GPU libre
set -e

echo "=== 1. parar todo: eval, proxy, contenedores ==="
tmux kill-session -t evalrun 2>/dev/null || true
pkill -f 'eval/run.py' 2>/dev/null || true
pkill -f 'litellm' 2>/dev/null || true
docker ps -q --filter 'name=plebench' 2>/dev/null | xargs -r docker kill 2>/dev/null || true
docker ps -q --filter 'name=data-hall' 2>/dev/null | xargs -r docker kill 2>/dev/null || true
docker ps -q --filter 'name=fire-test' 2>/dev/null | xargs -r docker kill 2>/dev/null || true
sleep 3

echo "=== 2. descargar modelo bf16 de memoria y reimportar cuantizado ==="
ollama stop ple-nanbeige 2>/dev/null || true
sleep 2
ollama rm ple-nanbeige 2>/dev/null || true
cat > /tmp/Modelfile.pleq <<EOF
FROM /home/cruz_sanchez/models/aurora-nanbeige42-v18m-bf16.gguf
PARAMETER num_ctx 16384
PARAMETER temperature 0.2
EOF
echo "cuantizando q4_K_M (toma varios minutos)..."
ollama create ple-nanbeige -q q4_K_M -f /tmp/Modelfile.pleq 2>&1 | tail -2
ollama list 2>/dev/null | head -3
echo "IMPORT_DONE"
