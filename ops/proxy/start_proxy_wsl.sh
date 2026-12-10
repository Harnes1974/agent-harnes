#!/bin/bash
# Arranca el proxy LiteLLM que mapea gemini-4-neon (+ judges) al modelo local
# ple-nanbeige servido por Ollama en WSL. El harness PLE cree hablar con
# gemini-4-neon; en realidad validamos la plomeria contra el modelo local.
#
# Requiere: ollama serve corriendo con ple-nanbeige importado.
set -e

PROXY_KEY="ple-local-test-$(date +%s | sha256sum | head -c 16)"
echo "$PROXY_KEY" > /home/cruz_sanchez/.model_proxy_key
chmod 600 /home/cruz_sanchez/.model_proxy_key

# sustituir WINNER por el modelo real en el config
sed 's/WINNER/ple-nanbeige/g' /home/cruz_sanchez/proxy_local_config.yaml > /home/cruz_sanchez/proxy_runtime.yaml

pkill -f 'litellm' 2>/dev/null || true
sleep 1

export MODEL_PROXY_KEY="$PROXY_KEY"
nohup uv run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_runtime.yaml \
  --host 0.0.0.0 --port 4000 > /home/cruz_sanchez/logs/proxy.log 2>&1 &

echo "proxy arrancando, key en /home/cruz_sanchez/.model_proxy_key"
echo "esperando a que responda..."
for i in $(seq 1 60); do
  if curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1; then
    echo "PROXY UP tras ${i}s"
    break
  fi
  sleep 2
done

echo "==> test: chat completion a gemini-4-neon via proxy"
curl -s -m 200 http://localhost:4000/v1/chat/completions \
  -H "Authorization: Bearer $PROXY_KEY" \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "gemini-4-neon",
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
    print('PROXY tool_calls:', len(calls))
    if calls:
        print('name:', calls[0]['function']['name'])
        print('args:', calls[0]['function']['arguments'][:100])
    else:
        print('content:', str(msg.get('content'))[:150])
except Exception:
    print('RAW:', raw[:400])
"
echo "PROXY_TEST_DONE"
