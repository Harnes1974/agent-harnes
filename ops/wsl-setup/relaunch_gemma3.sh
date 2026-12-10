#!/bin/bash
# Relanzamiento completo post-prestamo GPU: ollama + gemma caliente + proxy + eval
export PATH="$PATH:/root/.local/bin:/home/cruz_sanchez/.local/bin"
echo "=== 1. levantar ollama ==="
pgrep -f 'ollama serve' >/dev/null 2>&1 || nohup ollama serve >/home/cruz_sanchez/logs/ollama.log 2>&1 &
sleep 6
curl -s http://localhost:11434/api/version 2>/dev/null | head -c 60
echo ""
echo ""
echo "=== 2. calentar gemma ==="
curl -s -X POST http://localhost:11434/api/generate -d '{"model":"gemma4-26b-32k","prompt":"responde solo: listo","stream":false,"options":{"num_predict":6}}' 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print('warm:', d.get('response','')[:30], '| load_ms:', d.get('load_duration',0)//1000000)" 2>/dev/null
nvidia-smi --query-gpu=memory.used --format=csv,noheader 2>/dev/null
echo ""
echo "=== 3. proxy litellm: vivo o relanzar ==="
if curl -s http://localhost:4000/health 2>/dev/null | grep -q healthy; then
  echo "proxy ya vivo"
else
  pkill -f 'litellm' 2>/dev/null
  sleep 2
  export PATH="$PATH:/root/.local/bin:/home/cruz_sanchez/.local/bin"
  cd /home/cruz_sanchez
  nohup litellm --config /home/cruz_sanchez/proxy_gemma_config.yaml --port 4000 >/home/cruz_sanchez/logs/proxy_gemma.log 2>&1 &
  sleep 10
  curl -s http://localhost:4000/health 2>/dev/null | head -c 80
  echo ""
fi
echo ""
echo "=== 4. smoke test proxy con nombre del harness ==="
curl -s -X POST http://localhost:4000/v1/chat/completions -H 'Content-Type: application/json' -H 'Authorization: Bearer sk-local' -d '{"model":"gemma-4-26b","messages":[{"role":"user","content":"di solo: ok"}],"max_tokens":5}' 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print('proxy ok:', d['choices'][0]['message']['content'][:20])" 2>/dev/null || echo "PROXY SMOKE FALLO"
echo ""
echo "=== 5. relanzar eval devset-gemma-3 ==="
cd /home/cruz_sanchez/ple-main
tmux kill-session -t evalrun 2>/dev/null
tmux new-session -d -s evalrun "export PATH=\"\$PATH:/root/.local/bin:/home/cruz_sanchez/.local/bin\" && cd /home/cruz_sanchez/ple-main && uv run eval/run.py --env-file local.env --run-name devset-gemma-3 --jobs-dir /home/cruz_sanchez/runs 2>&1 | tee /home/cruz_sanchez/logs/devset-gemma-3.log"
sleep 5
tmux ls 2>/dev/null | grep evalrun && echo "eval lanzado en tmux evalrun"
tail -4 /home/cruz_sanchez/logs/devset-gemma-3.log 2>/dev/null | cut -c1-130
echo "RELAUNCH_DONE"
