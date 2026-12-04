#!/usr/bin/env python3
"""La musica de nuestro emulador contra la de openMSX, registro a registro y cuadro a cuadro.

tools/omsx_psg.tcl apunta en openMSX los registros 0-13 del PSG cada vez que el cuadro sale de la musica (0xA058 en
la parte 1, 0x90AD en la parte 2), contando desde que el juego llega a 0x0103. Aqui, la misma cinta en
tools/mz_run.py, con los mismos puntos. Se cotejan los registros de tono, ruido, mezclador y volumen (0-10) desde el
primer cuadro con sonido de cada lado, que se alinean.

La musica va por los canales 0 y 1 del motor (PSG C y B); los efectos cogen el primer canal libre, que mientras
suena musica es el 2 (PSG A), y salen cuando el juego quiere (en la presentacion, al azar). Con --musica se cotejan
solo los registros de B y C (2-5, 9, 10) y sus bits del mezclador.

Uso: coteja_psg.py <a|b> <omsx_psg.txt> [cuadros]      (sale con error si algun cuadro difiere)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mz_run import MutanZone  # noqa: E402

FIN = {"a": 0xA058, "b": 0x90AD}


def nuestro(cara, cuadros, teclas=None):
    from mz_run import pulsa
    g = MutanZone(cara)
    g.carga()
    filas = []
    teclas = dict(teclas or {})

    def fin(m):
        filas.append(list(m.maq.psg[:14]))
        n = len(filas)
        if n in teclas:
            pulsa(m, teclas[n])
        if n - 10 in teclas:
            pulsa(m, [])
    g.ganchos[FIN[cara]] = fin
    while len(filas) < cuadros:
        g.un_cuadro()
    return filas


def lee_omsx(ruta):
    out = []
    for ln in open(ruta):
        p = [int(x) for x in ln.split()]
        out.append(p[1:15])
    return out


def primero_con_sonido(filas, canales=(0, 1, 2)):
    for i, f in enumerate(filas):
        if any(f[8 + c] & 0x0F for c in canales):
            return i
    return None


def clave(f, musica):
    if musica:
        return [f[2], f[3], f[4], f[5], f[9], f[10], f[7] & 0x36]
    return f[:11]


def main():
    cara, ruta = sys.argv[1], sys.argv[2]
    o = lee_omsx(ruta)
    n = int(sys.argv[3]) if len(sys.argv) > 3 and not sys.argv[3].startswith("--") else len(o)
    o = o[:n]
    e = nuestro(cara, n)
    musica = "--musica" in sys.argv
    can = (1, 2) if musica else (0, 1, 2)
    io, ie = primero_con_sonido(o, can), primero_con_sonido(e, can)
    print("cuadros: openMSX %d, nuestro %d; primer sonido: openMSX %s, nuestro %s" % (len(o), len(e), io, ie))
    if io is None or ie is None:
        sys.exit(1)
    k = min(len(o) - io, len(e) - ie)
    malos = [i for i in range(k) if clave(o[io + i], musica) != clave(e[ie + i], musica)]
    print("cotejados %d cuadros (%.1f s) desde el primer sonido: %d distintos" % (k, k / 50, len(malos)))
    for i in malos[:5]:
        print("  cuadro +%d: openMSX %s / nuestro %s" % (i, clave(o[io + i], musica), clave(e[ie + i], musica)))
    sys.exit(1 if malos else 0)


if __name__ == "__main__":
    main()
