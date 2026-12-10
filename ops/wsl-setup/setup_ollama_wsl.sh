#!/bin/bash
# Instala Ollama en WSL Ubuntu, importa el llama3.1-8b GGUF local y
# arranca el servidor en 0.0.0.0:11434 (accesible para Docker y para el proxy).
set -e

echo "==> instalando ollama"
if ! command -v ollama >/dev/null 2>&1; then
  curl -fsSL https://ollama.com/install.sh | sh 2>&1 | tail -3
fi
ollama --version

echo "==> arrancando ollama serve en 0.0.0.0"
# matar instancias previas
pkill -f 'ollama serve' 2>/dev/null || true
sleep 1
mkdir -p /home/cruz_sanchez/logs
OLLAMA_HOST=0.0.0.0:11434 nohup ollama serve > /home/cruz_sanchez/logs/ollama.log 2>&1 &
sleep 4

echo "==> verificando que escucha"
curl -s -m 3 http://localhost:11434/api/version && echo " <- ollama UP" || { echo "ollama no arranco"; tail -5 /home/cruz_sanchez/logs/ollama.log; exit 1; }

echo "==> importando llama3.1-8b instruct q8 desde /mnt/e (sin copiar: se referencia)"
cat > /tmp/Modelfile.ple <<'EOF'
FROM /mnt/e/NeuroSys_Training_Lab/02_Models/llama3_1_8b_instruct_ctf_toolkit_v7-q8_0.gguf
PARAMETER num_ctx 16384
PARAMETER temperature 0.2
EOF
# ollama create copia el gguf a su store; usar enlace simbolico para ahorrar disco
mkdir -p /home/cruz_sanchez/.ollama
if ! ollama list 2>/dev/null | grep -q '^ple-llama8b'; then
  ollama create ple-llama8b -f /tmp/Modelfile.ple 2>&1 | tail -3
fi
ollama list

echo "==> test de inferencia rapido"
RESP=$(curl -s -m 120 http://localhost:11434/v1/chat/completions -H 'Content-Type: application/json' -d '{
  "model": "ple-llama8b",
  "messages": [{"role": "user", "content": "Reply with exactly: READY"}],
  "max_tokens": 10
}')
echo "$resp$RESP" | head -c 400
echo
echo "OLLAMA_SETUP_DONE"
