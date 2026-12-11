#!/bin/bash
# Diagnosticar por que los rewards son ~0: agente no produjo o juez fallo?
cd /home/cruz_sanchez/runs/devset-gemma-4/attempt1/jobs/dev 2>/dev/null || exit 1

TASK="${1:-engineers-estimate-check}"
DIR=$(ls -d ${TASK}* 2>/dev/null | head -1)
echo "=== diagnosticando: $DIR ==="

echo "--- estructura del trial ---"
ls "$DIR" 2>/dev/null | head -8

echo "--- artifacts exportados? ---"
ls "$DIR/agent" 2>/dev/null | head -8
find "$DIR" -maxdepth 2 -type d -name artifacts 2>/dev/null | head -2
find "$DIR" -name 'trajectory*' 2>/dev/null | head -2

echo "--- grader/judge output ---"
cat "$DIR/verifier/grade.log" 2>/dev/null | tail -8 | cut -c1-130
cat "$DIR/verifier/judge_output.txt" 2>/dev/null | tail -5 | cut -c1-130

echo "--- reward.json completo ---"
cat "$DIR/verifier/reward.json" 2>/dev/null | head -c 400

echo ""
echo "--- cuantos archivos escribio el agente? ---"
find "$DIR" -path '*agent*' -type f 2>/dev/null | wc -l

echo "--- final del agent log ---"
AGLOG=$(find "$DIR" -name '*.log' -path '*agent*' 2>/dev/null | head -1)
[ -z "$AGLOG" ] && AGLOG=$(find "$DIR" -name 'hermes*.log' -o -name 'stdout*' 2>/dev/null | head -1)
echo "log: $AGLOG"
tail -6 "$AGLOG" 2>/dev/null | cut -c1-130
echo "DIAG_ZERO_DONE"
