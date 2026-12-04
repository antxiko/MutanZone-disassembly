#!/usr/bin/env python3
"""Lo ejecutado en el emulador (tools/cobertura.py) que el trazado estatico no ve como codigo.

Imprime el comienzo de cada tramo ejecutado fuera del codigo trazado: son destinos de saltos indirectos
(jp (hl), direcciones en la pila...) que hay que declarar en el .entries, cada uno con su porque.

Uso: semillas.py <trace.json> <cob.json> [...]
"""
import json
import sys


def main():
    t = json.load(open(sys.argv[1]))
    cod = set()
    for k, a, b in t["blocks"]:
        if k == "c":
            cod.update(range(a, b))
    ex = set()
    for f in sys.argv[2:]:
        ex.update(json.load(open(f)))
    fuera = sorted(e for e in ex if e not in cod and 0x100 <= e < 0xC000)
    fs = set(fuera)
    ini = [e for e in fuera if not any((e - k) in fs for k in range(1, 5))]
    print("ejecutadas fuera del trazado: %d, tramos: %d" % (len(fuera), len(ini)))
    for e in ini:
        print("0x%04X" % e)


main()
