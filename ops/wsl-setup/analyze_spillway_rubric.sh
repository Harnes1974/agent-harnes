#!/bin/bash
# Analizar que rubric items pasaron/fallaron en spillway 0.432 (piloto neon)
V=/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev/emergency-spillway-check__Tu93t5X/verifier
echo "=== archivos del verifier ==="
ls "$V" 2>/dev/null | head -10

echo ""
echo "=== grade output ==="
for F in "$V/grade.json" "$V/result.json" "$V/grade.log"; do
  if [ -f "$F" ]; then
    echo "--- $(basename $F) ---"
    head -c 1800 "$F" 2>/dev/null
    echo ""
    break
  fi
done

echo ""
echo "=== rubric items individuales ==="
python3 -c "
import json, glob
for f in glob.glob('$V/*.json'):
    try:
        d = json.load(open(f))
        s = json.dumps(d)
        if 'rubric' in s.lower() or 'checks' in s.lower():
            print('archivo:', f.split('/')[-1])
            print(json.dumps(d, indent=1)[:1600])
            break
    except: pass
" 2>/dev/null
echo "RUBRIC_ANALYSIS_DONE"
