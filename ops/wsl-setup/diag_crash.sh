#!/bin/bash
# Diagnostico del crash instantaneo NonZeroAgentExitCodeError
D=$(find /home/cruz_sanchez/runs/devset-full/attempt1/jobs/dev -maxdepth 1 -type d -name 'eor-review*' 2>/dev/null | head -1)
echo "dir: $D"

echo "=== 1. log del harness si existe ==="
L="$D/agent/agent-harnes.txt"
if [ -f "$L" ]; then
  echo "--- primeras lineas ---"
  head -15 "$L" | cut -c1-150
  echo "--- ultimas lineas ---"
  tail -12 "$L" | cut -c1-150
else
  echo "no hay agent-harnes.txt"
  ls "$D/agent/" 2>/dev/null | head -10
fi

echo "=== 2. stderr del serve si existe ==="
find "$D" -name '*.log' -o -name 'stderr*' 2>/dev/null | head -4
for f in $(find "$D/agent" -type f 2>/dev/null | head -6); do
  echo "--- $f ---"
  tail -5 "$f" 2>/dev/null | cut -c1-140
done

echo "=== 3. comparacion con tarea exitosa (fire-test) ==="
D2=$(find /home/cruz_sanchez/runs/devset-full/attempt1/jobs/dev -maxdepth 1 -type d -name 'fire-test*' 2>/dev/null | head -1)
echo "dir exitosa: $D2"
ls "$D2/agent/" 2>/dev/null | head -8

echo "=== 4. cuantas tareas con el mismo crash ==="
python3 - <<'PYEOF'
import json
d = json.load(open("/home/cruz_sanchez/runs/devset-full/results.json"))
crash = [t["id"] for t in d.get("tasks", []) if "NonZeroAgentExit" in str(t.get("status", ""))]
print(f"tareas con crash instantaneo: {len(crash)}")
for t in crash:
    print(" -", t)
PYEOF
