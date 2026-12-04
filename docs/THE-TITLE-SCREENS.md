# The title screens

Both parts begin with a minigame, and both have consequences: **the lives are set to 5 before the title screen** (0x0110) and the game starts with whatever is left when you leave it. Measured in the emulator (`tools/repaso.py`): three runs of the part 1 minigame end with 3, 3 and 1 lives, and the games start with 3, 3 and 1.

## Part 1: the shooting minigame

With the banner scrolling at the bottom, a crosshair moves in a window of the playfield with the direction keys (0x9422) and fires with space. Things appear at random, animate and disappear: shooting them with the crosshair on top gives a life (the same routine as the extra life in the game, 0x4BA4, up to 15: the touch only counts in the frame of the shot, when the crosshair's slot carries the count at 0xA891); if their animation ends on screen they flash with the colours at 0x9168 and take one away (0x93FD), never below 1. It lasts 120 seconds (the "TIEMPO" at the top) or until ENTER (game) or BS (demo).

![The part 1 minigame: the crosshair goes after what appears](imagenes/p1_minijuego.gif)

## Part 2: the maze

The title screen of side B is a 3D maze of 32 x 32 squares (the map, one bit per square, is at 0x8E21): Q moves forward, P turns right, O turns left, and the compass on the scoreboard shows the direction. Ten squares (0x8CDE) hold a life: **standing on one and firing wins it** (0x8A64), once each. It lasts 240 seconds or until ENTER.

![The maze, drawn from 0x8E21: in red the ten lives, in light blue the start](imagenes/laberinto.png)

The GIF goes from the start to the first two lives by the shortest path (computed on the same map, `tools/laberinto.py`):

![The part 2 maze, taking two lives](imagenes/p2_laberinto.gif)

Measured in the emulator: with 5 lives, taking two gives 7, firing again on the same one adds nothing, and the game starts with 7.
