#!/usr/bin/env python3
"""La musica del motor de la cinta (tools/musica.py, el motor aislado) contra lo que graba openMSX en el juego de
verdad (medidas/omsx_psg_*.txt, tools/omsx_psg.tcl), registro a registro y cuadro a cuadro."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
HAY = os.path.exists(os.path.join(RAIZ, "work", "mem_a.bin")) and os.path.exists(os.path.join(RAIZ, "work", "mem_b.bin"))


class Musica(unittest.TestCase):
    def test_las_cuatro_musicas_como_en_openmsx(self):
        import musica
        import coteja_psg as C
        for nombre, cara, gu, toca, cada, est, _ in musica.MUSICAS:
            c, vuelta = musica.cuadros_de(cara, gu, toca, cada, est)
            filas = [[dict(f).get(r, 0) for r in range(14)] for f in c]
            if "tras" in nombre:
                o = C.lee_omsx(os.path.join(RAIZ, "medidas", "omsx_psg_%s_ret.txt" % cara))
                clave = lambda f: [f[4], f[5], f[10]]          # noqa: E731  (el canal C: la musica de una voz)
                ini = [i for i in range(400, len(o) - 1) if clave(o[i]) == clave(filas[0])
                       and clave(o[i + 1]) == clave(filas[1])]
                self.assertTrue(ini, nombre)
                io, ie = ini[0], 0
            else:
                o = C.lee_omsx(os.path.join(RAIZ, "medidas", "omsx_psg_%s.txt" % cara))
                mus = cara == "a"                              # en la parte 1 los efectos al azar van por el canal A
                clave = lambda f, mus=mus: C.clave(f, mus)     # noqa: E731
                can = (1, 2) if mus else (0, 1, 2)
                io, ie = C.primero_con_sonido(o, can), C.primero_con_sonido(filas, can)
            k = min(len(o) - io, len(filas) - ie)
            self.assertGreater(k, 100, nombre)
            malos = [i for i in range(k) if clave(o[io + i]) != clave(filas[ie + i])]
            self.assertEqual(malos, [], nombre)


if __name__ == "__main__":
    unittest.main()
