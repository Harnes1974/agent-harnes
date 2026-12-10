#!/bin/bash
# Instala Ollama en WSL Ubuntu, importa aurora-nanbeige42-v18m (ganador del
# benchmark: tool-calling nativo correcto) y lo deja sirviendo en 0.0.0.0:11434.
set -e

echo "==> instalando ollama"
if ! command -v ollama >/dev/null 2>&1; then
  curl -fsSL https://ollama.com/install.sh | sh 2>&1 | tail -2
fi
ollama --version

echo "==> arrancando ollama serve en 0.0.0.0:11434"
pkill -f 'ollama serve' 2>/dev/null || true
sleep 1
mkdir -p /home/cruz_sanchez/logs
OLLAMA_HOST=0.0.0.0:11434 nohup ollama serve > /home/cruz_sanchez/logs/ollama.log 2>&1 &
sleep 4

curl -s -m 3 http://localhost:11434/api/version && echo " <- ollama UP" || {
  echo "ollama no arranco"; tail -10 /home/cruz_sanchez/logs/ollama.log; exit 1;
}

echo "==> importando aurora-nanbeige42-v18m bf16 (8.3GB - tarda en copiar al store)"
cat > /tmp/Modelfile.ple <<'EOF'
FROM /mnt/e/NeuroSys_Training_Lab/02_Models/aurora-nanbeige42-v18m-bf16.gguf
PARAMETER num_ctx 16384
PARAMETER temperature 0.2
EOF
if ! ollama list 2>/dev/null | grep -q '^ple-nanbeige'; then
  ollama create ple-nanbeige -f /tmp/Modelfile.ple 2>&1 | tail -2
fi
ollama list | head -5

echo "==> test de inferencia con tool-calling"
curl -s -m 180 http://localhost:11434/v1/chat/completions -H 'Content-Type: application/json' -d '{
  "model": "ple-nanbeige",
  "messages": [{"role": "user", "content": "Write the text HELLO into /app/hello.txt using the write_file tool."}],
  "tools": [{"type":"function","function":{"name":"write_file","description":"Write text to a file","parameters":{"type":"object","properties":{"path":{"type":"string"},"content":{"type":"string"}},"required":["path","content"]}}}],
  "max_tokens": 400
}' | python3 -c "
import json, sys
data = json.load(sys.stdin)
msg = data['choices'][0]['message']
calls = msg.get('tool_calls') or []
print('tool_calls:', len(calls))
if calls:
    print('name:', calls[0]['function']['name'])
    print('args:', calls[0]['function']['arguments'][:100])
else:
    print('content:', str(msg.get('content'))[:150])
"
echo "OLLAMA_SETUP_DONE"
