#!/usr/bin/env python3
"""Segunda pasada del porte p1 -> p2: solo comentarios C a mano, en instrucciones casadas en tramos de 4 o mas (y
que no sean la ultima del tramo), con el mismo texto de instruccion normalizado, donde la parte 2 aun no tiene
comentario a mano. Escribe work/p2_c.txt para tools/nota.py p2.
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
os.environ["ORIGEN"] = os.path.join(RAIZ, "src", "p1.asm")
os.environ["DESTINO"] = os.path.join(RAIZ, "src", "p2.asm")
import porta_notas as PN  # noqa: E402
from porta_p2 import CITA  # noqa: E402,F401


def main():
    A, B, sm = PN.alinea()
    mapa = PN.mapa_de_direcciones(A, B, sm)
    par = {}
    for i, j, n in sm.get_matching_blocks():
        if n < 4:
            continue
        for k in range(n - 1):
            if A[i + k]["plant"] == B[j + k]["plant"]:
                par[A[i + k]["addr"]] = B[j + k]["addr"]
    hechos = set()
    for ln in open(os.path.join(RAIZ, "src", "p2.mano"), encoding="utf-8"):
        m = re.match(r"^C 0x([0-9A-Fa-f]{4})", ln)
        if m:
            hechos.add(int(m.group(1), 16))

    def traduce(txt):
        malo = []

        def rep(m):
            v = int(m.group(1), 16)
            if v < 0x0100 or v >= 0xC000:
                return m.group(0)
            c = mapa.get(v)
            if not c:
                malo.append(v)
                return m.group(0)
            return "0x%04X" % c.most_common(1)[0][0]
        return CITA.sub(rep, txt), malo
    out = []
    for ln in open(os.path.join(RAIZ, "src", "p1.mano"), encoding="utf-8"):
        m = re.match(r"^C 0x([0-9A-Fa-f]{4}) (.*)$", ln.rstrip("\n"))
        if not m:
            continue
        a = int(m.group(1), 16)
        b = par.get(a)
        if b is None or b in hechos:
            continue
        t, malo = traduce(m.group(2))
        if malo:
            continue
        out.append("C 0x%04X %s" % (b, t))
        hechos.add(b)
    open(os.path.join(RAIZ, "work", "p2_c.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print(len(out), "comentarios mas")


main()
