#!/bin/bash
# WATCHDOG v2 estilo Phoenix/MADRE para artifacts_run
# FIX v2: el signo vital NO es el log central — una tarea long-horizon (hasta 6h) puede pasar
# largos tramos sin escribir al log del orquestador mientras el agente trabaja en su container.
# Signo vital real: mtime del archivo mas reciente dentro del run dir (trial.log, lock.json,
# result.json laten continuamente mientras hay vida).
RUNLOG=/home/cruz_sanchez/logs/full_run.log
WLOG=/home/cruz_sanchez/logs/watchdog.log
RUNDIR=/home/cruz_sanchez/runs/devset-hydrogen-full
STALL_MIN=45          # minutos sin NINGUN archivo escrito en run dir = stall real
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

wlog "WATCHDOG v2 iniciado — vital sign: archivos en run dir (stall>${STALL_MIN}min sin escritura, max_relaunch=$MAX_RELAUNCH)"

while true; do
  sleep 300  # check cada 5 min

  # metricas
  TMUX_UP=no; tmux has-session -t artifacts_run 2>/dev/null && TMUX_UP=yes
  EVAL_PROC=$(pgrep -f 'eval/run.py' 2>/dev/null | head -1)

  # SIGNO VITAL CORRECTO: archivo mas reciente en todo el run dir
  NEWEST=$(find "$RUNDIR" -type f -printf '%T@\n' 2>/dev/null | sort -rn | head -1 | cut -d. -f1)
  NOW=$(date +%s)
  if [ -n "$NEWEST" ]; then
    IDLE_MIN=$(( (NOW - NEWEST) / 60 ))
  else
    IDLE_MIN=0  # run dir vacio o inexistente = arrancando, no stall
  fi

  TRIALS=$(ls "$RUNDIR/attempt1/jobs/dev/" 2>/dev/null | grep -v '\.json' | wc -l)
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
    # stall REAL: ni un solo archivo escrito en 45+ min en todo el run dir — ni una tarea
    # long-horizon produce eso, porque trial.log/lock.json laten continuamente
    wlog "ESTADO STALLED — cero archivos escritos en ${IDLE_MIN}min en run dir con proceso vivo. trials=$TRIALS rewards=$REWARDS proxy=$PROXY_OK"
    if [ "$IDLE_MIN" -gt $((STALL_MIN*2)) ]; then
      wlog "STALL CONFIRMADO (${IDLE_MIN}min sin escritura de archivos) — freeze real. ACTUADOR RELAUNCH"
      pkill -f 'eval/run.py' 2>/dev/null; sleep 5
      relaunch
    fi
  elif [ "$PROXY_OK" = "no" ]; then
    wlog "WARN proxy caido con eval vivo — las llamadas API fallaran. trials=$TRIALS rewards=$REWARDS"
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
