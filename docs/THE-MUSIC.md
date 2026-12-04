# The music

The sound engine is the same in both parts: three channels of 25 bytes (0xA801, 0xA81A and 0xA833 in part 1) that go to the PSG in reverse order (channel 0 to voice C, 1 to B and 2 to A), an interpreter of 15 orders (note, volume, noise, two envelopes, calls, jumps and repeats: see [Under the hood](UNDER-THE-HOOD.html)) and one call per interrupt, 50 times a second. There is no music during the game: the three channels start with a script that only says "end" (0xA746) and the sound effects play, taking the first free channel.

All four are the tape's engine run in our emulator, without effects, and each one is checked against what openMSX records in the real game (a Philips VG-8020): **0 different frames** in all of them (`tests/test_musica.py`).

## Part 1: the title screen

It plays during the minigame and at the end of the part. Two voices (0xA543 and 0xA4AC); it lasts 38.4 s and starts again. Checked over 1,922 frames.

<audio controls src="musica/p1_presentacion.mp3"></audio>

## Part 1: after the minigame

One voice (0xA6CC), 5.9 s, until the game starts. Checked over 293 frames.

<audio controls src="musica/p1_tras_minijuego.mp3"></audio>

## Part 2: the title screen

It plays in the maze and at the end of the game. Three voices (0x9E59, 0x9E00 and 0x9DAA); it lasts 44.8 s and starts again. Checked over 2,241 frames.

<audio controls src="musica/p2_presentacion.mp3"></audio>

## Part 2: after the maze

One voice (0x9EF1), 2.7 s. Checked over 137 frames.

<audio controls src="musica/p2_tras_laberinto.mp3"></audio>
