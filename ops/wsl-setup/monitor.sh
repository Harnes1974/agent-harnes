#!/bin/bash
# Monitor de progreso del kit check: contenedores, GPU/ollama, archivos recientes
echo "--- docker ps ---"
docker ps --format '{{.Names}} | {{.Status}}' 2>/dev/null | head -6

echo "--- ollama cargado ---"
curl -s -m 2 http://localhost:11434/api/ps 2>/dev/null | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    ms = d.get('models', [])
    if ms:
        print(ms[0]['name'][:30], ms[0]['size_vram'] // 2**20, 'MiB VRAM')
    else:
        print('sin modelo cargado (inactivo)')
except Exception:
    print('ollama sin respuesta')
"

echo "--- proxy vivo ---"
curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && echo "proxy UP" || echo "proxy DOWN"

echo "--- archivos recientes (ultimos 3 min) ---"
find /home/cruz_sanchez/.cache/plebench -type f -mmin -3 2>/dev/null | head -8

echo "--- procesos clave ---"
pgrep -f 'kit check' >/dev/null && echo "kit check corriendo" || echo "kit check NO corre"
