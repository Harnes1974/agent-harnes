#!/bin/bash
# Que paso con fire-test durante el incidente: result.json sin reward?
cd /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev 2>/dev/null || exit 1
DIR=$(ls -d fire-test-validation-memo* 2>/dev/null | head -1)
echo "=== $DIR ==="

echo "--- archivos clave ---"
ls "$DIR/result.json" 2>/dev/null && echo "result.json EXISTE"
ls "$DIR/verifier/reward.json" 2>/dev/null && echo "reward EXISTE" || echo "sin reward.json"
ls "$DIR/verifier/grade.log" 2>/dev/null && echo "grade.log EXISTE" || echo "sin grade.log"

echo ""
echo "--- contenido result.json ---"
cat "$DIR/result.json" 2>/dev/null | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
    print(json.dumps(d, indent=1)[:400])
except Exception as e: print('no parsea:', str(e)[:60])
" 2>/dev/null

echo ""
echo "--- grade.log si existe ---"
cat "$DIR/verifier/grade.log" 2>/dev/null | head -10 | cut -c1-120

echo ""
echo "--- turnos en trajectory ---"
python3 - "$DIR/agent/trajectory.json" <<'PYEOF'
import json, sys, os
p = sys.argv[1]
if not os.path.exists(p): print("sin trajectory (no exporto artifacts)"); sys.exit()
d = json.load(open(p))
turns = d if isinstance(d, list) else d.get('turns', d.get('steps', []))
print(f"turnos: {len(turns)}")
api_fail = sum(1 for t in turns if "didn't answer" in json.dumps(t) or "temporarily unavailable" in json.dumps(t))
print(f"fallos API: {api_fail}")
if turns:
    print("ultimo:", json.dumps(turns[-1])[:200])
PYEOF

echo ""
echo "=== emergency-spillway (trial activo) ==="
SD=$(ls -d emergency-spillway* 2>/dev/null | head -1)
echo "$SD"
docker ps --format '{{.Names}}' 2>/dev/null | grep emergency | head -1 && echo "contenedor VIVO" || echo "sin contenedor"
echo "FIRETEST_RESULT_DONE"
