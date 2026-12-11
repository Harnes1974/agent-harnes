#!/bin/bash
# Relanzar piloto neon con CLI correcto: --tasks comma-sep, --trials, --out
UV=/home/cruz_sanchez/.local/bin/uv

# proxy ya debe estar up — verificar
if ! curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1; then
  echo "PROXY CAIDO — relanzar launch_neon_pilot.sh primero"
  exit 1
fi
echo "proxy up"

# env file para la corrida
cat > /home/cruz_sanchez/neon_pilot.env <<ENVEOF
MODEL_PROXY_URL=http://localhost:4000/v1
MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key | tr -d '[:space:]')
ENVEOF
echo "env file listo"

# limpiar out dir si quedo basura del intento fallido
rm -rf /home/cruz_sanchez/runs/devset-neon-pilot 2>/dev/null

tmux kill-session -t neonpilot 2>/dev/null
tmux new-session -d -s neonpilot "cd /home/cruz_sanchez/ple-main && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --tasks engineers-estimate-check,fire-test-validation-memo,emergency-spillway-check --trials 1 --out /home/cruz_sanchez/runs/devset-neon-pilot --env-file /home/cruz_sanchez/neon_pilot.env 2>&1 | tee /home/cruz_sanchez/logs/neon_pilot.log"
sleep 15
echo "==> tmux:"
tmux ls 2>/dev/null
echo "==> log head:"
tail -12 /home/cruz_sanchez/logs/neon_pilot.log 2>/dev/null | cut -c1-135
echo "RELAUNCH_DONE"
