# Por dentro

## Rehacer las cintas

Hacen falta las dos caras en la raíz del repositorio como `mutanzone_a.tsx` y `mutanzone_b.tsx` (las de la base de datos de Araubi; el `Makefile` comprueba su sha256), `make`, `pasmo` y Python 3:

    make verify     # extrae los bloques, traza, genera los listados y rehace las dos cintas
    make sanity     # ni un byte sin explicar, ningún dato leído como código
    make test       # las pruebas, con el emulador propio

`make verify` ensambla los cinco listados y monta con ellos las dos cintas (`tools/monta_cintas.py`): salen **idénticas a las originales**, sha256 incluido.

| Módulo | Bytes | Código | Datos | Comentado |
|---|---|---|---|---|
| `src/cargador.asm` (0xBFFA, las dos caras) | 1.031 | 602 | 429 | 49,6 % |
| `src/pantalla_a.asm`, `pantalla_b.asm` (0xA000) | 2 x 6.144 | 0 | 12.288 | - |
| `src/p1.asm` (0x0100, la cara A) | 48.895 | 13.827 | 35.068 | 42,5 % |
| `src/p2.asm` (0x0100, la cara B) | 48.895 | 13.166 | 35.729 | 41,0 % |

Ninguna rutina queda por debajo del 10 % de comentarios. Los datos están todos con nombre: el banco de dibujos dibujo a dibujo, el mapa, los bloques, los guiones de música con sus envolventes, las tablas de objetos y la RAM (que en la cinta es relleno de 0xFF).

## La cinta

Bloques KCS normales del MSX en las dos caras: la cabecera y el BIN del cargador (`BLOAD"CAS:",R`, 0xC000-0xC400, arranca en 0xC000) y tres bloques sin cabecera que lee el cargador con TAPION/TAPIN (0xC1FB):

1. 0x1800 bytes a 0xA000: la pantalla de carga, que se pone enseguida en SCREEN 2 (0xC233).
2. 0x3F00 bytes a 0x8000, que se copian a 0x0100 con la RAM puesta en la página 0 (0xC211).
3. 0x7FFF bytes a 0x4000.

Antes, el cargador busca RAM en las páginas 1 y 0 probando las 16 ranuras con WRSLT/RDSLT (0xC034), deja en 0x001C un `jp 0xC05B` (su propio CALSLT, que pone la BIOS en la página 0 para cada llamada) y al acabar salta a 0x0103.

## El programa

- **El bucle** (0x013D): teclas (o las de la demo), trucos, colores, pausa, el visor y el reloj, y el cuadro del juego (0x3B5A): el manejador de cada objeto, el desplazamiento del fondo, repintar el fondo donde estaban los objetos (una lista de hasta 30 rectángulos sucios), pintar los objetos, repintar lo que tapa y volcar la zona de juego entera a la VRAM. Espera a 3 interrupciones por vuelta, pero en la demo cada vuelta tarda de media 9,4 (medido en openMSX).
- **Los objetos**: fichas de 16 bytes (de 0xA87D a 0xAB4D en la parte 1, el jugador la primera) con marcas, estado, cuentas, dx, dy, dibujo, tipo, Y y X de 16 bits. Cada tipo tiene un descriptor de 7 bytes (0x79BD) con su manejador de cada cuadro, el de arranque y su tabla de estados; los manejadores de estado comparten unas pocas rutinas (andar, saltar, volar, soltar grupos...) a las que les dan su animación en IY. Los objetos que salen de la pantalla se aparcan en una lista (0xAB5E) y vuelven a crearse al entrar.
- **Los choques** van por bloques: cada tramo de 128 puntos del nivel tiene su lista de rectángulos con su clase (suelo, techo, lados, mortal), en 0x8245.
- **La música**: un intérprete de 15 órdenes en tres canales, llamado en cada interrupción desde H.TIMI (0xA044).

| Orden | Qué hace | Orden | Qué hace |
|---|---|---|---|
| 0x00 | fin | 0x10 | envolvente de tono (velocidad, tabla) |
| 0x02 | llama a otro guion | 0x12 | salta |
| 0x04 | nota (periodo, duración) | 0x14 | vuelve del guion llamado |
| 0x06 | volumen | 0x16 | nada |
| 0x08 / 0x0A | ruido encendido / apagado | 0x18 | repite n veces |
| 0x0C | frecuencia del ruido | 0x1A | fin de la repetición |
| 0x0E | envolvente de volumen (velocidad, tabla) | 0x1C | fin de repetición y salto |

## Los cotejos

Nada de lo que enseña la web es una captura: el emulador propio (`tools/mz_run.py`) ejecuta el cargador real con la cinta y luego el juego, con las rutinas de la BIOS que usa hechas a mano, y todo se compara con lo que da el propio juego y con openMSX (un Philips VG-8020 europeo, a 50 Hz). Lo que graba openMSX está en `medidas/`.

- **Música**: los registros del PSG cuadro a cuadro, los de nuestro motor contra los de openMSX en el juego de verdad: 0 cuadros distintos en las cuatro músicas (1.922, 293, 2.241 y 137 cuadros).
- **Imágenes**: la VRAM entera de la demo en la vuelta 600 y de la partida de la parte 2 en las vueltas 100 y 300, **0 bytes distintos** de 16.384 (en la vuelta 300 de la demo difieren 2 bytes de la barra de tiempo, que depende de cuántas interrupciones van).
- **Ritmo**: nuestras rutinas de BIOS no gastaban tiempo y el juego corría un 14 % más deprisa. Con lo que cuesta cada llamada medido en openMSX (SNSMAT 1.882 ciclos, GTSTCK 2.094, GTTRIG 2.120, RDVRM 1.951, la parte de la BIOS de la interrupción 1.890) y 2 ciclos más por acceso al VDP, va un 1,2 % más deprisa: de la vuelta 300 a la 699 de la demo, 74,45 s contra 75,35. Los GIF van a ese ritmo.
- **Dibujos**: las imágenes salen de `tools/imagenes.py` y se comparan con lo que pinta el código del juego ejecutado: pantallas de carga, marcos, fondo del nivel, pantalla del final y cada dibujo de cada tipo de objeto, idénticos.

## Las herramientas

| Herramienta | Qué hace |
|---|---|
| `tools/tsx_parse.py`, `monta_cintas.py` | de la cinta a los bloques, y de los listados a la cinta |
| `tools/z80trace.py`, `mkasm.py`, `entradas.py` | el trazado (con las entradas sacadas de las tablas del juego) y los listados |
| `tools/anota.py`, `datos.py`, `variables.py` | las notas automáticas y los datos por su estructura |
| `tools/mz_run.py` | el emulador: el Z80, la BIOS justa, la cinta, el cuadro de 50 Hz |
| `tools/musica.py`, `psg.py`, `coteja_psg.py` | las músicas y su cotejo |
| `tools/gifs.py`, `imagenes.py`, `coteja_vram.py` | los GIF, las imágenes y su cotejo |
| `tools/repaso.py`, `laberinto.py` | las pruebas de los secretos; el laberinto y sus caminos |
| `tools/omsx_*.tcl` | las sondas de openMSX |
