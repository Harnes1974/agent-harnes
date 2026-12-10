#!/bin/bash
# Inspeccion profunda del estado real de los trials
R=/home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev
J=data-hall-mep-routing__jyCMzyP
echo "=== trial.log completo (es la clave) ==="
cat "$R/$J/trial.log" 2>/dev/null | tail -30 | cut -c1-150
echo ""
echo "=== contenido de agent/ ==="
ls -la "$R/$J/agent/" 2>/dev/null | head -10
echo ""
echo "=== artifacts/logs ==="
ls -la "$R/$J/artifacts/logs/" 2>/dev/null | head -8
echo ""
echo "=== lock.json ==="
cat "$R/$J/lock.json" 2>/dev/null | head -10
echo ""
echo "=== proceso hermes vivo en contenedor? ==="
docker exec data-hall-mep-routing__jycmzyp__env-main-1 ps aux 2>/dev/null | grep -i 'hermes\|python\|agent' | grep -v grep | head -4 | cut -c1-130
echo ""
echo "=== ultimas lineas de cualquier log dentro del contenedor ==="
docker exec data-hall-mep-routing__jycmzyp__env-main-1 bash -c 'ls -t /opt/harness/*.log /tmp/*.log /logs/* 2>/dev/null | head -3' 2>/dev/null
echo "DEEP_INSPECT_DONE"
