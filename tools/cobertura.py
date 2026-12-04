#!/usr/bin/env python3
"""Cobertura dinamica: juega una parte con un mando al azar (semilla fija) y guarda lo ejecutado.

Uso: cobertura.py <a|b> <cuadros> <salida.json> [semilla] [teclas de arranque]
"""
import json
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mz_run import MutanZone, pulsa  # noqa: E402


def main():
    cara, n, sal = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    sem = int(sys.argv[4]) if len(sys.argv) > 4 else 1
    arranque = [x.split(",") for x in (sys.argv[5] if len(sys.argv) > 5 else "ret").split(";")]
    r = random.Random(sem)
    g = MutanZone(cara)
    g.carga()
    g.lee_de, g.escribe_de = {}, {}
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
    json.dump(sorted(g.ejecutado), open(sal, "w"))
    json.dump({"lee": {k: sorted(v) for k, v in g.lee_de.items()},
               "escribe": {k: sorted(v) for k, v in g.escribe_de.items()}},
              open(sal.replace(".json", "_rw.json"), "w"))
    print(cara, "cuadros", g.cuadro, "ejecutadas", len(g.ejecutado), "pc", hex(g.pc))


main()
