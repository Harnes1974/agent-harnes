#!/bin/bash
# Verificar: builds 29/29 realmente OK? imagenes docker existen?
echo "=== manual_build.log: desenlace collabora ==="
grep -i -A4 'Installing Collabora' /home/cruz_sanchez/logs/manual_build.log 2>/dev/null | head -12 | cut -c1-135
echo "--- errores o exito final ---"
grep -iE 'error|fail|gpg|keyserver|DONE|success|naming to' /home/cruz_sanchez/logs/manual_build.log 2>/dev/null | tail -8 | cut -c1-135

echo ""
echo "=== imagenes docker de tasks ==="
docker images 2>/dev/null | grep -iE 'solar|plebench|task' | head -8
echo "total imagenes:"; docker images -q 2>/dev/null | wc -l

echo ""
echo "=== fin del log ==="
tail -6 /home/cruz_sanchez/logs/manual_build.log 2>/dev/null | cut -c1-135
echo "VERIFY_BUILDS_DONE"
