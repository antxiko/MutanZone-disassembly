#!/usr/bin/env python3
"""De los bloques de las dos caras (extracted/a, extracted/b, de tools/tsx_parse.py) a los binarios de cada modulo.

    work/cargador.raw     el BIN del cargador con su cabecera de 6 bytes (carga, fin, arranque): org 0xBFFA
    work/pantalla_a.raw   la pantalla de carga de cada cara (0x1800 bytes que el cargador deja en 0xA000)
    work/pantalla_b.raw
    work/p1.raw           la parte 1 tal como queda en memoria: los 0x3F00 bytes del tercer bloque, que el cargador
    work/p2.raw           copia a 0x0100, y los 0x7FFF del cuarto, en 0x4000: de 0x0100 a 0xBFFE seguidos
    work/mem_a.bin        y la memoria entera de 64 KB de cada parte, para las herramientas que la necesitan
    work/mem_b.bin

El cargador es el mismo en las dos caras (se comprueba aqui).
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(cara, f):
    return open(os.path.join(RAIZ, "extracted", cara, f), "rb").read()


def main():
    w = os.path.join(RAIZ, "work")
    os.makedirs(w, exist_ok=True)
    ca, cb = lee("a", "block05.raw"), lee("b", "block05.raw")
    assert ca == cb, "el cargador no es el mismo en las dos caras"
    open(os.path.join(w, "cargador.raw"), "wb").write(ca)
    for cara, n in (("a", "p1"), ("b", "p2")):
        open(os.path.join(w, "pantalla_%s.raw" % cara), "wb").write(lee(cara, "block06.raw"))
        b7, b8 = lee(cara, "block07.raw"), lee(cara, "block08.raw")
        assert len(b7) == 0x3F00 and len(b8) == 0x7FFF
        open(os.path.join(w, n + ".raw"), "wb").write(b7 + b8)
        m = bytearray(0x10000)
        m[0x0100:0x4000] = b7
        m[0x4000:0xBFFF] = b8
        open(os.path.join(w, "mem_%s.bin" % cara), "wb").write(m)


main()
