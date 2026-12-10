#!/bin/bash
# Verifica HF token contra dataset gated y lista modelos Gemini disponibles
HF_TOKEN=$(cat /home/cruz_sanchez/.hf_token)
GEMINI_KEY=$(cat /home/cruz_sanchez/.gemini_key)

echo "==> HF token vs dataset gated"
curl -s -m 15 -H "Authorization: Bearer $HF_TOKEN" \
  https://huggingface.co/api/datasets/google/physical-engineerings-last-exam | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    print('HF_DATASET_OK gated:', d.get('gated'), '| sha:', str(d.get('sha'))[:10])
except Exception as e:
    print('HF_ERROR:', str(e)[:120])
"

echo "==> Gemini key: modelos disponibles"
curl -s -m 15 "https://generativelanguage.googleapis.com/v1beta/models?key=${GEMINI_KEY}&pageSize=100" | python3 -c "
import json, sys
try:
    d = json.load(sys.stdin)
    if 'error' in d:
        print('GEMINI_ERROR:', d['error'].get('message', '')[:150])
    else:
        ms = sorted(m['name'].split('/')[-1] for m in d.get('models', []))
        print('GEMINI_KEY_OK -', len(ms), 'modelos:')
        for m in ms:
            print(' ', m)
except Exception as e:
    print('GEMINI_PARSE_ERROR:', str(e)[:120])
"
