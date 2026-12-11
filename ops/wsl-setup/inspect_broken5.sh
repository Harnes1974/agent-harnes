#!/bin/bash
# Inspeccionar Dockerfiles de las 5 rotas: que tienen en comun?
CACHE=~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks
for T in backfeed-energization-reply permission-to-operate-memo pre-application-capacity-response solar-supplemental-review solar-witness-test-package; do
  echo "=== $T ==="
  ls "$CACHE/$T/environment/" 2>/dev/null | head -6
  DF="$CACHE/$T/environment/Dockerfile"
  if [ -f "$DF" ]; then
    echo "dockerfile existe, lineas clave:"
    grep -icE 'collabora|nextcloud' "$DF"
    grep -iE 'FROM|collabora|nextcloud' "$DF" 2>/dev/null | head -5 | cut -c1-120
  else
    echo "sin Dockerfile directo — buscar compose:"
    ls "$CACHE/$T/environment"/*.yml "$CACHE/$T/environment"/*.yaml 2>/dev/null | head -3
  fi
  echo ""
done
echo "INSPECT5_DONE"
