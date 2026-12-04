#!/usr/bin/env python3
"""Las imagenes de tools/imagenes.py (dibujadas desde los datos con codigo propio) contra lo que deja el codigo del
juego ejecutado en tools/mz_run.py: la VRAM o el bufer de la zona de juego, byte a byte."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
HAY = os.path.exists(os.path.join(RAIZ, "work", "mem_a.bin")) and os.path.exists(os.path.join(RAIZ, "work", "mem_b.bin"))


def tablas(v):
    """Dibujos, nombres y colores (sin la tabla de atributos de sprites, 0x1B00: CLRSPR deja ahi los sprites ocultos,
    que no salen en ninguna imagen)."""
    return bytes(v[0:0x1B00]) + bytes(v[0x2000:0x3800])


def maquina(cara):
    from mz_run import MutanZone
    g = MutanZone(cara)
    g.carga()
    return g


class Imagenes(unittest.TestCase):
    def test_pantallas_de_carga(self):
        import imagenes
        for c in "ab":
            g = maquina(c)                          # el cargador acaba de poner la pantalla
            v = imagenes.vram_carga(c)
            self.assertEqual(tablas(g.vdp.vram), tablas(v), c)

    def test_marco(self):
        import imagenes
        from musica import llama
        for c, inicia in (("a", 0xA020), ("b", 0x9891)):
            g = maquina(c)
            llama(g, inicia)
            v = imagenes.vram_marco(c)
            self.assertEqual(tablas(g.vdp.vram), tablas(v), c)

    def test_fondo_del_nivel(self):
        import numpy as np
        import imagenes
        from musica import llama
        for c, inicia, llena, pinta, buf in (("a", 0xA020, 0x4387, 0x42E9, 0xB000), ("b", 0x9891, 0x42DE, 0x426E, 0xB000)):
            g = maquina(c)
            llama(g, inicia)
            llama(g, llena)                     # la tira de caracteres con el fondo en 0 (desplazamiento 0)
            llama(g, pinta)                     # y pintada en el bufer
            b = np.frombuffer(bytes(g.mem[buf:buf + 0x1000]), dtype=np.uint8).reshape(128, 32)
            bits = np.unpackbits(b, axis=1)
            mio = imagenes.nivel_bits(c)[:, :256]
            self.assertEqual(int((bits != mio).sum()), 0, c)

    def test_final_p2(self):
        import imagenes
        from musica import llama
        g = maquina("b")
        llama(g, 0x9891)                        # inicia
        llama(g, 0x89DE)                        # el mapa del final en el bufer
        llama(g, 0x979F)                        # sus colores
        llama(g, 0x9282)                        # el bufer a la VRAM
        m = imagenes.mem("b")
        v = imagenes.vram_marco("b")
        for fila in range(16):
            for col in range(30):
                ch = m[0x62BE + fila * 30 + col]
                pat = 0x0408 + fila * 0x100 + col * 8
                v[pat:pat + 8] = m[0x7D3F + 8 * ch:0x7D3F + 8 * ch + 8] if ch else bytes(8)
                if ch:
                    cc = imagenes.w(m, 0x4463 + 2 * (0x10 + 8 * fila)) + (2 + 2 * col) // 2 * 8
                    v[0x2000 + cc:0x2008 + cc] = m[0x804F + 8 * ch:0x804F + 8 * ch + 8]
        self.assertEqual(tablas(g.vdp.vram), tablas(v))


if __name__ == "__main__":
    unittest.main()


class Dibujos(unittest.TestCase):
    def comprueba(self, cara, inicia, bandas, pinta_obj, ficha, tipos, ntipos, fin, sucios):
        import numpy as np
        import imagenes
        from dibujos import banco
        from musica import llama
        g = maquina(cara)
        llama(g, inicia)
        llama(g, bandas)
        m = imagenes.mem(cara)
        r = banco(m, tipos, ntipos, fin)
        malos, vistos = [], 0
        tablas_t = sorted(set(r["tipos"]))
        for tipo, t in enumerate(r["tipos"]):
            sig = min([x for x in tablas_t if x > t] + [fin])
            for k in range((sig - t) // 2):
                g.mem[0xB000:0xC000] = bytes(0x1000)
                g.mem[sucios] = 0                      # la lista de rectangulos sucios (30 como mucho) vacia
                g.mem[ficha:ficha + 16] = bytes(16)
                g.mem[ficha] = 0x80
                g.mem[ficha + 0x0A] = tipo
                g.mem[ficha + 0x0B] = 0x30             # Y
                g.mem[ficha + 0x0C] = 0x10             # X (medias columnas)
                g.mem[ficha + 0x09] = k                # el dibujo k del tipo
                g.mem[ficha + 0x06] = 1                # una pieza, si es compuesto con lista
                llama(g, pinta_obj, {"ix": ficha})
                buf = np.unpackbits(np.frombuffer(bytes(g.mem[0xB000:0xC000]), dtype=np.uint8).reshape(128, 32),
                                    axis=1)
                mio = np.zeros_like(buf)
                for dy, dx, px, ms in imagenes.monta(m, imagenes.w(m, t + 2 * k)):
                    y0, x0 = 0x30 + dy, 0x10 * 4 + dx
                    for y in range(px.shape[0]):
                        for x in range(px.shape[1]):
                            if 0 <= y0 + y < 128 and 0 <= x0 + x < 256 and ms[y, x] | px[y, x]:
                                mio[y0 + y, x0 + x] = px[y, x]
                vistos += 1
                if int((buf != mio).sum()):
                    malos.append((tipo, k, int((buf != mio).sum())))
        self.assertEqual(malos, [], "%s: %d tipos, distintos %s" % (cara, vistos, malos[:8]))

    def test_dibujos_p1(self):
        self.comprueba("a", 0xA020, 0x01A0, 0x3CD4, 0xA89D, 0x41B, 63, 0x06ED, 0x9F40)

    def test_dibujos_p2(self):
        self.comprueba("b", 0x9891, 0x01A6, 0x3BAC, 0xA305, 0x466, 48, 0x06B8, 0x6627)
