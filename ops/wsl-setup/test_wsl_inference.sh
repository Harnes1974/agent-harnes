#!/bin/bash
# Test de inferencia con tool-calling contra el ollama de WSL
python3 <<'PYEOF'
import json
import time
import urllib.request

body = {
    "model": "ple-nanbeige",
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
    "http://localhost:11434/v1/chat/completions",
    data=json.dumps(body).encode(),
    headers={"Content-Type": "application/json"},
)
t0 = time.time()
with urllib.request.urlopen(req, timeout=240) as resp:
    data = json.loads(resp.read())
secs = time.time() - t0
msg = data["choices"][0]["message"]
calls = msg.get("tool_calls") or []
print(f"latencia: {secs:.1f}s")
print(f"tool_calls: {len(calls)}")
if calls:
    print("name:", calls[0]["function"]["name"])
    print("args:", calls[0]["function"]["arguments"][:120])
    print("INFERENCE_OK")
else:
    print("content:", str(msg.get("content"))[:150])
    print("INFERENCE_NO_TOOLS")
PYEOF
