#!/bin/bash
# Reimportar ple-nanbeige a ollama y verificar inferencia + GPU
set -e

echo "=== 1. GPU visible en WSL? ==="
nvidia-smi -L 2>/dev/null | head -2 || echo "sin nvidia-smi"

echo "=== 2. ollama create ==="
cat > /tmp/Modelfile.ple <<EOF
FROM /home/cruz_sanchez/models/aurora-nanbeige42-v18m-bf16.gguf
PARAMETER num_ctx 16384
PARAMETER temperature 0.2
EOF
ollama create ple-nanbeige -f /tmp/Modelfile.ple 2>&1 | tail -3

echo "=== 3. verificacion ==="
ollama list 2>/dev/null | head -4
