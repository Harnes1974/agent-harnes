#!/bin/bash
# Verifica estado de ollama y modelos disponibles
pgrep -x ollama >/dev/null && echo "ollama VIVO" || echo "ollama MUERTO"
curl -s -m 8 http://127.0.0.1:11434/api/tags 2>/dev/null > /tmp/ollama_tags.json
if [ -s /tmp/ollama_tags.json ]; then
  python3 - <<'PYEOF'
import json
d = json.load(open("/tmp/ollama_tags.json"))
for m in d.get("models", []):
    print(f"{m['name']} | {round(m.get('size',0)/1e9,1)} GB")
if not d.get("models"):
    print("sin modelos instalados")
PYEOF
else
  echo "ollama API no responde"
fi
echo "--- disco/models dir ---"
ls ~/.ollama/models/manifests/registry.ollama.ai/library/ 2>/dev/null | head -10 || ls /usr/share/ollama/.ollama/models 2>/dev/null | head -5 || echo "sin dir de modelos visible"
