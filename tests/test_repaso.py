#!/usr/bin/env python3
"""Los secretos de la web, comprobados ejecutando las cintas en tools/mz_run.py (tools/repaso.py)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
HAY = os.path.exists(os.path.join(RAIZ, "work", "mem_a.bin")) and os.path.exists(os.path.join(RAIZ, "work", "mem_b.bin"))


class Repaso(unittest.TestCase):
    def test_vidas_del_minijuego_llegan_a_la_partida(self):
        import repaso
        self.assertTrue(repaso.vidas_minijuego())

    def test_charly(self):
        import repaso
        self.assertTrue(repaso.charly())

    def test_egos(self):
        import repaso
        self.assertTrue(repaso.egos())

    def test_teclas_de_color(self):
        import repaso
        self.assertTrue(repaso.colores())

    def test_tab_como_enter(self):
        import repaso
        self.assertTrue(repaso.tab())

    def test_vidas_del_laberinto(self):
        import repaso
        self.assertTrue(repaso.p2_vida_laberinto())

    def test_seguir_desde_el_punto_de_control(self):
        import repaso
        self.assertTrue(repaso.continua())

    def test_trucos_parte_2(self):
        import repaso
        self.assertTrue(repaso.p2_trucos())


if __name__ == "__main__":
    unittest.main()
