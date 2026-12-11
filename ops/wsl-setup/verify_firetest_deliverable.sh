#!/bin/bash
# Verificar si fire-test entrego lo pedido: tarea vs deliverables
cd /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev 2>/dev/null || exit 1
DIR=$(ls -d fire-test-validation-memo* 2>/dev/null | head -1)

echo "=== INSTRUCCION DE LA TAREA (turno 1) ==="
python3 - "$DIR/agent/trajectory.json" <<'PYEOF'
import json, sys
d = json.load(open(sys.argv[1]))
turns = d if isinstance(d, list) else d.get('turns', d.get('steps', []))
if turns:
    print(json.dumps(turns[0])[:700])
PYEOF

echo ""
echo "=== ENTREGABLES PRODUCIDOS ==="
find "$DIR/deliverables" -type f 2>/dev/null | head -12
echo ""
cat "$DIR/deliverables/capture.json" 2>/dev/null | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
    for f in d.get('files',{}): print('archivo:', f)
except: pass
" 2>/dev/null

echo ""
echo "=== FINAL MESSAGE (extracto) ==="
cat "$DIR/deliverables/final_message.md" 2>/dev/null | head -25 | cut -c1-118
echo "VERIFY_FIRETEST_DONE"
