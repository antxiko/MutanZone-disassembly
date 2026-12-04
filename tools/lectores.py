#!/usr/bin/env python3
"""Los bloques de datos de una parte, partidos por quien los lee en las partidas de tools/cobertura.py.

Para cada zona de datos del trazado imprime tramos seguidos con el mismo conjunto de lectores (las instrucciones que
los leen como dato) y los tramos que ninguna partida lee. Tambien marca lo que se ESCRIBE (variables y buferes).

Uso: lectores.py <trace.json> <cob_rw.json> [...]
"""
import json
import sys


def main():
    t = json.load(open(sys.argv[1]))
    lee, esc = {}, {}
    for f in sys.argv[2:]:
        d = json.load(open(f))
        for k, v in d["lee"].items():
            lee.setdefault(int(k), set()).update(v)
        for k, v in d["escribe"].items():
            esc.setdefault(int(k), set()).update(v)
    for k, a, b in t["blocks"]:
        if k != "d":
            continue
        print("== datos 0x%04X-0x%04X (%d)" % (a, b - 1, b - a))
        i = a
        while i < b:
            clave = (tuple(sorted(lee.get(i, ()))), bool(esc.get(i)))
            j = i + 1
            while j < b and (tuple(sorted(lee.get(j, ()))), bool(esc.get(j))) == clave:
                j += 1
            lect, es = clave
            if lect or es:
                print("   0x%04X-0x%04X %5d  lee %s%s" % (i, j - 1, j - i, " ".join("%04X" % x for x in lect[:8])
                                                        + (" +%d" % (len(lect) - 8) if len(lect) > 8 else ""),
                                                        "  ESCRITO" if es else ""))
            else:
                print("   0x%04X-0x%04X %5d  (nadie)" % (i, j - 1, j - i))
            i = j


main()
