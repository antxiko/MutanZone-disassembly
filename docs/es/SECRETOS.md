# Secretos

Todo lo de esta página está comprobado ejecutando la cinta en nuestro emulador (`tools/repaso.py`, `tests/test_repaso.py`).

## CHARLY: vidas infinitas

Pulsando a la vez **C, H, A, R, L e Y** en la presentación (tabla de teclas 0x822F en la parte 1, 0x72BA en la 2), 0xA7AC pasa de 1 a 0 (0x9C5A). Es lo que se resta a las vidas en cada muerte (0x3A2D), así que **morir ya no quita vidas**. Medido: cinco muertes seguidas y las vidas siguen en 5.

## EGOS: los enemigos no matan

Pulsando a la vez **E, G, O y S** durante la partida (tabla 0x823C; 0x72C7 en la parte 2), 0xA7A9 pasa a 0xFF (0x9C68). Es la marca de "ya tocado" que el choque con un enemigo pone al matar al jugador (0x4C48), y con ella puesta el choque no hace nada. Medido: 278 choques con enemigos y ninguna muerte por ellos. Morir de otra forma (al vacío, en un bloque mortal) la quita al reaparecer (0x3A3A), y hay que volver a pulsarla.

## Las vidas de las presentaciones

La partida empieza con las vidas que deja la presentación (ver [Las presentaciones](LAS-PRESENTACIONES.html)): en la parte 1 se ganan disparando a lo que aparece en el minijuego (hasta 15) y se pierden dejándolo escapar; en la parte 2, el laberinto esconde **diez vidas** (0x8CDE), y se ganan poniéndose encima y disparando. Medido: 5 vidas, dos cogidas, la partida empieza con 7.

## Las teclas de color

Durante la partida, las teclas **1 a 9** cambian el color de los dibujos de la zona de juego (0x9ED5: la tabla de 0x9F23, del negro al blanco), y con el **0** pulsado a la vez cambian el color del fondo. Medido: las teclas 1 a 9 dan 0x10, 0x30, 0x50, 0x70, 0x80, 0x90, 0xB0, 0xE0 y 0xF0.

## TAB hace de ENTER

La lectura de teclas trata TAB como ENTER (0x9BEA): empieza la partida en la presentación y lanza la maza en la parte 1. El letrero lo dice ("TAB MAZA"). Medido: TAB en la presentación empieza la partida.

## Seguir desde el punto de control

Al acabarse las vidas, si se ha llegado a algún punto de control sale una cuenta de 9 a 0 en el marcador; pulsando BS antes de que acabe, la siguiente partida empieza en ese punto (0x02D5). Medido poniendo a mano el punto 2: tras la cuenta y BS, la partida empieza con el fondo en 0x021E, el del punto 2.
