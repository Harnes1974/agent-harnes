#!/bin/bash
# Diagnostico urgente: que paso con el devset-full
echo "=== 1. eval vivo? ==="
pgrep -f 'eval/run.py' >/dev/null && echo "VIVO pid=$(pgrep -f 'eval/run.py' | head -1)" || echo "MUERTO"
ps -o etime= -p $(pgrep -f 'eval/run.py' | head -1) 2>/dev/null | xargs -I{} echo "tiempo: {}"

echo "=== 2. results.json contenido ==="
python3 - <<'PYEOF'
import json
try:
    d = json.load(open("/home/cruz_sanchez/runs/devset-full/results.json"))
    print("score:", d.get("score"), "| complete:", d.get("complete"))
    print("unmeasured:", len(d.get("unmeasured", [])), "tareas")
    measured = [t for t in d.get("tasks", []) if t.get("measured")]
    print("medidas:", len(measured))
    for t in d.get("tasks", [])[:6]:
        print("-", t.get("id"), "| score:", t.get("score"), "| measured:", t.get("measured"), "| sec:", t.get("seconds"), "| status:", str(t.get("status"))[:70])
except Exception as e:
    print("error:", str(e)[:100])
PYEOF

echo "=== 3. log: secuencia final ==="
tail -15 /home/cruz_sanchez/logs/devset-full.log 2>/dev/null | grep -vi 'fetching\|rate limited\|HTTP Error' | cut -c1-150

echo "=== 4. evidencia de corridas de agentes ==="
ls /home/cruz_sanchez/runs/devset-full/attempt1/jobs/dev/ 2>/dev/null | head -8 | xargs -I{} echo "job: {}"
ls /home/cruz_sanchez/runs/devset-full/attempt1/jobs/dev/ 2>/dev/null | wc -l | xargs -I{} echo "total jobs: {}"

echo "=== 5. llamadas al modelo en proxy ==="
grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | xargs -I{} echo "posts totales: {}"
