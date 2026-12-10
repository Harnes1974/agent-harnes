#!/bin/bash
# Diagnostico decisivo: rate limits en proxy + estructura real del trajectory + proceso eval

echo "=== 1. requests al proxy durante la corrida (18:35-18:46) ==="
grep -c '429' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | xargs -I{} echo "lineas con 429: {}"
grep -c '200' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | xargs -I{} echo "lineas con 200: {}"
echo "--- ultimas 8 lineas proxy log ---"
tail -8 /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | cut -c1-160

echo ""
echo "=== 2. estructura real de un step del trajectory ==="
python3 - /home/cruz_sanchez/runs/pilot-1/attempt1/jobs/dev/les-mesh-resolution__cqzewLZ/agent/trajectory.json <<'PYEOF'
import json
import sys

d = json.load(open(sys.argv[1]))
steps = d.get("steps", [])
if steps:
    print("keys de un step:", sorted(steps[1].keys()) if len(steps) > 1 else sorted(steps[0].keys()))
    # muestra 3 steps con contenido real
    for idx in (2, len(steps)//2, len(steps)-3):
        if 0 <= idx < len(steps):
            s = steps[idx]
            print(f"--- step {idx} ---")
            print(json.dumps(s, default=str)[:500])
PYEOF

echo ""
echo "=== 3. rate limit headers / errores en proxy ==="
grep -i 'rate\|quota\|error\|exception' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null | tail -6 | cut -c1-160
