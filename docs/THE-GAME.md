# The game

*Mutan Zone* (Opera Soft, 1989) comes on a two-sided tape, and each side is one part of the game: on side A you go on foot, on side B on a flying bike. Both carry the same loader and an almost identical loading screen (see [The graphics](THE-GRAPHICS.html)).

## Part 1: on foot

A soldier crosses from left to right a level 8,192 pixels wide (see [The levels](THE-LEVELS.html)) full of mutants, falling rocks, jumping things and generators that release enemies in groups. The keys, as the title screen's own banner writes them:

| Key | What it does |
|---|---|
| Q / A / O / P | up (jump), down (crouch), left, right; also the cursor keys and both joysticks |
| SPACE | fire, in six directions depending on what is pressed (table 0x7F5B) |
| ENTER or TAB | the mace |
| BS | quit the game |
| STOP | pause (until pressed again) |

The soldier crouches (his collision box goes from 32 to 14 pixels high, 0x3806), hangs from the edges of blocks when he hits them almost at their height and climbs up (states 8 and 6, 0x3783 and 0x37B8). He starts with **5 lives** (or whatever the title screen leaves: see [The title screens](THE-TITLE-SCREENS.html)), and one object gives an extra one, up to 15 (0x4BA4).

The bar on the scoreboard is the time: it loses a segment every 50 frames, one second (0x03AF); when its 20 segments are gone the digit next to it goes down (from 9 to 0) and the bar refills. One object fills it up (0x4D5C). The small window in the middle of the scoreboard is a **scanner**: it copies a 20 x 4 character piece of the playfield and follows a zigzag path; if it finds the soldier, it goes to his row and drops an object there (0x0318, 0x54F9).

The level has **six checkpoints** (table 0x7C1B). Dying sends you back to the last one and, when the lives run out, if you reached any a 9-to-0 countdown appears: pressing BS before it ends goes back to the title screen keeping the checkpoint, and the next game starts there, with the lives of a new game (0x02D5; checked in the emulator).

The demo is a real game Opera recorded on the tape: 806 pairs of (frames, keys) at 0x714F that the game reads as if they were the keyboard (0x70E5). It starts by pressing BS on the title screen:

![The demo of part 1, at the MSX's pace](imagenes/p1_demo.gif)

At the end of the level there is an object that ends the part when touched (0x4D7D): the playfield keeps the background and the banner "AEROMOTO M 6147 IX LOCALIZADA. PROXIMO OBJETIVO: DESTRUIR JEFE MUTANTE Y LOCALIZAR CIENTIFICOS" ("flying bike M 6147 IX located. Next objective: destroy the mutant boss and find the scientists") scrolls across it until BS is pressed. The GIF calls that routine in the middle of a game, without crossing the level:

![The end of part 1](imagenes/p1_final.gif)

## Part 2: on the flying bike

On side B the soldier rides a flying bike that moves with inertia: horizontal speed goes from -3 to 3 and vertical from -4 to 4, and it slows down by itself when the keys are released (0x367D). The keys change:

| Key | What it does |
|---|---|
| Q / O / P | up, left, right |
| SPACE | missiles (four at most at a time, slots at 0xA465) |
| A | bombs (two at a time, slots at 0xA4A5), which fall with the bike's speed |
| BS | start |
| STOP | pause |

Hitting a wall **at full speed** wrecks the bike and the rider is thrown off; at lower speed it just bounces (0x37BB). Along the level there are switches that are turned on with a bomb and doors that open when all their switches are on (tables 0x7161 and 0x7181).

![The flying bike, at the MSX's pace](imagenes/p2_partida.gif)

The ending of the game (0x6DAC) fades the playfield to black, draws its own screen with the bike and writes "OPERA SOFT" and "MCMLXXXVIII", the year in Roman numerals: 1988, although the tape came out in 1989. It starts again with BS.

![The ending screen, drawn from its data](imagenes/final_p2.png)
