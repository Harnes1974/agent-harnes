#!/bin/bash
# RECUPERACION POST-INCIDENTE: recrear variante 32k + warm + verificar proxy + relanzar experimento
# Ejecutar en WSL despues de que el pull de Windows termine
set -e

echo "=== 1. verificar gemma4:26b disponible ==="
curl -s -m 5 http://localhost:11434/api/tags 2>/dev/null | python3 -c "
import json,sys
d=json.load(sys.stdin)
names=[m['name'] for m in d.get('models',[])]
print('modelos:', names)
ok = any('gemma4' in n for n in names)
print('gemma presente:', ok)
exit(0 if ok else 1)
" || { echo "gemma aun no esta — esperar pull"; exit 1; }

echo ""
echo "=== 2. recrear variante 32k ==="
cat > /tmp/Modelfile.gemma <<'EOF'
FROM gemma4:26b
PARAMETER num_ctx 32768
PARAMETER temperature 0.2
EOF
ollama create gemma4-26b-32k -f /tmp/Modelfile.gemma 2>&1 | tail -1 || echo "create fallo — probar desde windows"

echo ""
echo "=== 3. calentar gemma ==="
curl -s -m 180 http://localhost:11434/api/generate -d '{"model":"gemma4-26b-32k","prompt":"hi","stream":false,"options":{"num_predict":5}}' 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); print('warm ok, load_ms:', d.get('load_duration',0)//1000000)" 2>/dev/null || echo "warm fallo"
nvidia-smi --query-gpu=memory.used --format=csv,noheader 2>/dev/null

echo ""
echo "=== 4. verificar proxy ==="
curl -s -m 10 -o /dev/null -w "proxy health: %{http_code}\n" http://127.0.0.1:4000/health/liveliness 2>/dev/null || echo "proxy caido — relanzar"
python3 - <<'PYEOF'
import json, urllib.request
payload = {"model": "gemma-4-26b", "messages": [{"role": "user", "content": "di ok"}], "max_tokens": 5}
req = urllib.request.Request(
    "http://127.0.0.1:4000/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "Authorization": "Bearer ple-local-test-key-7f3a9b1c"},
)
try:
    with urllib.request.urlopen(req, timeout=90) as r:
        d = json.loads(r.read())
    print("PROXY->GEMMA OK:", (d["choices"][0]["message"].get("content") or "")[:40])
except Exception as e:
    print("PROXY FALLO:", str(e)[:100])
PYEOF

echo ""
echo "=== 5. estado del experimento anterior ==="
ls /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev/*/result.json 2>/dev/null | wc -l
echo "completadas antes del incidente (esperado: 1 = engineers-estimate)"
docker ps --format '{{.Names}}' 2>/dev/null | grep -c 'env-main' || echo "0 trials activos"
echo "RECOVERY_CHECK_DONE"
