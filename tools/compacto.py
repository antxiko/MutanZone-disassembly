#!/usr/bin/env python3
"""El listado en compacto para leerlo: una linea por bloque (corta en etiquetas y tras saltos/ret), con las
instrucciones separadas por '|'. Uso: compacto.py <asm> <desde> <hasta>"""
import re
import sys


def main():
    asm, d0, d1 = sys.argv[1], int(sys.argv[2], 16), int(sys.argv[3], 16)
    out, cur, ini = [], [], None
    etq = None
    for ln in open(asm, encoding="utf-8"):
        m = re.match(r"^([A-Za-z_]\w*):", ln)
        if m:
            if cur:
                out.append((ini, cur)); cur = []
            etq = m.group(1)
            continue
        m = re.match(r"^\t(.*?)\s*;([0-9a-f]{4})(.*)$", ln)
        if not m:
            continue
        a = int(m.group(2), 16)
        if not (d0 <= a < d1):
            continue
        ins = re.sub(r"\s+", " ", m.group(1)).replace("0", "0") 
        ins = re.sub(r"\b0([0-9a-f]+)h\b", lambda x: x.group(1).lstrip("0").upper() or "0", ins)
        if etq:
            if cur:
                out.append((ini, cur)); cur = []
            cur.append(etq + ":")
            ini = a
            etq = None
        if not cur:
            ini = a
        cur.append(ins)
        if re.match(r"(jp|jr|ret|djnz|reti)\b", ins) and not re.match(r"(jr|jp|ret) (n?z|n?c|p|m|pe|po)\b", ins):
            out.append((ini, cur)); cur = []
    if cur:
        out.append((ini, cur))
    for a, c in out:
        print("%04X %s" % (a, "|".join(c)))


main()
