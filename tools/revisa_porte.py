#!/usr/bin/env python3
"""Revisa los comentarios portados de la parte 1 a la 2 (work/p2_portado.txt, work/p2_c.txt): los que caen en un
call o un jp se quitan de src/p2.mano si en la parte 2 la instruccion salta a otra rutina que en la parte 1 (el
alineado casa `call X` con cualquier `call`). tools/anota.py pone luego el nombre de la rutina buena.
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
os.environ["ORIGEN"] = os.path.join(RAIZ, "src", "p1.asm")
os.environ["DESTINO"] = os.path.join(RAIZ, "src", "p2.asm")
import porta_notas as PN  # noqa: E402


def instr(asm):
    out = {}
    for ln in open(asm, encoding="utf-8"):
        m = re.match(r"^\t(\S[^;]*?)\s*;([0-9a-f]{4})", ln)
        if m and not ln.startswith("\tdef"):
            out[int(m.group(2), 16)] = re.sub(r"\s+", " ", m.group(1)).strip()
    return out


def main():
    A, B, sm = PN.alinea()
    mapa = PN.mapa_de_direcciones(A, B, sm)
    par, dirs1, dirs2 = {}, {}, {}
    for i, j, n in sm.get_matching_blocks():
        for k in range(n):
            par[B[j + k]["addr"]] = A[i + k]["addr"]
            dirs1[A[i + k]["addr"]] = A[i + k]["dirs"]
            dirs2[B[j + k]["addr"]] = B[j + k]["dirs"]
    i1, i2 = instr(os.path.join(RAIZ, "src", "p1.asm")), instr(os.path.join(RAIZ, "src", "p2.asm"))
    portados = set()
    for f in ("p2_portado.txt", "p2_c.txt"):
        r = os.path.join(RAIZ, "work", f)
        if os.path.exists(r):
            for ln in open(r, encoding="utf-8"):
                m = re.match(r"^C 0x([0-9A-F]{4}) (.*)$", ln.rstrip("\n"))
                if m:
                    portados.add((int(m.group(1), 16), m.group(2)))
    quitar = set()
    for b, txt in portados:
        x2 = i2.get(b, "")
        if not re.match(r"^(call|jp)\b", x2):
            continue
        a = par.get(b)
        x1 = i1.get(a, "")
        t1 = x1.split(",")[-1].split()[-1] if x1 else None
        t2 = x2.split(",")[-1].split()[-1]
        if t1 != t2:
            quitar.add((b, txt))
            print("  0x%04X %-28s (en la parte 1: %s) quita: %s" % (b, x2, x1, txt))
    ruta = os.path.join(RAIZ, "src", "p2.mano")
    lin = open(ruta, encoding="utf-8").read().splitlines()
    out = []
    for ln in lin:
        m = re.match(r"^C 0x([0-9A-F]{4}) (.*)$", ln)
        if m and (int(m.group(1), 16), m.group(2)) in quitar:
            continue
        out.append(ln)
    open(ruta, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print(len(quitar), "quitados")


main()
