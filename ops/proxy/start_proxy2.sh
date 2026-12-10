#!/bin/bash
# Arranca el proxy LiteLLM (gemini-4-neon -> ple-nanbeige local) y lo verifica.
# Corre como una sola sesion persistente: usar como comando background de Cascade.
UV=/home/cruz_sanchez/.local/bin/uv

PROXY_KEY="ple-local-test-key-7f3a9b1c"
echo "$PROXY_KEY" > /home/cruz_sanchez/.model_proxy_key
chmod 600 /home/cruz_sanchez/.model_proxy_key

sed 's/WINNER/ple-nanbeige/g' /home/cruz_sanchez/proxy_local_config.yaml > /home/cruz_sanchez/proxy_runtime.yaml
echo "==> config efectivo:"
grep -A2 'model_name: gemini-4-neon' /home/cruz_sanchez/proxy_runtime.yaml | head -4

pkill -f 'litellm' 2>/dev/null || true
sleep 1

export MODEL_PROXY_KEY="$PROXY_KEY"
echo "==> lanzando litellm (primera vez descarga deps, varios minutos)"
nohup "$UV" run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_runtime.yaml \
  --host 0.0.0.0 --port 4000 > /home/cruz_sanchez/logs/proxy.log 2>&1 &
PROXY_PID=$!
echo "proxy pid=$PROXY_PID"

echo "==> esperando salud del proxy (hasta 6 min)..."
UP=0
for i in $(seq 1 90); do
  if curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1; then
    echo "PROXY UP tras ~$((i*4))s"
    UP=1
    break
  fi
  if ! kill -0 $PROXY_PID 2>/dev/null; then
    echo "PROCESO PROXY MURIO - log:"
    tail -15 /home/cruz_sanchez/logs/proxy.log | cut -c1-160
    exit 1
  fi
  sleep 4
done
if [ "$UP" != "1" ]; then
  echo "TIMEOUT esperando proxy - ultimas lineas:"
  tail -10 /home/cruz_sanchez/logs/proxy.log | cut -c1-160
  exit 1
fi

echo "==> test tool-calling a gemini-4-neon via proxy"
python3 <<'PYEOF'
import json
import time
import urllib.request

key = open("/home/cruz_sanchez/.model_proxy_key").read().strip()
body = {
    "model": "gemini-4-neon",
    "messages": [{"role": "user", "content": "Write the text HELLO into /app/hello.txt using the write_file tool."}],
    "tools": [{
        "type": "function",
        "function": {
            "name": "write_file",
            "description": "Write text to a file",
            "parameters": {
                "type": "object",
                "properties": {"path": {"type": "string"}, "content": {"type": "string"}},
                "required": ["path", "content"],
            },
        },
    }],
    "max_tokens": 400,
}
req = urllib.request.Request(
    "http://localhost:4000/v1/chat/completions",
    data=json.dumps(body).encode(),
    headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
)
t0 = time.time()
try:
    with urllib.request.urlopen(req, timeout=240) as resp:
        data = json.loads(resp.read())
    secs = time.time() - t0
    msg = data["choices"][0]["message"]
    calls = msg.get("tool_calls") or []
    print(f"latencia: {secs:.1f}s  tool_calls: {len(calls)}")
    if calls:
        print("name:", calls[0]["function"]["name"])
        print("args:", calls[0]["function"]["arguments"][:120])
        print("PROXY_TOOLCALLING_OK")
    else:
        print("content:", str(msg.get("content"))[:150])
        print("PROXY_NO_TOOLS")
except Exception as exc:
    print("PROXY_ERROR:", str(exc)[:200])
    try:
        print("body:", exc.read()[:300] if hasattr(exc, "read") else "")
    except Exception:
        pass
PYEOF
echo "PROXY_SCRIPT_DONE"
