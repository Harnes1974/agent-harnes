#!/bin/bash
# Diagnostico completo: actividad del agente local + builds fallidos
echo "=== 1. actividad del agente en data-hall ==="
D=/home/cruz_sanchez/runs/devset-local-1/attempt1/jobs/dev/data-hall-mep-routing__Aeeikzp
ls "$D" 2>/dev/null
echo "--- agent dir ---"
ls "$D/agent" 2>/dev/null | head -8
echo "--- serve.log tail ---"
tail -6 "$D/agent/serve.log" 2>/dev/null | cut -c1-145
echo "--- agent-harnes.txt tail ---"
tail -6 "$D/agent/agent-harnes.txt" 2>/dev/null | cut -c1-145

echo ""
echo "=== 2. actividad en fire-test ==="
D2=/home/cruz_sanchez/runs/devset-local-1/attempt1/jobs/dev/fire-test-validation-memo__TN3bopS
ls "$D2/agent" 2>/dev/null | head -8
tail -4 "$D2/agent/agent-harnes.txt" 2>/dev/null | cut -c1-145

echo ""
echo "=== 3. llamadas proxy en ultimos minutos ==="
grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_local.log 2>/dev/null | xargs -I{} echo "posts acumulados: {}"

echo ""
echo "=== 4. que 5 tareas fallaron en build ==="
python3 - <<'PYEOF'
import re
log = open("/home/cruz_sanchez/logs/devset-local-1.log", errors="ignore").read()
# nombres de tareas con build iniciado
started = re.findall(r"building ([a-z0-9-]+)'s image", log)
print("builds iniciados:", len(started))
# errores
fails = re.findall(r"ERROR: failed to build", log)
print("builds fallidos:", len(fails))
# que tareas estan en attempt1
import os
jobs = "/home/cruz_sanchez/runs/devset-local-1/attempt1/jobs/dev"
if os.path.isdir(jobs):
    present = sorted(d for d in os.listdir(jobs) if "__" in d)
    print(f"tareas en attempt1: {len(present)}")
PYEOF

echo ""
echo "=== 5. detalle del error de build ==="
grep -A4 'UV_GITHUB_TOKEN' /home/cruz_sanchez/logs/devset-local-1.log 2>/dev/null | grep -vi 'export\|if \[' | head -6 | cut -c1-150
