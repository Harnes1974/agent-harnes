#!/usr/bin/env python3
# Sumar tokens de trajectory.json por tarea — costo real del piloto
import json, glob, os

R = "/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev"
total_in = total_out = 0
print("=== tokens por tarea ===")
for d in sorted(glob.glob(os.path.join(R, "*/"))):
    task = os.path.basename(d.rstrip('/')).split('__')[0]
    tr_files = glob.glob(os.path.join(d, "**/trajectory.json"), recursive=True)
    if not tr_files:
        print(f"{task}: sin trajectory")
        continue
    tr = json.load(open(tr_files[0]))
    turns = tr if isinstance(tr, list) else tr.get('turns', tr.get('messages', []))
    ti = to = 0
    for t in turns:
        u = (t.get('usage') or {}) if isinstance(t, dict) else {}
        ti += u.get('prompt_tokens') or u.get('input_tokens') or 0
        to += u.get('completion_tokens') or u.get('output_tokens') or 0
    print(f"{task}: in={ti:,} out={to:,} turns={len(turns)}")
    total_in += ti; total_out += to

print(f"\n=== TOTAL piloto: in={total_in:,} out={total_out:,} ===")
# gemini hydrogen pricing estimado (verificar en AI Studio): ~$1.25/M in, ~$10/M out (tier pro)
cost_lo = total_in/1e6*1.25 + total_out/1e6*10
print(f"costo estimado (tarifa pro tipica): ${cost_lo:.2f}")
print(f"proyeccion 29 tasks: ${cost_lo/3*29:.2f}")
print("SUM_DONE")
