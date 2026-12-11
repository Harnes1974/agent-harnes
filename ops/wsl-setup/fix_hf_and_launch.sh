#!/bin/bash
# Extraer HF_TOKEN de scripts viejos, verificar download, estado git WSL
echo "=== HF_TOKEN en scripts (sin mostrar el valor) ==="
HF_LINE=$(grep -h 'HF_TOKEN' /root/setup/bootstrap_wsl.sh /root/setup/launch_gemma_run.sh 2>/dev/null | grep -v '^#' | head -1)
echo "linea encontrada: $(echo "$HF_LINE" | sed 's/=hf_[A-Za-z0-9]*/=hf_<HIDDEN>/' | cut -c1-80)"

# extraer valor
HFV=$(echo "$HF_LINE" | grep -oE 'hf_[A-Za-z0-9]{20,}' | head -1)
if [ -n "$HFV" ]; then
  echo "token extraido OK (longitud ${#HFV})"
  echo "HF_TOKEN=$HFV" >> /home/cruz_sanchez/neon_pilot.env
  echo "agregado a neon_pilot.env"
else
  echo "NO se pudo extraer token de los scripts"
fi

echo ""
echo "=== estado git del repo WSL (uncommitted changes warning) ==="
cd /home/cruz_sanchez/Agent_Harnes 2>/dev/null && git status --short 2>/dev/null | head -8
echo "---"
cd /home/cruz_sanchez/Agent_Harnes 2>/dev/null && git log --oneline -1 2>/dev/null

echo ""
echo "=== cache cff3e546: completo o parcial? ==="
ls /root/.cache/plebench/tasks/cff3e546812e6528c2671ee3a513136254361d78/tasks 2>/dev/null | wc -l
ls /home/cruz_sanchez/.cache/plebench/tasks/cff3e546812e6528c2671ee3a513136254361d78/tasks 2>/dev/null | wc -l

echo ""
echo "=== commit del piloto (de results.json) ==="
ls /home/cruz_sanchez/runs/devset-neon-pilot/attempt1/*.json 2>/dev/null | head -2
python3 -c "
import json, glob
fs = glob.glob('/home/cruz_sanchez/runs/devset-neon-pilot/**/*.json', recursive=True)
for f in fs[:20]:
    try:
        d = json.load(open(f))
        if 'tasks_commit' in str(d)[:2000] or 'commit' in str(d.get('config',{})):
            print(f.split('/')[-1], ':', str(d.get('config',{}))[:200])
            break
    except: pass
" 2>/dev/null | head -3
echo "HF_FIX_DONE"
