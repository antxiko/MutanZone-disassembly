#!/usr/bin/env python3
"""Ningun punto de entrada puede caer dentro de un rango declarado como datos (en el .nocode o con una D en las
notas): un punto de entrada metido en dibujos hace que el trazador los lea como codigo, y ni el reensamblado ni el
presupuesto lo notan.

Uso: check_entradas.py <entries> <notes> [nocode]
"""
import re
import sys

RANGO = re.compile(r"^D\s+0x([0-9A-Fa-f]+)\s+0x([0-9A-Fa-f]+)\s+(.*)$")
NOCODE = re.compile(r"^0x([0-9A-Fa-f]+)\s+0x([0-9A-Fa-f]+)\s+(.*)$")
ENTRADA = re.compile(r"^0x([0-9A-Fa-f]{4})\b\s*(.*)")


def rangos(ruta, rx):
    out = []
    try:
        f = open(ruta, encoding="utf-8")
    except OSError:
        return out
    for ln in f:
        if ln.lstrip().startswith("#"):
            continue
        m = rx.match(ln.strip())
        if m:
            out.append((int(m.group(1), 16), int(m.group(2), 16), m.group(3).strip()))
    return out


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    entradas_p, notas_p = argv[1], argv[2]
    zonas = rangos(notas_p, RANGO)
    if len(argv) > 3:
        zonas += rangos(argv[3], NOCODE)

    entradas = []
    for ln in open(entradas_p, encoding="utf-8"):
        if ln.lstrip().startswith("#"):
            continue
        m = ENTRADA.match(ln.strip())
        if m:
            entradas.append((int(m.group(1), 16), m.group(2)))

    malas = []
    for a, nombre in entradas:
        for ini, fin, texto in zonas:
            if ini <= a < fin:
                malas.append((a, nombre, ini, fin, texto))
                break

    print("  %d puntos de entrada contra %d rangos de datos declarados"
          % (len(entradas), len(zonas)))
    if not malas:
        print("  OK: ningun punto de entrada cae dentro de una zona de datos")
        return 0

    print()
    print("  CONTRADICCION: %d puntos de entrada caen dentro de datos declarados."
          % len(malas))
    print("  O el punto de entrada esta mal, o el rango lo esta. Las dos cosas no")
    print("  pueden ser ciertas, y mientras lo sean el listado publicado miente.")
    print()
    for a, nombre, ini, fin, texto in malas:
        print("    0x%04X %-24s dentro de 0x%04X-0x%04X  %s"
              % (a, nombre, ini, fin, texto[:44]))
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
