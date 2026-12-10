#!/bin/bash
# Regrade piloto-4 desde deliverables existentes (no repite la corrida del agente)
if [ ! -f /home/cruz_sanchez/pilot.env ]; then
  cat > /home/cruz_sanchez/pilot.env <<ENVEOF
MODEL_PROXY_URL=http://localhost:4000/v1
MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
HF_TOKEN=$(cat /home/cruz_sanchez/.hf_token)
JUDGE_MODEL=judge-hydrogen
ENVEOF
  chmod 600 /home/cruz_sanchez/pilot.env
fi

cat > /root/setup/regrade_inner.sh <<'INNEREOF'
#!/bin/bash
export PATH="/root/.local/bin:$PATH"
cd /home/cruz_sanchez/ple-main
exec /home/cruz_sanchez/.local/bin/uv run python eval/run.py \
  --regrade /home/cruz_sanchez/runs/pilot-4 \
  --env-file /home/cruz_sanchez/pilot.env 2>&1 | tee /home/cruz_sanchez/logs/regrade4.log
INNEREOF
sed -i 's/\r$//' /root/setup/regrade_inner.sh
chmod +x /root/setup/regrade_inner.sh

tmux kill-session -t regrade 2>/dev/null || true
tmux new-session -d -s regrade 'bash /root/setup/regrade_inner.sh'
sleep 10
tmux ls 2>/dev/null
echo "=== log regrade ==="
tail -5 /home/cruz_sanchez/logs/regrade4.log 2>/dev/null | grep -v Fetching | cut -c1-150
echo "REGRADE_LAUNCHED"
