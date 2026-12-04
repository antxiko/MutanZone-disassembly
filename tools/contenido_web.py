#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui.

Las cifras estan medidas sobre los cinco listados (cargador, las dos pantallas de carga y las dos partes): CODIGO y
DATOS con tools/presupuesto.py (suman los 111.109 bytes de las dos caras: 1.031 del cargador, 2 x 6.144 de las
pantallas y 2 x 48.895 de las partes), RUTINAS las etiquetas de los listados, INSTRUCCIONES y COMENTARIOS las lineas
de instruccion y las que llevan comentario. tests/test_web.py las vuelve a medir.
"""

NOMBRE = "Mutan Zone"
EMPRESA = "Opera Soft"
ANIO = 1989
REPOSITORIO = "https://github.com/antxiko/MutanZone-disassembly"

CODIGO = 27595
DATOS = 83514
RUTINAS = 2492
INSTRUCCIONES = 12959
COMENTARIOS = 5439


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


CIFRAS_EXTRA = {
    "es": [("2", "caras de cinta rehechas byte a byte"),
           ("4", "m&uacute;sicas id&eacute;nticas a openMSX"),
           ("547", "dibujos comprobados con la rutina del juego")],
    "en": [("2", "tape sides rebuilt byte by byte"),
           ("4", "songs identical to openMSX"),
           ("547", "sprites checked against the game's routine")],
}

PIE_LEGAL = {
    "es": "<em>Mutan Zone</em> lo public&oacute; Opera Soft para MSX en 1989, en una cinta de dos caras. Todos los "
          "derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y "
          "documentaci&oacute;n, y la cinta no se distribuye.",
    "en": "<em>Mutan Zone</em> was published by Opera Soft for the MSX in 1989, on a two-sided tape. All rights in "
          "the game remain with their holders. This is preservation, study and documentation work, and the tape is "
          "not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Mutan Zone - desensamblado comentado de la cinta",
        claim="Un soldado contra los mutantes en la primera parte, y una aeromoto con misiles y bombas en la segunda: "
              "las dos caras de la cinta desmontadas y rehechas byte a byte. Los dos niveles enteros dibujados desde "
              "sus datos, los 547 dibujos de los objetos, las cuatro m&uacute;sicas id&eacute;nticas a openMSX, la "
              "demo que Opera grab&oacute; en la cinta en GIF, el minijuego de tiro y el laberinto en 3D de las "
              "presentaciones (que deciden con cu&aacute;ntas vidas se empieza) y dos trucos de teclado: "
              "<b>CHARLY</b> y <b>EGOS</b>.",
        ficha=["Opera Soft - <b>1989</b>", "Cinta de <b>dos caras</b>: una parte en cada una",
               "<b>MSX</b> (RAM en la p&aacute;gina 0)", "Volcado <b>940b5ea2...</b> / <b>008ff28a...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas del juego.</b> Las im&aacute;genes est&aacute;n dibujadas desde los "
              "bytes de la cinta y los GIF son la cinta <b>ejecutada por un emulador propio</b> "
              "(<code>tools/mz_run.py</code>, que corre el cargador de verdad); todo est&aacute; cotejado con lo que "
              "deja el c&oacute;digo del juego y con openMSX (ver Por dentro).",
    ),
    "en": dict(
        titulo="Mutan Zone - commented disassembly of the tape",
        claim="A soldier against the mutants in the first part, and a flying bike with missiles and bombs in the "
              "second: both sides of the tape taken apart and rebuilt byte by byte. Both levels drawn whole from their "
              "data, the 547 object sprites, the four songs identical to openMSX, the demo Opera recorded on the tape "
              "as a GIF, the shooting minigame and the 3D maze of the title screens (which decide how many lives you "
              "start with) and two keyboard cheats: <b>CHARLY</b> and <b>EGOS</b>.",
        ficha=["Opera Soft - <b>1989</b>", "<b>Two-sided</b> tape: one part on each side",
               "<b>MSX</b> (RAM in page 0)", "Dumps <b>940b5ea2...</b> / <b>008ff28a...</b>"],
        aviso="<b>There are no screenshots of the game here.</b> The pictures are drawn from the bytes of the tape and "
              "the GIFs are the tape <b>run by our own emulator</b> (<code>tools/mz_run.py</code>, which runs the real "
              "loader); everything is checked against what the game's own code leaves behind and against openMSX "
              "(see Under the hood).",
    ),
}

# Los tres bloques: el juego | curiosidades | por dentro.
PAGINAS = [
    [("THE-GAME.html", "EL-JUEGO.html", "The game", "El juego",
      "the two parts, how they are played, the demo and games in GIF, the endings",
      "las dos partes, c&oacute;mo se juegan, la demo y partidas en GIF, los finales"),
     ("THE-TITLE-SCREENS.html", "LAS-PRESENTACIONES.html", "The title screens", "Las presentaciones",
      "the shooting minigame and the 3D maze that hand out the lives",
      "el minijuego de tiro y el laberinto en 3D que reparten las vidas"),
     ("THE-LEVELS.html", "LOS-NIVELES.html", "The levels", "Los niveles",
      "both levels whole, with every object in its place", "los dos niveles enteros, con cada objeto en su sitio"),
     ("THE-MUSIC.html", "LA-MUSICA.html", "The music", "La m&uacute;sica",
      "the four songs, played by the tape's own engine", "las cuatro m&uacute;sicas, tocadas por el motor de la cinta"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "every text on the tape", "todos los textos de la cinta"),
     ("THE-GRAPHICS.html", "LOS-GRAFICOS.html", "The graphics", "Los gr&aacute;ficos",
      "loading screens, frame, every sprite with who uses it, characters, letters",
      "pantallas de carga, marco, todos los dibujos con qui&eacute;n los usa, caracteres, letras")],
    [("SECRETS.html", "SECRETOS.html", "Secrets", "Secretos",
      "CHARLY and EGOS, the lives of the title screens, colour keys, continuing with BS",
      "CHARLY y EGOS, las vidas de las presentaciones, las teclas de color, seguir con BS"),
     ("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "code nobody calls, part 1 inside part 2, MSX-DOS left on the tape",
      "c&oacute;digo que nadie llama, la parte 1 dentro de la 2, MSX-DOS en la cinta")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the tapes, the loader, the engine, the checks against openMSX, the tools",
      "rehacer las cintas, el cargador, el motor, los cotejos con openMSX, las herramientas")],
]

VIEJAS = {}

LOGOTIPO = "carga_a.png"

SOPORTE = {"es": ("La cinta", "cinta"), "en": ("The tape", "tape")}
