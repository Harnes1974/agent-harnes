#!/bin/bash
# Confirmar build solar y lanzar corrida completa 29 tasks a 2 paralelo
echo "=== esperando fin del build solar (max 4 min) ==="
for i in $(seq 1 24); do
  docker images 2>/dev/null | grep -q 'solar-test-build' && { echo "SOLAR BUILD VERDE tras ~$((i*10))s extra"; break; }
  grep -q 'ERROR' /home/cruz_sanchez/logs/solar_dockerbuild3.log 2>/dev/null && { echo "SOLAR BUILD FALLO — revisar log"; break; }
  sleep 10
done
docker images 2>/dev/null | grep solar-test-build | head -1

echo ""
echo "=== confirmacion final collabora en el log ==="
grep -m1 'Install complete\|coolwsd' /home/cruz_sanchez/logs/solar_dockerbuild3.log 2>/dev/null | cut -c1-110

echo ""
echo "=== pre-launch: matar residuos ==="
tmux kill-session -t neonpilot 2>/dev/null
tmux kill-session -t evalrun 2>/dev/null
docker ps --format '{{.Names}}' 2>/dev/null | grep -iE 'verifier|trial|egress' | while read c; do docker stop "$c" >/dev/null 2>&1; done
echo "residuos limpiados"

echo ""
echo "=== LANZANDO corrida completa 29 tasks, 2 paralelo ==="
UV=/home/cruz_sanchez/.local/bin/uv
rm -rf /home/cruz_sanchez/runs/devset-hydrogen-full 2>/dev/null
tmux kill-session -t artifacts_run 2>/dev/null
tmux new-session -d -s artifacts_run "export PATH=/usr/local/bin:\$PATH && cd /home/cruz_sanchez/ple-main && $UV run python eval/run.py /home/cruz_sanchez/Agent_Harnes --trials 2 --out /home/cruz_sanchez/runs/devset-hydrogen-full --env-file /home/cruz_sanchez/neon_pilot.env 2>&1 | tee /home/cruz_sanchez/logs/full_run.log"
sleep 20
echo "=== estado ==="
tmux ls 2>/dev/null | grep artifacts_run && echo "artifacts_run ACTIVO"
tail -6 /home/cruz_sanchez/logs/full_run.log 2>/dev/null | cut -c1-130
echo "FULL_LAUNCH_DONE"
