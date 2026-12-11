#!/bin/bash
# Diagnosticar como murio engineers-estimate-check en el experimento 1-paralelo
cd /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev 2>/dev/null || exit 1
DIR=$(ls -d engineers-estimate-check* 2>/dev/null | head -1)
echo "=== $DIR ==="

echo "--- turnos y final de trajectory ---"
python3 - "$DIR/agent/trajectory.json" <<'PYEOF'
import json, sys, os
try:
    p = sys.argv[1]
    if not os.path.exists(p): print("sin trajectory"); sys.exit()
    d = json.load(open(p))
    turns = d if isinstance(d, list) else d.get('turns', d.get('messages', d.get('steps', [])))
    print(f"turnos totales: {len(turns)}")
    # murio por API o termino normal?
    last = json.dumps(turns[-1])[:260] if turns else 'n/a'
    print("ULTIMO TURNO:", last)
    # buscar evidencia de timeouts de API en los ultimos turnos
    api_fail = 0
    writes = 0
    for t in turns:
        s = json.dumps(t)
        if "didn't answer" in s or "temporarily unavailable" in s: api_fail += 1
        if 'write' in s.lower() or '.pdf' in s or 'Memo' in s: writes += 1
    print(f"turnos con fallo API: {api_fail} | turnos mencionando escritura/memo: {writes}")
except Exception as e:
    print("err:", str(e)[:100])
PYEOF

echo ""
echo "--- archivos que el agente produjo en deliverables ---"
ls -la "$DIR/deliverables" 2>/dev/null | head -10
find "$DIR" -name '*.pdf*' 2>/dev/null | grep -v verifier | head -5
find "$DIR" -iname '*memo*' 2>/dev/null | grep -v verifier | head -5

echo ""
echo "--- que pedia la tarea exactamente ---"
python3 - "$DIR/config.json" <<'PYEOF'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
    instr = json.dumps(d)[:0]  # solo verificar parse
    # buscar instrucciones
    def find_key(obj, key, depth=0):
        if depth > 4: return None
        if isinstance(obj, dict):
            for k, v in obj.items():
                if key in str(k).lower(): return str(v)[:200]
                r = find_key(v, key, depth+1)
                if r: return r
        return None
    print("instruccion:", find_key(d, 'instruction') or find_key(d, 'prompt') or 'no encontrada')
except Exception as e:
    print("err:", str(e)[:80])
PYEOF
echo "DIAG_EXP1_DONE"
