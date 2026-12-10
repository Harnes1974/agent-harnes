#!/bin/bash
# Extraer el error exacto del build fallido del log devset-local-1
L=/home/cruz_sanchez/logs/devset-local-1.log
echo "=== contexto amplio del error de build solar-witness ==="
grep -n 'solar-witness' "$L" 2>/dev/null | grep -i 'error\|fail' | head -3
echo ""
echo "=== lineas alrededor del primer ERROR de build ==="
LN=$(grep -n 'ERROR: failed to build' "$L" 2>/dev/null | head -1 | cut -d: -f1)
if [ -n "$LN" ]; then
  START=$((LN-45))
  [ $START -lt 1 ] && START=1
  sed -n "${START},$((LN+15))p" "$L" | cut -c1-150
fi
