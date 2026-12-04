#!/usr/bin/env python3
"""Recoloca en src/<m>.mano los comentarios C que no caen en el primer byte de una instruccion: van a la instruccion
que contiene esa direccion o, si esa ya tiene comentario, a la siguiente libre (como mucho 3 instrucciones mas
alla). Imprime cada movimiento para revisarlo.

Uso: recoloca_c.py <modulo>
"""
import bisect
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    mod = sys.argv[1]
    ins = {}
    for ln in open(os.path.join(RAIZ, "src", mod + ".asm"), encoding="utf-8"):
        m = re.match(r"^\t(\S[^;]*?)\s*;([0-9a-f]{4})", ln)
        if m and not ln.startswith("\tdef"):
            ins[int(m.group(2), 16)] = re.sub(r"\s+", " ", m.group(1)).strip()
    orden = sorted(ins)
    ruta = os.path.join(RAIZ, "src", mod + ".mano")
    lineas = open(ruta, encoding="utf-8").read().splitlines()
    tienen = set()
    for ln in lineas:
        m = re.match(r"^C 0x([0-9A-Fa-f]{4})\s", ln)
        if m and int(m.group(1), 16) in ins:
            tienen.add(int(m.group(1), 16))
    out = []
    for ln in lineas:
        m = re.match(r"^C 0x([0-9A-Fa-f]{4})\s+(.*)$", ln)
        if m and int(m.group(1), 16) not in ins:
            a = int(m.group(1), 16)
            i = bisect.bisect_right(orden, a) - 1
            cand = orden[max(i, 0):i + 4]
            dst = next((c for c in cand if c not in tienen), None)
            if dst is None:
                print("  SIN SITIO 0x%04X %s" % (a, m.group(2)))
                continue
            tienen.add(dst)
            print("  0x%04X -> 0x%04X %-22s %s" % (a, dst, ins[dst], m.group(2)))
            ln = "C 0x%04X %s" % (dst, m.group(2))
        out.append(ln)
    open(ruta, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")


main()
