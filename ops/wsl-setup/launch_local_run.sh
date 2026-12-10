#!/bin/bash
# Lanza el dev set completo contra ple-nanbeige local (costo cero).
# Run dir NUEVO: no mezclar artifacts de modelos distintos en un mismo run.
set -e

echo "=== 1. reiniciar proxy con config local ==="
pkill -f 'litellm' 2>/dev/null || true
sleep 2
export MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
cd /home/cruz_sanchez
nohup /home/cruz_sanchez/.local/bin/uv run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_runtime.yaml --host 0.0.0.0 --port 4000 \
  > /home/cruz_sanchez/logs/proxy_local.log 2>&1 &
echo "proxy lanzado pid $!"
sleep 12

echo "=== 2. verificar proxy sirviendo ==="
curl -s -m 10 -o /dev/null -w "proxy health: %{http_code}\n" http://127.0.0.1:4000/health/liveliness 2>/dev/null || echo "proxy no responde aun"

echo "=== 3. test llamada gemini-4-neon via proxy ==="
python3 - <<'PYEOF'
import json, time, urllib.request
payload = {"model": "gemini-4-neon", "messages": [{"role": "user", "content": "responde solo: listo"}], "max_tokens": 30}
req = urllib.request.Request(
    "http://127.0.0.1:4000/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "Authorization": "Bearer ple-local-test-key-7f3a9b1c"},
)
try:
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=180) as r:
        d = json.loads(r.read())
    print(f"proxy->nanbeige OK en {time.time()-t0:.1f}s:", d["choices"][0]["message"]["content"][:80])
except Exception as e:
    print("ERROR proxy:", str(e)[:150])
PYEOF

echo "=== 4. ajustar pilot.env: juez local ==="
cat > /home/cruz_sanchez/pilot.env <<ENVEOF
MODEL_PROXY_URL=http://localhost:4000/v1
MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
HF_TOKEN=$(cat /home/cruz_sanchez/.hf_token)
JUDGE_MODEL=gemini-4-neon
ENVEOF
chmod 600 /home/cruz_sanchez/pilot.env
echo "pilot.env: JUDGE_MODEL=gemini-4-neon (el kit pedira gemini-4-neon-judge, que el proxy local sirve)"

echo "=== 5. lanzar eval devset-local-1 ==="
bash /root/setup/launch_run.sh devset-local-1 "" 2
sleep 4
tmux ls 2>/dev/null | grep evalrun && echo "tmux evalrun ACTIVO"
tail -3 /home/cruz_sanchez/logs/devset-local-1.log 2>/dev/null | cut -c1-140
