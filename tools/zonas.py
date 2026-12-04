#!/usr/bin/env python3
"""Resumen de los datos de una parte por RUTINA lectora: tramos seguidos leidos por la misma rutina (la etiqueta
que contiene la instruccion lectora en el listado), con los huecos sin leer de hasta H bytes absorbidos.

Uso: zonas.py <asm> <trace.json> <hueco> <cob_rw.json> [...]
"""
import bisect
import json
import re
import sys


def main():
    asm, tr, H = sys.argv[1], sys.argv[2], int(sys.argv[3])
    etiq = []
    for ln in open(asm, encoding="utf-8"):
        m = re.match(r"^([A-Za-z_]\w*):", ln)
        if m:
            pend = m.group(1)
            continue
        m = re.match(r"^\t.*;([0-9a-f]{4})", ln)
        if m and 'pend' in dir():
            pass
    # etiquetas con su direccion: la primera instruccion detras
    pend = None
    for ln in open(asm, encoding="utf-8"):
        m = re.match(r"^([A-Za-z_]\w*):", ln)
        if m:
            pend = m.group(1)
            continue
        m = re.match(r"^\t.*;([0-9a-f]{4})", ln)
        if m and pend:
            etiq.append((int(m.group(1), 16), pend))
            pend = None
    etiq.sort()
    dirs = [e[0] for e in etiq]

    def rutina(pc):
        i = bisect.bisect_right(dirs, pc) - 1
        return etiq[i][1] if i >= 0 else "?"
    t = json.load(open(tr))
    lee, esc = {}, set()
    for f in sys.argv[4:]:
        d = json.load(open(f))
        for k, v in d["lee"].items():
            lee.setdefault(int(k), set()).update(rutina(x) for x in v if x >= 0x100)
        esc.update(int(k) for k in d["escribe"])
    for k, a, b in t["blocks"]:
        if k != "d":
            continue
        print("== datos 0x%04X-0x%04X (%d)" % (a, b - 1, b - a))
        tramos = []
        for i in range(a, b):
            c = ("ESCRITO",) if i in esc else tuple(sorted(lee.get(i, ())))
            if tramos and tramos[-1][2] == c and tramos[-1][1] == i:
                tramos[-1][1] = i + 1
            else:
                tramos.append([i, i + 1, c])
        # absorber huecos sin leer cortos entre dos tramos de la misma clave
        res = []
        for tr_ in tramos:
            if (res and not tr_[2] and tr_[1] - tr_[0] <= H):
                res.append(tr_)
                continue
            if len(res) >= 2 and not res[-1][2] and res[-2][2] == tr_[2] and res[-1][1] - res[-1][0] <= H:
                hueco = res.pop()
                res[-1][1] = tr_[1]
                continue
            if res and res[-1][2] == tr_[2]:
                res[-1][1] = tr_[1]
                continue
            res.append(tr_)
        for x0, x1, c in res:
            print("   0x%04X-0x%04X %5d  %s" % (x0, x1 - 1, x1 - x0, " ".join(c) if c else "(nadie)"))


main()
