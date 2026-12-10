#!/bin/bash
# Diagnostico critico: corridas largas con score 0 - que hizo el agente y por que no califico
D=$(find /home/cruz_sanchez/runs/devset-full/attempt1/jobs/dev -maxdepth 1 -type d -name 'data-hall-mep-routing__*' 2>/dev/null | grep -v offset | head -1)
echo "dir: $D"
L="$D/agent/agent-harnes.txt"

echo "=== 1. orchestrator: completo o crash? ==="
grep -n 'orchestrator' "$L" 2>/dev/null | head -4 | cut -c1-150

echo "=== 2. que escribio el agente (write_file paths) ==="
grep -o 'write_file {"path": "[^"]*"' "$L" 2>/dev/null | sort -u | head -15
echo "--- exec con redirection a archivos (>> o > file) ---"
grep -o 'write_file {[^}]*}' "$L" 2>/dev/null | wc -l | xargs -I{} echo "write_file calls totales: {}"

echo "=== 3. mensaje final del agente ==="
grep -n '"type": "result"' "$L" 2>/dev/null | tail -1 | cut -c1-400

echo "=== 4. verdict del grader: que falto? ==="
G="$D/verifier/grade.log"
if [ -f "$G" ]; then
  tail -25 "$G" 2>/dev/null | cut -c1-150
else
  echo "sin grade.log"
  ls "$D/verifier/" 2>/dev/null | head -6
fi

echo "=== 5. artifact: que se exporto ==="
ls /home/cruz_sanchez/Agent_Harnes/artifacts/data-hall-mep-routing/files/filesystem/ 2>/dev/null | head -10 || echo "sin artifact exportado"
