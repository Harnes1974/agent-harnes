#!/bin/bash
# Test connectivity from WSL to Windows-host Ollama
echo "=== test 1: localhost forwarding ==="
curl -s -m 3 http://localhost:11434/api/version && echo " <- localhost WORKS" || echo "localhost FAILS"

echo "=== test 2: windows host ip (default gateway) ==="
GW=$(ip route | awk '/default/ {print $3}')
echo "gateway: $GW"
curl -s -m 3 "http://$GW:11434/api/version" && echo " <- gateway WORKS" || echo "gateway FAILS"

echo "=== test 3: mirrored networking? ==="
curl -s -m 3 http://host.docker.internal:11434/api/version 2>/dev/null && echo " <- host.docker.internal WORKS" || echo "host.docker.internal FAILS"

echo "=== ollama listen address on windows ==="
# check if ollama binds 0.0.0.0 or 127.0.0.1
curl -s -m 3 http://127.0.0.1:11434/api/version >/dev/null 2>&1 && echo "127.0.0.1 reachable (loopback)"
