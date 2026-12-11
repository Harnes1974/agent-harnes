#!/bin/bash
# Diagnosticar los 5 builds fallidos de collabora
CACHE=~/.cache/plebench/tasks
echo "=== tasks en cache ==="
ls "$CACHE" 2>/dev/null | head -35

echo ""
echo "=== buscando Dockerfiles con collabora/libreoffice ==="
grep -l -i collabora "$CACHE"/*/Dockerfile 2>/dev/null | head -8
grep -l -i collabora "$CACHE"/*/*/Dockerfile 2>/dev/null | head -8

echo ""
echo "=== lineas collabora en un Dockerfile tipico ==="
DF=$(grep -l -i collabora "$CACHE"/*/Dockerfile 2>/dev/null | head -1)
[ -z "$DF" ] && DF=$(grep -ril collabora "$CACHE" 2>/dev/null | grep -i dockerfile | head -1)
echo "dockerfile: $DF"
grep -n -i -B2 -A4 collabora "$DF" 2>/dev/null | head -30 | cut -c1-135
echo "DIAG_COL_DONE"
