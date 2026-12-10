#!/bin/bash
# Diagnostico real del verifier: docker logs + estado del contenedor
VC=fire-test-validation-memo__nfwpu4y__verifier__trial-main-1
echo "=== docker logs del verifier (ultimas 30) ==="
docker logs "$VC" 2>&1 | tail -30 | cut -c1-150
echo ""
echo "=== estado del contenedor ==="
docker inspect "$VC" --format '{{.State.Status}} | started: {{.State.StartedAt}} | pid: {{.State.Pid}}' 2>/dev/null
echo ""
echo "=== test rapido docker exec ==="
docker exec "$VC" echo "exec funciona" 2>&1 | head -2
echo ""
echo "=== sidecar egress logs (pista de conexiones del juez) ==="
docker logs fire-test-validation-memo__nfwpu4y__verifier__trial-harbor-docker-egress-control-sidecar-1 2>&1 | tail -8 | cut -c1-140
echo "DIAG_VERIFIER_DONE"
