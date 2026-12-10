#!/bin/bash
# Copia el GGUF al filesystem nativo Linux y luego importa a ollama.
# Evita la doble copia lenta a traves del mount 9P de Windows.
set -e

echo "==> matando import anterior"
pkill -f 'ollama create' 2>/dev/null || true
sleep 1

SRC="/mnt/e/NeuroSys_Training_Lab/02_Models/aurora-nanbeige42-v18m-bf16.gguf"
DST="/home/cruz_sanchez/models/aurora-nanbeige42-v18m-bf16.gguf"
mkdir -p /home/cruz_sanchez/models

if [ ! -f "$DST" ]; then
  echo "==> copiando 8.3GB de 9P a filesystem nativo (inicio $(date +%H:%M:%S))"
  time cp "$SRC" "$DST"
  echo "==> copia terminada $(date +%H:%M:%S)"
else
  echo "==> copia ya existe, verificando tamaño"
  ls -la "$DST"
fi

cat > /tmp/Modelfile.ple <<EOF
FROM $DST
PARAMETER num_ctx 16384
PARAMETER temperature 0.2
EOF

echo "==> importando a ollama"
ollama create ple-nanbeige -f /tmp/Modelfile.ple 2>&1 | tail -3
ollama list | head -4

echo "==> test de inferencia con tool-calling"
curl -s -m 240 http://localhost:11434/v1/chat/completions -H 'Content-Type: application/json' -d '{
  "model": "ple-nanbeige",
  "messages": [{"role": "user", "content": "Write the text HELLO into /app/hello.txt using the write_file tool."}],
  "tools": [{"type":"function","function":{"name":"write_file","description":"Write text to a file","parameters":{"type":"object","properties":{"path":{"type":"string"},"content":{"type":"string"}},"required":["path","content"]}}}],
  "max_tokens": 400
}' | python3 -c "
import json, sys
raw = sys.stdin.read()
try:
    data = json.loads(raw)
    msg = data['choices'][0]['message']
    calls = msg.get('tool_calls') or []
    print('tool_calls:', len(calls))
    if calls:
        print('name:', calls[0]['function']['name'])
        print('args:', calls[0]['function']['arguments'][:100])
    else:
        print('content:', str(msg.get('content'))[:150])
except Exception as e:
    print('RAW:', raw[:300])
"
echo "IMPORT_AND_TEST_DONE"
