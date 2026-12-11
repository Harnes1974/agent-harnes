#!/bin/bash
# VERIFICACION URGENTE: el pipeline usa ollama WSL o Windows? sigue vivo fire-test?
echo "=== ollama serve corre DENTRO de WSL? ==="
ps aux 2>/dev/null | grep '[o]llama serve' | head -2 | cut -c1-90

echo ""
echo "=== data dir de ollama en WSL ==="
du -sh /usr/share/ollama/.ollama 2>/dev/null
ls /usr/share/ollama/.ollama/models/manifests/registry.ollama.ai/library/ 2>/dev/null | head -8

echo ""
echo "=== quien responde en localhost:11434 desde WSL? ==="
curl -s -m 5 http://localhost:11434/api/tags 2>/dev/null | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
    print('modelos visibles desde WSL localhost:', [m['name'] for m in d.get('models',[])][:6])
except Exception as e: print('no responde o no parsea:', str(e)[:60])
"

echo ""
echo "=== gemma responde via proxy? ==="
python3 - <<'PYEOF'
import json, urllib.request
payload = {"model": "gemma-4-26b", "messages": [{"role": "user", "content": "di ok"}], "max_tokens": 5}
req = urllib.request.Request(
    "http://127.0.0.1:4000/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "Authorization": "Bearer ple-local-test-key-7f3a9b1c"},
)
try:
    with urllib.request.urlopen(req, timeout=60) as r:
        d = json.loads(r.read())
    print("PROXY->GEMMA OK:", (d["choices"][0]["message"].get("content") or "")[:40])
except Exception as e:
    print("PROXY FALLO:", str(e)[:120])
PYEOF

echo ""
echo "=== fire-test contenedor vivo? ==="
docker ps --format '{{.Names}}' 2>/dev/null | grep fire-test | head -2

echo ""
echo "=== gpu activa? ==="
nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv,noheader 2>/dev/null
echo "EMERGENCY_CHECK_DONE"
