#!/bin/bash
# Sincronizar harness Windows -> WSL: elimina copias viejas divergentes
# Windows (repo git) es la fuente de verdad
SRC="/mnt/c/Users/Cruz Sanchez/Agent_Harnes"
DST="/home/cruz_sanchez/Agent_Harnes"

echo "=== estado pre-sync: archivos divergentes ==="
for f in harness.py hermes_runner.py serve.py submission.yaml taskbridge.py requirements.txt; do
  if [ -f "$SRC/$f" ] && [ -f "$DST/$f" ]; then
    if ! diff -q "$SRC/$f" "$DST/$f" >/dev/null 2>&1; then
      echo "DIVERGE: $f"
    fi
  elif [ -f "$SRC/$f" ]; then
    echo "FALTA EN WSL: $f"
  fi
done
# proxy configs
for f in "$SRC"/ops/proxy/*.yaml; do
  base=$(basename "$f")
  if [ ! -f "$DST/ops/proxy/$base" ]; then
    echo "FALTA EN WSL: ops/proxy/$base"
  elif ! diff -q "$f" "$DST/ops/proxy/$base" >/dev/null 2>&1; then
    echo "DIVERGE: ops/proxy/$base"
  fi
done

echo ""
echo "=== sincronizando ==="
mkdir -p "$DST/ops/proxy"
for f in harness.py hermes_runner.py serve.py submission.yaml taskbridge.py requirements.txt README.md; do
  [ -f "$SRC/$f" ] && cp "$SRC/$f" "$DST/$f" && echo "sync: $f"
done
cp "$SRC"/ops/proxy/*.yaml "$DST/ops/proxy/" 2>/dev/null && echo "sync: ops/proxy/*.yaml"
cp "$SRC"/ops/proxy/*.sh "$DST/ops/proxy/" 2>/dev/null

echo ""
echo "=== verificacion post-sync ==="
DIVERGE=0
for f in harness.py hermes_runner.py serve.py submission.yaml taskbridge.py requirements.txt; do
  if [ -f "$SRC/$f" ] && ! diff -q "$SRC/$f" "$DST/$f" >/dev/null 2>&1; then
    echo "AUN DIVERGE: $f"; DIVERGE=1
  fi
done
[ "$DIVERGE" = "0" ] && echo "SYNC COMPLETO — cero divergencias en archivos clave"

echo ""
echo "=== model_api actual en submission.yaml WSL ==="
grep -i model_api "$DST/submission.yaml" 2>/dev/null | head -2
echo "SYNC_DONE"
