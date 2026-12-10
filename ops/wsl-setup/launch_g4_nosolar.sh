#!/bin/bash
# Relanzar eval excluyendo las 5 tareas solar rotas (builds que mueren en Collabora)
TASKS='cooling-water-flush-plan,data-center-site-model,data-hall-device-takeoff,data-hall-mep-routing,data-hall-mep-routing-offset,division-26-specifications,emergency-spillway-check,engineers-estimate-check,eor-review-corrections,fill-compaction-acceptance,fire-solve-convergence,fire-test-validation-memo,footing-settlement-verification,foundation-strategy,frame-extension-method,heat-rejection-life-cycle-cost,landscape-sheet-revision,les-mesh-resolution,lv-cable-sizing,mv-conveyance-study,roof-deck-design,seismic-diaphragm-shear,shoring-design-verification,wind-diaphragm-shear'

echo "=== matando corrida anterior ==="
tmux kill-session -t evalrun 2>/dev/null
pkill -f 'eval/run.py' 2>/dev/null
sleep 3
pgrep -f 'eval/run.py' >/dev/null && echo "AUN VIVO - forzando" && pkill -9 -f 'eval/run.py' || echo "eval anterior muerto"
docker ps --format '{{.Names}}' 2>/dev/null | grep -i 'plebench\|env-main\|verifier\|egress' | while read c; do docker stop "$c" >/dev/null 2>&1; done
echo ""
echo "=== lanzando devset-gemma-4 sin solar (24 tareas) ==="
sed -i 's/\r$//' /root/setup/launch_run.sh 2>/dev/null
bash /root/setup/launch_run.sh devset-gemma-4 "$TASKS" 2 2>&1 | tail -6 | cut -c1-140
sleep 6
tmux ls 2>/dev/null | grep evalrun && echo "evalrun ACTIVO"
tail -4 /home/cruz_sanchez/logs/devset-gemma-4.log 2>/dev/null | cut -c1-135
echo "G4_LAUNCH_DONE"
