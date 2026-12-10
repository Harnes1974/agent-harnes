#!/bin/bash
# Build manual de un verifier fallido para capturar el error exacto
T=/home/cruz_sanchez/ple-main/tasks/dev/solar-witness-test-package
echo "=== estructura de la tarea ==="
ls "$T" 2>/dev/null
ls "$T/verifier" 2>/dev/null | head -6
echo ""
echo "=== donde esta el Dockerfile que falla ==="
find /home/cruz_sanchez/ple-main/tasks/dev/solar-witness-test-package -name 'Dockerfile*' 2>/dev/null | head -4
echo ""
echo "=== el install.sh de nextcloud que muere ==="
grep -rn 'install.sh' "$T" 2>/dev/null | head -3 | cut -c1-140
find /home/cruz_sanchez/ple-main -path '*nextcloud_browser*install.sh' 2>/dev/null | head -2
echo ""
echo "=== contenido install.sh (primeras 40 lineas) ==="
IS=$(find /home/cruz_sanchez/ple-main -path '*nextcloud_browser*install.sh' 2>/dev/null | head -1)
if [ -n "$IS" ]; then head -40 "$IS" | cut -c1-145; else echo "no encontrado en ple-main - quizas viene del repo de herramientas externo"; fi
