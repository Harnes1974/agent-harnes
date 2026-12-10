#!/bin/bash
# Espera a que termine la descarga de gemma4:26b y corre el test automaticamente
LOG=/home/cruz_sanchez/logs/gemma_pull.log
for i in $(seq 1 40); do
  if grep -qi 'success' "$LOG" 2>/dev/null; then
    echo "DESCARGA COMPLETA tras ${i}x30s"
    break
  fi
  if ! tmux has-session -t gemmapull 2>/dev/null; then
    echo "sesion pull murio sin success - revisar"
    tail -3 "$LOG" 2>/dev/null | tr '\r' '\n' | tail -3 | cut -c1-110
    exit 1
  fi
  sleep 30
done
ollama list 2>/dev/null | grep gemma | head -2
echo ""
bash /root/setup/test_gemma.sh
