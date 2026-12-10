#!/bin/bash
# Analisis del colapso a 680s del piloto-3: que paso realmente
D=$(find /home/cruz_sanchez/runs/pilot-3/attempt1/jobs/dev -maxdepth 1 -type d -name 'les-mesh*' 2>/dev/null | head -1)
echo "dir: $D"
L="$D/agent/agent-harnes.txt"

echo "=== 1. mensajes del orchestrator (fallback/audit/exit) ==="
grep -n 'harness:' "$L" 2>/dev/null | head -8 | cut -c1-160

echo "=== 2. resultado final ==="
grep -n '"type": "result"\|time is up\|stop condition' "$L" 2>/dev/null | tail -4 | cut -c1-160

echo "=== 3. errores API visibles en la trayectoria ==="
grep -ci '429\|rate_limit\|RateLimit\|503\|ServiceUnavailable' "$L" 2>/dev/null | xargs -I{} echo "lineas con errores API: {}"

echo "=== 4. que entrego el agente: archivos finales escritos ==="
grep -o 'write_file {"path": "[^"]*"' "$L" 2>/dev/null | sort -u | head -10

echo "=== 5. ultimas acciones antes del cierre ==="
tail -8 "$L" 2>/dev/null | cut -c1-140

echo "=== 6. cuantas llamadas al modelo hubo (proxy en ventana 19:31-19:45) ==="
echo "(evidencia indirecta: total 429s era 130 acumulados al final)"
