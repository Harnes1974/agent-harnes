#!/bin/bash
# Estado del regrade piloto-4
echo "=== tmux ==="
tmux ls 2>/dev/null || echo "sin sesiones"

echo "=== regrade log (final) ==="
tail -10 /home/cruz_sanchez/logs/regrade4.log 2>/dev/null | grep -v Fetching | cut -c1-150

echo "=== results.json pilot-4 ==="
python3 - <<'PYEOF'
import json
try:
    d = json.load(open("/home/cruz_sanchez/runs/pilot-4/results.json"))
    print("score:", d.get("score"), "| complete:", d.get("complete"), "| unmeasured:", d.get("unmeasured"))
    for t in d.get("tasks", []):
        print("task:", t.get("id"), "| score:", t.get("score"), "| measured:", t.get("measured"), "| seconds:", t.get("seconds"))
        print("  status:", str(t.get("status"))[:100])
        print("  graded_by:", str(t.get("graded_by"))[:60])
        print("  artifact:", str(t.get("artifact"))[:60])
except Exception as e:
    print("no parseable aun:", str(e)[:80])
PYEOF
