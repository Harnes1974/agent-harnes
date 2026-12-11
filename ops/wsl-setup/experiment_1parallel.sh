#!/bin/bash
# Experimento critico post-crash: 3 tareas a 1-paralelo con GPU dedicada
# Hipotesis: si scores suben, el problema era throughput, no capacidad del modelo
set -e

echo "=== 1. levantar ollama ==="
pgrep -f 'ollama serve' >/dev/null 2>&1 || nohup ollama serve >/home/cruz_sanchez/logs/ollama.log 2>&1 &
sleep 6
curl -s -m 5 http://localhost:11434/api/version 2>/dev/null || echo "ollama no responde"

echo "=== 2. calentar gemma ==="
curl -s -m 120 http://localhost:11434/api/generate -d '{"model":"gemma4-26b-32k","prompt":"hi","stream":false,"options":{"num_predict":5}}' 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); print('warm ok, load_ms:', d.get('load_duration',0)//1000000)" 2>/dev/null || echo "warm fallo"
nvidia-smi --query-gpu=memory.used --format=csv,noheader 2>/dev/null

echo "=== 3. proxy litellm ==="
pkill -f 'litellm' 2>/dev/null || true
sleep 2
export MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
export PATH="$PATH:/home/cruz_sanchez/.local/bin"
cd /home/cruz_sanchez
nohup /home/cruz_sanchez/.local/bin/uv run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_gemma_config.yaml --host 0.0.0.0 --port 4000 \
  > /home/cruz_sanchez/logs/proxy_gemma.log 2>&1 &
sleep 14
curl -s -m 10 -o /dev/null -w "proxy health: %{http_code}\n" http://127.0.0.1:4000/health/liveliness 2>/dev/null || echo "proxy no responde"

echo "=== 4. smoke test ==="
python3 - <<'PYEOF'
import json, time, urllib.request
payload = {"model": "gemma-4-26b", "messages": [{"role": "user", "content": "responde solo: listo"}], "max_tokens": 20}
req = urllib.request.Request(
    "http://127.0.0.1:4000/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "Authorization": "Bearer ple-local-test-key-7f3a9b1c"},
)
try:
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=180) as r:
        d = json.loads(r.read())
    print(f"smoke OK en {time.time()-t0:.1f}s:", (d["choices"][0]["message"].get("content") or "")[:60])
except Exception as e:
    print("SMOKE FALLO:", str(e)[:120])
PYEOF

echo "=== 5. lanzar experimento: 3 tareas, 1-paralelo ==="
# engineers-estimate-check (fallo por timeout cliente), fire-test-validation-memo (0.014 completada),
# emergency-spillway-check (0.0) — comparables directo contra devset-gemma-4
TASKS='engineers-estimate-check,fire-test-validation-memo,emergency-spillway-check'
sed -i 's/\r$//' /root/setup/launch_run.sh 2>/dev/null
bash /root/setup/launch_run.sh devset-gemma-5-1p "$TASKS" 1 2>&1 | tail -5 | cut -c1-135
sleep 5
tmux ls 2>/dev/null | grep evalrun && echo "evalrun ACTIVO"
echo "EXPERIMENT_LAUNCH_DONE"
