#!/bin/bash
# Launcher generalizado: corre eval/run.py en tmux con salida a runs/<nombre>
# Uso: bash launch_run.sh <nombre-run> <tasks-csv-o-vacio-para-todas> [trials]
RUN_NAME="${1:?uso: launch_run.sh <nombre> [tasks-csv] [trials]}"
TASKS="$2"
TRIALS="${3:-1}"

echo "==> recreando pilot.env si falta"
if [ ! -f /home/cruz_sanchez/pilot.env ]; then
  cat > /home/cruz_sanchez/pilot.env <<ENVEOF
MODEL_PROXY_URL=http://localhost:4000/v1
MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
HF_TOKEN=$(cat /home/cruz_sanchez/.hf_token)
JUDGE_MODEL=judge-hydrogen
ENVEOF
  chmod 600 /home/cruz_sanchez/pilot.env
  echo "pilot.env recreado"
fi

TASK_ARGS=""
if [ -n "$TASKS" ]; then
  TASK_ARGS="--tasks $TASKS"
fi

cat > /root/setup/run_${RUN_NAME}.sh <<INNEREOF
#!/bin/bash
export PATH="/root/.local/bin:\$PATH"
cd /home/cruz_sanchez/ple-main
exec /home/cruz_sanchez/.local/bin/uv run python eval/run.py /home/cruz_sanchez/Agent_Harnes \
  $TASK_ARGS \
  --trials $TRIALS \
  --env-file /home/cruz_sanchez/pilot.env \
  --out /home/cruz_sanchez/runs/${RUN_NAME} 2>&1 | tee -a /home/cruz_sanchez/logs/${RUN_NAME}.log
INNEREOF
sed -i 's/\r$//' /root/setup/run_${RUN_NAME}.sh
chmod +x /root/setup/run_${RUN_NAME}.sh

tmux kill-session -t evalrun 2>/dev/null || true
tmux new-session -d -s evalrun "bash /root/setup/run_${RUN_NAME}.sh"
sleep 6
tmux ls 2>/dev/null
pgrep -f 'eval/run.py' | head -1 | xargs -I{} echo "eval proceso pid={}"
echo "LAUNCH_${RUN_NAME}_DONE"
