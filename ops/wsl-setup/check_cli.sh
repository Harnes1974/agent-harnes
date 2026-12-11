#!/bin/bash
# Inspeccionar CLI real de eval/run.py para flags correctos
grep -n 'tasks' /home/cruz_sanchez/ple-main/eval/run.py | grep -v '^#' | head -8 | cut -c1-140
echo "---"
grep -n 'parallel' /home/cruz_sanchez/ple-main/eval/run.py | head -4 | cut -c1-140
echo "---"
grep -n 'name' /home/cruz_sanchez/ple-main/eval/run.py | grep -iE 'add_argument|parser' | head -4 | cut -c1-140
echo "--- help usage real ---"
export PATH="$HOME/.local/bin:$PATH"
cd /home/cruz_sanchez/ple-main && uv run python eval/run.py --help 2>&1 | head -30 | cut -c1-140
echo "CLI_CHECK_DONE"
