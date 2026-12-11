#!/bin/bash
# Estado de fire-test en el experimento 1-paralelo
echo "--- fire-test contenedor vivo? ---"
docker ps --format '{{.Names}}' 2>/dev/null | grep fire-test | head -2
echo ""
echo "--- completa? ---"
if ls /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev/fire-test*/result.json >/dev/null 2>&1; then
  echo "COMPLETA - reward:"
  cat /home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev/fire-test*/verifier/reward.json 2>/dev/null | head -c 200
  echo ""
  find /home/cruz_sanchez/runs/devset-gemma-5-1p -name 'grade.log' -path '*fire*' 2>/dev/null | head -1 | xargs cat 2>/dev/null | head -8 | cut -c1-120
else
  echo "aun corre"
fi
echo ""
echo "--- turnos y actividad ---"
python3 - <<'PYEOF'
import json, glob, os, time
fs = glob.glob('/home/cruz_sanchez/runs/devset-gemma-5-1p/attempt1/jobs/dev/fire-test*/agent/trajectory.json')
if fs:
    d = json.load(open(fs[0]))
    turns = d if isinstance(d, list) else d.get('turns', d.get('steps', []))
    age = (time.time() - os.path.getmtime(fs[0])) / 60
    print(f"turnos: {len(turns)} | ultima escritura hace {age:.0f} min")
    if turns:
        last = json.dumps(turns[-1])[:150]
        print("ultimo turno:", last)
else:
    print("sin trajectory aun")
PYEOF
echo ""
echo "--- gpu ---"
nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader 2>/dev/null
echo "FIRETEST_CHECK_DONE"
