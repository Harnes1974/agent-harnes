#!/bin/bash
# Prueba que modelos Gemini responden con esta key (diagnostica 429)
GEMINI_KEY=$(cat /home/cruz_sanchez/.gemini_key)

python3 - "$GEMINI_KEY" <<'PYEOF'
import json
import sys
import time
import urllib.request
import urllib.error

key = sys.argv[1]
candidates = [
    "gemini-4-neon",
    "gemini-4-hydrogen",
    "gemini-3.1-pro-preview",
    "gemini-2.5-pro",
    "gemini-3.5-flash",
    "gemini-2.5-flash",
    "gemini-2.5-flash-lite",
]
for model in candidates:
    body = {
        "model": model,
        "messages": [{"role": "user", "content": "Reply with exactly: OK"}],
        "max_tokens": 20,
    }
    req = urllib.request.Request(
        "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=45) as resp:
            data = json.loads(resp.read())
        txt = str(data["choices"][0]["message"].get("content", ""))[:30]
        print(f"PASS {model}: {txt}")
    except urllib.error.HTTPError as exc:
        msg = exc.read()[:120].decode("utf-8", "replace").replace("\n", " ")
        print(f"FAIL {model}: HTTP {exc.code} - {msg[:100]}")
    except Exception as exc:
        print(f"FAIL {model}: {str(exc)[:100]}")
    time.sleep(2)
PYEOF
