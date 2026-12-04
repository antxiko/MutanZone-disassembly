"""Lo que tiene que cumplir la web (docs/): las cifras de la portada son las de los listados, las dos lenguas tienen
las mismas paginas, todo lo que enlazan existe, no se nombra otro juego de la serie y estan las cuatro musicas, los
GIF y las imagenes."""
import glob
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(RAIZ, "docs")
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import contenido_web as C  # noqa: E402

MODULOS = ("cargador", "pantalla_a", "pantalla_b", "p1", "p2")
OTROS_JUEGOS = (
    "Tennis", "Pitfall", "Temptations", "Stardust", "Ale Hop", "Colt 36", "Antarctic", "Athletic Land",
    "Monkey Academy", "F-1 Spirit", "Pippols", "Time Pilot", "Frogger", "Super Cobra", "Billiards", "Mahjong",
    "Hyper Rally", "Nemesis", "Demonia", "Cabbage", "Hole in One", "Casio World Open", "3D Golf", "Konami",
    "Yie Ar Kung-Fu", "King's Valley", "Sky Jaguar", "Mopi Ranger", "War in Middle Earth", "Ping Pong", "Road Fighter",
    "Hyper Sports", "Hyper Olympic", "Goonies", "Knightmare", "Twin Bee", "Circus Charlie", "Comic Bakery",
    "Magical Tree", "King Kong", "Vampire Killer", "Q*bert", "Quarth", "Metal Gear", "Space Manbow", "Salamander",
    "Parodius", "Usas", "Galious", "Goemon", "Hinotori", "Shalom", "Rastan", "Dunk Shot", "Pennant", "Game Master",
    "Synthesizer", "Gryzor", "Majutsushi", "Pooyan", "Malaya", "Bosconian", "Alcazar", "Higemaru", "Golvellius",
    "Snatcher", "Lupin", "Elevator Action", "Nyancle", "Quinpl", "Nuclear Bowls",
)


def lee(ruta):
    with open(ruta, encoding="utf-8") as f:
        return f.read()


def paginas():
    return glob.glob(os.path.join(DOCS, "*.md")) + glob.glob(os.path.join(DOCS, "es", "*.md"))


class TestWeb(unittest.TestCase):
    def test_las_cifras_de_la_portada_son_las_de_los_listados(self):
        n = c = etiquetas = 0
        for m in MODULOS:
            for ln in open(os.path.join(RAIZ, "src", m + ".asm"), encoding="utf-8"):
                if re.match(r"^[A-Za-z_][A-Za-z_0-9]*:", ln):
                    etiquetas += 1
                r = re.match(r"^\t.*;([0-9a-f]{4})(.*)$", ln)
                if r and not ln.startswith("\tdef"):
                    n += 1
                    c += ";" in r.group(2)
        self.assertEqual((n, c, etiquetas), (C.INSTRUCCIONES, C.COMENTARIOS, C.RUTINAS))

    def test_codigo_y_datos_suman_las_dos_caras(self):
        self.assertEqual(C.CODIGO + C.DATOS, 1031 + 2 * 6144 + 2 * 48895)
        traza = os.path.join(RAIZ, "work", "p1.trace.json")
        if not os.path.exists(traza):
            self.skipTest("sin trazado (make trazado)")
        cod = 0
        for m in MODULOS:
            for k, a, b in json.load(open(os.path.join(RAIZ, "work", m + ".trace.json")))["blocks"]:
                if k == "c":
                    cod += b - a
        self.assertEqual(cod, C.CODIGO)

    def test_las_dos_lenguas_tienen_las_mismas_paginas(self):
        en = glob.glob(os.path.join(DOCS, "*.md"))
        es = glob.glob(os.path.join(DOCS, "es", "*.md"))
        self.assertEqual(len(en), len(es))
        self.assertEqual(len(en), sum(len(b) for b in C.PAGINAS))
        for b in C.PAGINAS:
            for p in b:
                self.assertTrue(os.path.exists(os.path.join(DOCS, p[0].replace(".html", ".md"))), p[0])
                self.assertTrue(os.path.exists(os.path.join(DOCS, "es", p[1].replace(".html", ".md"))), p[1])

    def test_lo_enlazado_existe(self):
        for p in paginas():
            base = os.path.dirname(p)
            for r in re.findall(r"\]\(([^)#]+)\)|src=\"([^\"]+)\"", lee(p)):
                r = r[0] or r[1]
                if r.startswith("http"):
                    continue
                destino = os.path.normpath(os.path.join(base, r.replace(".html", ".md")))
                self.assertTrue(os.path.exists(destino), "%s -> %s" % (os.path.basename(p), r))

    def test_no_se_nombra_otro_juego_de_la_serie(self):
        for p in paginas() + [os.path.join(RAIZ, f) for f in ("README.md", "README.es.md", "LICENSE",
                                                              "AVISO-LEGAL.md", "LEGAL-NOTICE.md")]:
            t = lee(p)
            for j in OTROS_JUEGOS:
                self.assertNotIn(j, t, "%s nombra %s" % (p, j))

    def test_estan_las_musicas_los_gif_y_las_imagenes(self):
        for f in ("p1_presentacion", "p1_tras_minijuego", "p2_presentacion", "p2_tras_laberinto"):
            self.assertTrue(os.path.exists(os.path.join(DOCS, "musica", f + ".mp3")), f)
        for f in ("p1_demo", "p1_minijuego", "p2_laberinto", "p2_partida", "p1_final"):
            self.assertTrue(os.path.exists(os.path.join(DOCS, "imagenes", f + ".gif")), f)
        for f in ("carga_a", "carga_b", "marco_p1", "marco_p2", "nivel_p1", "nivel_p2", "dibujos_p1", "dibujos_p2",
                  "caracteres_p1", "caracteres_p2", "letras_p1", "letras_p2", "laberinto", "final_p2"):
            self.assertTrue(os.path.exists(os.path.join(DOCS, "imagenes", f + ".png")), f)


if __name__ == "__main__":
    unittest.main()
