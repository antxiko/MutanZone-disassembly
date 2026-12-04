# Secrets

Everything on this page is checked by running the tape in our emulator (`tools/repaso.py`, `tests/test_repaso.py`).

## CHARLY: infinite lives

Pressing **C, H, A, R, L and Y** together on the title screen (key table 0x822F in part 1, 0x72BA in part 2) turns 0xA7AC from 1 to 0 (0x9C5A). That is what is taken from the lives at every death (0x3A2D), so **dying no longer costs lives**. Measured: five deaths in a row and the lives stay at 5.

## EGOS: enemies don't kill

Pressing **E, G, O and S** together during the game (table 0x823C; 0x72C7 in part 2) sets 0xA7A9 to 0xFF (0x9C68). It is the "already hit" mark that touching an enemy sets when it kills the player (0x4C48), and while it is set touching does nothing. Measured: 278 touches with enemies and no deaths from them. Dying in another way (falling, a deadly block) clears it on respawning (0x3A3A), and the keys have to be pressed again.

## The lives of the title screens

The game starts with the lives the title screen leaves (see [The title screens](THE-TITLE-SCREENS.html)): in part 1 they are won by shooting what appears in the minigame (up to 15) and lost by letting it get away; in part 2 the maze hides **ten lives** (0x8CDE), won by standing on them and firing. Measured: 5 lives, two taken, the game starts with 7.

## The colour keys

During the game, keys **1 to 9** change the colour of the playfield pictures (0x9ED5: the table at 0x9F23, from black to white), and with **0** held at the same time they change the background colour. Measured: keys 1 to 9 give 0x10, 0x30, 0x50, 0x70, 0x80, 0x90, 0xB0, 0xE0 and 0xF0.

## TAB works as ENTER

The keyboard reading treats TAB as ENTER (0x9BEA): it starts the game on the title screen and throws the mace in part 1. The banner says so ("TAB MAZA"). Measured: TAB on the title screen starts the game.

## Continuing from the checkpoint

When the lives run out, if you reached a checkpoint a 9-to-0 countdown appears on the scoreboard; pressing BS before it ends, the next game starts at that checkpoint (0x02D5). Measured by setting checkpoint 2 by hand: after the countdown and BS, the game starts with the background at 0x021E, the one of checkpoint 2.
