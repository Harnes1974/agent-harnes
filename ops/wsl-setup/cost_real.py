#!/usr/bin/env python3
# Costo real con cache discount — datos del piloto
tasks = {
    'spillway':   dict(pin=9045071,  out=62351, cached=8476192),
    'engineers':  dict(pin=9044564,  out=41537, cached=8544811),
    'fire-test':  dict(pin=7629849,  out=56871, cached=7107138),
}

print("=== costo por tarea (USD) ===")
print("escenarios: A) sin descuento cache  B) cache a 25%  C) cache gratis (sponsor)\n")

# tarifas gemini pro estandar (<=200k) y long-context (>200k)
# in $1.25/M, cached $0.31/M, out $10/M  |  long: in $2.50, cached $0.625, out $15
for label, ri, rc, ro in [("standard<=200k", 1.25, 0.31, 10.0), ("long>200k", 2.50, 0.625, 15.0)]:
    print(f"--- tarifa {label} ---")
    tot = {'A':0,'B':0,'C':0}
    for t, d in tasks.items():
        un = (d['pin'] - d['cached'])/1e6
        ca = d['cached']/1e6
        out = d['out']/1e6
        a = (un+ca)*ri + out*ro          # sin cache discount
        b = un*ri + ca*rc + out*ro       # cache al precio reducido
        c = un*ri + out*ro               # cache gratis (tier patrocinado)
        tot['A']+=a; tot['B']+=b; tot['C']+=c
        print(f"{t:12s} uncached_in={un:.2f}M cached={ca:.2f}M out={out:.3f}M  A=${a:.2f} B=${b:.2f} C=${c:.2f}")
    print(f"TOTAL 3 tareas:      A=${tot['A']:.2f} B=${tot['B']:.2f} C=${tot['C']:.2f}")
    print(f"proyeccion 29 tasks: A=${tot['A']/3*29:.2f} B=${tot['B']/3*29:.2f} C=${tot['C']/3*29:.2f}")
    print()
print("presupuesto disponible: $47.67")
print("NOTA: cached/total ratio ~90% — el harness re-usa contexto bien; el costo depende de si el tier cobra cache")
print("COST_REAL_DONE")
