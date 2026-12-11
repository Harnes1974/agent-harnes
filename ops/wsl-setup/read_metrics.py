#!/usr/bin/env python3
# Leer final_metrics de las 3 trayectorias del piloto
import json, glob, os

files = sorted(glob.glob("/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev/*/agent/trajectory.json"))
tot_in = tot_out = 0
for f in files:
    task = f.split('jobs/dev/')[1].split('__')[0]
    tr = json.load(open(f))
    fm = tr.get('final_metrics') or {}
    print(f"--- {task} ---")
    print(json.dumps(fm, indent=1)[:500])
    # sumar cualquier variante de tokens
    for k, v in fm.items() if isinstance(fm, dict) else []:
        lk = k.lower()
        if isinstance(v, (int, float)):
            if 'prompt' in lk or 'input' in lk: tot_in += v
            if 'completion' in lk or 'output' in lk: tot_out += v
    print()

print(f"TOTAL in={tot_in:,.0f} out={tot_out:,.0f}")
if tot_in + tot_out > 0:
    # tarifa gemini pro estimada: $1.25/M input, $10/M output
    cost = tot_in/1e6*1.25 + tot_out/1e6*10
    print(f"costo 3 tareas: ${cost:.2f} | proyeccion 29: ${cost/3*29:.2f} | presupuesto: $47.67")
print("METRICS_DONE")
