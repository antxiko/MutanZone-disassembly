# Curiosities

## Part 1 inside part 2

The two parts share the engine: 3,545 instructions match in the same sequence (`tools/porta_notas.py`), 56 % of the code. And part 2 carries part 1 routines it **never calls**: walking (0x85F3), the long jump (0x868A), turning round on hitting something (0x86EE), chasing (0x4B8D, 0x8738), falling sideways (0x8778), the part 1 ending banner (0x94A3), unhooking the interrupt (0x9543) and nine more pieces: 17 in all (`src/p2.entries`). No code that runs jumps to them (the only words that match fall in sprites and in the map, or in another of these pieces), and they never run in the emulator's games.

## Code nobody calls

- In the loader: a second load (0xC1C2) that does not show the screen and reads 16 KB into page 1 instead of 32 (what for is unknown: it would fit a tape with a shorter part). And a full CALSLT for expanded slots (0xC0AE) that the loader does not use, because it manages with its own.
- In part 1: the routine that gives back to H.TIMI what it held at start-up (0x9EA4): the game hooks its interrupt and never lets it go. And four more pieces (0x47F4, 0x4EB2, 0x533B, 0x9C57).

## MSX-DOS on the tape

The loader takes 0xC000-0xC400, but its code ends at 0xC25B: the rest is whatever was in the memory of the computer where the tape was recorded, and there you can read "AUTOEXEC BAT" and "COMMAND version 1.11": MSX-DOS had been there before.

## Memory used twice

- The frame and scoreboard patterns and colours travel on the tape at 0xAB0D-0xBE4E, the same area that later holds the object slots and the playfield buffer: they are painted once at start-up and that memory becomes something else.
- In part 2, the list of parked objects starts at 0x97B1, **on top of the start-up code** (copying to the VRAM, setting up the screen, drawing the frame), which is no longer needed, and continues over 0xFF filler up to 0x9990.

## The game lives in page 0

The loader puts RAM in pages 0 and 1 and copies the game there: the BIOS is no longer in its place. The game calls the BIOS through CALSLT (0x9B3D, with IX = the routine) and puts its own interrupt at 0x0038 (`jp 0x9EB1`), which in turn calls the BIOS KEYINT through CALSLT.

## Code that writes itself

The painting of flipped sprites (0x404E) writes each sprite byte as the displacement of the two `(ix+d)` instructions that follow: that way it reads the table at 0x46AC-0x47AB (every byte with its two half bytes reversed) with the byte itself as index, from -128 to +127 around 0x472C.

## 1988 at the end

The ending of the game writes MCMLXXXVIII, 1988 in Roman numerals; the tape came out in 1989.
