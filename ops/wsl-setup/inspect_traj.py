#!/usr/bin/env python3
# Inspeccionar estructura real de trajectory.json
import json, glob

tr_files = glob.glob("/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev/*/agent/trajectory.json") or \
           glob.glob("/home/cruz_sanchez/runs/devset-neon-pilot/attempt1/jobs/dev/**/trajectory.json", recursive=True)
print(f"encontrados: {len(tr_files)}")
for f in tr_files[:3]:
    print(f"  {f}")

if tr_files:
    f = tr_files[0]
    tr = json.load(open(f))
    print(f"\ntipo: {type(tr).__name__}")
    if isinstance(tr, dict):
        print(f"keys: {list(tr.keys())[:15]}")
        for k in list(tr.keys())[:3]:
            v = tr[k]
            print(f"  {k}: {type(v).__name__}", len(v) if hasattr(v, '__len__') else '')
    elif isinstance(tr, list):
        print(f"len: {len(tr)}")
        if tr:
            print(f"elem0 tipo: {type(tr[0]).__name__}")
            if isinstance(tr[0], dict):
                print(f"elem0 keys: {list(tr[0].keys())[:15]}")
    # buscar usage recursivamente
    txt = json.dumps(tr)[:200000]
    print(f"\n'usage' aparece: {txt.count('usage')} veces en primeros 200k chars")
    print(f"'prompt_tokens' aparece: {txt.count('prompt_tokens')}")
    print(f"'input_tokens' aparece: {txt.count('input_tokens')}")
print("INSPECT_DONE")
