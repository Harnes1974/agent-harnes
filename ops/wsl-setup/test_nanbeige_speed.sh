#!/bin/bash
# Test de inferencia ple-nanbeige: responde? que tan rapido?
python3 - <<'PYEOF'
import json, time, urllib.request

payload = {
    "model": "ple-nanbeige",
    "messages": [{"role": "user", "content": "Write a Python function that computes the factorial of n. Just the code, brief."}],
    "stream": False,
}
t0 = time.time()
req = urllib.request.Request(
    "http://127.0.0.1:11434/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json"},
)
try:
    with urllib.request.urlopen(req, timeout=300) as r:
        d = json.loads(r.read())
    dt = time.time() - t0
    msg = d["choices"][0]["message"]["content"]
    usage = d.get("usage", {})
    out_toks = usage.get("completion_tokens", "?")
    print(f"OK en {dt:.1f}s | tokens salida: {out_toks} | ~{out_toks/dt:.1f} tok/s" if isinstance(out_toks, int) else f"OK en {dt:.1f}s")
    print("respuesta (primeros 200c):", msg[:200])
except Exception as e:
    print("ERROR:", str(e)[:200])
PYEOF
echo "--- gpu usage durante idle ---"
nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader 2>/dev/null
