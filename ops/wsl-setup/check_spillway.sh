#!/bin/bash
# Resultado de emergency-spillway-check Config B — tercer punto ablacion
cd /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev 2>/dev/null || exit 1
DIR=$(ls -d emergency-spillway* 2>/dev/null | head -1)
echo "=== $DIR ==="

echo "--- reward/grade ---"
cat "$DIR/verifier/grade.log" 2>/dev/null | head -8 | cut -c1-120

echo ""
echo "--- trajectory stats ---"
python3 - "$DIR/agent/trajectory.json" <<'PYEOF'
import json, sys, os
p = sys.argv[1]
if not os.path.exists(p): print("sin trajectory"); sys.exit()
d = json.load(open(p))
turns = d if isinstance(d, list) else d.get('turns', d.get('steps', []))
api_fail = sum(1 for t in turns if "didn't answer" in json.dumps(t) or "temporarily unavailable" in json.dumps(t))
print(f"turnos: {len(turns)} | fallos API: {api_fail}")
if turns:
    print("INSTRUCCION:", json.dumps(turns[0])[:450])
    print("")
    print("ULTIMO TURNO:", json.dumps(turns[-1])[:300])
PYEOF

echo ""
echo "--- deliverables ---"
find "$DIR/deliverables/files" -type f 2>/dev/null | head -8
echo ""
echo "--- final message extracto ---"
cat "$DIR/deliverables/final_message.md" 2>/dev/null | head -18 | cut -c1-118
echo "SPILLWAY_CHECK_DONE"
