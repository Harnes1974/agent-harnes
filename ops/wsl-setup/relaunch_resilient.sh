#!/bin/bash
# 1. Rearranca proxy con fallback chain hydrogen->flash
# 2. Relanza piloto DESCONECTADO con setsid+nohup (sobrevive a sesiones WSL)
UV=/home/cruz_sanchez/.local/bin/uv
export GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key)
export MODEL_PROXY_KEY="ple-local-test-key-7f3a9b1c"

echo "==> 1. proxy con fallback chain"
cp '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/ops/proxy/proxy_fallback_config.yaml' /home/cruz_sanchez/proxy_fallback_config.yaml
pkill -f 'litellm' 2>/dev/null || true
sleep 2
nohup "$UV" run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm \
  --config /home/cruz_sanchez/proxy_fallback_config.yaml \
  --host 0.0.0.0 --port 4000 > /home/cruz_sanchez/logs/proxy_neon.log 2>&1 &
echo "proxy lanzado pid=$!"

echo "==> esperando proxy (hasta 3 min)..."
UP=0
for i in $(seq 1 45); do
  if curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1; then
    echo "PROXY UP tras ~$((i*4))s"; UP=1; break
  fi
  sleep 4
done
[ "$UP" = "1" ] || { echo "PROXY NO LEVANTO - abortando"; tail -6 /home/cruz_sanchez/logs/proxy_neon.log | cut -c1-150; exit 1; }

echo "==> 2. piloto desconectado con setsid (sobrevive a cierre de sesion)"
cat > /root/setup/pilot_detached.sh <<'INNEREOF'
#!/bin/bash
export PATH="/root/.local/bin:$PATH"
cd /home/cruz_sanchez/ple-main
exec /home/cruz_sanchez/.local/bin/uv run python eval/run.py /home/cruz_sanchez/Agent_Harnes \
  --tasks les-mesh-resolution \
  --trials 1 \
  --env-file /home/cruz_sanchez/pilot.env \
  --out /home/cruz_sanchez/runs/pilot-2 >> /home/cruz_sanchez/logs/pilot2.log 2>&1
INNEREOF
sed -i 's/\r$//' /root/setup/pilot_detached.sh
chmod +x /root/setup/pilot_detached.sh

# verifier image ya esta buildeada (cache) - arranque rapido esta vez
setsid nohup bash /root/setup/pilot_detached.sh </dev/null >/dev/null 2>&1 &
disown
echo "piloto pilot-2 lanzado desconectado"
echo "monitorear: tail /home/cruz_sanchez/logs/pilot2.log"
echo "RELAUNCH_DONE"
