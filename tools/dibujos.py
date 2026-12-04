#!/usr/bin/env python3
"""El banco de dibujos de una parte, recorrido como lo recorre el juego (0x3CD4 pinta_objeto, 0x3EE7 busca_dibujo):

    0x041B (p1)  una palabra por tipo de objeto -> su tabla de dibujos
    tabla        una palabra por dibujo; el bit 15 dice "girado" (se pinta dado la vuelta)
    dibujo       alto, ancho (bit 7 de ancho: marca) y alto*ancho bytes: cada byte, 4 pixeles con la mascara en una
                 mitad y el dibujo en la otra (0x4010)
    compuesto    0x80, n y n piezas de 5 bytes (dy, dx, dx girado, dibujo): bit 7 del alto, sin dibujo propio
    compuesto+   0x81.., palabra del dibujo base y palabra de la lista de piezas (ix+6 piezas de 5 bytes)

Uso (modulo): banco(mem, tabla_tipos, n_tipos) -> dict con 'tipos', 'tablas', 'dibujos' {dir: (alto, ancho, fin)},
'compuestos' {dir: (tipo, piezas, fin)}, 'piezas' {lista: fin}.
"""


def banco(m, t0, nt, fin_tablas=None):
    def w(a):
        return m[a] | m[a + 1] << 8
    tipos = [w(t0 + 2 * i) for i in range(nt)]
    ini_tablas = sorted(set(tipos))
    tablas = {}
    pend = []
    # las tablas acaban donde empieza la siguiente; la ultima, en el primer dibujo
    for i, t in enumerate(ini_tablas):
        tablas[t] = None
    dibujos, compuestos, listas = {}, {}, {}

    def visita(d):
        d &= 0x7FFF
        if d in dibujos or d in compuestos:
            return
        b, c = m[d], m[d + 1]
        if b & 0x80:
            if b & 0x7F == 0:
                n = c
                compuestos[d] = ("piezas", n, d + 2 + 5 * n)
                for k in range(n):
                    pend.append(w(d + 2 + 5 * k + 3))
            else:
                base, lista = w(d + 1), w(d + 3)
                compuestos[d] = ("base", base, d + 5)
                pend.append(base)
                listas.setdefault(lista, d)
        else:
            dibujos[d] = (b, c & 0x7F, d + 2 + b * (c & 0x7F))
    primero = min(w(t) & 0x7FFF for t in ini_tablas)
    for i, t in enumerate(ini_tablas):
        fin = ini_tablas[i + 1] if i + 1 < len(ini_tablas) else fin_tablas
        a = t
        while (fin is None and a < primero and a + 1 < primero) or (fin is not None and a < fin):
            pend.append(w(a))
            a += 2
            if fin is None:
                break
        tablas[t] = a
    while pend:
        visita(pend.pop())
    # las listas de piezas: tantas piezas como quepan hasta lo siguiente (el largo lo da el objeto en +6)
    hecho = False
    while not hecho:
        hecho = True
        inicios = sorted(set(list(dibujos) + list(compuestos) + list(listas)))
        for l in sorted(listas):
            sig = min(x for x in inicios if x > l)
            for k in range((sig - l) // 5):
                d = w(l + 5 * k + 3) & 0x7FFF
                if d not in dibujos and d not in compuestos:
                    visita(d)
                    while pend:
                        visita(pend.pop())
                    hecho = False
    return {"tipos": tipos, "tablas": tablas, "dibujos": dibujos, "compuestos": compuestos, "listas": listas}


if __name__ == "__main__":
    import sys
    m = open(sys.argv[1], "rb").read()
    t0, nt = int(sys.argv[2], 0), int(sys.argv[3], 0)
    r = banco(m, t0, nt, int(sys.argv[4], 0) if len(sys.argv) > 4 else None)
    print("tablas", len(r["tablas"]), "dibujos", len(r["dibujos"]), "compuestos", len(r["compuestos"]),
          "listas de piezas", len(r["listas"]))
    zonas = sorted([(a, f[2], "d") for a, f in r["dibujos"].items()] + [(a, f[2], "c") for a, f in r["compuestos"].items()])
    huecos, prev = [], None
    for a, f, k in zonas:
        if prev and a > prev:
            huecos.append((prev, a))
        prev = max(prev or 0, f)
    print("de 0x%04X a 0x%04X; huecos:" % (zonas[0][0], prev), " ".join("0x%04X-0x%04X(%d)" % (x, y, y - x) for x, y in huecos))
    print("listas:", " ".join("0x%04X" % x for x in sorted(r["listas"])))
