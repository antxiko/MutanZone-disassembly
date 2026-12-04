#!/usr/bin/env python3
"""Las comprobaciones del desensamblado de Mutan Zone.

Necesitan las dos cintas en la raiz (mutanzone_a.tsx y mutanzone_b.tsx) y `make listados` hecho.
"""
import hashlib
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))

MODULOS = {"cargador": 0xBFFA, "pantalla_a": 0xA000, "pantalla_b": 0xA000, "p1": 0x0100, "p2": 0x0100}
HAY_CINTA = os.path.exists(os.path.join(RAIZ, "mutanzone_a.tsx")) and os.path.exists(os.path.join(RAIZ, "mutanzone_b.tsx"))


def py(*args):
    return subprocess.run([sys.executable] + list(args), cwd=RAIZ, capture_output=True, text=True)


class Reensamblado(unittest.TestCase):
    def test_cada_listado_da_su_binario(self):
        for m in MODULOS:
            out = os.path.join(RAIZ, "work", "_test_%s.bin" % m)
            r = subprocess.run(["pasmo", "--bin", os.path.join(RAIZ, "src", m + ".asm"), out], capture_output=True)
            self.assertEqual(r.returncode, 0, m)
            self.assertEqual(open(out, "rb").read(), open(os.path.join(RAIZ, "work", m + ".raw"), "rb").read(), m)

    def test_las_dos_cintas_salen_identicas(self):
        for m in MODULOS:
            out = os.path.join(RAIZ, "work", m + ".bin")
            subprocess.run(["pasmo", "--bin", os.path.join(RAIZ, "src", m + ".asm"), out], capture_output=True)
        r = py("tools/monta_cintas.py")
        self.assertEqual(r.returncode, 0, r.stdout)
        self.assertEqual(r.stdout.count("IDENTICA"), 2)

    def test_el_cargador_es_el_mismo_en_las_dos_caras(self):
        a = open(os.path.join(RAIZ, "extracted", "a", "block05.raw"), "rb").read()
        b = open(os.path.join(RAIZ, "extracted", "b", "block05.raw"), "rb").read()
        self.assertEqual(a, b)


class Explicado(unittest.TestCase):
    def test_ni_un_byte_sin_explicar(self):
        r = py("tools/presupuesto.py", "work", "src")
        self.assertEqual(r.returncode, 0, r.stdout)

    def test_ningun_dato_como_codigo(self):
        r = py("tools/check_datos_como_codigo.py", "work", "src")
        self.assertEqual(r.returncode, 0, r.stdout)

    def test_densidad_y_cero_flojas(self):
        for m in ("cargador", "p1", "p2"):
            r = py("tools/densidad.py", os.path.join("src", m + ".asm"))
            flojas = int(re.search(r"---- (\d+) rutinas por debajo", r.stdout).group(1))
            dens = float(re.search(r"comentarios, ([\d.]+) %", r.stdout).group(1))
            self.assertEqual(flojas, 0, m)
            self.assertGreaterEqual(dens, 40.0, m)

    def test_comentarios_en_su_sitio(self):
        for m in ("cargador", "p1", "p2"):
            r = py("tools/valida_c.py", os.path.join("src", m + ".asm"), os.path.join("src", m + ".notes"))
            self.assertIn("0 fuera de sitio, 0 repetidos", r.stdout, m)

    def test_lo_ejecutado_esta_trazado(self):
        import glob
        for m, cara in (("p1", "a"), ("p2", "b")):
            cob = sorted(glob.glob(os.path.join(RAIZ, "work", "cob_%s[0-9].json" % cara)))
            if not cob:
                self.skipTest("sin partidas de tools/cobertura.py")
            r = py("tools/semillas.py", os.path.join("work", m + ".trace.json"), *cob)
            self.assertIn("ejecutadas fuera del trazado: 0", r.stdout, m)


class Emulador(unittest.TestCase):
    def test_el_cargador_deja_la_memoria_de_la_cinta(self):
        from mz_run import MutanZone
        for cara in "ab":
            g = MutanZone(cara)
            g.carga()
            mem = open(os.path.join(RAIZ, "work", "mem_%s.bin" % cara), "rb").read()
            self.assertEqual(bytes(g.mem[0x0100:0xBFFF]), mem[0x0100:0xBFFF], cara)
            self.assertEqual(g.pc, 0x0103)

    def test_las_dos_partes_corren(self):
        from mz_run import MutanZone
        for cara in "ab":
            g = MutanZone(cara)
            g.carga()
            g.cuadros(200)
            self.assertIn(0x0038, g.bios_usadas, cara)      # la interrupcion llega a la KEYINT


if __name__ == "__main__":
    unittest.main()
