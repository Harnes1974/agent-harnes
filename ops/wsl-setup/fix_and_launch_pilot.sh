#!/bin/bash
# FIX COMPLETO: harbor install + proxy restart con juez + relanzar piloto
UV=/home/cruz_sanchez/.local/bin/uv

echo "==> 1. harbor install"
$UV tool install harbor==0.20.0 --with websockets 2>&1 | tail -2 | cut -c1-130

echo "==> 2. restart proxy con config actualizado (juez incluido)"
pkill -f litellm 2>/dev/null; sleep 3
export GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key | tr -d '[:space:]')
export MODEL_PROXY_KEY="ple-local-test-key-7f3a9b1c"
cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/proxy/proxy_neon_config.yaml' /home/cruz_sanchez/proxy_neon_config.yaml
nohup "$UV" run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_neon_config.yaml \
  --host 0.0.0.0 --port 4000 > /home/cruz_sanchez/logs/proxy_neon.log 2>&1 &
for i in $(seq 1 45); do
  curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && { echo "PROXY UP ~$((i*4))s"; break; }
  sleep 4
done

echo "==> 3. env file"
cat > /home/cruz_sanchez/neon_pilot.env <<ENVEOF
MODEL_PROXY_URL=http://localhost:4000/v1
MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
GEMINI_API_KEY=$GEMINI_API_KEY
ENVEOF

echo "==> 4. lanzar piloto"
rm -rf /home/cruz_sanchez/runs/devset-neon-pilot 2>/dev/null
tmux kill-session -t neonpilot 2>/dev/null
tmux new-session -d -s neonpilot "cd /home/cruz_sanchez/ple-main && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --tasks engineers-estimate-check,fire-test-validation-memo,emergency-spillway-check --trials 1 --out /home/cruz_sanchez/runs/devset-neon-pilot --env-file /home/cruz_sanchez/neon_pilot.env 2>&1 | tee /home/cruz_sanchez/logs/neon_pilot.log"
sleep 20
echo "==> tmux:"
tmux ls 2>/dev/null
echo "==> log:"
tail -10 /home/cruz_sanchez/logs/neon_pilot.log 2>/dev/null | cut -c1-135
echo "FIX_LAUNCH_DONE"
