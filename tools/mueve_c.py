#!/usr/bin/env python3
"""Mueve comentarios C de src/<m>.mano de una direccion a otra, todos a la vez (vale para cadenas a->b, b->c).
Si el destino ya tenia comentario y ese no se mueve, el que llega lo sustituye.

Uso: mueve_c.py <modulo> AAAA:BBBB [AAAA:BBBB ...]
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
mod = sys.argv[1]
mov = {int(a, 16): int(b, 16) for a, b in (x.split(":") for x in sys.argv[2:])}
ruta = os.path.join(RAIZ, "src", mod + ".mano")
lin = open(ruta, encoding="utf-8").read().splitlines()
llegan = set(mov.values())
out = []
for ln in lin:
    m = re.match(r"^C 0x([0-9A-Fa-f]{4})\s+(.*)$", ln)
    if m:
        a = int(m.group(1), 16)
        if a in mov:
            ln = "C 0x%04X %s" % (mov[a], m.group(2))
        elif a in llegan:
            continue
    out.append(ln)
open(ruta, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print(mod, len(mov), "movidos")
