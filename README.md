# Mutan Zone (Opera Soft, 1989) - commented disassembly

*(Tambien [en castellano](README.es.md).)*

Both sides of the tape of *Mutan Zone* for MSX taken apart: the loader, the two loading screens and the two parts of
the game, commented and rebuilt byte by byte. The web is at **https://antxiko.github.io/MutanZone-disassembly/**.

- 100 % of the 111,109 bytes explained (27,595 of code, 83,514 of data), 42.0 % of the listing commented, no routine
  below 10 %.
- `make verify` rebuilds both tapes identical to the originals (sha256).
- The music, the pictures and the pace of the game checked against openMSX; the sprites, screens and levels against
  what the game's own code paints.

You need your own tapes (`mutanzone_a.tsx`, `mutanzone_b.tsx`, from Araubi's database), `make`, `pasmo` and Python 3
(with numpy, Pillow and lameenc for the pictures and the music). See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
