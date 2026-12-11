#!/bin/bash
# Verificar requisito kit artifacts — compuerta Stage 1
export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
cd /home/cruz_sanchez/ple-main 2>/dev/null || { echo "sin ple-main"; exit 1; }

echo "=== kit artifacts --help ==="
uv run python -m kit artifacts --help 2>&1 | head -22 | cut -c1-125

echo ""
echo "=== kit --help general (por si artifacts es subcomando distinto) ==="
uv run python -m kit --help 2>&1 | head -15 | cut -c1-125
echo "KIT_CHECK_DONE"
