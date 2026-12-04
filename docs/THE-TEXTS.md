# The texts

The texts are ASCII, in capitals, in each part's own font (10 digits and 26 letters of 8 x 8: see [The graphics](THE-GRAPHICS.html)). They are in Spanish. The banners scroll across the playfield 4 pixels at a time, bringing in half a letter each time (0x9E23).

| Where | Text | In English |
|---|---|---|
| Title screen, part 1 (0x7024) | PULSA ENTER PARA COMENZAR JUEGO · PULSA BS PARA COMENZAR DEMO · Q ARRIBA · A ABAJO · O IZQUIERDA · P DERECHA · SPC DISPARO · ENTER MAZA · TAB MAZA · BS ABANDONAR · STOP PARADA | press ENTER to start the game · press BS to start the demo · Q up · A down · O left · P right · SPC fire · ENTER mace · TAB mace · BS quit · STOP pause |
| Minigame, part 1 (0x996F) | TIEMPO 120 | time 120 |
| End of part 1 (0x7E06) | AEROMOTO M 6147 IX LOCALIZADA · PROXIMO OBJETIVO · DESTRUIR JEFE MUTANTE Y LOCALIZAR CIENTIFICOS | flying bike M 6147 IX located · next objective · destroy the mutant boss and find the scientists |
| Title screen, part 2 (0x624B) | PULSA RETURN PARA COMENZAR · Q ARRIBA · A BOMBAS · O IZQUIERDA · P DERECHA · SPC MISILES · BS COMENZAR · STOP PARADA | press RETURN to start · Q up · A bombs · O left · P right · SPC missiles · BS start · STOP pause |
| Maze, part 2 (0x908B) | TIEMPO 240 | time 240 |
| End of the game (0x6FEC) | OPERA SOFT · MCMLXXXVIII | Opera Soft · 1988 |

The big title of the part 1 title screen is not text: it is a map of 11 rows of 14 characters (0x98D5) with its own letter drawings and colours (0x94D5 and 0x9645), painted together with its mirror image (0x926B).

And the loader keeps leftovers of other texts that are not the game's: see [Curiosities](CURIOSITIES.html).
