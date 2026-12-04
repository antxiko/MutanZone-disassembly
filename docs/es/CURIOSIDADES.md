# Curiosidades

## La parte 1 dentro de la parte 2

Las dos partes comparten el motor: 3.545 instrucciones casan en la misma secuencia (`tools/porta_notas.py`), el 56 % del código. Y la parte 2 arrastra rutinas de la parte 1 que **nunca llama**: andar (0x85F3), el salto largo (0x868A), dar la vuelta al chocar (0x86EE), perseguir (0x4B8D, 0x8738), caer de lado (0x8778), el letrero del final de la parte 1 (0x94A3), desenganchar la interrupción (0x9543) y nueve trozos más: 17 en total (`src/p2.entries`). Ningún código que se ejecute salta a ellas (las únicas palabras que coinciden caen en dibujos y en el mapa, o en otro de estos trozos), y en las partidas del emulador no se ejecutan.

## Código que nadie llama

- En el cargador: una segunda carga (0xC1C2) que no pone la pantalla y lee 16 KB en la página 1 en vez de 32 (no se sabe para qué: encajaría con una cinta con una parte más corta). Y un CALSLT completo para ranuras expandidas (0xC0AE) que el cargador no usa, porque se apaña con el suyo.
- En la parte 1: la rutina que devuelve a H.TIMI lo que tenía al arrancar (0x9EA4): el juego engancha su interrupción y no la suelta nunca. Y cuatro trozos más (0x47F4, 0x4EB2, 0x533B, 0x9C57).

## MSX-DOS en la cinta

El cargador ocupa 0xC000-0xC400, pero su código acaba en 0xC25B: lo demás es lo que había en la memoria del ordenador donde se grabó la cinta, y ahí se lee "AUTOEXEC BAT" y "COMMAND version 1.11": antes había estado el MSX-DOS.

## La memoria, aprovechada dos veces

- Los dibujos y colores del marco y del marcador viajan en la cinta en 0xAB0D-0xBE4E, la misma zona que luego son las fichas de objetos y el búfer de la zona de juego: se pintan una vez al arrancar y esa memoria pasa a ser otra cosa.
- En la parte 2, la lista de objetos aparcados empieza en 0x97B1, **encima del código de arranque** (copiar a la VRAM, poner la pantalla, dibujar el marco), que ya no hace falta, y sigue por un relleno de 0xFF hasta 0x9990.

## El juego vive en la página 0

El cargador pone RAM en las páginas 0 y 1 y copia allí el juego: la BIOS ya no está en su sitio. El juego llama a la BIOS por CALSLT (0x9B3D, con IX = la rutina) y pone su propia interrupción en 0x0038 (`jp 0x9EB1`), que a su vez llama a la KEYINT de la BIOS por CALSLT.

## Código que se escribe a sí mismo

El pintado de dibujos girados (0x404E) escribe cada byte del dibujo como desplazamiento de las dos instrucciones `(ix+d)` que vienen detrás: así lee la tabla de 0x46AC-0x47AB (cada byte con sus dos medios bytes dados la vuelta) con el propio byte de índice, de -128 a +127 alrededor de 0x472C.

## 1988 en el final

El final del juego escribe MCMLXXXVIII, 1988 en números romanos; la cinta salió en 1989.
