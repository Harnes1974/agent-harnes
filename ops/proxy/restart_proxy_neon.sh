#!/bin/bash
# Rearranca el proxy LiteLLM con la config de modelos reales (neon->hydrogen).
# Corre como sesion persistente (comando background de Cascade).
UV=/home/cruz_sanchez/.local/bin/uv

export GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key)
export MODEL_PROXY_KEY="ple-local-test-key-7f3a9b1c"

cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/proxy/proxy_neon_config.yaml' /home/cruz_sanchez/proxy_neon_config.yaml

echo "==> matando proxy viejo"
pkill -f 'litellm' 2>/dev/null || true
sleep 2

echo "==> lanzando litellm con config neon->hydrogen"
mkdir -p /home/cruz_sanchez/logs
nohup "$UV" run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_neon_config.yaml \
  --host 0.0.0.0 --port 4000 > /home/cruz_sanchez/logs/proxy_neon.log 2>&1 &
PROXY_PID=$!
echo "proxy pid=$PROXY_PID"

echo "==> esperando salud (hasta 4 min)..."
UP=0
for i in $(seq 1 60); do
  if curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1; then
    echo "PROXY UP tras ~$((i*4))s"
    UP=1
    break
  fi
  if ! kill -0 $PROXY_PID 2>/dev/null; then
    echo "PROCESO MURIO - log:"
    tail -12 /home/cruz_sanchez/logs/proxy_neon.log | cut -c1-150
    exit 1
  fi
  sleep 4
done
if [ "$UP" != "1" ]; then
  echo "TIMEOUT - ultimas lineas:"
  tail -8 /home/cruz_sanchez/logs/proxy_neon.log | cut -c1-150
  exit 1
fi

echo "==> test tool-calling: gemini-4-neon via proxy -> hydrogen real"
python3 <<'PYEOF'
import json
import time
import urllib.request
import urllib.error

key = "ple-local-test-key-7f3a9b1c"

def test(model, label):
    body = {
        "model": model,
        "messages": [{"role": "user", "content": "Use the write_file tool to write HELLO into /app/hello.txt"}],
        "max_tokens": 1024,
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
    }
    req = urllib.request.Request(
        "http://localhost:4000/v1/chat/completions",
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
    )
    t0 = time.time()
    try:
        with urllib.request.urlopen(req, timeout=120) as resp:
            data = json.loads(resp.read())
        secs = time.time() - t0
        msg = data["choices"][0]["message"]
        calls = msg.get("tool_calls") or []
        print(f"{label}: {secs:.1f}s tool_calls={len(calls)}")
        if calls:
            print(f"  -> {calls[0]['function']['name']} args={calls[0]['function']['arguments'][:80]}")
            print(f"{label}_OK")
        else:
            print(f"  content: {str(msg.get('content'))[:100]}")
    except urllib.error.HTTPError as exc:
        print(f"{label}: HTTP {exc.code} - {exc.read()[:150].decode('utf-8','replace')}")
    except Exception as exc:
        print(f"{label}: ERROR {str(exc)[:150]}")

test("gemini-4-neon", "NEON_VIA_PROXY")
test("judge-hydrogen", "JUDGE_VIA_PROXY")
PYEOF
echo "RESTART_DONE"
