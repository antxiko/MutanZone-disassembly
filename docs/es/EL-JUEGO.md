# El juego

*Mutan Zone* (Opera Soft, 1989) viene en una cinta de dos caras, y cada cara es una parte del juego: en la cara A se va a pie, en la cara B en aeromoto. Las dos llevan el mismo cargador y una pantalla de carga casi igual (ver [Los gráficos](LOS-GRAFICOS.html)).

## Parte 1: a pie

Un soldado cruza de izquierda a derecha un nivel de 8.192 puntos de ancho (ver [Los niveles](LOS-NIVELES.html)) lleno de mutantes, rocas que caen, cosas que saltan y generadores que sueltan enemigos en grupo. Las teclas, tal como las escribe el propio letrero de la presentación:

| Tecla | Qué hace |
|---|---|
| Q / A / O / P | arriba (saltar), abajo (agacharse), izquierda, derecha; también los cursores y los dos mandos |
| ESPACIO | disparo, en seis direcciones según lo pulsado (tabla 0x7F5B) |
| ENTER o TAB | la maza |
| BS | abandonar la partida |
| STOP | parada (hasta volver a pulsarla) |

El soldado se agacha (la caja de choque baja de 32 a 14 puntos de alto, 0x3806), se cuelga de los bordes de los bloques al chocar con ellos casi a su altura y sube a pulso (estados 8 y 6, 0x3783 y 0x37B8). Empieza con **5 vidas** (o las que deje la presentación: ver [Las presentaciones](LAS-PRESENTACIONES.html)), y hay un objeto que da una más, hasta 15 (0x4BA4).

La barra del marcador es el tiempo: pierde un segmento cada 50 cuadros, un segundo (0x03AF); al vaciarse los 20 segmentos baja la cifra de al lado (de 9 a 0) y se rellena. Hay un objeto que la deja llena (0x4D5C). La ventanita del centro del marcador es un **visor**: copia un trozo de 20 x 4 caracteres de la zona de juego y recorre un camino en zigzag; si encuentra al soldado, va a su fila y suelta allí un objeto (0x0318, 0x54F9).

El nivel tiene **seis puntos de control** (tabla 0x7C1B). Al morir se vuelve al último y, al acabarse las vidas, si se ha llegado a alguno sale una cuenta de 9 a 0: pulsando BS antes de que acabe se vuelve a la presentación sin perder el punto, y la partida siguiente empieza en él, con las vidas de una partida nueva (0x02D5; comprobado en el emulador).

La partida de la demo es una de verdad que Opera grabó en la cinta: 806 parejas de (cuadros, teclas) en 0x714F que el juego va leyendo como si fueran el teclado (0x70E5). Sale pulsando BS en la presentación:

![La demo de la parte 1, al ritmo del MSX](../imagenes/p1_demo.gif)

Al final del nivel hay un objeto que, al tocarlo, acaba la parte (0x4D7D): la zona de juego se queda con el fondo y por ella corre el letrero "AEROMOTO M 6147 IX LOCALIZADA. PRÓXIMO OBJETIVO: DESTRUIR JEFE MUTANTE Y LOCALIZAR CIENTÍFICOS", hasta pulsar BS. El GIF llama a esa rutina en plena partida, sin recorrer el nivel:

![El final de la parte 1](../imagenes/p1_final.gif)

## Parte 2: en aeromoto

En la cara B el soldado va en una aeromoto que vuela con inercia: la velocidad horizontal va de -3 a 3 y la vertical de -4 a 4, y frena sola al soltar las teclas (0x367D). Las teclas cambian:

| Tecla | Qué hace |
|---|---|
| Q / O / P | subir, izquierda, derecha |
| ESPACIO | misiles (cuatro a la vez como mucho, fichas de 0xA465) |
| A | bombas (dos a la vez, fichas de 0xA4A5), que caen con la velocidad de la moto |
| BS | comenzar |
| STOP | parada |

Chocar contra una pared **a toda velocidad** estrella la moto y el piloto sale despedido; a menos velocidad solo rebota (0x37BB). Por el nivel hay interruptores que se encienden con una bomba y puertas que se abren cuando están encendidos todos los suyos (tablas 0x7161 y 0x7181).

![La aeromoto, al ritmo del MSX](../imagenes/p2_partida.gif)

El final del juego (0x6DAC) funde la zona de juego a negro, pinta una pantalla propia con la aeromoto y escribe "OPERA SOFT" y "MCMLXXXVIII", el año en números romanos: 1988, aunque la cinta salió en 1989. Vuelve a empezar con BS.

![La pantalla del final, dibujada desde sus datos](../imagenes/final_p2.png)
