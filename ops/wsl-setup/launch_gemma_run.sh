#!/bin/bash
# Lanza el dev set contra gemma4-26b-32k local self-hosteado (costo cero, modelo listado oficial).
set -e

echo "=== 1. copiar config gemma al home y reiniciar proxy ==="
cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/proxy/proxy_gemma_config.yaml' /home/cruz_sanchez/proxy_gemma_config.yaml
sed -i 's/\r$//' /home/cruz_sanchez/proxy_gemma_config.yaml
pkill -f 'litellm' 2>/dev/null || true
sleep 2
export MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
cd /home/cruz_sanchez
nohup /home/cruz_sanchez/.local/bin/uv run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_gemma_config.yaml --host 0.0.0.0 --port 4000 \
  > /home/cruz_sanchez/logs/proxy_gemma.log 2>&1 &
echo "proxy gemma lanzado pid $!"
sleep 14

echo "=== 2. verificar proxy ==="
curl -s -m 10 -o /dev/null -w "proxy health: %{http_code}\n" http://127.0.0.1:4000/health/liveliness 2>/dev/null || echo "proxy no responde aun"

echo "=== 3. test llamada gemma-4-26b via proxy ==="
python3 - <<'PYEOF'
import json, time, urllib.request
payload = {"model": "gemma-4-26b", "messages": [{"role": "user", "content": "responde solo: listo"}], "max_tokens": 30}
req = urllib.request.Request(
    "http://127.0.0.1:4000/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "Authorization": "Bearer ple-local-test-key-7f3a9b1c"},
)
try:
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=300) as r:
        d = json.loads(r.read())
    print(f"proxy->gemma OK en {time.time()-t0:.1f}s:", (d["choices"][0]["message"].get("content") or "")[:80])
except Exception as e:
    print("ERROR proxy:", str(e)[:150])
PYEOF

echo "=== 4. pilot.env con juez gemma ==="
cat > /home/cruz_sanchez/pilot.env <<ENVEOF
MODEL_PROXY_URL=http://localhost:4000/v1
MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
HF_TOKEN=$(cat /home/cruz_sanchez/.hf_token)
JUDGE_MODEL=gemma-4-26b
ENVEOF
chmod 600 /home/cruz_sanchez/pilot.env
echo "JUDGE_MODEL=gemma-4-26b configurado"

echo "=== 5. lanzar eval devset-gemma-1 ==="
bash /root/setup/launch_run.sh devset-gemma-1 "" 2
sleep 5
tmux ls 2>/dev/null | grep evalrun && echo "evalrun ACTIVO"
tail -3 /home/cruz_sanchez/logs/devset-gemma-1.log 2>/dev/null | cut -c1-140
echo "LAUNCH_GEMMA_DONE"
