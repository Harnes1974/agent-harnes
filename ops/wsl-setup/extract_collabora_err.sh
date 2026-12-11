#!/bin/bash
# Extraer error exacto del build collabora — v2
L=/home/cruz_sanchez/logs/solar_dockerbuild.log
echo "=== lineas con #59 alrededor del fallo ==="
grep '#59' "$L" | tail -35 | cut -c1-148
echo ""
echo "=== errores E: o Failed especificos ==="
grep -E 'E:|Failed|failed to fetch|404|403|GPG error|NO_PUBKEY' "$L" | head -12 | cut -c1-148
echo "ERRTRACT_DONE"
