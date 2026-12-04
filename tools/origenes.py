#!/usr/bin/env python3
"""Desde donde se llega a cada tramo que el trazado no ve: juega como tools/cobertura.py y apunta la instruccion
anterior a cada entrada en esos tramos (el jp (hl), el ret o el salto que los explica).

Uso: origenes.py <a|b> <cuadros> <semilla> <trace.json> [teclas de arranque]
"""
import json
import os
import random
import sys
from collections import defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mz_run import MutanZone, pulsa  # noqa: E402


def main():
    cara, n, sem, tr = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    arranque = [x.split(",") for x in (sys.argv[5] if len(sys.argv) > 5 else "ret").split(";")]
    t = json.load(open(tr))
    cod = set()
    for k, a, b in t["blocks"]:
        if k == "c":
            cod.update(range(a, b))
    r = random.Random(sem)
    g = MutanZone(cara)
    g.carga()
    orig = defaultdict(set)
    prev = [0]

    def vig(pc):
        if pc not in cod and prev[0] in cod and pc >= 0x100:
            orig[pc].add(prev[0])
        prev[0] = pc
    g.vigila = vig
    g.cuadros(150)
    for teclas in arranque:
        pulsa(g, teclas)
        g.cuadros(15)
        pulsa(g, [])
        g.cuadros(100)
    acciones = [[], ["o"], ["p"], ["q"], ["a"], ["espacio"], ["o", "espacio"],
                ["p", "espacio"], ["q", "p"], ["q", "o"], ["a", "p"], ["a", "o"]]
    k = 0
    while g.cuadro < n:
        if k <= 0:
            pulsa(g, r.choice(acciones))
            k = r.randint(5, 60)
        g.un_cuadro()
        k -= 1
    for d in sorted(orig):
        print("0x%04X <- %s" % (d, " ".join("0x%04X" % o for o in sorted(orig[d]))))


main()
