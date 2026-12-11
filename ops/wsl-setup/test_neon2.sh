#!/bin/bash
# Test neon con budget de tokens real — thinking models comen el max_tokens
KEY=$(cat /home/cruz_sanchez/.gemini_key | tr -d '[:space:]')
echo "=== neon max_tokens=2000 ==="
curl -s -m 90 "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions" \
  -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-neon","messages":[{"role":"user","content":"Reply with exactly: NEON_OK"}],"max_tokens":2000}' 2>&1 | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
    m=d['choices'][0]['message']
    print('content:', repr(m.get('content'))[:100])
    print('finish:', d['choices'][0].get('finish_reason'))
    print('usage:', d.get('usage'))
except Exception as e:
    print('parse err:', e)
    print(sys.stdin.read()[:300] if not sys.stdin.closed else '')
"
echo ""
echo "=== hydrogen control max_tokens=2000 ==="
curl -s -m 90 "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions" \
  -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-hydrogen","messages":[{"role":"user","content":"Reply with exactly: HYDROGEN_OK"}],"max_tokens":2000}' 2>&1 | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
    m=d['choices'][0]['message']
    print('content:', repr(m.get('content'))[:100])
    print('finish:', d['choices'][0].get('finish_reason'))
    print('usage:', d.get('usage'))
except Exception as e:
    print('parse err:', e)
"
echo "NEON2_DONE"
