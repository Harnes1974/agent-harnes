#!/bin/bash
# Diagnostico profundo: que hacia hermes en el loop + estado del proceso eval
T=/home/cruz_sanchez/runs/pilot-1/attempt1/jobs/dev/les-mesh-resolution__cqzewLZ/agent/trajectory.json

echo "=== pasos del trajectory: tipos y secuencia ==="
python3 - "$T" <<'PYEOF'
import json
import sys

d = json.load(open(sys.argv[1]))
steps = d.get("steps", [])
print("total steps:", len(steps))
for i, s in enumerate(steps[:14]):
    kind = s.get("type", "?")
    content = str(s.get("content") or s.get("message") or "")[:110].replace("\n", " ")
    print(f"[{i}] {kind}: {content}")
print("...")
for i, s in enumerate(steps[-6:]):
    kind = s.get("type", "?")
    content = str(s.get("content") or s.get("message") or "")[:110].replace("\n", " ")
    print(f"[end-{len(steps)-6+i}] {kind}: {content}")
notes = d.get("notes")
if notes:
    print("NOTES:", str(notes)[:300])
fm = d.get("final_metrics")
if fm:
    print("METRICS:", str(fm)[:300])
PYEOF

echo "=== job.log de harbor: como termino ==="
tail -12 /home/cruz_sanchez/runs/pilot-1/attempt1/jobs/dev/job.log 2>/dev/null | cut -c1-150

echo "=== lineas finales completas del pilot.log ==="
tail -5 /home/cruz_sanchez/logs/pilot.log 2>/dev/null | grep -v Fetching | cut -c1-200
