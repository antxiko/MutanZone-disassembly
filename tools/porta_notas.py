#!/usr/bin/env python3
"""Alinea dos listados que comparten codigo (las dos partes de Mutan Zone) y saca el mapa de direcciones.

  ORIGEN=... DESTINO=... python tools/porta_notas.py mapa [minimo]
      Lista los tramos comunes: cuantas instrucciones y donde caen en cada listado.

  python tools/porta_notas.py porta 0xDESDE 0xHASTA
      Para ese rango del destino, los comentarios del origen con las direcciones traducidas.

COMO ALINEA: se comparan las dos secuencias de instrucciones NORMALIZADAS -toda direccion, literal o etiqueta,
sustituida por un hueco, con la longitud de la instruccion pegada detras- con difflib, y los tramos comunes salen
solos. El mapa de direcciones sale de la propia alineacion: cada par de instrucciones casadas da un par (origen ->
destino), y cada operando-direccion de un par casado, otro. Lo que no sabe traducir se marca con <<?>>.

tools/porta_p2.py, porta_c.py y revisa_porte.py lo usan para pasar a la parte 2 lo escrito a mano de la parte 1.
"""
import difflib
import os
import re
import sys
from collections import Counter

ASM = re.compile(r'^\t(?P<ins>\S.*?)\s*;(?P<addr>[0-9a-f]{4})(?:\s{2,};\s?(?P<com>.*))?$')
ETQ = re.compile(r'^(?P<nom>[A-Za-z_][A-Za-z0-9_]*):')
HEX4 = re.compile(r'\b0([0-9a-f]{4})h\b')
SIM = re.compile(r'\b([A-Za-z_][A-Za-z0-9_]*)\b')
CITA = re.compile(r'0x([0-9A-Fa-f]{4})')

REGS = {'a', 'b', 'c', 'd', 'e', 'h', 'l', 'af', 'bc', 'de', 'hl', 'ix', 'iy',
        'sp', 'i', 'r', 'nz', 'z', 'nc', 'po', 'pe', 'p', 'm'}

ORIGEN = os.environ.get('ORIGEN', 'src/p1.asm')
DESTINO = os.environ.get('DESTINO', 'src/p2.asm')


def lee(path):
    """addr -> (texto, comentario o None); y el mapa nombre -> addr."""
    ins, etq, orden = {}, {}, []
    with open(path, encoding='utf-8') as f:
        for line in f:
            line = line.rstrip('\n')
            m = ETQ.match(line)
            if m:
                orden.append(('E', m.group('nom')))
                continue
            m = ASM.match(line)
            if not m:
                continue
            t = m.group('ins').strip()
            a = int(m.group('addr'), 16)
            if t.split()[0] in ('defb', 'defw', 'defs'):
                orden.append(('D', a))
                continue
            ins[a] = (t, m.group('com'))
            orden.append(('I', a))
    pend = []
    for tipo, v in orden:
        if tipo == 'E':
            pend.append(v)
        else:
            for nom in pend:
                etq[nom] = v
            pend = []
    return ins, etq


def plantilla(t, etq):
    """El texto con las direcciones fuera, y la lista de las que salen."""
    dirs = []

    def porhex(m):
        dirs.append(int(m.group(1), 16))
        return '@'

    def porsim(m):
        nom = m.group(1)
        if nom.lower() in REGS:
            return nom
        if nom in etq:
            dirs.append(etq[nom])
            return '@'
        return nom
    return SIM.sub(porsim, HEX4.sub(porhex, t)), dirs


def flujo(ins, etq):
    ks = sorted(ins)
    out = []
    for i, a in enumerate(ks):
        t, com = ins[a]
        p, d = plantilla(t, etq)
        largo = (ks[i + 1] - a) if i + 1 < len(ks) else 1
        out.append(dict(addr=a, txt=t, com=com, plant='%s|%d' % (p, largo), dirs=d))
    return out


def alinea():
    A = flujo(*lee(ORIGEN))
    B = flujo(*lee(DESTINO))
    sm = difflib.SequenceMatcher(None, [x['plant'] for x in A],
                                 [x['plant'] for x in B], autojunk=False)
    return A, B, sm


def mapa_de_direcciones(A, B, sm):
    mapa = {}
    for i, j, n in sm.get_matching_blocks():
        for k in range(n):
            a, b = A[i + k], B[j + k]
            mapa.setdefault(a['addr'], Counter())[b['addr']] += 1
            for x, y in zip(a['dirs'], b['dirs']):
                mapa.setdefault(x, Counter())[y] += 1
    return mapa


def traduce(txt, mapa):
    def rep(m):
        v = int(m.group(1), 16)
        c = mapa.get(v)
        if not c:
            return '0x%04X<<?>>' % v
        (d, _), = c.most_common(1)
        if len(c) > 1:
            return '0x%04X<<%s?>>' % (d, '/'.join('%04X' % k for k in c))
        return '0x%04X' % d
    return CITA.sub(rep, txt)


def cmd_mapa(minimo):
    A, B, sm = alinea()
    print('%s: %d instrucciones' % (ORIGEN, len(A)))
    print('%s: %d instrucciones' % (DESTINO, len(B)))
    total = 0
    for i, j, n in sm.get_matching_blocks():
        if n < minimo:
            continue
        ca = sum(1 for k in range(n) if A[i + k]['com'])
        cb = sum(1 for k in range(n) if B[j + k]['com'])
        porta = sum(1 for k in range(n) if A[i + k]['com'] and not B[j + k]['com'])
        total += n
        print('  %4d instr | origen 0x%04X-0x%04X (%3d C) -> destino 0x%04X-0x%04X (%3d C) | portables %d'
              % (n, A[i]['addr'], A[i + n - 1]['addr'], ca,
                 B[j]['addr'], B[j + n - 1]['addr'], cb, porta))
    print('total en comun: %d instrucciones' % total)


def cmd_porta(d0, d1):
    A, B, sm = alinea()
    mapa = mapa_de_direcciones(A, B, sm)
    print('# porte %s -> %s, destino 0x%04X-0x%04X' % (ORIGEN, DESTINO, d0, d1))
    n = 0
    for i, j, ln in sm.get_matching_blocks():
        if ln < 6 or B[j]['addr'] > d1 or B[j + ln - 1]['addr'] < d0:
            continue
        print('\n# --- tramo: origen 0x%04X-0x%04X -> destino 0x%04X-0x%04X (%d instr)'
              % (A[i]['addr'], A[i + ln - 1]['addr'],
                 B[j]['addr'], B[j + ln - 1]['addr'], ln))
        for k in range(ln):
            a, b = A[i + k], B[j + k]
            if not (d0 <= b['addr'] <= d1):
                continue
            if a['com'] and not b['com']:
                print('C 0x%04X %s' % (b['addr'], traduce(a['com'], mapa)))
                print('#      %-30s <- origen 0x%04X %s' % (b['txt'], a['addr'], a['txt']))
                n += 1
            elif a['com'] and b['com']:
                t = traduce(a['com'], mapa)
                if t.strip() != b['com'].strip():
                    print('#  COTEJO 0x%04X %s' % (b['addr'], b['txt']))
                    print('#     origen : %s' % t)
                    print('#     destino: %s' % b['com'])
    print('\n# total portables: %d' % n)


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ('mapa', 'porta'):
        print(__doc__)
        return 2
    if sys.argv[1] == 'mapa':
        cmd_mapa(int(sys.argv[2]) if len(sys.argv) > 2 else 12)
    else:
        cmd_porta(int(sys.argv[2], 16), int(sys.argv[3], 16))
    return 0


if __name__ == '__main__':
    sys.exit(main())
