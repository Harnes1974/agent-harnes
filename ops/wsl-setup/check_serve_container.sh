#!/bin/bash
# Evidencia de tool-calling dentro del contenedor serve
echo "=== archivos de log dentro del serve ==="
docker exec plebench-serve-5cee2bc8dea0 sh -c 'ls /opt/harness/ /tmp/ 2>/dev/null | grep -i -e log -e harnes | head -5; ls -la /root/*.log /opt/harness/*.log 2>/dev/null | head -4'
echo ""
echo "=== proceso hermes vivo dentro? ==="
docker exec plebench-serve-5cee2bc8dea0 sh -c 'ps aux 2>/dev/null | grep -v grep | grep -i -e hermes -e python | head -4 | cut -c1-120'
echo ""
echo "=== trial.log del host ==="
tail -5 /home/cruz_sanchez/runs/devset-local-1/attempt1/jobs/dev/data-hall-mep-routing__Aeeikzp/trial.log 2>/dev/null | cut -c1-140
echo ""
echo "=== harbor.log actividad global ==="
tail -4 /home/cruz_sanchez/runs/devset-local-1/attempt1/harbor.log 2>/dev/null | cut -c1-140
