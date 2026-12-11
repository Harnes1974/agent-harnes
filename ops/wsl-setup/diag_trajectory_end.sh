#!/bin/bash
# Ver como terminaron las trajectories: timeout, done, o crash?
cd /home/cruz_sanchez/runs/devset-gemma-4/attempt1/jobs/dev 2>/dev/null || exit 1

for T in engineers-estimate-check fire-test-validation-memo data-center-site-model; do
  DIR=$(ls -d ${T}* 2>/dev/null | head -1)
  TRAJ="$DIR/agent/trajectory.json"
  echo "=== $T ==="
  python3 - "$TRAJ" <<'PYEOF'
import json, sys, os
try:
    p = sys.argv[1]
    if not os.path.exists(p):
        print("sin trajectory"); sys.exit()
    d = json.load(open(p))
    # la estructura varia: buscar lista de turnos
    turns = d if isinstance(d, list) else d.get('turns', d.get('messages', d.get('steps', [])))
    if isinstance(turns, dict): turns = list(turns.values())
    print(f"turnos: {len(turns)}")
    # ultimo elemento
    if turns:
        last = turns[-1]
        s = json.dumps(last)[:220]
        print("ULTIMO:", s)
    # metadata
    if isinstance(d, dict):
        for k in ('ended_reason', 'status', 'done', 'error', 'elapsed_sec', 'duration'):
            if k in d: print(f"{k}: {str(d[k])[:100]}")
except Exception as e:
    print("err:", str(e)[:120])
PYEOF
  # tiempo total del trial por timestamps de archivos
  echo "duracion trial (min):"
  python3 -c "
import os, glob
fs = glob.glob('$DIR/**/*.log', recursive=True) + glob.glob('$DIR/agent/*.json')
if fs:
    ts = [os.path.getmtime(f) for f in fs]
    print(f'  {(max(ts)-min(ts))/60:.0f} min entre primer y ultimo archivo')
" 2>/dev/null
  echo ""
done
echo "TRAJ_DONE"
