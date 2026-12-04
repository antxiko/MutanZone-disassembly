# The levels

Each part is a single level of 8 x 512 blocks of 16 x 16 pixels: 8,192 x 128 pixels. The pictures are drawn from the data the way the game builds them (`columna_del_mapa`, 0x431B in part 1): each map byte is a block, each block is four 8 x 8 characters, and the characters are in the playfield colour (yellow on black, 0xB0 at 0x9F3F). On top, every object of the level list in its place, with its first sprite. What the game paints with its own code (the background of the first 256 pixels) matches the picture bit by bit (`tests/test_imagenes.py`).

| | Part 1 | Part 2 |
|---|---|---|
| Map | 0x57D7 (8 rows of 0x200) | 0x4E72 |
| Blocks | 256 at 0x67D7, and 117 more at 0x6BD7 for the columns with the variant bit set (0x6DAB: one bit per block) | 246 at 0x5E72, no variants |
| Characters | 256 at 0x856C | 210 at 0x76AF |
| Objects | 83 (0x7CB9: type, Y, X) | 68 (0x6EDB) |
| Checkpoints | 6 (0x7C1B) | 6 (0x7009) |

The X of the objects and of the background scroll is in half columns of 4 pixels: the background moves 4 pixels at a time by shifting the buffer half a byte with `rld`/`rrd` (0x4448), and the end is at 0x07C0.

## Part 1

Here in eight strips of 1,024 pixels, at real size; [the whole level in one picture](imagenes/nivel_p1.png).

![Part 1, strip 1](imagenes/nivel_p1_1.png)
![Part 1, strip 2](imagenes/nivel_p1_2.png)
![Part 1, strip 3](imagenes/nivel_p1_3.png)
![Part 1, strip 4](imagenes/nivel_p1_4.png)
![Part 1, strip 5](imagenes/nivel_p1_5.png)
![Part 1, strip 6](imagenes/nivel_p1_6.png)
![Part 1, strip 7](imagenes/nivel_p1_7.png)
![Part 1, strip 8](imagenes/nivel_p1_8.png)

## Part 2

[The whole level in one picture](imagenes/nivel_p2.png).

![Part 2, strip 1](imagenes/nivel_p2_1.png)
![Part 2, strip 2](imagenes/nivel_p2_2.png)
![Part 2, strip 3](imagenes/nivel_p2_3.png)
![Part 2, strip 4](imagenes/nivel_p2_4.png)
![Part 2, strip 5](imagenes/nivel_p2_5.png)
![Part 2, strip 6](imagenes/nivel_p2_6.png)
![Part 2, strip 7](imagenes/nivel_p2_7.png)
![Part 2, strip 8](imagenes/nivel_p2_8.png)

## What covers

In part 1 there are 24 background areas (0x6FAB: Y, X, height and width) that are repainted **after** the objects (0x3EAA): columns and ledges that stay in front. The game has no layers: what is in front is background painted again on top. In part 2 the list is empty.
