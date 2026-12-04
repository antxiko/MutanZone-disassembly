# Mutan Zone (Opera Soft, 1989) - desensamblado comentado

*(Also [in English](README.md).)*

Las dos caras de la cinta de *Mutan Zone* para MSX desmontadas: el cargador, las dos pantallas de carga y las dos
partes del juego, comentadas y rehechas byte a byte. La web esta en **https://antxiko.github.io/MutanZone-disassembly/es/**.

- El 100 % de los 111.109 bytes explicado (27.595 de codigo, 83.514 de datos), el 42,0 % del listado comentado y
  ninguna rutina por debajo del 10 %.
- `make verify` rehace las dos cintas identicas a las originales (sha256).
- La musica, las imagenes y el ritmo del juego cotejados con openMSX; los dibujos, pantallas y niveles con lo que
  pinta el propio codigo del juego.

Hacen falta las cintas propias (`mutanzone_a.tsx`, `mutanzone_b.tsx`, de la base de datos de Araubi), `make`, `pasmo`
y Python 3 (con numpy, Pillow y lameenc para las imagenes y la musica). Ver [AVISO-LEGAL.md](AVISO-LEGAL.md).
