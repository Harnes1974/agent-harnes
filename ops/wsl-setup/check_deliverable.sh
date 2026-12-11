#!/bin/bash
# Que entrego el agente vs que pedia la tarea
DIR=/home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev/engineers-estimate-check__9VpHq6a

echo "=== final_message.md del agente ==="
cat "$DIR/deliverables/final_message.md" 2>/dev/null | head -20 | cut -c1-118

echo ""
echo "=== archivos en deliverables/files ==="
find "$DIR/deliverables/files" -type f 2>/dev/null | head -10

echo ""
echo "=== capture.json (que esperaba el harness) ==="
cat "$DIR/deliverables/capture.json" 2>/dev/null | head -c 500

echo ""
echo "=== instruccion de la tarea (del trial log o config) ==="
python3 - "$DIR" <<'PYEOF'
import json, sys, os, re
d = sys.argv[1]
# buscar en config.json la instruccion
try:
    cfg = json.load(open(os.path.join(d, 'config.json')))
    s = json.dumps(cfg)
    # buscar memo o deliverable en la config
    m = re.findall(r'[^"]*Memo[^"]*', s)
    print("menciones 'Memo' en config:", m[:3] if m else "ninguna")
    m2 = re.findall(r'[^"]*deliverable[^"]*', s, re.I)
    print("menciones 'deliverable':", m2[:2] if m2 else "ninguna")
except Exception as e:
    print("cfg err:", str(e)[:60])
# la instruccion suele estar en el primer turno de la trajectory
try:
    tr = json.load(open(os.path.join(d, 'agent/trajectory.json')))
    turns = tr if isinstance(tr, list) else tr.get('turns', tr.get('steps', []))
    first = json.dumps(turns[0])[:600] if turns else 'n/a'
    print("\nPRIMER TURNO (instruccion):")
    print(first)
except Exception as e:
    print("traj err:", str(e)[:60])
PYEOF
echo "CHECK_DELIV_DONE"
