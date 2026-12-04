# Los gráficos

Todo dibujado desde los bytes de la cinta con código propio (`tools/imagenes.py`) y cotejado con lo que deja el código del juego ejecutado en nuestro emulador: las pantallas de carga, los marcos, la pantalla del final y **todos los dibujos de todos los tipos de objeto** salen idénticos byte a byte (`tests/test_imagenes.py`).

La pantalla es SCREEN 2 con los nombres seguidos: el marco y el marcador son caracteres fijos, y la zona de juego (30 x 16 caracteres, de la columna 1 y la fila 4) es un búfer de 128 filas de 32 bytes en 0xB000 que se vuelca entero a los dibujos de la VRAM en cada cuadro (0x9B4F). No hay sprites: los objetos se pintan en ese búfer con su máscara.

## Las pantallas de carga

0x1800 bytes de dibujos, con los nombres seguidos y todo blanco sobre negro (el cargador, 0xC233). Las dos caras llevan la misma salvo 67 bytes.

![La pantalla de carga de la cara A](../imagenes/carga_a.png) ![La pantalla de carga de la cara B](../imagenes/carga_b.png)

## El marco y el marcador

Un mapa de 20 x 32 caracteres (0xBBCF en la parte 1, 0xB888 en la 2) con sus dibujos y colores, y el tercio de abajo entero (0x400 bytes de dibujos y 0x400 de colores). Están en la zona que luego es búfer y fichas de objetos: se pintan una vez al arrancar y esa memoria pasa a otra cosa.

![El marco de la parte 1](../imagenes/marco_p1.png) ![El marco de la parte 2](../imagenes/marco_p2.png)

## Los dibujos de los objetos

Cada tipo de objeto apunta a su tabla de dibujos (0x041B en la parte 1, 0x0466 en la 2). Cada dibujo es ancho (en bytes de 4 puntos) y alto, y luego un byte por cada 4 puntos: la mitad alta es el dibujo y la baja la máscara (0x401D). El bit 15 de la palabra de la tabla lo pinta girado, con la tabla de 0x46AC que da la vuelta a cada medio byte. Los compuestos son listas de piezas de 5 bytes (dy, dx, dx girado y el dibujo). En la parte 1, 63 tipos, 151 dibujos y 55 compuestos; en la 2, 48 tipos, 133 dibujos y 68 compuestos.

Cada fila de la hoja dice el tipo y quién lo usa: su rutina de arranque y la de cada cuadro.

[![Los dibujos de la parte 1](../imagenes/dibujos_p1.png)](../imagenes/dibujos_p1.png)

[![Los dibujos de la parte 2](../imagenes/dibujos_p2.png)](../imagenes/dibujos_p2.png)

## Los caracteres del fondo

Los de los bloques de los niveles: 256 en la parte 1 (0x856C) y 210 en la 2 (0x76AF).

![Los caracteres de la parte 1](../imagenes/caracteres_p1.png) ![Los caracteres de la parte 2](../imagenes/caracteres_p2.png)

## Las letras

Las cifras y letras de los textos: parte 1 en 0x97B5 y 0x9805, parte 2 en 0x8F6B y 0x8FBB.

![Las letras de la parte 1](../imagenes/letras_p1.png) ![Las letras de la parte 2](../imagenes/letras_p2.png)

## La pantalla del final

Un mapa de 16 x 30 caracteres (0x62BE) con sus dibujos (0x7D3F) y colores (0x804F): los dibujos van al búfer de la zona de juego y los colores, directos a la VRAM.

![La pantalla del final](../imagenes/final_p2.png)
