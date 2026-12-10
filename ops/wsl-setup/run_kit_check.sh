#!/bin/bash
# Ejecuta kit check completo contra el modelo local via proxy LiteLLM.
# Valida plomeria end-to-end: protocolo, Hermes, audit, MCP, cancel.
# NO mide calidad de gemini-4-neon real.
set -e

echo "==> verificando proxy vivo"
curl -s -m 2 http://localhost:4000/health/liveliness >/dev/null 2>&1 && echo "proxy UP" || {
  echo "PROXY MUERTO - rearrancar primero"; exit 1;
}
curl -s -m 2 http://localhost:11434/api/version >/dev/null 2>&1 && echo "ollama UP" || {
  echo "OLLAMA MUERTO - rearrancar primero"; exit 1;
}

echo "==> creando env-file local"
cat > /home/cruz_sanchez/local.env <<'EOF'
MODEL_PROXY_URL=http://localhost:4000
MODEL_PROXY_KEY=ple-local-test-key-7f3a9b1c
EOF
chmod 600 /home/cruz_sanchez/local.env

echo "==> verificando host.docker.internal alcanzable desde contenedor de prueba"
docker run --rm --add-host host.docker.internal:host-gateway alpine:latest \
  sh -c "wget -q -O- --timeout=5 http://host.docker.internal:4000/health/liveliness >/dev/null 2>&1 && echo CONTAINER_REACHES_PROXY || echo CONTAINER_NO_REACH" 2>&1 | tail -1

cd /home/cruz_sanchez/ple-main
echo "==> lanzando kit check (con smoke + MCP + cancel)"
echo "    inicio: $(date +%H:%M:%S)"
/home/cruz_sanchez/.local/bin/uv run python -m kit check /home/cruz_sanchez/Agent_Harnes \
  --env-file /home/cruz_sanchez/local.env \
  --cancel-test 2>&1
echo "    fin: $(date +%H:%M:%S)"
echo "KIT_CHECK_DONE"
