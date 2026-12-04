# Under the hood

## Rebuilding the tapes

You need both sides in the root of the repository as `mutanzone_a.tsx` and `mutanzone_b.tsx` (those of Araubi's database; the `Makefile` checks their sha256), `make`, `pasmo` and Python 3:

    make verify     # extracts the blocks, traces, generates the listings and rebuilds both tapes
    make sanity     # not a byte unexplained, no data read as code
    make test       # the tests, with our own emulator

`make verify` assembles the five listings and builds both tapes with them (`tools/monta_cintas.py`): they come out **identical to the originals**, sha256 included.

| Module | Bytes | Code | Data | Commented |
|---|---|---|---|---|
| `src/cargador.asm` (0xBFFA, both sides) | 1,031 | 602 | 429 | 49.6% |
| `src/pantalla_a.asm`, `pantalla_b.asm` (0xA000) | 2 x 6,144 | 0 | 12,288 | - |
| `src/p1.asm` (0x0100, side A) | 48,895 | 13,827 | 35,068 | 42.5% |
| `src/p2.asm` (0x0100, side B) | 48,895 | 13,166 | 35,729 | 41.0% |

No routine stays below 10 % of comments. All the data is named: the sprite bank sprite by sprite, the map, the blocks, the music scripts with their envelopes, the object tables and the RAM (which on the tape is 0xFF filler).

## The tape

Plain MSX KCS blocks on both sides: the header and the BIN of the loader (`BLOAD"CAS:",R`, 0xC000-0xC400, starts at 0xC000) and three headerless blocks that the loader reads with TAPION/TAPIN (0xC1FB):

1. 0x1800 bytes to 0xA000: the loading screen, shown at once in SCREEN 2 (0xC233).
2. 0x3F00 bytes to 0x8000, copied to 0x0100 with RAM switched into page 0 (0xC211).
3. 0x7FFF bytes to 0x4000.

Before that, the loader looks for RAM in pages 1 and 0 by trying the 16 slots with WRSLT/RDSLT (0xC034), leaves a `jp 0xC05B` at 0x001C (its own CALSLT, which puts the BIOS in page 0 for each call) and when done jumps to 0x0103.

## The program

- **The loop** (0x013D): keys (or the demo's), cheats, colours, pause, the scanner and the clock, and the game frame (0x3B5A): every object's handler, the background scroll, repainting the background where the objects were (a list of up to 30 dirty rectangles), painting the objects, repainting what covers them and copying the whole playfield to the VRAM. It waits for 3 interrupts per turn, but in the demo each turn takes 9.4 on average (measured in openMSX).
- **The objects**: 16-byte slots (from 0xA87D to 0xAB4D in part 1, the player first) with flags, state, counters, dx, dy, sprite, type, Y and a 16-bit X. Each type has a 7-byte descriptor (0x79BD) with its every-frame handler, its start-up one and its state table; the state handlers share a few routines (walk, jump, fly, release groups...) to which they hand their animation in IY. Objects that leave the screen are parked in a list (0xAB5E) and created again when they come in.
- **Collisions** go by blocks: each 128-pixel stretch of the level has its list of rectangles with their class (floor, ceiling, sides, deadly), at 0x8245.
- **The music**: a 15-order interpreter on three channels, called on every interrupt from H.TIMI (0xA044).

| Order | What it does | Order | What it does |
|---|---|---|---|
| 0x00 | end | 0x10 | pitch envelope (speed, table) |
| 0x02 | call another script | 0x12 | jump |
| 0x04 | note (period, duration) | 0x14 | return from the called script |
| 0x06 | volume | 0x16 | nothing |
| 0x08 / 0x0A | noise on / off | 0x18 | repeat n times |
| 0x0C | noise frequency | 0x1A | end of repeat |
| 0x0E | volume envelope (speed, table) | 0x1C | end of repeat and jump |

## The checks

Nothing the web shows is a screenshot: our own emulator (`tools/mz_run.py`) runs the real loader with the tape and then the game, with the BIOS routines it uses written by hand, and everything is compared with what the game itself gives and with openMSX (a European Philips VG-8020, at 50 Hz). What openMSX records is in `medidas/`.

- **Music**: the PSG registers frame by frame, our engine against openMSX in the real game: 0 different frames in the four songs (1,922, 293, 2,241 and 137 frames).
- **Pictures**: the whole VRAM of the demo at turn 600 and of the part 2 game at turns 100 and 300, **0 different bytes** out of 16,384 (at turn 300 of the demo 2 bytes of the time bar differ, which depends on how many interrupts have gone by).
- **Pace**: our BIOS routines took no time and the game ran 14 % too fast. With the cost of each call measured in openMSX (SNSMAT 1,882 cycles, GTSTCK 2,094, GTTRIG 2,120, RDVRM 1,951, the BIOS part of the interrupt 1,890) and 2 more cycles per VDP access, it runs 1.2 % fast: from turn 300 to 699 of the demo, 74.45 s against 75.35. The GIFs go at that pace.
- **Sprites**: the pictures come from `tools/imagenes.py` and are compared with what the game's code paints when run: loading screens, frames, level background, ending screen and every sprite of every object type, identical.

## The tools

| Tool | What it does |
|---|---|
| `tools/tsx_parse.py`, `monta_cintas.py` | from the tape to the blocks, and from the listings to the tape |
| `tools/z80trace.py`, `mkasm.py`, `entradas.py` | the trace (with the entry points taken from the game's tables) and the listings |
| `tools/anota.py`, `datos.py`, `variables.py` | the automatic notes and the data by its structure |
| `tools/mz_run.py` | the emulator: the Z80, the BIOS it needs, the tape, the 50 Hz frame |
| `tools/musica.py`, `psg.py`, `coteja_psg.py` | the songs and their check |
| `tools/gifs.py`, `imagenes.py`, `coteja_vram.py` | the GIFs, the pictures and their check |
| `tools/repaso.py`, `laberinto.py` | the tests of the secrets; the maze and its paths |
| `tools/omsx_*.tcl` | the openMSX probes |
