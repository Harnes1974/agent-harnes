#!/bin/bash
# Diagnostica las dos fallas del piloto: exit 1 de Hermes + timeout prematuro a 7 min
L=/home/cruz_sanchez/runs/pilot-1/attempt1/jobs/dev/les-mesh-resolution__cqzewLZ/agent/agent-harnes.txt
T=/home/cruz_sanchez/runs/pilot-1/attempt1/jobs/dev/les-mesh-resolution__cqzewLZ/agent/trajectory.json

echo "=== 1. deadline/timeout/budget en el log ==="
grep -n -i 'deadline\|time_left\|time is up\|budget\|reserve\|21600' "$L" 2>/dev/null | head -10 | cut -c1-160

echo "=== 2. error de hermes (exit 1) ==="
grep -n -i 'error\|traceback\|exception\|invalid\|refus' "$L" 2>/dev/null | head -10 | cut -c1-160

echo "=== 3. primeras acciones de hermes ==="
head -25 "$L" 2>/dev/null | cut -c1-150

echo "=== 4. result.json / grading ==="
find /home/cruz_sanchez/runs/pilot-1 -name 'results.json' -o -name 'result*.json' 2>/dev/null | head -3
R=$(find /home/cruz_sanchez/runs/pilot-1 -maxdepth 2 -name 'results.json' 2>/dev/null | head -1)
if [ -n "$R" ]; then
  python3 -c "
import json
d = json.load(open('$R'))
print(json.dumps(d, indent=1)[:800])
"
fi

echo "=== 5. eval sigue corriendo? ==="
pgrep -f 'eval/run.py' >/dev/null && echo SI || echo NO

echo "=== 6. deadline en trajectory (primeros eventos) ==="
python3 -c "
import json
try:
    d = json.load(open('$T'))
    if isinstance(d, list):
        for ev in d[:4]:
            print(str(ev)[:200])
    elif isinstance(d, dict):
        print('keys:', list(d.keys())[:10])
        for k in list(d.keys())[:3]:
            print(k, ':', str(d[k])[:150])
except Exception as e:
    print('parse error:', str(e)[:100])
"
