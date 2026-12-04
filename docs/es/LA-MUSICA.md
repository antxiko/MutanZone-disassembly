# La música

El motor de sonido es el mismo en las dos partes: tres canales de 25 bytes (0xA801, 0xA81A y 0xA833 en la parte 1) que van al PSG en orden inverso (canal 0 a la voz C, el 1 a la B y el 2 a la A), un intérprete de 15 órdenes (nota, volumen, ruido, dos envolventes, llamadas, saltos y repeticiones: ver [Por dentro](POR-DENTRO.html)) y una llamada por interrupción, 50 veces por segundo. Durante la partida no hay música: los tres canales arrancan con un guion que solo dice "fin" (0xA746) y suenan los efectos, que cogen el primer canal libre.

Las cuatro son el motor de la cinta ejecutado en nuestro emulador, sin efectos, y cada una está cotejada con lo que graba openMSX en el juego de verdad (un Philips VG-8020): **0 cuadros distintos** en todas (`tests/test_musica.py`).

## Parte 1: la presentación

Suena durante el minijuego y en el final de la parte. Dos voces (0xA543 y 0xA4AC); dura 38,4 s y vuelve a empezar. Cotejada durante 1.922 cuadros.

<audio controls src="../musica/p1_presentacion.mp3"></audio>

## Parte 1: después del minijuego

Una voz (0xA6CC), 5,9 s, hasta que empieza la partida. Cotejada durante 293 cuadros.

<audio controls src="../musica/p1_tras_minijuego.mp3"></audio>

## Parte 2: la presentación

Suena en el laberinto y en el final del juego. Tres voces (0x9E59, 0x9E00 y 0x9DAA); dura 44,8 s y vuelve a empezar. Cotejada durante 2.241 cuadros.

<audio controls src="../musica/p2_presentacion.mp3"></audio>

## Parte 2: después del laberinto

Una voz (0x9EF1), 2,7 s. Cotejada durante 137 cuadros.

<audio controls src="../musica/p2_tras_laberinto.mp3"></audio>
