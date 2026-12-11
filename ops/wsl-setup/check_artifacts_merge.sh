#!/bin/bash
# Verificar: kit artifacts acepta mezcla de corridas? como exporta?
export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
cd /home/cruz_sanchez/ple-main

echo "=== help de artifacts en run.py ==="
uv run python eval/run.py --help 2>&1 | grep -A4 'artifacts' | head -8 | cut -c1-130

echo ""
echo "=== como funciona --artifacts en el codigo ==="
grep -n -B2 -A15 'def.*artifact\|--artifacts' eval/run.py 2>/dev/null | head -40 | cut -c1-130

echo ""
echo "=== build solar: terminado? ==="
tail -2 /home/cruz_sanchez/logs/solar_dockerbuild3.log 2>/dev/null | cut -c1-120
docker images 2>/dev/null | grep solar-test | head -1
echo "MERGE_CHECK_DONE"
