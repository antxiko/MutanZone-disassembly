#!/usr/bin/env python3
"""Mete directivas en src/<modulo>.mano (lo escrito a mano; tools/anota.py hace el .notes): lee de un fichero (o de la entrada) lineas `C|L|B|D|F 0xADDR ...`.
Una C, L o F de la misma direccion que ya estaba se SUSTITUYE (avisando, para no pisar sin querer un comentario
bueno: ver la memoria "mete_c pisa los comentarios"); las B se anaden; una D con la misma direccion de inicio
se sustituye. Escribe en utf-8 y deja el fichero ordenado como estaba, con lo nuevo al final.

Uso:  nota.py <modulo> <fichero>      (o '-' para la entrada)
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def clave(ln):
    p = ln.split(None, 2)
    if len(p) >= 2 and p[0] in ("C", "L", "F", "D"):
        try:
            return p[0], int(p[1], 0)
        except ValueError:
            return None
    return None


def mete(b, nuevas):
    ruta = os.path.join(RAIZ, "src", "%s.mano" % b)
    viejas = open(ruta, encoding="utf-8").read().splitlines() if os.path.exists(ruta) else []
    # lo de tools/anota.py va al final y se reescribe entero: lo escrito a mano va DELANTE de su marca
    INI = "# --- AUTO (tools/anota.py): no tocar a mano, se reescribe ---"
    auto = []
    if INI in viejas:
        auto = viejas[viejas.index(INI):]
        viejas = viejas[:viejas.index(INI)]
    pos = {}
    for i, ln in enumerate(viejas):
        k = clave(ln)
        if k:
            pos[k] = i
    pisadas = 0
    for ln in nuevas:
        ln = ln.rstrip()
        if not ln or ln.startswith("#"):
            continue
        k = clave(ln)
        if k and k in pos:
            if viejas[pos[k]] != ln:
                pisadas += 1
                print("  pisa: %s\n     -> %s" % (viejas[pos[k]], ln))
            viejas[pos[k]] = ln
        else:
            viejas.append(ln)
            if k:
                pos[k] = len(viejas) - 1
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(viejas + auto) + "\n")
    print("%s: %d lineas, %d sustituidas" % (b, len(nuevas), pisadas))


if __name__ == "__main__":
    b = sys.argv[1]
    src = sys.stdin if sys.argv[2] == "-" else open(sys.argv[2], encoding="utf-8")
    mete(b, src.read().splitlines())
