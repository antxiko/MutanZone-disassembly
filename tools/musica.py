#!/usr/bin/env python3
"""Las musicas de Mutan Zone, tocadas por el motor de la propia cinta.

Para cada musica, la parte cargada en tools/mz_run.py (el cargador de verdad), se llama a toca_musica con los tres
guiones (como hace el juego) y luego, una vez por cuadro, a la rutina de cada cuadro del motor (la que llama la
interrupcion); se apuntan los registros 0-12 del PSG que quedan escritos. Sin efectos: solo la musica.

La vuelta: una musica que no acaba vuelve a un estado de los canales que ya tuvo. Se busca la primera repeticion del
estado ENTERO del motor (los tres canales con sus pilas, el mezclador y el ruido): desde ahi es la vuelta, y la MP3
lleva una entera mas 8 segundos de fundido.

El cotejo con openMSX esta en tools/coteja_psg.py (la de la presentacion de cada parte, en el juego de verdad).

Uso: musica.py <carpeta>      -> p1_presentacion.mp3, p1_tras_minijuego.mp3, p2_presentacion.mp3, p2_tras_laberinto.mp3
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from mz_run import MutanZone  # noqa: E402
import psg  # noqa: E402

HZ = 50
MUSICAS = [
    # nombre, cara, guiones (canal 0, 1, 2), toca_musica, cada cuadro, estado del motor, donde suena
    ("p1_presentacion", "a", (0xA543, 0xA4AC, 0xA746), 0xA08E, 0xA142, (0xA801, 0xA86D),
     "parte 1: la presentacion (el minijuego) y el final de la parte"),
    ("p1_tras_minijuego", "a", (0xA6CC, 0xA746, 0xA746), 0xA08E, 0xA142, (0xA801, 0xA86D),
     "parte 1: al acabar el minijuego, hasta que empieza la partida"),
    ("p2_presentacion", "b", (0x9E59, 0x9E00, 0x9DAA), 0x99C1, 0x9A75, (0xA049, 0xA0B5),
     "parte 2: la presentacion (el laberinto) y el final del juego"),
    ("p2_tras_laberinto", "b", (0x9EF1, 0x9D8E, 0x9D8E), 0x99C1, 0x9A75, (0xA049, 0xA0B5),
     "parte 2: al acabar el laberinto, hasta que empieza la partida"),
]


def llama(g, d, regs=None):
    """call d en la maquina g hasta que vuelve (con la BIOS de mz_run)."""
    for k, v in (regs or {}).items():
        setattr(g, k, v)
    g.sp = 0xF000
    g._push(0xFFF0)
    g.pc = d
    n = 0
    while g.pc != 0xFFF0:
        g.paso()
        n += 1
        if n > 2_000_000:
            raise RuntimeError("0x%04X no vuelve" % d)


def cuadros_de(cara, guiones, toca, cada, estado, tope=6000):
    g = MutanZone(cara)
    g.carga()
    llama(g, toca, {"hl": guiones[0], "de": guiones[1], "bc": guiones[2]})
    vistos = {}
    out = []
    vuelta = None
    for n in range(tope):
        clave = bytes(g.mem[estado[0]:estado[1]])
        if clave in vistos:
            vuelta = vistos[clave]
            break
        vistos[clave] = n
        llama(g, cada)
        out.append([(r, g.maq.psg[r]) for r in range(13)])
        if not any(g.mem[c] & 0x80 for c in (estado[0], estado[0] + 0x19, estado[0] + 0x32)):
            break
    return out, vuelta


def main():
    sal = sys.argv[1] if len(sys.argv) > 1 else "docs/audio"
    os.makedirs(sal, exist_ok=True)
    for nombre, cara, guiones, toca, cada, estado, donde in MUSICAS:
        c, vuelta = cuadros_de(cara, guiones, toca, cada, estado)
        largo, fundido = psg.desarrolla(c, vuelta, hz=HZ)
        m = psg.sintetiza(largo, hz=HZ)
        psg.a_mp3(m, os.path.join(sal, nombre + ".mp3"), fundido_cuadros=fundido, hz=HZ)
        print("%-20s %5d cuadros (%.1f s)%s" % (nombre, len(c), len(c) / HZ,
                                               ", vuelve al cuadro %d" % vuelta if vuelta is not None else ", acaba"))


if __name__ == "__main__":
    main()
