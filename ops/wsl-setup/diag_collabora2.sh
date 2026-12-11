#!/bin/bash
# Diag collabora v2: dentro del directorio commit-hash
CACHE=~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b
echo "=== contenido cache commit ==="
ls "$CACHE" 2>/dev/null | head -35

echo ""
echo "=== tasks solar y su estructura ==="
ls -d "$CACHE"/*solar* 2>/dev/null
find "$CACHE" -maxdepth 2 -iname '*solar*' 2>/dev/null | head -8

echo ""
echo "=== dockerfiles con collabora ==="
grep -ril collabora "$CACHE" --include='Dockerfile*' 2>/dev/null | head -8
grep -rl collabora "$CACHE" 2>/dev/null | head -8

echo ""
echo "=== detalle collabora ==="
F=$(grep -rl collabora "$CACHE" --include='Dockerfile*' 2>/dev/null | head -1)
echo "archivo: $F"
grep -n -i -B2 -A5 collabora "$F" 2>/dev/null | head -25 | cut -c1-135
echo "DIAG2_DONE"
