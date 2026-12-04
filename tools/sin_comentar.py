#!/usr/bin/env python3
"""Los bloques (de etiqueta a etiqueta) con mas instrucciones sin comentar, con direccion e instruccion, para
comentarlos. Uso: sin_comentar.py <asm> [cuantos] [solo_flojas]"""
import re
import sys

L = open(sys.argv[1], encoding="utf-8").read().splitlines()
n = int(sys.argv[2]) if len(sys.argv) > 2 else 20
solo = len(sys.argv) > 3
bl, nom, cur = [], None, []
for ln in L:
    m = re.match(r"^([A-Za-z_]\w*):", ln)
    if m:
        if cur:
            bl.append((nom, cur))
        nom, cur = m.group(1), []
        continue
    m = re.match(r"^\t(\S[^;]*?)\s*;([0-9a-f]{4})(.*)$", ln)
    if m and not ln.startswith("\tdef"):
        cur.append((m.group(2), re.sub(r"\s+", " ", m.group(1).strip()), ";" in m.group(3)))
if cur:
    bl.append((nom, cur))
if solo:
    bl = [b for b in bl if len(b[1]) >= 6 and sum(1 for x in b[1] if x[2]) * 100 // len(b[1]) < 10]
bl.sort(key=lambda b: -sum(1 for x in b[1] if not x[2]))
for nm, c in bl[:n]:
    print("== %s (%d, sin %d)" % (nm, len(c), sum(1 for x in c if not x[2])))
    print(" | ".join("%s %s%s" % (a, i, " *" if k else "") for a, i, k in c))
