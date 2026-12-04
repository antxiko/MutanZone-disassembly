#!/usr/bin/env python3
"""Las direcciones de datos que cita el codigo de un listado: cada constante de 16 bits de una instruccion que cae
dentro de una zona de datos del trazado, con la instruccion y la rutina que la citan.

Uso: citas.py <asm> <trace.json> [desde hasta]
"""
import json
import re
import sys


def citas(asm, tr):
    t = json.load(open(tr))
    datos = [(a, b) for k, a, b in t["blocks"] if k == "d"]
    out = []
    rut = "?"
    for ln in open(asm, encoding="utf-8"):
        m = re.match(r"^([A-Za-z_]\w*):", ln)
        if m:
            if not re.match(r"^L_[0-9A-F]{4}$", m.group(1)):
                rut = m.group(1)          # la rutina con nombre que contiene la cita
            continue
        m = re.match(r"^\t(\S[^;]*?)\s*;([0-9a-f]{4})", ln)
        if not m or ln.startswith("\tdef"):
            continue
        ins, ad = m.group(1).strip(), int(m.group(2), 16)
        for x in re.finditer(r"\b0?([0-9a-f]{4})h\b|\b[Ll]_?([0-9A-Fa-f]{4})\b|\bDATA_\w*?([0-9A-F]{4})\b", ins):
            v = int(next(g for g in x.groups() if g), 16)
            if any(a <= v < b for a, b in datos):
                out.append((v, ad, re.sub(r"\s+", " ", ins), rut))
    return out


if __name__ == "__main__":
    asm, tr = sys.argv[1], sys.argv[2]
    d0 = int(sys.argv[3], 16) if len(sys.argv) > 3 else 0
    d1 = int(sys.argv[4], 16) if len(sys.argv) > 4 else 0x10000
    for v, ad, ins, rut in sorted(citas(asm, tr)):
        if d0 <= v < d1:
            print("%04X  %04X %-22s %s" % (v, ad, ins, rut))
