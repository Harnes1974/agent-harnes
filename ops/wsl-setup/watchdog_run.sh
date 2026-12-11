#!/bin/bash
# WATCHDOG estilo Phoenix/MADRE para artifacts_run
# Patron portado: umbrales duros como decisor primario, whitelist de actuadores, sin LLM
# Estados: HEALTHY / STALLED / DEAD — Actuadores: LOG_ALERT, RELAUNCH (max 2), CLEAN_ZOMBIE
RUNLOG=/home/cruz_sanchez/logs/full_run.log
WLOG=/home/cruz_sanchez/logs/watchdog.log
RUNDIR=/home/cruz_sanchez/runs/devset-hydrogen-full
STALL_MIN=40          # minutos sin actividad en log = stall (los builds tardan ~30, margen)
MAX_RELAUNCH=2
RELAUNCH_COUNT=0
UV=/home/cruz_sanchez/.local/bin/uv
TASKS=/root/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks

wlog() { echo "$(date '+%m-%d %H:%M') $1" | tee -a "$WLOG"; }

relaunch() {
  [ "$RELAUNCH_COUNT" -ge "$MAX_RELAUNCH" ] && { wlog "RELAUNCH denegado — limite $MAX_RELAUNCH alcanzado. INTERVENCION HUMANA REQUERIDA"; return 1; }
  RELAUNCH_COUNT=$((RELAUNCH_COUNT+1))
  wlog "ACTUADOR RELAUNCH #$RELAUNCH_COUNT — eval muerto, relanzando (trials completos persisten en run dir)"
  HFV=$(cat /home/cruz_sanchez/.hf_token 2>/dev/null | tr -d '[:space:]')
  tmux kill-session -t artifacts_run 2>/dev/null
  tmux new-session -d -s artifacts_run "export PATH=/usr/local/bin:\$PATH HF_TOKEN=$HFV && cd /home/cruz_sanchez/ple-main && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --tasks-dir $TASKS --trials 2 --out $RUNDIR --env-file /home/cruz_sanchez/neon_pilot.env 2>&1 | tee -a $RUNLOG"
  wlog "relaunch lanzado, reanudando monitoreo en 120s"
  sleep 120
}

wlog "WATCHDOG iniciado — monitoreando artifacts_run (stall>${STALL_MIN}min, max_relaunch=$MAX_RELAUNCH)"

while true; do
  sleep 300  # check cada 5 min

  # metricas
  TMUX_UP=no; tmux has-session -t artifacts_run 2>/dev/null && TMUX_UP=yes
  EVAL_PROC=$(pgrep -f 'eval/run.py' 2>/dev/null | head -1)
  if [ -f "$RUNLOG" ]; then
    MTIME=$(stat -c %Y "$RUNLOG" 2>/dev/null); NOW=$(date +%s)
    IDLE_MIN=$(( (NOW - MTIME) / 60 ))
  else
    IDLE_MIN=999
  fi
  TRIALS=$(ls "$RUNDIR/attempt1/jobs/dev/" 2>/dev/null | wc -l)
  REWARDS=$(find "$RUNDIR" -name reward.json 2>/dev/null | wc -l)
  PROXY_OK=no; curl -s -m 3 http://localhost:4000/health/liveliness >/dev/null 2>&1 && PROXY_OK=yes

  # fin natural: 29 rewards = corrida completa
  if [ "$REWARDS" -ge 29 ]; then
    wlog "CORRIDA COMPLETA — 29/29 rewards. Watchdog termina en estado de exito"
    exit 0
  fi

  # decision por umbrales duros (patron Phoenix: sin LLM)
  if [ "$TMUX_UP" = "no" ] && [ -z "$EVAL_PROC" ]; then
    wlog "ESTADO DEAD — tmux caido y sin proceso eval. trials=$TRIALS rewards=$REWARDS"
    relaunch
  elif [ "$IDLE_MIN" -gt "$STALL_MIN" ] && [ -n "$EVAL_PROC" ]; then
    wlog "ESTADO STALLED — log sin actividad ${IDLE_MIN}min con proceso vivo. trials=$TRIALS rewards=$REWARDS proxy=$PROXY_OK"
    # actuador conservador: NO matar a ciegas — un build de 60min o una tarea larga parece stall
    # solo alertar fuerte; si el stall supera 2x umbral Y el proxy responde, es candidato a freeze real
    if [ "$IDLE_MIN" -gt $((STALL_MIN*2)) ] && [ "$PROXY_OK" = "yes" ]; then
      wlog "STALL EXTREMO (${IDLE_MIN}min) con proxy sano — probable freeze real. ACTUADOR RELAUNCH"
      pkill -f 'eval/run.py' 2>/dev/null; sleep 5
      relaunch
    fi
  elif [ "$PROXY_OK" = "no" ]; then
    wlog "WARN proxy caido con eval vivo — las llamadas API fallaran. trials=$TRIALS rewards=$REWARDS"
    # actuador: reiniciar proxy (no la corrida)
    export GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key 2>/dev/null | tr -d '[:space:]')
    export MODEL_PROXY_KEY="ple-local-test-key-7f3a9b1c"
    pgrep -f litellm >/dev/null 2>&1 || {
      nohup "$UV" run --no-project --python 3.11 --with 'litellm[proxy]==1.90.0' litellm --config /home/cruz_sanchez/proxy_neon_config.yaml --host 0.0.0.0 --port 4000 >> /home/cruz_sanchez/logs/proxy_neon.log 2>&1 &
      wlog "ACTUADOR: proxy relanzado"
    }
  else
    wlog "HEALTHY trials=$TRIALS rewards=$REWARDS idle=${IDLE_MIN}min proxy=ok relaunches=$RELAUNCH_COUNT"
  fi
done
