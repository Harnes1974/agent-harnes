#!/bin/bash
# Leer rewards del piloto neon — momento de la verdad
R=/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev
echo "=== rewards ==="
for D in "$R"/*/; do
  T=$(basename "$D" | sed 's/__.*//')
  RW="$D/verifier/reward.json"
  if [ -f "$RW" ]; then
    echo "--- $T ---"
    cat "$RW" 2>/dev/null | head -8 | cut -c1-130
  else
    echo "--- $T: sin reward aun ---"
    ls "$D" 2>/dev/null | head -4
  fi
done
echo ""
echo "=== comparacion historica gemma ==="
echo "gemma: engineers-estimate=0.0 (deriva), fire-test=correcto/timeout-juez, spillway=0.0 (sin memo fisico)"
echo ""
echo "=== archivos fisicos producidos (la mejora clave del harness endurecido) ==="
for D in "$R"/*/; do
  T=$(basename "$D" | sed 's/__.*//')
  echo "--- $T ---"
  find "$D" -name '*.pdf' -o -name '*.docx' 2>/dev/null | head -4
done
echo "PILOT_REWARDS_DONE"
