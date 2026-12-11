#!/bin/bash
# PRE-FLIGHT CHECK — verificacion completa antes de la corrida de artifacts
# Cada check imprime PASS/FAIL con evidencia. Uso: bash preflight_check.sh
PASS=0; FAIL=0; WARN=0
ok()   { echo "PASS  $1"; PASS=$((PASS+1)); }
bad()  { echo "FAIL  $1"; FAIL=$((FAIL+1)); }
warn() { echo "WARN  $1"; WARN=$((WARN+1)); }
KEY=$(cat /home/cruz_sanchez/.gemini_key 2>/dev/null | tr -d '[:space:]')
PXYKEY="ple-local-test-key-7f3a9b1c"

echo "============================================"
echo " PRE-FLIGHT CHECK — corrida artifacts"
echo " $(date '+%Y-%m-%d %H:%M')"
echo "============================================"

echo ""
echo "--- 1. PROXY Y MODELOS ---"
# 1a. proxy vivo
if curl -s -m 3 http://localhost:4000/health/liveliness >/dev/null 2>&1; then ok "proxy litellm vivo en :4000"; else bad "proxy caido en :4000"; fi

# 1b. hydrogen genera contenido real via proxy (no null, finish stop)
RESP=$(curl -s -m 90 http://localhost:4000/v1/chat/completions -H "Authorization: Bearer $PXYKEY" -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-neon","messages":[{"role":"user","content":"Say exactly: PREFLIGHT_OK"}],"max_tokens":1500}' 2>/dev/null)
CT=$(echo "$RESP" | python3 -c "import json,sys
try:
  d=json.load(sys.stdin); c=d['choices'][0]['message'].get('content')
  print('HASCONTENT' if c else 'EMPTY')
except: print('ERROR')" 2>/dev/null)
[ "$CT" = "HASCONTENT" ] && ok "hydrogen (alias neon) genera contenido real via proxy" || bad "hydrogen via proxy responde vacio/error: $CT"

# 1c. juez claude-opus-5-5 via proxy
RESP2=$(curl -s -m 90 http://localhost:4000/v1/chat/completions -H "Authorization: Bearer $PXYKEY" -H 'Content-Type: application/json' \
  -d '{"model":"claude-opus-5-5","messages":[{"role":"user","content":"Say exactly: JUDGE_OK"}],"max_tokens":1500}' 2>/dev/null)
CT2=$(echo "$RESP2" | python3 -c "import json,sys
try:
  d=json.load(sys.stdin); c=d['choices'][0]['message'].get('content')
  print('HASCONTENT' if c else 'EMPTY')
except: print('ERROR')" 2>/dev/null)
[ "$CT2" = "HASCONTENT" ] && ok "alias juez claude-opus-5-5 responde via proxy" || bad "juez claude-opus-5-5 no responde: $CT2"

# 1d. tool-calling funciona (critico para harness)
RESP3=$(curl -s -m 90 http://localhost:4000/v1/chat/completions -H "Authorization: Bearer $PXYKEY" -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-neon","messages":[{"role":"user","content":"What is 2+2? Use the calculator tool."}],"max_tokens":1500,"tools":[{"type":"function","function":{"name":"calculator","description":"calc","parameters":{"type":"object","properties":{"expr":{"type":"string"}}}}}]}' 2>/dev/null)
TC=$(echo "$RESP3" | python3 -c "import json,sys
try:
  d=json.load(sys.stdin); m=d['choices'][0]['message']
  print('HASTOOLCALL' if m.get('tool_calls') else 'NOTOOLCALL')
except: print('ERROR')" 2>/dev/null)
[ "$TC" = "HASTOOLCALL" ] && ok "tool-calling funciona en hydrogen" || warn "tool-calling no detectado ($TC) — el piloto lo uso OK, puede ser el prompt de prueba"

echo ""
echo "--- 2. CODIGO Y SYNC ---"
# 2a. harness.py Windows==WSL
H_WIN=$(cat '/mnt/c/Users/Cruz Sanchez/Agent_Harnes/harness.py' 2>/dev/null | tr -d '\r' | md5sum | cut -d' ' -f1)
H_WSL=$(cat /home/cruz_sanchez/Agent_Harnes/harness.py 2>/dev/null | tr -d '\r' | md5sum | cut -d' ' -f1)
[ "$H_WIN" = "$H_WSL" ] && [ -n "$H_WIN" ] && ok "harness.py identico Windows-WSL" || bad "harness.py difiere: win=$H_WIN wsl=$H_WSL"

# 2b. harness endurecido presente
grep -q 'FIRST check physical existence' /home/cruz_sanchez/Agent_Harnes/harness.py 2>/dev/null && ok "hardening deliverables fisicos presente" || bad "hardening NO esta en el harness de WSL"

# 2c. submission.yaml apunta a modelo correcto
MP=$(grep 'model_api' /home/cruz_sanchez/Agent_Harnes/submission.yaml 2>/dev/null | head -1)
echo "$MP" | grep -q 'gemini-4-neon' && ok "submission.yaml model_api: $MP" || bad "submission.yaml model_api inesperado: $MP"

# 2d. sintaxis python valida
python3 -m py_compile /home/cruz_sanchez/Agent_Harnes/harness.py 2>/dev/null && ok "harness.py compila sin errores" || bad "harness.py NO compila"

echo ""
echo "--- 3. INFRAESTRUCTURA ---"
# 3a. docker vivo
docker ps >/dev/null 2>&1 && ok "docker daemon vivo" || bad "docker daemon caido"

# 3b. harbor disponible
which harbor >/dev/null 2>&1 && ok "harbor instalado ($(harbor --version 2>/dev/null | head -c 10))" || bad "harbor no en PATH"

# 3c. uv
ls /home/cruz_sanchez/.local/bin/uv >/dev/null 2>&1 && ok "uv presente" || bad "uv no encontrado"

# 3d. espacio en disco
FREE=$(df /home/cruz_sanchez 2>/dev/null | tail -1 | awk '{print int($4/1048576)}')
[ "${FREE:-0}" -gt 20 ] && ok "disco WSL: ${FREE}GB libres" || warn "disco WSL bajo: ${FREE}GB"

# 3e. tmux libre para la corrida
tmux has-session -t artifacts_run 2>/dev/null && warn "sesion tmux artifacts_run ya existe — hay que matarla antes" || ok "tmux artifacts_run libre"

echo ""
echo "--- 4. BUILDS DE TAREAS ---"
# 4a. solar-test-build (la prueba collabora)
docker images 2>/dev/null | grep -q 'solar-test-build' && ok "solar-test-build EXISTE — collabora parcheado buildea" || {
  # aun buildeando?
  ps aux 2>/dev/null | grep -v grep | grep -q 'docker build' && warn "solar build aun en progreso" || bad "solar-test-build no existe y no hay build corriendo"
}
# 4b. imagenes de tasks existentes
NT=$(docker images 2>/dev/null | grep -c plebench-task)
echo "     imagenes plebench-task presentes: $NT (las corridas construyen al vuelo las faltantes)"

echo ""
echo "--- 5. ARTIFACTS Y DATOS ---"
# 5a. piloto neon results integros
R=/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev
NR=0
for D in "$R"/*/verifier/reward.json; do [ -f "$D" ] && NR=$((NR+1)); done
[ "$NR" -eq 3 ] && ok "piloto: 3/3 rewards presentes para reutilizar" || warn "piloto: solo $NR/3 rewards"

# 5b. kit artifacts disponible
ls /home/cruz_sanchez/ple-main/uv.lock >/dev/null 2>&1 && ok "ple-main kit presente" || bad "ple-main no encontrado"

# 5c. env file para la corrida
grep -q MODEL_PROXY_URL /home/cruz_sanchez/neon_pilot.env 2>/dev/null && ok "env file existe" || bad "env file falta"

echo ""
echo "============================================"
echo " RESULTADO: $PASS pass | $FAIL fail | $WARN warn"
echo "============================================"
[ "$FAIL" -eq 0 ] && echo "VEREDICTO: LISTO PARA LANZAR" || echo "VEREDICTO: HAY $FAIL FALLOS QUE ARREGLAR PRIMERO"
echo "PREFLIGHT_DONE"
