# Los niveles

Cada parte es un solo nivel de 8 x 512 bloques de 16 x 16 puntos: 8.192 x 128 puntos. Las imágenes están dibujadas desde los datos como los arma el juego (`columna_del_mapa`, 0x431B en la parte 1): cada byte del mapa es un bloque, cada bloque son cuatro caracteres de 8 x 8, y los caracteres van en el color de la zona de juego (amarillo sobre negro, 0xB0 en 0x9F3F). Encima, cada objeto de la lista del nivel en su sitio, con su primer dibujo. Lo que el juego pinta con su propio código (el fondo de los primeros 256 puntos) coincide bit a bit con la imagen (`tests/test_imagenes.py`).

| | Parte 1 | Parte 2 |
|---|---|---|
| Mapa | 0x57D7 (8 filas de 0x200) | 0x4E72 |
| Bloques | 256 en 0x67D7, y 117 más en 0x6BD7 para las columnas con la variante puesta (0x6DAB: un bit por bloque) | 246 en 0x5E72, sin variantes |
| Caracteres | 256 en 0x856C | 210 en 0x76AF |
| Objetos | 83 (0x7CB9: tipo, Y, X) | 68 (0x6EDB) |
| Puntos de control | 6 (0x7C1B) | 6 (0x7009) |

La X de los objetos y del desplazamiento del fondo va en medias columnas de 4 puntos: el fondo avanza de 4 en 4 puntos corriendo el búfer medio byte con `rld`/`rrd` (0x4448), y el final está en 0x07C0.

## Parte 1

Aquí en ocho tiras de 1.024 puntos, a tamaño real; [el nivel entero en una imagen](../imagenes/nivel_p1.png).

![Parte 1, tira 1](../imagenes/nivel_p1_1.png)
![Parte 1, tira 2](../imagenes/nivel_p1_2.png)
![Parte 1, tira 3](../imagenes/nivel_p1_3.png)
![Parte 1, tira 4](../imagenes/nivel_p1_4.png)
![Parte 1, tira 5](../imagenes/nivel_p1_5.png)
![Parte 1, tira 6](../imagenes/nivel_p1_6.png)
![Parte 1, tira 7](../imagenes/nivel_p1_7.png)
![Parte 1, tira 8](../imagenes/nivel_p1_8.png)

## Parte 2

[El nivel entero en una imagen](../imagenes/nivel_p2.png).

![Parte 2, tira 1](../imagenes/nivel_p2_1.png)
![Parte 2, tira 2](../imagenes/nivel_p2_2.png)
![Parte 2, tira 3](../imagenes/nivel_p2_3.png)
![Parte 2, tira 4](../imagenes/nivel_p2_4.png)
![Parte 2, tira 5](../imagenes/nivel_p2_5.png)
![Parte 2, tira 6](../imagenes/nivel_p2_6.png)
![Parte 2, tira 7](../imagenes/nivel_p2_7.png)
![Parte 2, tira 8](../imagenes/nivel_p2_8.png)

## Lo que tapa

En la parte 1 hay 24 zonas del fondo (0x6FAB: Y, X, alto y ancho) que se repintan **después** de los objetos (0x3EAA): son columnas y salientes que quedan por delante. El juego no tiene planos: lo de delante es fondo pintado otra vez encima. En la parte 2 la lista está vacía.
