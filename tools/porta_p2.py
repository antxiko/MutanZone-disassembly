#!/usr/bin/env python3
"""Porta a la parte 2 lo escrito a mano de la parte 1 por el codigo que comparten (la alineacion de
tools/porta_notas.py: instrucciones normalizadas casadas con difflib):

  - nombres (L) de las rutinas que empiezan en una instruccion casada, con las direcciones de su texto traducidas;
  - comentarios a mano (C) y cabeceras (B) de instrucciones casadas;
  - el mapa de variables: cada variable de la parte 1 (tools/variables.py) que tiene pareja en la parte 2.

Lo que el mapa no sabe traducir se marca <<?>> y la linea NO se porta (se lista para hacerla a mano).
Escribe work/p2_portado.txt (para tools/nota.py p2) y work/p2_variables.py.

Uso: porta_p2.py
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
os.environ["ORIGEN"] = os.path.join(RAIZ, "src", "p1.asm")
os.environ["DESTINO"] = os.path.join(RAIZ, "src", "p2.asm")
import porta_notas as PN  # noqa: E402
import variables as V  # noqa: E402

CITA = re.compile(r"0x([0-9A-Fa-f]{4})\b")


def main():
    A, B, sm = PN.alinea()
    mapa = PN.mapa_de_direcciones(A, B, sm)
    casadas, quedan = {}, {}
    for i, j, n in sm.get_matching_blocks():
        if n < 8:
            continue          # los tramos cortos casan rutinas distintas con la misma forma
        for k in range(n):
            casadas[A[i + k]["addr"]] = B[j + k]["addr"]
            quedan[A[i + k]["addr"]] = n - k       # instrucciones del tramo desde esta

    def unico(v):
        c = mapa.get(v)
        if not c:
            return None
        (d, k), = c.most_common(1)
        if len(c) > 1 and k < 2 * sum(c.values()) / 3:
            return None
        return d

    def traduce(txt):
        malo = []

        def rep(m):
            v = int(m.group(1), 16)
            if v < 0x0100 or v >= 0xC000:
                return m.group(0)
            d = unico(v)
            if d is None:
                malo.append(v)
                return "0x%04X<<?>>" % v
            return "0x%04X" % d
        t = CITA.sub(rep, txt)
        return t, malo
    out, sin = [], []
    for ln in open(os.path.join(RAIZ, "src", "p1.mano"), encoding="utf-8"):
        ln = ln.rstrip("\n")
        p = ln.split(None, 2)
        if len(p) < 3 or p[0] not in ("L", "C", "B"):
            continue
        a = int(p[1], 0)
        if a not in casadas:
            continue
        if quedan[a] < (4 if p[0] in ("L", "B") else 2):
            continue          # en el borde del tramo el alineado puede casar de mas
        t, malo = traduce(p[2])
        if malo:
            sin.append("%s 0x%04X %s" % (p[0], casadas[a], t))
            continue
        out.append("%s 0x%04X %s" % (p[0], casadas[a], t))
    open(os.path.join(RAIZ, "work", "p2_portado.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    open(os.path.join(RAIZ, "work", "p2_sin_portar.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(sin) + "\n")
    p2 = {}
    for v, txt in V.P1.items():
        d = unico(v)
        if d is not None and d not in p2:
            t, malo = traduce(txt)
            p2[d] = t if not malo else txt
    with open(os.path.join(RAIZ, "work", "p2_variables.py"), "w", encoding="utf-8", newline="\n") as f:
        f.write("P2_PORTADAS = {\n")
        for d in sorted(p2):
            f.write("    0x%04X: %r,\n" % (d, p2[d]))
        f.write("}\n")
        for nom, rangos in (("IX_FICHA_P2", V.IX_FICHA["p1"]), ("IX_CANAL_P2", V.IX_CANAL["p1"])):
            rr = []
            for x, y in rangos:
                bs = [b for a, b in casadas.items() if x <= a < y]
                if bs:
                    rr.append((min(bs), max(bs) + 1))
            f.write("%s = [%s]\n" % (nom, ", ".join("(0x%04X, 0x%04X)" % r for r in rr)))
    print("portadas %d lineas, %d sin traducir del todo, %d variables" % (len(out), len(sin), len(p2)))


if __name__ == "__main__":
    main()
