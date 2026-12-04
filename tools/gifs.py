#!/usr/bin/env python3
"""Los GIF de la web: las cintas ejecutadas en tools/mz_run.py y pintadas con tools/vdp.py, un cuadro de 50 Hz cada
20 ms (los iguales seguidos se juntan). Al ritmo del MSX: el juego avanza cuando su bucle se lo dice (cada 3
interrupciones en la partida, cada 4 en el minijuego), no cuando lo decide el GIF.

  p1_demo          la demo de la parte 1 (BS en la presentacion): la partida que Opera grabo en la cinta (0x714F)
  p1_minijuego     el minijuego de la presentacion de la parte 1, con el punto de mira yendo a por las burbujas
  p2_laberinto     el laberinto de la presentacion de la parte 2, hasta dos casillas con vida (tools/laberinto.py)
  p2_partida       la aeromoto de la parte 2: adelante, misiles y bombas
  p1_final         el final de la parte 1 (0x9DDE, llamado en la partida)

Uso: gifs.py <carpeta> [nombre ...]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from mz_run import MutanZone, pulsa  # noqa: E402
import vdp  # noqa: E402


def foto(g):
    return vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=1)


def graba(g, gif, cuadros, cada=None):
    for i in range(cuadros):
        if cada:
            cada(g, i)
        g.un_cuadro()
        gif.pon(foto(g), 1)


def espera_bucle(g, d, tecla=None, tope=1500):
    """Hasta que el programa pasa por d (pulsando la tecla a ratos si se da)."""
    visto = []
    g.ganchos[d] = lambda m: visto.append(1)
    n = 0
    while not visto and n < tope:
        if tecla:
            # 3 cuadros pulsada y 30 suelta: BS tambien corta la demo si sigue pulsada al empezar
            pulsa(g, [tecla] if n % 33 < 3 else [])
        g.un_cuadro()
        n += 1
    del g.ganchos[d]
    pulsa(g, [])


def p1_demo(sal):
    g = MutanZone("a")
    g.carga()
    g.cuadros(150)
    espera_bucle(g, 0x013D, "bs")
    gif = vdp.Gif(ms=20)
    graba(g, gif, 50 * 45)
    gif.guarda(os.path.join(sal, "p1_demo.gif"))
    return len(gif)


def p1_minijuego(sal):
    g = MutanZone("a")
    g.carga()
    espera_bucle(g, 0x91FE)
    gif = vdp.Gif(ms=20)

    def mira(m, i):
        # el punto de mira (la ficha 0xA88D) va hacia la burbuja (tipos 0x27 y 0x31) mas cercana
        cy, cx = m.mem[0xA898], m.mem[0xA899]
        mejor = None
        for f in range(0xA89D, 0xAB5D, 16):
            if m.mem[f] & 0x80 and m.mem[f + 0x0A] in (0x27, 0x31):
                d = abs(m.mem[f + 0x0B] - cy) + abs(m.mem[f + 0x0C] - cx)
                if mejor is None or d < mejor[0]:
                    mejor = (d, m.mem[f + 0x0B], m.mem[f + 0x0C])
        t = []
        if mejor:
            if mejor[1] < cy - 2:
                t.append("q")
            elif mejor[1] > cy + 2:
                t.append("a")
            if mejor[2] < cx - 2:
                t.append("o")
            elif mejor[2] > cx + 2:
                t.append("p")
            if mejor[0] < 12 and i % 8 < 4:
                t.append("espacio")
        pulsa(m, t)
    graba(g, gif, 50 * 30, mira)
    gif.guarda(os.path.join(sal, "p1_minijuego.gif"))
    return len(gif)


def p2_laberinto(sal):
    from laberinto import camino, carga
    g = MutanZone("b")
    g.carga()
    espera_bucle(g, 0x8952)
    gif = vdp.Gif(ms=20)
    for v in carga()[1][:2]:
        teclas = camino((g.mem[0xA2F0], g.mem[0xA2F1]), g.mem[0xA2EA], v) + ["espacio"]
        for t in teclas:
            antes = bytes(g.mem[0xA2EA:0xA2EB]) + bytes(g.mem[0xA2F0:0xA2F2]) + bytes([g.mem[0x9FFE]])
            pulsa(g, [t])
            for _ in range(40):
                g.un_cuadro()
                gif.pon(foto(g), 1)
                if bytes(g.mem[0xA2EA:0xA2EB]) + bytes(g.mem[0xA2F0:0xA2F2]) + bytes([g.mem[0x9FFE]]) != antes:
                    break
            pulsa(g, [])
            for _ in range(12):
                g.un_cuadro()
                gif.pon(foto(g), 1)
    graba(g, gif, 50)
    gif.guarda(os.path.join(sal, "p2_laberinto.gif"))
    return len(gif)


def p2_partida(sal):
    g = MutanZone("b")
    g.carga()
    g.cuadros(200)
    espera_bucle(g, 0x013D, "ret")
    gif = vdp.Gif(ms=20)

    def vuela(m, i):
        t = []
        if i % 16 < 7:
            t.append("p")
        if i % 30 < 3:
            t.append("espacio")
        if i % 45 == 20:
            t.append("a")
        if m.mem[0xA2F0] > 0x60 and i % 10 < 4:
            t.append("q")
        pulsa(m, t)
    graba(g, gif, 50 * 30, vuela)
    gif.guarda(os.path.join(sal, "p2_partida.gif"))
    return len(gif)


def p1_final(sal):
    g = MutanZone("a")
    g.carga()
    g.cuadros(150)
    espera_bucle(g, 0x013D, "ret")
    g.cuadros(30)
    # el objeto del final (0x4D7D) salta a final_parte1 al tocarlo: aqui se le llama sin recorrer el nivel
    g.pc = 0x9DDE
    gif = vdp.Gif(ms=20)
    graba(g, gif, 50 * 16)
    gif.guarda(os.path.join(sal, "p1_final.gif"))
    return len(gif)


GIFS = {"p1_demo": p1_demo, "p1_minijuego": p1_minijuego, "p2_laberinto": p2_laberinto,
        "p2_partida": p2_partida, "p1_final": p1_final}


def main():
    sal = sys.argv[1]
    os.makedirs(sal, exist_ok=True)
    for n in (sys.argv[2:] or list(GIFS)):
        k = GIFS[n](sal)
        print("%-14s %5d imagenes, %d KB" % (n, k, os.path.getsize(os.path.join(sal, n + ".gif")) // 1024))


if __name__ == "__main__":
    main()
