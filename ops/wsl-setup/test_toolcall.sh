#!/bin/bash
# Test decisivo: ple-nanbeige emite tool_calls validos en formato OpenAI?
python3 - <<'PYEOF'
import json, time, urllib.request

payload = {
    "model": "gemini-4-neon",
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
                "properties": {"command": {"type": "string", "description": "the command to run"}},
                "required": ["command"],
            },
        },
    }],
    "tool_choice": "auto",
    "max_tokens": 400,
}
req = urllib.request.Request(
    "http://127.0.0.1:4000/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "Authorization": "Bearer ple-local-test-key-7f3a9b1c"},
)
t0 = time.time()
try:
    with urllib.request.urlopen(req, timeout=600) as r:
        d = json.loads(r.read())
    dt = time.time() - t0
    msg = d["choices"][0]["message"]
    tc = msg.get("tool_calls")
    print(f"respuesta en {dt:.0f}s")
    if tc:
        print(f"TOOL CALL VALIDO: {json.dumps(tc[0])[:200]}")
    else:
        content = (msg.get("content") or "")[:250]
        print(f"SIN tool_calls - contenido textual: {content}")
        print("finish_reason:", d["choices"][0].get("finish_reason"))
except Exception as e:
    print("ERROR:", str(e)[:200])
PYEOF
