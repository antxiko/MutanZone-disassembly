#!/usr/bin/env python3
"""Monta las dos cintas con lo que dan los listados ensamblados y comprueba que salen las originales.

Cada cara: los metadatos del volcado (src/cinta_X.json: los parametros de cada bloque KCS, tal cual), la cabecera
de cinta del BIN (10 veces 0xD0, el tipo "binario", y el nombre de 6 letras "mutan "), el cargador
(work/cargador.bin), la pantalla de carga (work/pantalla_X.bin) y la parte partida en sus dos bloques: 0x3F00
bytes y 0x7FFF.
"""
import hashlib
import json
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHA = {"a": "940b5ea2c86ee0236bc784a4036bd2cfcf5ebb5a8452344bb6b2465dd967b9df",
       "b": "008ff28a1aa52831ff7295c00be0fbb51c75e8ec14c8135aa81ea90643898c39"}
CABECERA = bytes([0xD0] * 10) + b"mutan "


def w(f):
    return open(os.path.join(RAIZ, "work", f), "rb").read()


def monta(cara):
    man = json.load(open(os.path.join(RAIZ, "src", "cinta_%s.json" % cara)))
    parte = w("p%d.bin" % (1 if cara == "a" else 2))
    datos = {"block04.raw": CABECERA, "block05.raw": w("cargador.bin"), "block06.raw": w("pantalla_%s.bin" % cara),
             "block07.raw": parte[:0x3F00], "block08.raw": parte[0x3F00:]}
    out = bytearray(b"ZXTape!\x1a" + bytes(man["version"]))
    for b in man["blocks"]:
        head = bytes.fromhex(b["head"])
        pay = datos[b["data"]] if b.get("data") else b""
        out.append(b["id"])
        if b["id"] == 0x4B:
            out += struct.pack("<I", len(head) + len(pay)) + head + pay
        else:
            out += head + pay
    return bytes(out)


def main():
    mal = 0
    for cara in "ab":
        t = monta(cara)
        h = hashlib.sha256(t).hexdigest()
        ok = h == SHA[cara]
        mal += not ok
        print("  cinta %s: %d bytes  %s  %s" % (cara, len(t), h, "IDENTICA a la original" if ok else "DISTINTA"))
    sys.exit(1 if mal else 0)


main()
