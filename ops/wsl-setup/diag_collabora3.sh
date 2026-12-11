#!/bin/bash
# Diag collabora v3: error real en logs de corridas + estado .finished
echo "=== .finished: que builds completaron ==="
ls ~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/.finished 2>/dev/null | head -35
echo ""
echo "total tasks:"; ls ~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks 2>/dev/null | wc -l
echo "total finished:"; ls ~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/.finished 2>/dev/null | wc -l

echo ""
echo "=== errores de build en logs viejos ==="
grep -il 'collabora\|gpg\|keyserver' /home/cruz_sanchez/logs/*.log 2>/dev/null | head -4
grep -i -B2 -A6 'collabora\|keyserver\|gpg: key' /home/cruz_sanchez/logs/gemma4.log /home/cruz_sanchez/logs/eval_gemma4.log 2>/dev/null | head -30 | cut -c1-135

echo ""
echo "=== buscar en TODOS los logs ==="
for L in /home/cruz_sanchez/logs/*.log; do
  HIT=$(grep -i -m1 'collabora' "$L" 2>/dev/null)
  [ -n "$HIT" ] && echo "$L: $HIT" | cut -c1-140
done
echo "DIAG3_DONE"
