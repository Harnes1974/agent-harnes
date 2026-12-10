#!/bin/bash
# Reinicio rapido del proxy con el alias judge-hydrogen-judge corregido
UV=/home/cruz_sanchez/.local/bin/uv
export GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key)
export MODEL_PROXY_KEY="ple-local-test-key-7f3a9b1c"

cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/proxy/proxy_fallback_config.yaml' /home/cruz_sanchez/proxy_fallback_config.yaml
pkill -f 'litellm' 2>/dev/null || true
sleep 2
nohup "$UV" run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_fallback_config.yaml \
  --host 0.0.0.0 --port 4000 > /home/cruz_sanchez/logs/proxy_neon.log 2>&1 &

for i in $(seq 1 40); do
  if curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1; then
    echo "PROXY UP tras ~$((i*3))s"
    break
  fi
  sleep 3
done

echo "=== verificacion alias judge-hydrogen-judge ==="
curl -s -m 30 -X POST http://localhost:4000/v1/chat/completions \
  -H "Authorization: Bearer ple-local-test-key-7f3a9b1c" \
  -H "Content-Type: application/json" \
  -d '{"model": "judge-hydrogen-judge", "messages": [{"role": "user", "content": "responde OK"}], "max_tokens": 20}' 2>/dev/null | head -c 200
echo ""
echo "RESTART_DONE"
