#!/bin/bash
# Diagnostico raiz del fallo de build nextcloud en las 5 tareas utility
T=/home/cruz_sanchez/runs/devset-gemma-1/tasks/solar-witness-test-package
echo "=== estructura ==="
ls "$T" 2>/dev/null
echo "--- verifier ---"
ls "$T/verifier" 2>/dev/null | head -8
echo ""
echo "=== dockerfiles ==="
find "$T" -name 'Dockerfile*' 2>/dev/null | head -4
echo ""
echo "=== install.sh nextcloud (el que muere) ==="
IS=$(find "$T" -name 'install.sh' -path '*nextcloud*' 2>/dev/null | head -1)
[ -z "$IS" ] && IS=$(find "$T" -name 'install.sh' 2>/dev/null | head -1)
echo "path: $IS"
if [ -n "$IS" ]; then cat "$IS" | head -60 | cut -c1-145; fi
