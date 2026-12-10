#!/bin/bash
# Estado real de fire-test en devset-local-2
D=/home/cruz_sanchez/runs/devset-local-2/attempt1/jobs/dev/fire-test-validation-memo__TN3bopS
echo "=== contenido del job ==="
ls "$D" 2>/dev/null
echo "--- verifier dir ---"
ls "$D/verifier" 2>/dev/null | head -5
echo "--- reward ---"
cat "$D/verifier/reward.txt" 2>/dev/null || echo "(sin reward)"
echo "--- result.json ---"
head -c 400 "$D/result.json" 2>/dev/null || echo "(sin result.json)"
echo ""
echo "=== harnes.txt: que paso ==="
wc -l "$D/agent/agent-harnes.txt" 2>/dev/null
tail -10 "$D/agent/agent-harnes.txt" 2>/dev/null | cut -c1-150
echo ""
echo "=== artifacts producidos ==="
ls -la "$D/artifacts" 2>/dev/null | head -8
find "$D/artifacts" -type f 2>/dev/null | head -8
echo ""
echo "=== estado global corrida ==="
ls /home/cruz_sanchez/runs/devset-local-2/attempt1/jobs/dev/ 2>/dev/null | grep '__' | while read j; do
  JD="/home/cruz_sanchez/runs/devset-local-2/attempt1/jobs/dev/$j"
  R=$(cat "$JD/verifier/reward.txt" 2>/dev/null || echo '-')
  A=$(find "$JD/artifacts" -type f 2>/dev/null | wc -l)
  echo "$j | reward: $R | artifact files: $A"
done
echo ""
echo "=== gemma pull progreso ==="
tail -2 /home/cruz_sanchez/logs/gemma_pull.log 2>/dev/null | cut -c1-100
