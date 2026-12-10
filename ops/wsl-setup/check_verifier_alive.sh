#!/bin/bash
# Verifier vivo o trabado? mirar dentro del contenedor verifier
VC=fire-test-validation-memo__nfwpu4y__verifier__trial-main-1
echo "=== procesos en verifier via /proc ==="
docker exec "$VC" bash -c '
for pid in /proc/[0-9]*; do
  cmd=$(tr "\0" " " < "$pid/cmdline" 2>/dev/null | cut -c1-110)
  case "$cmd" in *python*|*grade*|*judge*|*bash\ /*) echo "${pid#/proc/}: $cmd";; esac
done' 2>/dev/null | head -6
echo ""
echo "=== archivos recientes dentro del verifier ==="
docker exec "$VC" bash -c 'find /private /logs /tmp -type f -mmin -5 2>/dev/null | head -6' 2>/dev/null
echo ""
echo "=== test-stdout acumulado ==="
wc -c /home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev/fire-test-validation-memo__nFWpu4Y/verifier/test-stdout.txt 2>/dev/null
tail -8 /home/cruz_sanchez/runs/devset-gemma-2/attempt1/jobs/dev/fire-test-validation-memo__nFWpu4Y/verifier/test-stdout.txt 2>/dev/null | cut -c1-140
echo "VERIFIER_CHECK_DONE"
