#!/bin/bash
# RELAUNCH completo: HF token + git limpio + download commit nuevo + parche collabora si hace falta
UV=/home/cruz_sanchez/.local/bin/uv

echo "=== 1. HF_TOKEN al env file ==="
HFV=$(cat /home/cruz_sanchez/.hf_token 2>/dev/null | tr -d '[:space:]')
if [ -n "$HFV" ]; then
  grep -q HF_TOKEN /home/cruz_sanchez/neon_pilot.env 2>/dev/null || echo "HF_TOKEN=$HFV" >> /home/cruz_sanchez/neon_pilot.env
  echo "token en env file (longitud ${#HFV})"
  export HF_TOKEN="$HFV"
else
  echo "FATAL: .hf_token vacio"; exit 1
fi

echo ""
echo "=== 2. git limpio en repo WSL (commit local de la copia de trabajo) ==="
cd /home/cruz_sanchez/Agent_Harnes
git add -A 2>/dev/null
git commit -m 'wsl working copy: hardened harness + neon model_api + ops scripts' >/dev/null 2>&1 && echo "commit local hecho" || echo "nada que commitear"
git status --short 2>/dev/null | head -3
echo "estado: $(git status --short 2>/dev/null | wc -l) archivos sin commitear"

echo ""
echo "=== 3. download commit nuevo (en background dentro del propio run) — test rapido de auth ==="
python3 -c "
import os
os.environ['HF_TOKEN'] = '$HFV'
try:
    from huggingface_hub import HfApi
    api = HfApi()
    info = api.dataset_info('google/physical-engineerings-last-exam')
    print('AUTH OK — dataset accesible, sha:', str(info.sha)[:12])
except Exception as e:
    print('AUTH FALLO:', str(e)[:150])
" 2>&1 | tail -2

echo ""
echo "=== 4. relanzar corrida ==="
tmux kill-session -t artifacts_run 2>/dev/null
rm -rf /home/cruz_sanchez/runs/devset-hydrogen-full 2>/dev/null
tmux new-session -d -s artifacts_run "export PATH=/usr/local/bin:\$PATH HF_TOKEN=$HFV && cd /home/cruz_sanchez/ple-main && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --trials 2 --out /home/cruz_sanchez/runs/devset-hydrogen-full --env-file /home/cruz_sanchez/neon_pilot.env 2>&1 | tee /home/cruz_sanchez/logs/full_run.log"
sleep 25
echo "=== estado ==="
tmux ls 2>/dev/null | grep artifacts_run && echo "artifacts_run ACTIVO"
tail -5 /home/cruz_sanchez/logs/full_run.log 2>/dev/null | cut -c1-130
echo "RELAUNCH2_DONE"
