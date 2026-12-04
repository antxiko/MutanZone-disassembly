#!/usr/bin/env python3
"""Las imagenes de la web, dibujadas desde los datos de las cintas con codigo propio (no son capturas). Cada una
sigue lo que hace el juego con esos datos, y tests/test_imagenes.py las coteja con la VRAM del emulador:

  carga_a/b         la pantalla de carga: 0x1800 bytes de dibujos con los nombres seguidos y todo blanco sobre negro
  marco_p1/p2       el marco y el marcador: el mapa de 20 x 32 caracteres (0xBBCF / 0xB888) y el tercio de abajo
  nivel_p1/p2       el nivel entero: 8 filas de 0x200 bloques de 2 x 2 caracteres (mapa, bloques, variantes) en el
                    color de la zona de juego, con los objetos de la lista del nivel en su sitio (su primer dibujo)
  dibujos_p1/p2     todos los dibujos del banco, por tipo de objeto (los compuestos montados con sus piezas)
  caracteres_p1/p2  los caracteres del fondo
  letras_p1/p2      las cifras y letras de los textos
  laberinto         el mapa del laberinto de la parte 2 (32 x 32) con sus 10 vidas
  final_p2          la pantalla del final de la parte 2 (0x62BE con los caracteres de 0x7D3F y sus colores de 0x804F)

De cada una: <nombre>.png a tamano real (1:1) y, si es mas ancha que la pagina, <nombre>_web.png reducida a la mitad
sin suavizar (NEAREST) solo cuando hace falta.

Uso: imagenes.py <carpeta> [nombre ...]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import vdp  # noqa: E402
from dibujos import banco  # noqa: E402

PAL = vdp.PALETA
SCREEN2 = bytes([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x01])


def mem(cara):
    return open(os.path.join(RAIZ, "work", "mem_%s.bin" % cara), "rb").read()


def w(m, a):
    return m[a] | m[a + 1] << 8


def guarda(im, sal, nombre):
    im.save(os.path.join(sal, nombre + ".png"))


# ------------------------------------------------------------------ pantallas de VRAM

def vram_carga(cara):
    d = open(os.path.join(RAIZ, "work", "pantalla_%s.raw" % cara), "rb").read()
    v = bytearray(0x4000)
    v[0:0x1800] = d
    v[0x1800:0x1B00] = bytes(range(256)) * 3
    v[0x2000:0x3800] = bytes([0xF0]) * 0x1800
    for i in range(32):
        v[0x1B00 + 4 * i] = 209
    return v


MARCO = {"a": dict(marcador=0xAB0D, colores=0xAF0D, dibujos=0xB30D, colores_c=0xB76D, mapa=0xBBCF),
         "b": dict(marcador=0xA7C6, colores=0xABC6, dibujos=0xAFC6, colores_c=0xB426, mapa=0xB888)}


def vram_marco(cara):
    """Como 0x9FBB (dibuja_marco) sobre la VRAM que deja 0x9F80 (pantalla): dibujos a cero y colores 0xE0."""
    m, k = mem(cara), MARCO[cara]
    v = bytearray(0x4000)
    v[0x1800:0x1B00] = bytes(range(256)) * 3
    v[0x2000:0x3800] = bytes([0xE0]) * 0x1800
    v[0x1400:0x1800] = m[k["marcador"]:k["marcador"] + 0x400]
    v[0x3400:0x3800] = m[k["colores"]:k["colores"] + 0x400]
    hl = 0
    for i in range(20 * 32):
        c = m[k["mapa"] + i]
        if c >= 0x30:
            n = (c - 0x30) * 8
            v[hl:hl + 8] = m[k["dibujos"] + n:k["dibujos"] + n + 8]
            v[0x2000 + hl:0x2008 + hl] = m[k["colores_c"] + n:k["colores_c"] + n + 8]
        hl += 8
    for i in range(32):
        v[0x1B00 + 4 * i] = 209
    return v


def pinta_vram(v, regs=SCREEN2):
    return vdp.imagen(bytes(v), bytes(regs), escala=1)


# ------------------------------------------------------------------ el nivel

NIVEL = {"a": dict(mapa=0x57D7, bloques=0x67D7, variantes=0x6DAB, car=0x856C, objetos=0x7CB9, tipos=0x41B,
                   ntipos=63, fin_tablas=0x06ED),
         "b": dict(mapa=0x4E72, bloques=0x5E72, variantes=None, car=0x76AF, objetos=0x6EDB, tipos=0x466,
                   ntipos=48, fin_tablas=0x06B8)}


def nivel_bits(cara):
    """El nivel en una matriz de puntos (1 = dibujo) de 128 x 8192, como lo arma 0x431B (columna_del_mapa)."""
    import numpy as np
    m, k = mem(cara), NIVEL[cara]
    out = np.zeros((128, 0x200 * 16), dtype=np.uint8)
    bits = [0x80, 0x40, 0x20, 0x10, 8, 4, 2, 1]
    for f in range(8):
        for col in range(0x200):
            b = m[k["mapa"] + f * 0x200 + col]
            if k["variantes"] and m[k["variantes"] + f * 0x40 + col // 8] & bits[col % 8]:
                b += 0x100
            q = k["bloques"] + 4 * b
            for j, (dy, dx) in enumerate(((0, 0), (0, 8), (8, 0), (8, 8))):
                ch = m[q + j]
                g = m[k["car"] + 8 * ch:k["car"] + 8 * ch + 8]
                for y in range(8):
                    for x in range(8):
                        if g[y] & (0x80 >> x):
                            out[f * 16 + dy + y, col * 16 + dx + x] = 1
    return out


def dibujo_bits(m, d):
    """Un dibujo del banco: (pixeles, mascara) de alto x ancho*4 (sin girar)."""
    import numpy as np
    an, al = m[d], m[d + 1] & 0x7F
    px = np.zeros((al, an * 4), dtype=np.uint8)
    ms = np.zeros((al, an * 4), dtype=np.uint8)
    for y in range(al):
        for x in range(an):
            b = m[d + 2 + y * an + x]
            for i in range(4):
                px[y, x * 4 + i] = (b >> (7 - i)) & 1
                ms[y, x * 4 + i] = (b >> (3 - i)) & 1
    return px, ms


def monta(m, d, girado=False):
    """El dibujo d (palabra de la tabla: bit 15 girado) montado: [(dy, dx, px, mascara)] con dx en puntos."""
    import numpy as np
    gir = bool(d & 0x8000) ^ girado
    d &= 0x7FFF
    b = m[d]
    if not b & 0x80:
        px, ms = dibujo_bits(m, d)
        if gir:
            px, ms = px[:, ::-1], ms[:, ::-1]
        return [(0, 0, px, ms)]
    out = []
    if b & 0x7F:
        out += monta(m, w(m, d + 1), gir)
        lista, n = w(m, d + 3), 1
        piezas = [(lista + 5 * i) for i in range(n)]
    else:
        piezas = [d + 2 + 5 * i for i in range(m[d + 1])]
    for p in piezas:
        dy = (m[p] ^ 0x80) - 0x80
        dx = (m[p + (2 if gir else 1)] ^ 0x80) - 0x80
        for (y, x, px, ms) in monta(m, w(m, p + 3), gir):
            out.append((dy + y, dx * 4 + x, px, ms))
    return out


def lienzo_de(piezas, fondo=None):
    import numpy as np
    from PIL import Image
    y0 = min(p[0] for p in piezas)
    x0 = min(p[1] for p in piezas)
    y1 = max(p[0] + p[2].shape[0] for p in piezas)
    x1 = max(p[1] + p[2].shape[1] for p in piezas)
    rgba = np.zeros((y1 - y0, x1 - x0, 4), dtype=np.uint8)
    for y, x, px, ms in piezas:
        sub = rgba[y - y0:y - y0 + px.shape[0], x - x0:x - x0 + px.shape[1]]
        tapa = ms.astype(bool) | px.astype(bool)
        sub[tapa] = (0, 0, 0, 255)
        sub[px.astype(bool)] = PAL[0x0B] + (255,)
    return Image.fromarray(rgba, "RGBA")


def nivel(cara, sal):
    import numpy as np
    from PIL import Image
    m, k = mem(cara), NIVEL[cara]
    bits = nivel_bits(cara)
    fg, bg = PAL[0x0B], PAL[0x01]
    rgb = np.zeros(bits.shape + (3,), dtype=np.uint8)
    rgb[:] = bg
    rgb[bits == 1] = fg
    im = Image.fromarray(rgb, "RGB").convert("RGBA")
    r = banco(m, k["tipos"], k["ntipos"], k["fin_tablas"])
    a = k["objetos"]
    n = 0
    while m[a] != 0xFF:
        tipo, y, x = m[a], m[a + 1], w(m, a + 2)
        a += 4
        t = r["tipos"][tipo]
        d0 = w(m, t)
        try:
            spr = lienzo_de(monta(m, d0))
        except (IndexError, ValueError):
            continue
        y0 = min(p[0] for p in monta(m, d0))
        x0 = min(p[1] for p in monta(m, d0))
        im.alpha_composite(spr, (max(0, x * 4 + x0), max(0, min(127, y + y0))))
        n += 1
    im = im.convert("RGB")
    nom = "nivel_%s" % ("p1" if cara == "a" else "p2")
    guarda(im, sal, nom)
    for i in range(8):                     # en tiras de 1.024 puntos (64 bloques), a tamano real, para la web
        guarda(im.crop((i * 1024, 0, (i + 1) * 1024, 128)), sal, "%s_%d" % (nom, i + 1))
    return n


DESC = {"a": (0x79BD, "p1"), "b": (0x64A9, "p2")}


def quien_usa(cara):
    """El nombre de las rutinas de cada tipo (manejador de arranque y de cada cuadro de su descriptor)."""
    m = mem(cara)
    d0, mod = DESC[cara]
    nom = {}
    for ln in open(os.path.join(RAIZ, "src", mod + ".mano"), encoding="utf-8"):
        p = ln.split(None, 3)
        if len(p) >= 3 and p[0] == "L":
            nom[int(p[1], 0)] = p[2]
    out = {}
    for t in range(NIVEL[cara]["ntipos"]):
        a = d0 + 7 * t
        out[t] = "%s / %s" % (nom.get(w(m, a + 3), "0x%04X" % w(m, a + 3)), nom.get(w(m, a + 1), "0x%04X" % w(m, a + 1)))
    return out


def hoja_dibujos(cara, sal):
    from PIL import Image, ImageDraw
    m, k = mem(cara), NIVEL[cara]
    usa = quien_usa(cara)
    r = banco(m, k["tipos"], k["ntipos"], k["fin_tablas"])
    filas = []
    vistas = set()
    for tipo, t in enumerate(r["tipos"]):
        if t in vistas:
            continue
        vistas.add(t)
        fin = min([x for x in sorted(set(r["tipos"])) if x > t] + [k["fin_tablas"]])
        imgs = []
        for a in range(t, fin, 2):
            try:
                imgs.append(lienzo_de(monta(m, w(m, a))))
            except (IndexError, ValueError):
                pass
        if imgs:
            filas.append((tipo, imgs))
    ancho = 1024
    x, y, alto_fila = 0, 0, 0
    pos = []
    for tipo, imgs in filas:
        if x > 0:
            x, y = 0, y + alto_fila + 14
        alto_fila = 0
        pos.append(("tipo %d: %s" % (tipo, usa[tipo]), 0, y))
        y += 12
        for im in imgs:
            if x + im.width > ancho:
                x, y = 0, y + alto_fila + 4
                alto_fila = 0
            pos.append((im, x, y))
            x += im.width + 4
            alto_fila = max(alto_fila, im.height)
    lienzo = Image.new("RGB", (ancho, y + alto_fila + 4), (24, 24, 32))
    dr = ImageDraw.Draw(lienzo)
    for p, x, y in pos:
        if isinstance(p, str):
            dr.text((x, y), p, fill=(200, 200, 200))
        else:
            lienzo.paste(p, (x, y), p)
    guarda(lienzo, sal, "dibujos_%s" % ("p1" if cara == "a" else "p2"))
    return sum(len(i) for _, i in filas)


def rejilla(glifos, columnas=32, color=(0x0B, 0x01), escala=1):
    from PIL import Image
    import numpy as np
    n = len(glifos)
    filas = (n + columnas - 1) // columnas
    rgb = np.zeros((filas * 9, columnas * 9, 3), dtype=np.uint8)
    rgb[:] = (24, 24, 32)
    for i, g in enumerate(glifos):
        fy, fx = (i // columnas) * 9, (i % columnas) * 9
        for y in range(8):
            for x in range(8):
                if isinstance(g[0], tuple):
                    pat, col = g[0][y], g[1][y]
                    c = col >> 4 if pat & (0x80 >> x) else col & 15
                    rgb[fy + y, fx + x] = PAL[c] if c else PAL[1]
                else:
                    rgb[fy + y, fx + x] = PAL[color[0]] if g[y] & (0x80 >> x) else PAL[color[1]]
    return Image.fromarray(rgb, "RGB")


def caracteres(cara, sal):
    m, k = mem(cara), NIVEL[cara]
    n = 256 if cara == "a" else (0x7D3F - 0x76AF) // 8
    gl = [m[k["car"] + 8 * i:k["car"] + 8 * i + 8] for i in range(n)]
    guarda(rejilla(gl), sal, "caracteres_%s" % ("p1" if cara == "a" else "p2"))
    return n


def letras(cara, sal):
    m = mem(cara)
    cif, let = (0x97B5, 0x9805) if cara == "a" else (0x8F6B, 0x8FBB)
    gl = [m[cif + 8 * i:cif + 8 * i + 8] for i in range(10)] + [m[let + 8 * i:let + 8 * i + 8] for i in range(26)]
    guarda(rejilla(gl, columnas=36, color=(0x0F, 0x01)), sal, "letras_%s" % ("p1" if cara == "a" else "p2"))
    return len(gl)


def laberinto(sal):
    from PIL import Image
    import numpy as np
    sys.path.insert(0, AQUI)
    from laberinto import carga
    pared, vidas, pasos = carga()
    rgb = np.zeros((32 * 8, 32 * 8, 3), dtype=np.uint8)
    for f in range(32):
        for c in range(32):
            col = PAL[0x0A] if pared[f][c] else PAL[0x01]
            rgb[f * 8:f * 8 + 8, c * 8:c * 8 + 8] = col
    for f, c in vidas:
        rgb[f * 8 + 2:f * 8 + 6, c * 8 + 2:c * 8 + 6] = PAL[0x08]
    rgb[5 * 8 + 2:5 * 8 + 6, 18 * 8 + 2:18 * 8 + 6] = PAL[0x07]
    guarda(Image.fromarray(rgb, "RGB"), sal, "laberinto")
    return len(vidas)


def final_p2(sal):
    """La pantalla del final: 0x89DE pinta el mapa 0x62BE (16 filas de 30) con los caracteres de 0x7D3F en el bufer de
    la zona de juego (que el volcado lleva a la VRAM desde 0x0408) y 0x979F pone sus colores de 0x804F directamente en
    la tabla de colores (fila de puntos 0x10 + 8 por fila, columna 2 + 2 por caracter, por la tabla de 0x4463)."""
    m = mem("b")
    v = vram_marco("b")
    for fila in range(16):
        for col in range(30):
            ch = m[0x62BE + fila * 30 + col]
            pat = 0x0408 + fila * 0x100 + col * 8
            v[pat:pat + 8] = m[0x7D3F + 8 * ch:0x7D3F + 8 * ch + 8] if ch else bytes(8)
            if ch:
                c = w(m, 0x4463 + 2 * (0x10 + 8 * fila)) + (2 + 2 * col) // 2 * 8
                v[0x2000 + c:0x2008 + c] = m[0x804F + 8 * ch:0x804F + 8 * ch + 8]
    guarda(pinta_vram(v), sal, "final_p2")
    return 1


def main():
    sal = sys.argv[1]
    os.makedirs(sal, exist_ok=True)
    pedidas = sys.argv[2:]

    def quiere(n):
        return not pedidas or n in pedidas
    if quiere("carga"):
        for c in "ab":
            guarda(pinta_vram(vram_carga(c)), sal, "carga_%s" % c)
        print("carga_a, carga_b")
    if quiere("marco"):
        for c in "ab":
            guarda(pinta_vram(vram_marco(c)), sal, "marco_%s" % ("p1" if c == "a" else "p2"))
        print("marco_p1, marco_p2")
    if quiere("nivel"):
        for c in "ab":
            print("nivel", c, nivel(c, sal), "objetos")
    if quiere("dibujos"):
        for c in "ab":
            print("dibujos", c, hoja_dibujos(c, sal))
    if quiere("caracteres"):
        for c in "ab":
            print("caracteres", c, caracteres(c, sal))
    if quiere("letras"):
        for c in "ab":
            print("letras", c, letras(c, sal))
    if quiere("laberinto"):
        print("laberinto", laberinto(sal))
    if quiere("final"):
        print("final_p2", final_p2(sal))


if __name__ == "__main__":
    main()
