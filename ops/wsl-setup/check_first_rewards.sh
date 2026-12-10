#!/bin/bash
# Chequeo de primeros rewards del devset-gemma-2
R=/home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev
echo "=== rewards existentes ==="
ls "$R" 2>/dev/null | grep '__' | while read j; do
  RW=$(cat "$R/$j/verifier/reward.txt" 2>/dev/null || echo '-')
  AF=$(find "$R/$j/artifacts" -type f 2>/dev/null | wc -l)
  echo "$j | reward: $RW | artifact files: $AF"
done
echo ""
echo "=== fire-test: estado detallado ==="
FT=$(ls "$R" 2>/dev/null | grep 'fire-test' | head -1)
echo "job: $FT"
ls "$R/$FT/verifier/" 2>/dev/null | head -6
find "$R/$FT/artifacts" -type f 2>/dev/null | head -8
echo ""
echo "=== harbor log: completados/fallidos ==="
grep -i 'complet\|finish\|reward\|fail\|error' /home/cruz_sanchez/runs/devset-gemma-2/attempt1/harbor.log 2>/dev/null | tail -6 | cut -c1-140
echo ""
echo "=== data-hall-mep-routing: sigue vivo? ==="
DH=$(ls "$R" 2>/dev/null | grep 'data-hall' | head -1)
ls "$R/$DH/agent/" 2>/dev/null | head -5
echo "REWARD_CHECK_DONE"
