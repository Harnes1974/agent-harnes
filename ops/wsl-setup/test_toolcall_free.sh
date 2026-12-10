#!/bin/bash
# Reimport rapido (layers cacheados) + test decisivo tool-calling con GPU libre
set -e

echo "=== 1. reimport bf16 (layers cacheados = rapido) ==="
cat > /tmp/Modelfile.ple <<EOF
FROM /home/cruz_sanchez/models/aurora-nanbeige42-v18m-bf16.gguf
PARAMETER num_ctx 16384
PARAMETER temperature 0.2
EOF
ollama create ple-nanbeige -f /tmp/Modelfile.ple 2>&1 | tail -1
ollama list | head -2

echo "=== 2. test tool-calling DIRECTO a ollama (sin proxy) ==="
python3 - <<'PYEOF'
import json, time, urllib.request

payload = {
    "model": "ple-nanbeige",
    "messages": [
        {"role": "user", "content": "List the files in the current directory using the shell tool."}
    ],
    "tools": [{
        "type": "function",
        "function": {
            "name": "shell",
            "description": "Run a shell command",
            "parameters": {
                "type": "object",
                "properties": {"command": {"type": "string"}},
                "required": ["command"],
            },
        },
    }],
    "stream": False,
}
req = urllib.request.Request(
    "http://127.0.0.1:11434/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json"},
)
t0 = time.time()
try:
    with urllib.request.urlopen(req, timeout=420) as r:
        d = json.loads(r.read())
    dt = time.time() - t0
    msg = d["choices"][0]["message"]
    tc = msg.get("tool_calls")
    print(f"respuesta en {dt:.0f}s")
    if tc:
        print(f"TOOL_CALL_VALIDO: {json.dumps(tc[0])[:220]}")
    else:
        print(f"SIN tool_calls. contenido: {(msg.get('content') or '')[:200]}")
        print("finish:", d["choices"][0].get("finish_reason"), "| role:", msg.get("role"))
except Exception as e:
    print("ERROR:", str(e)[:200])
PYEOF
echo "TEST_DONE"
