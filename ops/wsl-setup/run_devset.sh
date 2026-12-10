#!/bin/bash
# Corrida completa del dev set (29 tareas) contra gemini-4-hydrogen real.
# PRE-REQUISITO: piloto validado (run_pilot.sh completado con grading exitoso).
# Duracion estimada: dias de computo con cuota gratuita — planificar apagados/reanudacion.
# eval/run.py tiene checkpointing: reanuda tareas ya completadas si se relanza con el mismo --out.

echo "==> verificando proxy"
curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && echo "proxy UP" || {
  echo "PROXY MUERTO - correr restart_proxy_neon.sh primero"; exit 1;
}

echo "==> env-file (reutiliza pilot.env si existe)"
if [ ! -f /home/cruz_sanchez/pilot.env ]; then
  {
    echo "MODEL_PROXY_URL=http://localhost:4000"
    echo "MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c"
    echo "HF_TOKEN=$(cat /home/cruz_sanchez/.hf_token)"
    echo "JUDGE_MODEL=judge-hydrogen"
  } > /home/cruz_sanchez/pilot.env
  chmod 600 /home/cruz_sanchez/pilot.env
fi

export PATH="/root/.local/bin:$PATH"
cd /home/cruz_sanchez/ple-main

echo "==> lanzando dev set completo (29 tareas, trials 2 en paralelo)"
echo "    inicio: $(date)"
echo "    log: /home/cruz_sanchez/logs/devset.log"
echo "    reanudable: relanzar mismo comando con mismo --out tras interrupcion"
/home/cruz_sanchez/.local/bin/uv run python eval/run.py /home/cruz_sanchez/Agent_Harnes \
  --trials 2 \
  --env-file /home/cruz_sanchez/pilot.env \
  --out /home/cruz_sanchez/runs/devset-full 2>&1 | tee -a /home/cruz_sanchez/logs/devset.log
echo "    fin: $(date)"
echo "DEVSET_DONE"
