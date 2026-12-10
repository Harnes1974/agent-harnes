#!/bin/bash
# Fix model mismatch y relanzar devset gemma
set -e

echo "=== 1. sincronizar submission.yaml en WSL ==="
cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/submission.yaml' /home/cruz_sanchez/Agent_Harnes/submission.yaml
sed -i 's/\r$//' /home/cruz_sanchez/Agent_Harnes/submission.yaml
grep model_api /home/cruz_sanchez/Agent_Harnes/submission.yaml

echo "=== 2. alias fallback gemini-4-neon en proxy gemma (resiliencia) ==="
cp /home/cruz_sanchez/proxy_gemma_config.yaml /home/cruz_sanchez/proxy_gemma_config.yaml.bak
python3 - <<'PYEOF'
cfg = "/home/cruz_sanchez/proxy_gemma_config.yaml"
text = open(cfg).read()
if "gemini-4-neon" not in text:
    # insertar alias despues del bloque gemma-4-26b-judge
    block = """  - model_name: gemini-4-neon
    litellm_params:
      model: ollama_chat/gemma4-26b-32k
      api_base: http://127.0.0.1:11434
      num_ctx: 32768
  - model_name: gemini-4-neon-judge
    litellm_params:
      model: ollama_chat/gemma4-26b-32k
      api_base: http://127.0.0.1:11434
      num_ctx: 32768
"""
    marker = "  # fallback: el kit pide"
    text = text.replace(marker, block + marker)
    open(cfg, "w").write(text)
    print("alias gemini-4-neon agregado")
else:
    print("alias ya existe")
PYEOF

echo "=== 3. reiniciar proxy con config actualizada ==="
pkill -f 'litellm' 2>/dev/null || true
sleep 2
export MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
cd /home/cruz_sanchez
nohup /home/cruz_sanchez/.local/bin/uv run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_gemma_config.yaml --host 0.0.0.0 --port 4000 \
  > /home/cruz_sanchez/logs/proxy_gemma.log 2>&1 &
sleep 14
curl -s -m 8 -o /dev/null -w "proxy health: %{http_code}\n" http://127.0.0.1:4000/health/liveliness 2>/dev/null || echo "proxy no responde"

echo "=== 4. smoke test gemma-4-26b via proxy ==="
python3 - <<'PYEOF'
import json, time, urllib.request
payload = {"model": "gemma-4-26b", "messages": [{"role": "user", "content": "di solo: ok"}], "max_tokens": 15}
req = urllib.request.Request(
    "http://127.0.0.1:4000/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "Authorization": "Bearer ple-local-test-key-7f3a9b1c"},
)
try:
    t0 = time.time()
    with urllib.request.urlopen(req, timeout=300) as r:
        d = json.loads(r.read())
    print(f"smoke OK en {time.time()-t0:.1f}s:", (d["choices"][0]["message"].get("content") or "")[:60])
except Exception as e:
    print("ERROR smoke:", str(e)[:140])
PYEOF

echo "=== 5. relanzar eval devset-gemma-2 ==="
tmux kill-session -t evalrun 2>/dev/null || true
bash /root/setup/launch_run.sh devset-gemma-2 "" 2
sleep 4
tmux ls 2>/dev/null | grep evalrun && echo "evalrun ACTIVO"
echo "RELAUNCH_DONE"
