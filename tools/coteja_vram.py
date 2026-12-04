#!/usr/bin/env python3
"""La VRAM de nuestro emulador contra la de openMSX en la misma vuelta del bucle de juego.

tools/omsx_vram.tcl, en openMSX: en la presentacion pulsa una tecla 6 cuadros, 20 cuadros despues de entrar en su
bucle; cuando arranca el bucle de juego (0x013D) cuenta sus vueltas y vuelca la VRAM entera y los registros del VDP en las vueltas pedidas. Aqui lo
mismo en tools/mz_run.py, y se comparan los 16 KB y los registros.

Uso: coteja_vram.py <a|b> <tecla> <prefijo omsx> <vuelta> [vuelta ...]
     (tecla: bs para la demo de la parte 1, ret para la partida)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mz_run import MutanZone, pulsa  # noqa: E402


def nuestras(cara, tecla, vueltas):
    g = MutanZone(cara)
    g.carga()
    cuenta = [0]
    fotos = {}

    inter = [0]
    timi = 0xA044 if cara == "a" else 0x9099

    def cuenta_int(m):
        inter[0] += 1
    g.ganchos[timi] = cuenta_int

    def vuelta(m):
        cuenta[0] += 1
        if cuenta[0] in vueltas:
            fotos[cuenta[0]] = bytes(m.vdp.vram) + bytes(m.vdp.regs) + inter[0].to_bytes(4, "little")
    g.ganchos[0x013D] = vuelta
    titulo = []
    g.ganchos[TITULO[cara]] = lambda m: titulo.append(1) if not titulo else None
    n, k = 0, None
    while len(fotos) < len(vueltas) and n < 200000:
        if titulo and k is None:
            k = 0
        if k is not None:
            k += 1
            if k == 20:
                pulsa(g, [tecla])
            elif k == 26:
                pulsa(g, [])
        g.un_cuadro()
        n += 1
    return fotos


TITULO = {"a": 0x91FE, "b": 0x8952}


def main():
    cara, tecla, pref = sys.argv[1], sys.argv[2], sys.argv[3]
    vueltas = [int(x) for x in sys.argv[4:]]
    f = nuestras(cara, tecla, vueltas)
    malos = 0
    for v in vueltas:
        o = open("%s_%d.bin" % (pref, v), "rb").read()
        e = f.get(v)
        if e is None:
            print("vuelta %d: nuestro emulador no llega" % v)
            malos += 1
            continue
        d = [i for i in range(0x4000) if o[i] != e[i]]
        r = [i for i in range(8) if o[0x4000 + i] != e[0x4000 + i]]
        io, ie = int.from_bytes(o[0x4008:0x400C], "little"), int.from_bytes(e[0x4008:0x400C], "little")
        print("vuelta %d: %d bytes de VRAM distintos de 16384, registros distintos %s; interrupciones desde el "
              "arranque: openMSX %d, nuestro %d" % (v, len(d), r, io, ie))
        if d:
            print("   primeros: %s" % " ".join("%04X" % i for i in d[:12]))
        malos += bool(d or r)
    sys.exit(1 if malos else 0)


if __name__ == "__main__":
    main()
