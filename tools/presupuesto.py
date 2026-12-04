#!/usr/bin/env python3
"""Presupuesto de las cintas: ni un byte sin explicar.

Cada byte de cada modulo tiene que ser una de dos cosas: codigo que el trazador alcanza desde los puntos de entrada
(work/<m>.trace.json), o un byte dentro de una zona de datos con nombre y explicacion (directiva D de src/<m>.notes).
Es un control distinto del reensamblado: un byte puede reensamblar perfecto y estar sin explicar.

Ademas, ninguna zona D puede pisar codigo trazado (eso lo mira tools/check_datos_como_codigo.py).

Uso: presupuesto.py <work> <src> [modulos...]
"""
import json
import os
import sys

MODULOS = {"cargador": 0xBFFA, "pantalla_a": 0xA000, "pantalla_b": 0xA000, "p1": 0x0100, "p2": 0x0100}


def zonas_d(ruta):
    out = []
    if not os.path.exists(ruta):
        return out
    for ln in open(ruta, encoding="utf-8"):
        p = ln.split(None, 4)
        if len(p) >= 4 and p[0] == "D":
            out.append((int(p[1], 0), int(p[2], 0), p[3]))
    return out


def main():
    work, src = sys.argv[1], sys.argv[2]
    mods = sys.argv[3:] or list(MODULOS)
    malos = 0
    for mod in mods:
        org = MODULOS[mod]
        raw = os.path.join(work, mod + ".raw")
        tr = os.path.join(work, mod + ".trace.json")
        if not os.path.exists(raw) or not os.path.exists(tr):
            continue
        n = os.path.getsize(raw)
        cod = set()
        for k, a, b in json.load(open(tr))["blocks"]:
            if k == "c":
                cod.update(range(a, b))
        dat = set()
        for a, b, nom in zonas_d(os.path.join(src, mod + ".notes")):
            dat.update(range(a, b))
        sin = [a for a in range(org, org + n) if a not in cod and a not in dat]
        tramos = []
        for a in sin:
            if tramos and tramos[-1][1] == a:
                tramos[-1][1] = a + 1
            else:
                tramos.append([a, a + 1])
        c = sum(1 for a in range(org, org + n) if a in cod)
        print("  %-11s %6d bytes: %6d codigo, %6d datos, %5d sin explicar%s" % (
            mod, n, c, n - c - len(sin), len(sin),
            "" if not tramos else "  -> " + " ".join("0x%04X-0x%04X" % (x, y - 1) for x, y in tramos[:8])))
        malos += len(sin)
    if malos:
        print("  FALTAN %d bytes por explicar" % malos)
        sys.exit(1)
    print("  ni un byte sin explicar")


if __name__ == "__main__":
    main()
