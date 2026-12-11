#!/bin/bash
# Symlinkar harbor a /usr/local/bin y relanzar piloto
ln -sf /root/.local/bin/harbor /usr/local/bin/harbor
ln -sf /root/.local/bin/hb /usr/local/bin/hb 2>/dev/null
echo "harbor: $(which harbor)"
harbor --version 2>&1 | head -1 | cut -c1-80

UV=/home/cruz_sanchez/.local/bin/uv
curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && echo "proxy up" || echo "PROXY CAIDO"

rm -rf /home/cruz_sanchez/runs/devset-neon-pilot 2>/dev/null
tmux kill-session -t neonpilot 2>/dev/null
tmux new-session -d -s neonpilot "export PATH=/usr/local/bin:\$PATH && cd /home/cruz_sanchez/ple-main && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --tasks engineers-estimate-check,fire-test-validation-memo,emergency-spillway-check --trials 1 --out /home/cruz_sanchez/runs/devset-neon-pilot --env-file /home/cruz_sanchez/neon_pilot.env 2>&1 | tee /home/cruz_sanchez/logs/neon_pilot.log"
sleep 25
echo "==> tmux:"
tmux ls 2>/dev/null
echo "==> log:"
tail -8 /home/cruz_sanchez/logs/neon_pilot.log 2>/dev/null | cut -c1-135
echo "HARBOR_FIX_DONE"
