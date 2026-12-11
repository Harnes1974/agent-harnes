#!/bin/bash
# PILOTO NEON: 3 mismas tareas del experimento gemma, mismo harness endurecido
# Mide el salto real modelo-a-modelo antes de la corrida completa de artifacts
set -x
UV=/home/cruz_sanchez/.local/bin/uv

# 0. verificar key
if [ ! -f /home/cruz_sanchez/.gemini_key ]; then
  echo "FALTA /home/cruz_sanchez/.gemini_key — escribe la key ahi primero"
  exit 1
fi
echo "key presente: $(wc -c < /home/cruz_sanchez/.gemini_key) chars"

# 1. sync harness endurecido + submission apuntando a neon
cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/harness.py' /home/cruz_sanchez/Agent_Harnes/harness.py
sed -i 's|model_api: google-cloud/gemma-4-26b|model_api: google-cloud/gemini-4-neon|' /home/cruz_sanchez/Agent_Harnes/submission.yaml
grep model_api /home/cruz_sanchez/Agent_Harnes/submission.yaml | head -1

# 2. restart proxy neon (mata el de gemma)
pkill -f litellm 2>/dev/null; sleep 2
export GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key | tr -d '[:space:]')
export MODEL_PROXY_KEY="ple-local-test-key-7f3a9b1c"
cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/proxy/proxy_neon_config.yaml' /home/cruz_sanchez/proxy_neon_config.yaml
mkdir -p /home/cruz_sanchez/logs
nohup "$UV" run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_neon_config.yaml \
  --host 0.0.0.0 --port 4000 > /home/cruz_sanchez/logs/proxy_neon.log 2>&1 &
echo "proxy lanzado pid=$!"

for i in $(seq 1 45); do
  curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && { echo "PROXY UP tras ~$((i*4))s"; break; }
  sleep 4
done

# 3. smoke test real contra neon (una llamada, centavos)
echo "==> smoke test neon"
RESP=$(curl -s -m 60 http://localhost:4000/v1/chat/completions \
  -H "Authorization: Bearer ple-local-test-key-7f3a9b1c" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-neon","messages":[{"role":"user","content":"Say OK"}],"max_tokens":16}')
echo "$RESP" | head -c 300
echo ""
echo "$RESP" | grep -q '"content"' && echo "SMOKE OK — neon responde" || { echo "SMOKE FALLO — revisar key/billing"; tail -6 /home/cruz_sanchez/logs/proxy_neon.log | cut -c1-140; exit 1; }

# 4. lanzar piloto: 3 mismas tareas, 1 paralelo, nombre devset-neon-pilot
echo "==> lanzando piloto 3 tareas"
tmux kill-session -t neonpilot 2>/dev/null
tmux new-session -d -s neonpilot "cd /home/cruz_sanchez/ple-main && export MODEL_PROXY_URL=http://localhost:4000/v1 MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c GEMINI_API_KEY=$GEMINI_API_KEY && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --task engineers-estimate-check --task fire-test-validation-memo --task emergency-spillway-check --parallel 1 --name devset-neon-pilot 2>&1 | tee /home/cruz_sanchez/logs/neon_pilot.log"
sleep 8
echo "==> tmux state:"
tmux ls 2>/dev/null
tail -5 /home/cruz_sanchez/logs/neon_pilot.log 2>/dev/null | cut -c1-130
echo "PILOT_LAUNCH_DONE"
