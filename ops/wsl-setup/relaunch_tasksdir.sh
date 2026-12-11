#!/bin/bash
# Relanzar corrida completa con --tasks-dir (evita download rate-limited)
UV=/home/cruz_sanchez/.local/bin/uv
TASKS=/root/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks

echo "=== matar corrida rate-limited ==="
tmux kill-session -t artifacts_run 2>/dev/null
pkill -f 'eval/run.py' 2>/dev/null
sleep 3

echo "=== verificar tasks-dir: 29 carpetas con task.toml ==="
CNT=0
for D in "$TASKS"/*/; do [ -f "$D/task.toml" ] && CNT=$((CNT+1)); done
echo "tareas validas en tasks-dir: $CNT"

echo ""
echo "=== parche collabora confirmado en este cache ==="
grep -c 'www.collaboraoffice' "$TASKS/solar-supplemental-review/environment/tools/mcp_servers/nextcloud_browser/scripts/install.sh" 2>/dev/null | xargs echo "solar-supplemental parche:"

echo ""
echo "=== relanzar 29 tasks, 2 paralelo, tasks-dir local ==="
rm -rf /home/cruz_sanchez/runs/devset-hydrogen-full 2>/dev/null
HFV=$(cat /home/cruz_sanchez/.hf_token 2>/dev/null | tr -d '[:space:]')
tmux new-session -d -s artifacts_run "export PATH=/usr/local/bin:\$PATH HF_TOKEN=$HFV && cd /home/cruz_sanchez/ple-main && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --tasks-dir $TASKS --trials 2 --out /home/cruz_sanchez/runs/devset-hydrogen-full --env-file /home/cruz_sanchez/neon_pilot.env 2>&1 | tee /home/cruz_sanchez/logs/full_run.log"
sleep 20
echo "=== estado ==="
tmux ls 2>/dev/null | grep artifacts_run && echo "artifacts_run ACTIVO"
tail -6 /home/cruz_sanchez/logs/full_run.log 2>/dev/null | cut -c1-130
echo "TASKSDIR_LAUNCH_DONE"
