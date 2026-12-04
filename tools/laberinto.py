#!/usr/bin/env python3
"""El laberinto de la presentacion de la parte 2, desde sus datos: el mapa de 0x8E21 (32 x 32, un bit por casilla,
1 = pared), las 10 casillas con vida (0x8CDE) y los pasos de cada direccion (0x8C9E: 0 norte, 1 oeste, 2 sur,
3 este; P resta uno a la direccion y O suma uno).

camino(desde, dir, hasta) -> la lista de teclas (q avanza, p, o) que lleva de una casilla a otra.
"""
import os
from collections import deque

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def carga():
    m = open(os.path.join(RAIZ, "work", "mem_b.bin"), "rb").read()
    bits = m[0x8CBE:0x8CC6]
    pared = [[bool(m[0x8E21 + f * 4 + c // 8] & bits[c % 8]) for c in range(32)] for f in range(32)]
    vidas = [(m[0x8CDE + 2 * i], m[0x8CDF + 2 * i]) for i in range(10)]
    s = [(m[0x8C9E + 2 * d] ^ 0x80) - 0x80 for d in range(4)], [(m[0x8C9F + 2 * d] ^ 0x80) - 0x80 for d in range(4)]
    pasos = list(zip(*s))
    return pared, vidas, pasos


def camino(desde, d0, destino, frente=False):
    """Teclas para llegar a `destino` (o, con frente, a quedar mirando a `destino` desde la casilla de al lado)."""
    pared, vidas, pasos = carga()
    ini = (desde[0], desde[1], d0)
    prev = {ini: None}
    q = deque([ini])
    fin = None
    while q:
        f, c, d = q.popleft()
        df, dc = pasos[d]
        if (not frente and (f, c) == tuple(destino)) or (frente and (f + df, c + dc) == tuple(destino)):
            fin = (f, c, d)
            break
        for tecla, nuevo in (("q", (f + df, c + dc, d)), ("p", (f, c, (d - 1) & 3)), ("o", (f, c, (d + 1) & 3))):
            nf, nc, nd = nuevo
            if tecla == "q" and pared[nf][nc] and not (frente and (nf, nc) == tuple(destino)):
                continue
            if tecla == "q" and pared[nf][nc]:
                continue
            if nuevo not in prev:
                prev[nuevo] = ((f, c, d), tecla)
                q.append(nuevo)
    if fin is None:
        return None
    teclas = []
    while prev[fin]:
        fin, t = prev[fin]
        teclas.append(t)
    return teclas[::-1]


if __name__ == "__main__":
    pared, vidas, pasos = carga()
    print("pasos", pasos, "vidas", vidas)
    for v in vidas:
        print(v, "".join(camino((5, 18), 1, v, frente=True) or "?"))
