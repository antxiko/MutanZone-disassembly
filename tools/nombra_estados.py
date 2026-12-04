#!/usr/bin/env python3
"""Nombres para los manejadores de estado cortos (los que solo ponen la animacion en IY, o algun dato, y saltan a
una rutina comun): cada uno se nombra por la rutina a la que salta y la animacion que le da, y se dice que tipos y
estados lo usan (de las tablas de descriptores y de estados). Escribe las lineas L en la salida.

Uso: nombra_estados.py <a|b> <asm> > lote
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from entradas import PARTE  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    cara, asm = sys.argv[1], sys.argv[2]
    p = PARTE[cara]
    m = open(os.path.join(RAIZ, "work", "mem_%s.bin" % cara), "rb").read()

    def w(a):
        return m[a] | m[a + 1] << 8
    # nombres de las etiquetas (L_xxxx o bautizadas) y el codigo de cada direccion
    nombre, ins = {}, {}
    pend = None
    for ln in open(asm, encoding="utf-8"):
        mm = re.match(r"^([A-Za-z_]\w*):", ln)
        if mm:
            pend = mm.group(1)
            continue
        mm = re.match(r"^\t(.*?)\s*;([0-9a-f]{4})", ln)
        if mm:
            a = int(mm.group(2), 16)
            ins[a] = re.sub(r"\s+", " ", mm.group(1))
            if pend:
                nombre[a] = pend
                pend = None
    usos = {}
    d0, nd = p["desc"]
    e0, e1 = p["estados"]
    vistas = set()
    for k in range(nd):
        a = d0 + 7 * k
        t = w(a + 5)
        if t in vistas:
            continue          # tabla compartida: se cita el primer tipo que la tiene
        vistas.add(t)
        if e0 <= t < e1:
            n = 1
            while t + 2 * (n - 1) < e1:
                h = w(t + 2 * (n - 1))
                usos.setdefault(h, []).append((k, n))
                n += 1
                if t + 2 * (n - 1) >= e1 or any(t + 2 * (n - 1) == w(d0 + 7 * j + 5) for j in range(nd) if j != k
                                               and w(d0 + 7 * j + 5) > t):
                    break
    salida, usados = [], set()
    for a in sorted(set(w(x) for x in range(e0, e1, 2))):
        if not re.match(r"^L_[0-9A-F]{4}$", nombre.get(a, "L_")):
            continue
        # recorre el manejador corto hasta el jp
        cur, datos, destino, ok = a, [], None, True
        for _ in range(6):
            i = ins.get(cur)
            if i is None:
                ok = False
                break
            j = re.match(r"^jp (\w+)$", i) or re.match(r"^jr (\w+)$", i)
            if j:
                destino = j.group(1)
                break
            if i == "ret":
                destino = "ret"
                break
            datos.append(i)
            nxt = [b for b in sorted(ins) if b > cur]
            cur = nxt[0] if nxt else None
        if not ok or destino is None:
            continue
        an = [re.search(r"ld iy,0?([0-9a-f]+)h", x) for x in datos]
        an = [x.group(1).upper() for x in an if x]
        tip = sorted(set(k for k, n in usos.get(a, [])))
        est = ", ".join("tipo %d estado %d" % (k, n) for k, n in usos.get(a, [])[:6])
        if len(usos.get(a, [])) > 6:
            est += "..."
        dn = destino if destino != "ret" else "nada"
        if re.match(r"^L_[0-9A-F]{4}$", dn):
            dn = "x" + dn[2:].lower()
        base = "e_%s" % dn
        nom = "%s_%s" % (base, an[0].lower() if an else "%04x" % a)
        if nom in usados:
            nom = "%s_%04x" % (nom, a)
        usados.add(nom)
        que = ("animacion 0x%s y " % an[0]) if an else ""
        extra = [x for x in datos if not x.startswith("ld iy,")]
        salida.append("L 0x%04X %s  Estado (%s): %s%s%s" % (
            a, nom, est or "sin uso en las tablas", que, "salta a " + destino if destino != "ret" else "nada",
            (" (" + "; ".join(extra) + ")") if extra else ""))
    print("\n".join(salida))


main()
