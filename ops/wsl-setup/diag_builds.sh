#!/bin/bash
# Diagnostico de los 5 verifier builds que fallan (solar-* y otros)
echo "=== que tareas son ==="
ls /home/cruz_sanchez/ple-main/tasks/dev/ 2>/dev/null | head -40
echo ""
echo "=== dockerfiles que usan UV_GITHUB_TOKEN ==="
grep -l 'UV_GITHUB_TOKEN' /home/cruz_sanchez/ple-main/tasks/dev/*/verifier/Dockerfile 2>/dev/null | head -8
echo ""
echo "=== error exacto del ultimo intento ==="
grep -B1 -A8 'ERROR: failed to build' /home/cruz_sanchez/logs/devset-local-1.log 2>/dev/null | head -25 | cut -c1-150
echo ""
echo "=== test: github alcanzable desde WSL/docker? ==="
timeout 15 git ls-remote https://github.com/NousResearch/hermes-agent HEAD 2>&1 | head -2 | cut -c1-100
echo ""
echo "=== que clonan exactamente ==="
grep -B3 -A8 'UV_GITHUB_TOKEN' /home/cruz_sanchez/ple-main/tasks/dev/solar-witness-test-package/verifier/Dockerfile 2>/dev/null | head -20 | cut -c1-150
