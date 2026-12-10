#!/bin/bash
# Test: completion real a gemini-4-neon via endpoint OpenAI-compatible de AI Studio
GEMINI_KEY=$(cat /home/cruz_sanchez/.gemini_key)

python3 - "$GEMINI_KEY" <<'PYEOF'
import json
import sys
import time
import urllib.request

key = sys.argv[1]
body = {
    "model": "gemini-4-neon",
    "messages": [{"role": "user", "content": "Reply with exactly: NEON_OK"}],
    "max_tokens": 50,
}
req = urllib.request.Request(
    "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
    data=json.dumps(body).encode(),
    headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
)
t0 = time.time()
try:
    with urllib.request.urlopen(req, timeout=60) as resp:
        data = json.loads(resp.read())
    secs = time.time() - t0
    content = data["choices"][0]["message"].get("content", "")
    print(f"NEON_RESPONSE {secs:.1f}s: {str(content)[:80]}")
    usage = data.get("usage", {})
    print("tokens:", usage.get("prompt_tokens"), "in /", usage.get("completion_tokens"), "out")
except urllib.error.HTTPError as exc:
    print("NEON_HTTP_ERROR:", exc.code, exc.read()[:250].decode("utf-8", "replace"))
except Exception as exc:
    print("NEON_ERROR:", str(exc)[:200])
PYEOF
