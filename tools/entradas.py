#!/usr/bin/env python3
"""Escribe src/pN.entries: los puntos de entrada que el trazado no puede deducir, sacados de las tablas del juego.

Cada parte tiene:
  - el arranque (0x0103), la interrupcion (jp en 0x0038) y H.TIMI (jp en 0xFD9F), que pone el propio juego;
  - los descriptores de los tipos de objeto (7 bytes: marca, manejador de cada cuadro, manejador de arranque y
    tabla de estados), que se saltan con jp (hl) en el bucle de objetos;
  - las tablas de estados (una palabra por estado), que se saltan con jp (hl);
  - la tabla de comandos del interprete de musica, que se salta con jp (hl);
  - las listas de movimientos del jugador (direccion pulsada -> rutina), que se saltan con jp (hl).

Uso: entradas.py <a|b>
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

PARTE = {
    "a": dict(n="p1", interr=0x9EB1, timi=0xA044, desc=(0x79BD, 63), estados=(0x7B76, 0x7C0A),
              musica=(0xA05E, 15), jp_obj=(0x8DEF, 0x8DDB), jp_mus=0xA2C9, listas=(0x7E67, 0x7E80), jp_lista=0x36E3,
              sueltos=[(0x47F4, "ajusta el dibujo por C o B (sigue a anima, que vuelve antes en 0x47F3)"),
                       (0x4EB2, "un ret entre dos rutinas"),
                       (0x533B, "azar y salto atras a 0x52E8"),
                       (0x9C57, "jp 0x9C77 (rellena_vram)"),
                       (0x9EA4, "desengancha: devuelve a H.TIMI los 5 bytes guardados en 0xA058")]),
    "b": dict(n="p2", interr=0x9550, timi=0x9099, desc=(0x64A9, 48), estados=(0x65F9, 0x6627),
              musica=(0x9991, 15), jp_obj=None, jp_mus=0x9BFC, listas=(0x7029,), jp_lista=0x3606,
              sueltos=[(0x0413, "ld hl,0x9D8E delante de musica_hl: la musica_partida de la parte 1 (0x0403)"),
                       (0x484B, "ajusta el dibujo por C o B: el mismo trozo suelto que la parte 1 en 0x47F4"),
                       (0x4888, "recupera tipo, Y y X de la entrada de aparcados del objeto"),
                       (0x4B4F, "ld iy,0xA305 / ld b,0x16 delante de una rutina: entrada sin uso"),
                       (0x4B8D, "persigue: la 0x4B11 de la parte 1"),
                       (0x4BFE, "toca_jugador_ficha: la 0x4B82 de la parte 1"),
                       (0x4C89, "call 0x4C8E y salta: el principio de mata_y_muere de la parte 1"),
                       (0x4CAF, "muere_borrado: la 0x4C73 de la parte 1"),
                       (0x85F3, "anda: la 0x8E91 de la parte 1"),
                       (0x868A, "salto_largo: la 0x8F28 de la parte 1"),
                       (0x86EE, "anda_y_gira: la 0x8F8F de la parte 1"),
                       (0x8738, "persigue_paso: la 0x8FD9 de la parte 1"),
                       (0x8778, "cae_lado: la 0x9019 de la parte 1"),
                       (0x92B6, "color_zona_inicial: la 0x9B83 de la parte 1"),
                       (0x9384, "rellena con A 0x1C x 0x30 de la VRAM desde 0x2648"),
                       (0x94A3, "letrero_final: la 0x9E04 de la parte 1"),
                       (0x9543, "desengancha H.TIMI: la 0x9EA4 de la parte 1")]),
}


def main():
    cara = sys.argv[1]
    p = PARTE[cara]
    m = open(os.path.join(RAIZ, "work", "mem_%s.bin" % cara), "rb").read()

    def w(a):
        return m[a] | m[a + 1] << 8
    out = ["# Puntos de entrada que el trazado no deduce solo. Generado por tools/entradas.py desde las tablas.", ""]
    out.append("0x0103   # arranque: el cargador acaba en jp 0x0103")
    if p["interr"]:
        out.append("0x%04X   # la interrupcion: el juego escribe jp 0x%04X en 0x0038" % (p["interr"], p["interr"]))
        out.append("0x%04X   # H.TIMI: el juego escribe jp 0x%04X en 0xFD9F" % (p["timi"], p["timi"]))
    vistos = set()
    d0, nd = p["desc"]
    out.append("")
    out.append("# Descriptores de objeto en 0x%04X (%d tipos de 7 bytes): manejador de cada cuadro y de arranque" % (d0, nd))
    for k in range(nd):
        a = d0 + 7 * k
        for off, que in ((1, "cada cuadro"), (3, "arranque")):
            v = w(a + off)
            if v not in vistos:
                vistos.add(v)
                out.append("0x%04X   # tipo %d, %s (0x%04X)" % (v, k, que, a + off))
    e0, e1 = p["estados"]
    out.append("")
    out.append("# Tablas de estados 0x%04X-0x%04X: una palabra por estado, se saltan con jp (hl)" % (e0, e1 - 1))
    for a in range(e0, e1, 2):
        v = w(a)
        if v not in vistos:
            vistos.add(v)
            out.append("0x%04X   # estado de la palabra 0x%04X" % (v, a))
    t0, nt = p["musica"]
    out.append("")
    out.append("# Comandos del interprete de musica: tabla de 0x%04X, %d entradas, se saltan con jp (hl) en 0x%04X"
               % (t0, nt, p["jp_mus"]))
    for k in range(nt):
        v = w(t0 + 2 * k)
        if v not in vistos:
            vistos.add(v)
            out.append("0x%04X   # comando %d (0x%04X)" % (v, 2 * k, t0 + 2 * k))
    out.append("")
    out.append("# Movimientos del jugador: listas de (direccion pulsada, rutina) acabadas en 0xFF, jp (hl) en 0x%04X"
               % p["jp_lista"])
    for l0 in p["listas"]:
        a = l0
        while m[a] != 0xFF:
            v = w(a + 1)
            if v not in vistos:
                vistos.add(v)
                out.append("0x%04X   # lista 0x%04X, direccion 0x%02X" % (v, l0, m[a]))
            a += 3
    if p.get("sueltos"):
        out.append("")
        out.append("# Codigo SIN LLAMAR: ningun call, jp, jr ni palabra de la memoria apunta aqui (buscado en las 64 KB)")
        out.append("# y ninguna partida lo ejecuta; se declara para que se lea como codigo")
        for a, txt in p["sueltos"]:
            out.append("0x%04X   # SIN LLAMAR: %s" % (a, txt))
    open(os.path.join(RAIZ, "src", p["n"] + ".entries"), "w", encoding="utf-8").write("\n".join(out) + "\n")
    print(p["n"], len(vistos), "entradas de tablas")


if __name__ == "__main__":
    main()
