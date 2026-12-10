#!/bin/bash
# Lanza el piloto dentro de tmux: el servidor tmux persiste en el VM WSL
# independientemente de sesiones/terminales. Recrea pilot.env si fue borrado.

echo "==> tmux disponible?"
if ! command -v tmux >/dev/null 2>&1; then
  echo "instalando tmux..."
  apt-get install -y tmux >/dev/null 2>&1 || { echo "FALLO install tmux"; exit 1; }
fi
tmux -V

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
else
  echo "pilot.env ya existe"
fi

echo "==> script de corrida dentro de tmux"
cat > /root/setup/pilot_tmux.sh <<'INNEREOF'
#!/bin/bash
export PATH="/root/.local/bin:$PATH"
cd /home/cruz_sanchez/ple-main
exec /home/cruz_sanchez/.local/bin/uv run python eval/run.py /home/cruz_sanchez/Agent_Harnes \
  --tasks les-mesh-resolution \
  --trials 1 \
  --env-file /home/cruz_sanchez/pilot.env \
  --out /home/cruz_sanchez/runs/pilot-3 2>&1 | tee -a /home/cruz_sanchez/logs/pilot3.log
INNEREOF
sed -i 's/\r$//' /root/setup/pilot_tmux.sh
chmod +x /root/setup/pilot_tmux.sh

echo "==> lanzando en sesion tmux 'pilot'"
tmux kill-session -t pilot 2>/dev/null || true
tmux new-session -d -s pilot 'bash /root/setup/pilot_tmux.sh'
sleep 6
echo "==> verificacion:"
tmux ls 2>/dev/null
pgrep -f 'eval/run.py' | head -1 | xargs -I{} echo "eval proceso pid={}"
ls -la /home/cruz_sanchez/logs/pilot3.log 2>/dev/null && echo LOG_CREADO
echo "LAUNCH_DONE"
