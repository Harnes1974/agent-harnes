#!/bin/bash
# Test decisivo gemma4:26b en RTX 3060: velocidad + tool-calling
python3 - <<'PYEOF'
import json, time, urllib.request

def call(payload, timeout=600):
    req = urllib.request.Request(
        "http://127.0.0.1:11434/v1/chat/completions",
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json"},
    )
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=timeout) as r:
        d = json.loads(r.read())
    return d, time.time() - t0

print("=== 1. velocidad inferencia simple ===")
try:
    d, dt = call({
        "model": "gemma4:26b",
        "messages": [{"role": "user", "content": "Explain in one paragraph what a moment frame is in structural engineering."}],
        "stream": False,
    })
    msg = d["choices"][0]["message"]["content"]
    usage = d.get("usage", {})
    out_toks = usage.get("completion_tokens", 0)
    rate = out_toks / dt if dt > 0 and out_toks else 0
    print(f"OK en {dt:.1f}s | tokens: {out_toks} | {rate:.1f} tok/s")
    print("sample:", msg[:150].replace("\n", " "))
except Exception as e:
    print("ERROR velocidad:", str(e)[:200])

print()
print("=== 2. tool-calling ===")
try:
    d, dt = call({
        "model": "gemma4:26b",
        "messages": [{"role": "user", "content": "List the files in the current directory using the shell tool."}],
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
    })
    msg = d["choices"][0]["message"]
    tc = msg.get("tool_calls")
    if tc:
        print(f"TOOL_CALL_VALIDO en {dt:.0f}s: {json.dumps(tc[0])[:200]}")
    else:
        print(f"SIN tool_calls ({dt:.0f}s): {(msg.get('content') or '')[:200]}")
except Exception as e:
    print("ERROR toolcall:", str(e)[:200])
PYEOF
echo ""
echo "=== gpu tras carga ==="
nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader 2>/dev/null
ollama ps 2>/dev/null | head -2
echo "TEST_DONE"
