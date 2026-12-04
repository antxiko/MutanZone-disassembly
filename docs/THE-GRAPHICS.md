# The graphics

Everything drawn from the bytes of the tape with our own code (`tools/imagenes.py`) and checked against what the game's own code leaves when run in our emulator: the loading screens, the frames, the ending screen and **every sprite of every object type** come out identical byte by byte (`tests/test_imagenes.py`).

The screen is SCREEN 2 with sequential names: the frame and the scoreboard are fixed characters, and the playfield (30 x 16 characters, from column 1 and row 4) is a buffer of 128 rows of 32 bytes at 0xB000 copied whole to the VRAM patterns every frame (0x9B4F). There are no hardware sprites: the objects are painted into that buffer with their mask.

## The loading screens

0x1800 bytes of patterns, with sequential names and everything white on black (the loader, 0xC233). Both sides carry the same one except for 67 bytes.

![The side A loading screen](imagenes/carga_a.png) ![The side B loading screen](imagenes/carga_b.png)

## The frame and the scoreboard

A map of 20 x 32 characters (0xBBCF in part 1, 0xB888 in part 2) with their patterns and colours, and the whole bottom third (0x400 bytes of patterns and 0x400 of colours). They live in the area that later becomes buffer and object slots: they are painted once at start-up and that memory becomes something else.

![The part 1 frame](imagenes/marco_p1.png) ![The part 2 frame](imagenes/marco_p2.png)

## The object sprites

Each object type points to its sprite table (0x041B in part 1, 0x0466 in part 2). Each sprite is width (in bytes of 4 pixels) and height, and then one byte for every 4 pixels: the high half is the picture and the low half the mask (0x401D). Bit 15 of the table word paints it flipped, with the table at 0x46AC that reverses each half byte. Composites are lists of 5-byte pieces (dy, dx, flipped dx and the sprite). In part 1, 63 types, 151 sprites and 55 composites; in part 2, 48 types, 133 sprites and 68 composites.

Each row of the sheet gives the type and who uses it: its start-up routine and its every-frame routine.

[![The part 1 sprites](imagenes/dibujos_p1.png)](imagenes/dibujos_p1.png)

[![The part 2 sprites](imagenes/dibujos_p2.png)](imagenes/dibujos_p2.png)

## The background characters

Those of the level blocks: 256 in part 1 (0x856C) and 210 in part 2 (0x76AF).

![The part 1 characters](imagenes/caracteres_p1.png) ![The part 2 characters](imagenes/caracteres_p2.png)

## The letters

The digits and letters of the texts: part 1 at 0x97B5 and 0x9805, part 2 at 0x8F6B and 0x8FBB.

![The part 1 letters](imagenes/letras_p1.png) ![The part 2 letters](imagenes/letras_p2.png)

## The ending screen

A map of 16 x 30 characters (0x62BE) with their patterns (0x7D3F) and colours (0x804F): the patterns go to the playfield buffer and the colours straight to the VRAM.

![The ending screen](imagenes/final_p2.png)
