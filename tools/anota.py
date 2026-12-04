#!/usr/bin/env python3
"""Las notas de cada modulo: src/<m>.notes = lo escrito a mano (src/<m>.mano) mas lo automatico, que solo va donde
no hay comentario a mano:

  - en cada call o jp a una rutina con nombre: su nombre y su descripcion;
  - en cada instruccion que toca una variable conocida (tools/variables.py): cual es;
  - en cada campo de una ficha de objeto o de un canal de musica (IX en las rutinas que los manejan): que campo es;
  - en cada `ld ix,` de una rutina de la BIOS (las llamadas pasan por CALSLT): cual es;
  - modismos: la siguiente ficha (16 bytes), la vuelta de una pila...

Uso: anota.py [modulo ...]     (por defecto cargador, p1 y p2; luego `make listados`)
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import variables as V  # noqa: E402

RE_INS = re.compile(r"^\t(\S[^;]*?)\s*;([0-9a-fA-F]{4})\b")
RE_DIR = re.compile(r"\b0?([0-9a-f]{4})h\b")
RE_SALTO = re.compile(r"^(call|jp)\s+(?:(?:n?z|n?c|p[oe]?|m),)?(\w+)$")

MODISMOS = [
    (r"ld de,00010h", r"add (i[xy]),de", "la ficha siguiente (16 bytes)"),
    (r"ld de,0fff0h", r"add (i[xy]),de", "la ficha anterior (16 bytes)"),
    (r"ld bc,00010h", r"add (i[xy]),bc", "la ficha siguiente (16 bytes)"),
    (r"push (i[xy])", r"pop hl", "HL = la ficha"),
    (r"push hl", r"pop (i[xy])", "la ficha en HL"),
]


def clave(ln):
    p = ln.split(None, 2)
    return (p[0], int(p[1], 0)) if len(p) >= 2 and p[0] in ("L", "C", "D", "F") else None


def dentro(rangos, a):
    return any(x <= a < y for x, y in rangos)


def anota(m):
    mano = os.path.join(RAIZ, "src", m + ".mano")
    lineas = [ln.rstrip("\n") for ln in open(mano, encoding="utf-8") if ln.strip() and not ln.startswith("#")]
    dat = os.path.join(RAIZ, "src", m + ".datos")
    if os.path.exists(dat):
        lineas += [ln.rstrip("\n") for ln in open(dat, encoding="utf-8") if ln.strip() and not ln.startswith("#")]
    hechos = {clave(ln)[1] for ln in lineas if clave(ln) and clave(ln)[0] == "C"}
    nombres = {}
    for ln in lineas:
        p = ln.split(None, 3)
        if len(p) >= 3 and p[0] == "L":
            nombres[int(p[1], 0)] = (p[2], (p[3] if len(p) > 3 else "").strip())
    variables = V.VARIABLES.get(m, {})
    asm = os.path.join(RAIZ, "src", m + ".asm")
    auto = []
    if os.path.exists(asm):
        ant = None
        for ln in open(asm, encoding="utf-8"):
            mm = RE_INS.match(ln)
            if not mm or ln.startswith("\tdef"):
                continue
            ins, ad = re.sub(r"\s+", " ", mm.group(1)).strip(), int(mm.group(2), 16)
            txt = None
            if ad not in hechos:
                s = RE_SALTO.match(ins)
                if s:
                    t = s.group(2)
                    dst = None
                    if re.match(r"^L_[0-9A-F]{4}$", t):
                        dst = int(t[2:], 16)
                    elif re.match(r"^0?[0-9a-f]{4,5}h$", t):
                        dst = int(t.rstrip("h"), 16)
                    else:
                        for k, (n, d) in nombres.items():
                            if n == t:
                                dst = k
                                break
                    if dst in nombres and s.group(1) in ("call", "jp"):
                        n, d = nombres[dst]
                        txt = "%s: %s" % (n, d[:70]) if d else n
                if txt is None:
                    b = re.match(r"^ld ix,0?([0-9a-f]{4})h$", ins)
                    if b and int(b.group(1), 16) in V.BIOS:
                        txt = "IX = %s de la BIOS" % V.BIOS[int(b.group(1), 16)]
                if txt is None and not ins.startswith(("jp", "call", "jr", "djnz")):
                    for x in RE_DIR.finditer(ins):
                        v = int(x.group(1), 16)
                        if v in variables:
                            txt = "0x%04X %s" % (v, variables[v])
                            break
                if txt is None:
                    f = re.search(r"\(ix([+-])0?([0-9a-f]+)h\)", ins)
                    if f:
                        o = int(f.group(2), 16) * (1 if f.group(1) == "+" else -1)
                        if dentro(V.IX_CANAL.get(m, []), ad) and o in V.CANAL:
                            txt = "canal +0x%02X %s" % (o, V.CANAL[o])
                        elif dentro(V.IX_FICHA.get(m, []), ad) and o in V.FICHA:
                            txt = "ficha +0x%02X %s" % (o, V.FICHA[o])
                if txt is None and ant is not None:
                    for p1, p2, com in MODISMOS:
                        if re.fullmatch(p1, ant[1]) and re.fullmatch(p2, ins) and ant[0] not in hechos:
                            txt = com
                            break
                if txt:
                    auto.append("C 0x%04X %s" % (ad, txt))
                    hechos.add(ad)
            ant = (ad, ins)
    with open(os.path.join(RAIZ, "src", m + ".notes"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lineas + ["# --- AUTO (tools/anota.py): se rehace entero ---"] + auto) + "\n")
    print("%-10s %5d a mano, %5d automaticas" % (m, len(lineas), len(auto)))


def main():
    for m in (sys.argv[1:] or ["cargador", "pantalla_a", "pantalla_b", "p1", "p2"]):
        anota(m)


if __name__ == "__main__":
    main()
