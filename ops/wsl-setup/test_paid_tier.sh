#!/bin/bash
# Prueba de tier pagado: rafaga de 12 requests rapidos a hydrogen.
# En tier gratis esto produce 429s inmediatos; en Tier 1 deben pasar todos.
export GEMINI_API_KEY=$(cat /home/cruz_sanchez/.gemini_key)

python3 - <<'PYEOF'
import json
import os
import time
import urllib.request

key = os.environ["GEMINI_API_KEY"]
url = "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions"
ok = err429 = err_other = 0
t0 = time.time()

for i in range(12):
    body = json.dumps({
        "model": "gemini-4-hydrogen",
        "messages": [{"role": "user", "content": f"Responde solo el numero: {i}+{i}"}],
        "max_tokens": 50,
    }).encode()
    req = urllib.request.Request(
        url,
        data=body,
        headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            json.loads(r.read())
            ok += 1
    except urllib.error.HTTPError as e:
        if e.code == 429:
            err429 += 1
        else:
            err_other += 1
            print(f"error {e.code} en request {i}")
    except Exception as e:
        err_other += 1
        print(f"error no-http en request {i}: {str(e)[:60]}")

dt = time.time() - t0
print(f"RESULTADO: {ok}/12 ok, {err429} rate-limited, {err_other} otros errores en {dt:.1f}s")
print("TIER_PAGADO_ACTIVO" if ok >= 10 and err429 == 0 else "TIER_AUN_NO_PROPAGA" if err429 > 0 else "RESULTADO_MIXTO")
PYEOF
