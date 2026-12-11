#!/bin/bash
# Verificar si el build solar sigue vivo y el log crece
L=/home/cruz_sanchez/logs/solar_dockerbuild2.log
echo "=== log size/mtime ==="
ls -la "$L" 2>/dev/null | awk '{print $5" bytes"}'
date; stat -c '%y' "$L" 2>/dev/null | cut -c1-19
echo ""
echo "=== procesos docker build vivos ==="
ps aux 2>/dev/null | grep -iE 'docker build|buildkit' | grep -v grep | head -4 | cut -c1-120
echo ""
echo "=== docker buildx activity ==="
docker ps --format '{{.Names}} {{.Status}}' 2>/dev/null | grep -i build | head -3
echo ""
echo "=== piloto neon en paralelo ==="
grep -c 'chat/completions' /home/cruz_sanchez/logs/proxy_neon.log 2>/dev/null
ls /home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/ 2>/dev/null | head -4
echo "ALIVE_CHECK_DONE"
