#!/bin/bash
# Probar si gemini-4-neon GENUINO es accesible con la key actual (1 llamada, costo minimo)
KEY=$(cat /home/cruz_sanchez/.gemini_key | tr -d '[:space:]')
echo "=== test gemini-4-neon directo ==="
curl -s -m 60 "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions" \
  -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-neon","messages":[{"role":"user","content":"Reply with exactly: NEON_OK"}],"max_tokens":20}' 2>&1 | head -c 600
echo ""
echo ""
echo "=== control: gemini-4-hydrogen mismo formato ==="
curl -s -m 60 "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions" \
  -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-hydrogen","messages":[{"role":"user","content":"Reply with exactly: HYDROGEN_OK"}],"max_tokens":20}' 2>&1 | head -c 400
echo ""
echo "NEON_TEST_DONE"
