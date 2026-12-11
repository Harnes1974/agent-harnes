#!/bin/bash
# TEST REAL: kit artifacts sobre el entry WSL con artifacts de la corrida devset-gemma-4
export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
cd /home/cruz_sanchez/ple-main 2>/dev/null || exit 1

ENTRY=/home/cruz_sanchez/Agent_Harnes
echo "=== entry contents pre-check ==="
ls "$ENTRY" 2>/dev/null | head -12

echo ""
echo "=== corridas disponibles ==="
ls -d /home/cruz_sanchez/runs/*/ 2>/dev/null | head -6

echo ""
echo "=== corriendo kit artifacts con --from devset-gemma-4 ==="
RUN_DIR=$(ls -d /home/cruz_sanchez/runs/devset-gemma-4* 2>/dev/null | head -1)
echo "run: $RUN_DIR"
uv run python -m kit artifacts "$ENTRY" --from "$RUN_DIR" 2>&1 | tail -30 | cut -c1-125
echo "EXIT: $?"
echo "KIT_ARTIFACTS_TEST_DONE"
