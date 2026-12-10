#!/bin/bash
# Verifica gemini-4-hydrogen: completion real con budget amplio + tool-calling nativo
export GEMINI_KEY=$(cat /home/cruz_sanchez/.gemini_key)

python3 <<'PYEOF'
import json
import os
import time
import urllib.request
import urllib.error

key = os.environ["GEMINI_KEY"]

def call(body, label):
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

body1 = {
    "model": "gemini-4-hydrogen",
    "messages": [{"role": "user", "content": "What is 17 * 23? Answer with just the number."}],
    "max_tokens": 2048,
}
call(body1, "H1_plain")

body2 = {
    "model": "gemini-4-hydrogen",
    "messages": [{"role": "user", "content": "Use the write_file tool to write HELLO into /app/hello.txt"}],
    "max_tokens": 2048,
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
call(body2, "H2_tools")
PYEOF
