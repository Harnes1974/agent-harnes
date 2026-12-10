#!/bin/bash
# Verifica gemini-4-hydrogen: completion real con budget amplio + tool-calling nativo
GEMINI_KEY=$(cat /home/cruz_sanchez/.gemini_key)

python3 - "$GEMINI_KEY" <<'PYEOF'
import json
import sys
import time
import urllib.request
import urllib.error

key = sys.argv[1]

def call(model, body_extra, label):
    body = {
        "model": model,
        "messages": [{"role": "user", "content": "What is 17 * 23? Answer with just the number."}],
        "max_tokens": 2048,
    }
    body.update(body_extra)
    req = urllib.request.Request(
        "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
    )
    t0 = time.time()
    try:
        with urllib.request.urlopen(req, timeout=90) as resp:
            data = json.loads(resp.read())
        secs = time.time() - t0
        msg = data["choices"][0]["message"]
        content = str(msg.get("content") or "")[:60]
        calls = msg.get("tool_calls") or []
        print(f"{label}: {secs:.1f}s content='{content}' tool_calls={len(calls)}")
        if calls:
            print(f"  -> {calls[0]['function']['name']} args={calls[0]['function']['arguments'][:80]}")
            print(f"{label}_TOOLCALLING_OK")
        usage = data.get("usage", {})
        print(f"  tokens: {usage.get('prompt_tokens')} in / {usage.get('completion_tokens')} out")
    except urllib.error.HTTPError as exc:
        print(f"{label}: HTTP {exc.code} - {exc.read()[:100].decode('utf-8','replace')}")
    except Exception as exc:
        print(f"{label}: ERROR {str(exc)[:100]}")

# Test 1: completion normal
call("gemini-4-hydrogen", {}, "H1_plain")

# Test 2: tool-calling
tools = [{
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
    "messages": [{"role": "user", "content": "Use the write_file tool to write HELLO into /app/hello.txt"}],
}
call("gemini-4-hydrogen", tools, "H2_tools")
PYEOF
