#!/usr/bin/env python3
"""Mutan Zone ejecutado entero, desde la cinta: el Z80 de tools/z80run.py, la BIOS justa y la cinta.

Se arranca como el BLOAD"CAS:",R del MSX: el BIN de 0xC000 en su sitio y el PC en 0xC000. El cargador de la
cinta corre tal cual; sus TAPION/TAPIN se atienden aqui sirviendo los bloques KCS de la cara que toque. Al final
el cargador deja RAM en las paginas 0 y 1 y salta a 0x0103.

Como todo por debajo de 0x4000 es RAM con el juego dentro, la BIOS no se atrapa por el PC sino por donde se
llama:
    0x001C (CALSLT)   el juego llama a la BIOS con IX = la rutina (0x9B3D); se hace aqui la rutina IX
    PC < 0x0100       las llamadas directas del cargador, con la BIOS puesta en la pagina 0
La interrupcion: el juego pone "jp 0x9EB1" en 0x0038, y ese codigo llama a la KEYINT de la BIOS (IX = 0x0038):
aqui KEYINT apaga la peticion del VDP, abre las interrupciones (la de verdad acaba en ei) y salta a H.TIMI
(0xFD9F), donde el juego ha puesto "jp 0xA044". Las 5 copias de H.TIMI que guarda el juego son las del MSX
sin nada enganchado: cinco ret.

El cuadro: 313 lineas de 228 ciclos (71.364, el MSX europeo de 50 Hz), con los ciclos de tools/ciclos.py. Las
rutinas de la BIOS no gastan ciclos.

Lo que se apunta: cada direccion ejecutada (self.ejecutado).
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from z80run import Z80, ParadaZ80  # noqa: E402
from ciclos import ciclos  # noqa: E402

CICLOS_CUADRO = 228 * 313

TECLA = {"espacio": (8, 0), "izq": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "der": (8, 7),
         "f1": (6, 5), "f2": (6, 6), "f3": (6, 7), "f4": (7, 0), "f5": (7, 1), "shift": (6, 0),
         "ctrl": (6, 1), "graph": (6, 2), "stop": (7, 4), "esc": (7, 2), "ret": (7, 7), "bs": (7, 5),
         "tab": (7, 3), "sel": (7, 6), "ins": (8, 2), "supr": (8, 3), "home": (8, 1)}
for _i, _c in enumerate("01234567"):
    TECLA[_c] = (0, _i)
for _i, _c in enumerate("89"):
    TECLA[_c] = (1, _i)
for _i, _c in enumerate("abcdefghijklmnopqrstuvwxyz"):
    TECLA.setdefault(_c, (2 + (_i + 6) // 8, (_i + 6) % 8))
STICK = {frozenset(): 0, frozenset(["arriba"]): 1, frozenset(["arriba", "der"]): 2, frozenset(["der"]): 3,
         frozenset(["abajo", "der"]): 4, frozenset(["abajo"]): 5, frozenset(["abajo", "izq"]): 6,
         frozenset(["izq"]): 7, frozenset(["arriba", "izq"]): 8}

SCREEN2 = bytes([0x02, 0xE0, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x00])

# Lo que cuesta en ciclos cada llamada a la BIOS tal como la hace el juego (por CALSLT, de `call 0x001C` a la vuelta),
# medido en openMSX en un Philips VG-8020 (tools/omsx_bios.tcl, la mediana de 20.000 llamadas en la demo). La de
# KEYINT es solo lo de la BIOS: la parte del juego (H.TIMI, con la musica) se ejecuta aqui y cuenta sus ciclos.
# Sin esto el juego corre un 14 % mas deprisa que en el MSX (tools/coteja_vram.py).
# La de KEYINT, 1.890: lo que cuesta la interrupcion entera en openMSX (3.167, de 0x0038 al ret de 0x9ED4) menos lo
# que cuesta aqui sin la BIOS.
COSTE_BIOS = {0x0038: 1890, 0x004A: 1951, 0x00D5: 2094, 0x00D8: 2120, 0x0141: 1882}
# Y cada acceso al VDP (in/out a 0x98 y 0x99) cuesta en openMSX unos 2 ciclos mas que en las tablas: medido en el
# volcado de la zona de juego (0x9B4F, 3.872 accesos), 8.871 ciclos mas por volcado, 2.100 de ellos de interrupciones.
ESPERA_VDP = 2


def cinta(cara):
    """Los bloques de la cara ('a' o 'b') tal como los da la cinta: el BIN y los tres sin cabecera."""
    d = os.path.join(RAIZ, "extracted", cara)
    return [open(os.path.join(d, f), "rb").read() for f in ("06_raw_4b.bin", "07_raw_4b.bin", "08_raw_4b.bin")]


class MutanZone(Z80):
    def __init__(self, cara="a"):
        super().__init__()
        self.cara = cara
        ldr = open(os.path.join(RAIZ, "extracted", cara, "05_mutan.bin"), "rb").read()[6:]
        self.mem[0xC000:0xC000 + len(ldr)] = ldr
        self.bloques = cinta(cara)
        self.bloque = -1
        self.pos = 0
        self.mem[0xFD9F:0xFDA4] = bytes([0xC9] * 5)    # H.TIMI sin nada enganchado
        self.mem[0xFD9A:0xFD9F] = bytes([0xC9] * 5)    # H.KEYI
        self.mem[0xFCC1] = 0x00                       # EXPTBL: ranura 0 sin expandir
        self.mem[0xF3E9:0xF3EC] = bytes([15, 4, 4])   # FORCLR, BAKCLR, BDRCLR
        self.mem[0x0038] = 0xC9
        self.teclas = bytearray([0xFF] * 11)
        self.stick = 0
        self.trig = 0
        self.iff = False
        self.pide = False          # la peticion de interrupcion del VDP (bit 7 del estado)
        self.ciclos = 0
        self.cuadro = 0
        self.ejecutado = set()
        self.bios_usadas = set()
        self.vigila = None
        self.ganchos = {}
        self.lee_de = None          # {direccion: set(pc)}: quien lee cada byte como dato (si se pide)
        self.escribe_de = None      # {direccion: set(pc)}: quien escribe cada byte
        self._pc0 = 0
        self.sp = 0xF0A0
        self.pc = 0xC000

    def _leer(self, d):
        d &= 0xFFFF
        if self.lee_de is not None and not (self._pc0 <= d < self._pc0 + 4):
            self.lee_de.setdefault(d, set()).add(self._pc0)
        return self.mem[d]

    def _escribir(self, d, v):
        d &= 0xFFFF
        if self.escribe_de is not None:
            self.escribe_de.setdefault(d, set()).add(self._pc0)
        self.mem[d] = v & 0xFF

    # ------------------------------------------------------------------ la BIOS
    def _rutina(self, r):
        v = self.vdp
        self.bios_usadas.add(r)
        if r == 0x0038:                                   # KEYINT
            self.pide = False
            self.iff = True
            self.pc = 0xFD9F
            return
        if r == 0x00E1:                                   # TAPION: al siguiente bloque
            self.bloque += 1
            self.pos = 0
            self.f &= ~1
        elif r == 0x00E4:                                 # TAPIN: el siguiente byte
            b = self.bloques[self.bloque]
            if self.pos < len(b):
                self.a = b[self.pos]
                self.pos += 1
                self.f &= ~1
            else:
                self.f |= 1
        elif r == 0x000C:                                 # RDSLT: aqui todo es RAM plana
            self.a = self.mem[self.hl]
        elif r == 0x0014:                                 # WRSLT
            self.mem[self.hl] = self.e
        elif r == 0x0041:                                 # DISSCR
            v.regs[1] &= 0xBF
        elif r == 0x0044:                                 # ENASCR
            v.regs[1] |= 0x40
        elif r == 0x004A:                                 # RDVRM
            self.a = v.vram[self.hl & 0x3FFF]
        elif r == 0x0056:                                 # FILVRM: HL, BC bytes de A
            for i in range(self.bc):
                v.vram[(self.hl + i) & 0x3FFF] = self.a
        elif r == 0x005C:                                 # LDIRVM: RAM HL -> VRAM DE, BC bytes
            for i in range(self.bc):
                v.vram[(self.de + i) & 0x3FFF] = self.mem[(self.hl + i) & 0xFFFF]
        elif r == 0x005F:                                 # CHGMOD 2 (INIGRP): tablas de SCREEN 2
            assert self.a == 2, "CHGMOD %d" % self.a
            v.regs[:] = SCREEN2
            v.regs[1] |= self.mem[0xF3E0] & 0x03          # tamano de sprites de RG1SAV
            v.regs[7] = self.mem[0xF3EB] & 0x0F
            v.vram[0x1800:0x1B00] = bytes(range(256)) * 3
            # CLRSPR de la BIOS: Y = 209, X = 0, el dibujo i (x4 con sprites de 16x16) y el color de FORCLR
            grande = 4 if self.mem[0xF3E0] & 0x02 else 1
            for i in range(32):
                v.vram[0x1B00 + 4 * i:0x1B04 + 4 * i] = bytes([209, 0, (i * grande) & 0xFF,
                                                                self.mem[0xF3E9] & 0x0F])
        elif r == 0x0062:                                 # CHGCLR: el borde
            v.regs[7] = (self.mem[0xF3E9] & 0x0F) << 4 | (self.mem[0xF3EB] & 0x0F)
        elif r == 0x0141:                                 # SNSMAT
            self.a = self.teclas[self.a] if self.a < 11 else 0xFF
        elif r == 0x00D5:                                 # GTSTCK
            self.a = self.stick
        elif r == 0x00D8:                                 # GTTRIG
            self.a = self.trig
        else:
            raise ParadaZ80("BIOS 0x%04X" % r)
        self.pc = self._pop()

    def paso(self):
        pc = self.pc
        if pc in self.ganchos:
            self.ganchos[pc](self)
            pc = self.pc
        if pc == 0x001C:                                  # CALSLT
            self.ciclos += COSTE_BIOS.get(self.ix, 0)
            self._rutina(self.ix)
            return
        if pc < 0x0100 and pc not in (0x0038, 0x0039, 0x003A):   # 0x0038 es RAM: el jp de la interrupcion
            self._rutina(pc)
            return
        op = self.mem[pc]
        if op == 0xF3:
            self.iff = False
        elif op == 0xFB:
            self.iff = True
        self.ejecutado.add(pc)
        self._pc0 = pc
        if self.vigila:
            self.vigila(pc)
        bc = self.bc
        self._una()
        self.ciclos += ciclos(self.mem, pc, self.pc, bc, self.bc)
        if (op in (0xD3, 0xDB) and self.mem[(pc + 1) & 0xFFFF] in (0x98, 0x99)) or (
                op == 0xED and self.mem[(pc + 1) & 0xFFFF] in (0x41, 0x49, 0x51, 0x59, 0x61, 0x69, 0x79, 0x40, 0x48,
                                                                0x50, 0x58, 0x60, 0x68, 0x78) and (self.c & 0xFE) == 0x98):
            self.ciclos += ESPERA_VDP

    def un_cuadro(self):
        while self.ciclos < CICLOS_CUADRO:
            self.paso()
            if self.pide and self.iff and (self.vdp.regs[1] & 0x20):
                self.iff = False
                self._push(self.pc)
                self.pc = 0x0038
        self.ciclos -= CICLOS_CUADRO
        self.cuadro += 1
        self.pide = True

    def cuadros(self, n, cada=None):
        for _ in range(n):
            self.un_cuadro()
            if cada:
                cada(self)

    def carga(self, tope=200000):
        """Corre el cargador hasta el salto a 0x0103 (sin contar cuadros: la cinta no tiene reloj)."""
        n = 0
        while self.pc != 0x0103:
            self.paso()
            n += 1
            if n > tope * 100:
                raise ParadaZ80("el cargador no llego a 0x0103")


def pulsa(g, teclas):
    t = bytearray([0xFF] * 11)
    for k in teclas:
        if k in TECLA:
            f, b = TECLA[k]
            t[f] &= ~(1 << b) & 0xFF
    g.teclas[:] = t
    g.stick = STICK.get(frozenset(k for k in teclas if k in ("arriba", "abajo", "izq", "der")), 0)
    g.trig = 0xFF if "espacio" in teclas else 0


if __name__ == "__main__":
    import vdp
    cara = sys.argv[1] if len(sys.argv) > 1 else "a"
    g = MutanZone(cara)
    g.carga()
    print("cargado: bloques", g.bloque + 1, "ejecutadas", len(g.ejecutado))
    n = int(sys.argv[2]) if len(sys.argv) > 2 else 300
    g.cuadros(n)
    im = vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=2)
    im.save(sys.argv[3] if len(sys.argv) > 3 else "work/cuadro.png")
    print("cuadro", g.cuadro, "ejecutadas", len(g.ejecutado), "bios", sorted(hex(x) for x in g.bios_usadas),
          "pc", hex(g.pc))
