#!/bin/bash
# Ventana directa: docker logs del contenedor serve (aqui vive el harness)
echo "=== serve container 1 - ultimas lineas ==="
docker logs plebench-serve-5cee2bc8dea0 2>&1 | tail -12 | cut -c1-145
echo ""
echo "=== serve container 2 - ultimas lineas ==="
docker logs plebench-serve-28b6afe42922 2>&1 | tail -12 | cut -c1-145
echo ""
echo "=== evidencia de tool calls en logs ==="
docker logs plebench-serve-5cee2bc8dea0 2>&1 | grep -i -e 'exec {' -e 'write_file' -e 'tool' | tail -5 | cut -c1-145
