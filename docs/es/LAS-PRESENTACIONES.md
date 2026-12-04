# Las presentaciones

Las dos partes empiezan con un minijuego, y los dos tienen consecuencias: **las vidas se ponen a 5 antes de la presentación** (0x0110) y la partida empieza con las que queden al salir de ella. Medido en el emulador (`tools/repaso.py`): tres partidas del minijuego de la parte 1 acaban con 3, 3 y 1 vidas, y las partidas empiezan con 3, 3 y 1.

## Parte 1: el minijuego de tiro

Con el letrero corriendo abajo, en una ventana de la zona de juego se mueve un punto de mira con las teclas de dirección (0x9422) y dispara con el espacio. Van apareciendo al azar unas cosas que se animan y desaparecen: si se les dispara con el punto de mira encima dan una vida (la misma rutina que la vida extra de la partida, 0x4BA4, hasta 15: el choque solo cuenta en el cuadro del disparo, cuando la ficha del punto de mira lleva la cuenta en 0xA891); si se les acaba la animación en la pantalla destellan con los colores de 0x9168 y quitan una (0x93FD), nunca por debajo de 1. Dura 120 segundos (el "TIEMPO" de arriba) o hasta pulsar ENTER (partida) o BS (demo).

![El minijuego de la parte 1: el punto de mira va a por lo que aparece](../imagenes/p1_minijuego.gif)

## Parte 2: el laberinto

La presentación de la cara B es un laberinto en 3D de 32 x 32 casillas (el mapa, un bit por casilla, está en 0x8E21): Q avanza, P gira a la derecha, O a la izquierda, y la brújula del marcador marca la dirección. En diez casillas (0x8CDE) hay una vida: **poniéndose encima y disparando se gana** (0x8A64), una vez cada una. Dura 240 segundos o hasta pulsar ENTER.

![El laberinto, dibujado desde 0x8E21: en rojo las diez vidas, en celeste la salida](../imagenes/laberinto.png)

El GIF va desde la salida a las dos primeras vidas por el camino más corto (calculado sobre el mismo mapa, `tools/laberinto.py`):

![El laberinto de la parte 2, cogiendo dos vidas](../imagenes/p2_laberinto.gif)

Medido en el emulador: con 5 vidas, coger dos da 7, volver a disparar en la misma no suma, y la partida empieza con 7.
