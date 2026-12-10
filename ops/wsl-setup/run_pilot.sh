#!/bin/bash
# Piloto del dev set: 1 tarea rubric (les-mesh-resolution) contra gemini-4-hydrogen real.
# Valida: descarga dataset, build verifier, harness completo, grading con juez, artifacts.
# Corre como sesion persistente (comando background de Cascade). Duracion estimada: 1-4 h.

echo "==> verificando proxy y modelo real"
curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && echo "proxy UP" || {
  echo "PROXY MUERTO - correr restart_proxy_neon.sh primero"; exit 1;
}

echo "==> creando pilot.env (chmod 600)"
{
  echo "MODEL_PROXY_URL=http://localhost:4000"
  echo "MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c"
  echo "HF_TOKEN=$(cat /home/cruz_sanchez/.hf_token)"
  echo "JUDGE_MODEL=judge-hydrogen"
} > /home/cruz_sanchez/pilot.env
chmod 600 /home/cruz_sanchez/pilot.env

echo "==> memoria/disco disponibles"
free -g | head -2
df -h /home/cruz_sanchez | tail -1

export PATH="/root/.local/bin:$PATH"
echo "==> harbor: $(harbor --version 2>&1 | head -1)"

cd /home/cruz_sanchez/ple-main
echo "==> lanzando piloto: les-mesh-resolution (rubric, juez LLM)"
echo "    inicio: $(date +%H:%M:%S)"
echo "    log: /home/cruz_sanchez/logs/pilot.log"
/home/cruz_sanchez/.local/bin/uv run python eval/run.py /home/cruz_sanchez/Agent_Harnes \
  --tasks les-mesh-resolution \
  --trials 1 \
  --env-file /home/cruz_sanchez/pilot.env \
  --out /home/cruz_sanchez/runs/pilot-1 2>&1 | tee /home/cruz_sanchez/logs/pilot.log
echo "    fin: $(date +%H:%M:%S)"
echo "PILOT_DONE"
