#!/bin/bash
# Test honesto gemma4:26b: caliente, con num_ctx grande, generacion sostenida
set -e

echo "=== 1. recrear con num_ctx 32768 ==="
cat > /tmp/Modelfile.gemma <<EOF
FROM gemma4:26b
PARAMETER num_ctx 32768
PARAMETER temperature 0.2
EOF
ollama create gemma4-26b-32k -f /tmp/Modelfile.gemma 2>&1 | tail -1

echo "=== 2. calentar (carga en memoria) ==="
python3 -c "
import json, urllib.request, time
t0=time.time()
req = urllib.request.Request('http://127.0.0.1:11434/v1/chat/completions',
  data=json.dumps({'model':'gemma4-26b-32k','messages':[{'role':'user','content':'hi'}],'max_tokens':5,'stream':False}).encode(),
  headers={'Content-Type':'application/json'})
urllib.request.urlopen(req, timeout=600).read()
print(f'cargada en {time.time()-t0:.0f}s')
"

echo "=== 3. velocidad sostenida CALIENTE (3 mediciones) ==="
python3 - <<'PYEOF'
import json, time, urllib.request

for i in range(3):
    payload = {
        "model": "gemma4-26b-32k",
        "messages": [{"role": "user", "content": "Write 300 words explaining how a shear wall resists lateral loads in a building."}],
        "stream": False,
    }
    req = urllib.request.Request(
        "http://127.0.0.1:11434/v1/chat/completions",
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json"},
    )
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=600) as r:
        d = json.loads(r.read())
    dt = time.time() - t0
    out_toks = d.get("usage", {}).get("completion_tokens", 0)
    print(f"run{i+1}: {dt:.1f}s | {out_toks} tokens | {out_toks/dt:.1f} tok/s")
PYEOF

echo "=== 4. memoria/gpu ==="
nvidia-smi --query-gpu=memory.used --format=csv,noheader 2>/dev/null
ollama ps 2>/dev/null | head -2
echo "WARM_TEST_DONE"
