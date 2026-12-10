#!/bin/bash
# Extraer resultado del verifier de fire-test
FT=/home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev/fire-test-validation-memo__nFWpu4Y
echo "=== grade.log ==="
cat "$FT/verifier/grade.log" 2>/dev/null | tail -25 | cut -c1-150
echo ""
echo "=== reward.txt / result.json ==="
cat "$FT/verifier/reward.txt" 2>/dev/null
cat "$FT/result.json" 2>/dev/null | head -10 | cut -c1-140
echo ""
echo "=== verifier sigue corriendo? ==="
docker ps --format '{{.Names}}' 2>/dev/null | grep -i 'verifier' | head -3
echo ""
echo "=== que deliverables produjo (app/files) ==="
find "$FT/artifacts/app" -type f 2>/dev/null | head -15
echo ""
echo "=== posts actuales ==="
grep -c 'POST /v1/chat' /home/cruz_sanchez/logs/proxy_gemma.log 2>/dev/null
echo "GRADE_EXTRACT_DONE"
