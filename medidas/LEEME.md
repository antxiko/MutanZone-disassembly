# Medidas de openMSX

Lo que graba openMSX ejecutando las cintas, para cotejar con nuestro emulador (tools/mz_run.py):

- `omsx_psg_a.txt`, `omsx_psg_b.txt`: los registros 0-13 del PSG en cada cuadro, desde que cada parte llega a
  0x0103, en un Philips VG-8020 (MSX1 europeo, 50 Hz) con `tools/omsx_psg.tcl` (3.000 cuadros: la musica de la
  presentacion).
- `omsx_psg_a_ret.txt`, `omsx_psg_b_ret.txt`: lo mismo pulsando ENTER en el cuadro 400 (la musica de despues del
  minijuego y del laberinto).

`tools/coteja_psg.py` y `tests/test_musica.py` comparan estas trazas con el motor ejecutado en nuestro emulador.
- `omsx_vram_demo_300.bin`, `omsx_vram_demo_600.bin`: la VRAM entera (16 KB, los 8 registros del VDP y las
  interrupciones desde el arranque) en las vueltas 300 y 600 del bucle de la demo de la parte 1 (BS en la
  presentacion), con `tools/omsx_vram.tcl`; `omsx_vram_p2_100.bin` y `_300.bin`, lo mismo en la partida de la parte 2.
  `tools/coteja_vram.py` las compara con nuestro emulador: `coteja_vram.log`.
- `omsx_vueltas_demo.txt`: el instante de cada vuelta del bucle de la demo (las 700 primeras), para medir el ritmo:
  de la vuelta 300 a la 699, 75,35 s en openMSX y 74,45 s en nuestro emulador (un 1,2 % mas deprisa) con los costes
  de la BIOS y de los accesos al VDP medidos en openMSX (`tools/omsx_bios.tcl`).
