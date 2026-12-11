#!/bin/bash
# Test: buildear solar-supplemental-review directamente para ver si el fallo GPG persiste
CACHE=~/.cache/plebench/tasks/9ca4de831267dd81750f958c6c6c58df6407104b/tasks
T=solar-supplemental-review
cd "$CACHE/$T/environment" || { echo "sin env dir"; exit 1; }

echo "=== compose file ==="
cat docker-compose.yml 2>/dev/null | head -25 | cut -c1-120

echo ""
echo "=== intentando build (timeout 8 min, log a solar_build_test.log) ==="
timeout 480 docker compose build 2>&1 | tee /home/cruz_sanchez/logs/solar_build_test.log | grep -iE 'error|fail|collabora|gpg|sqv|DONE|naming to' | head -20 | cut -c1-135
EXIT=${PIPESTATUS[0]}
echo ""
echo "exit del build: $EXIT"
tail -5 /home/cruz_sanchez/logs/solar_build_test.log 2>/dev/null | cut -c1-135
echo "BUILD_TEST_DONE"
