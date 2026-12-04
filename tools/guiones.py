#!/usr/bin/env python3
"""Los guiones de musica de una parte, leidos con la gramatica del interprete (p1 0xA2B7, tabla de ordenes 0xA05E):

    0x00 fin                     1 byte     0x02 llama a <palabra>     3      0x04 nota <periodo> <duracion>  5
    0x06 volumen <n>             2          0x08 ruido encendido       1      0x0A ruido apagado              1
    0x0C frecuencia de ruido <n> 2          0x0E env. volumen <v> <tabla> 4   0x10 env. tono <v> <tabla>      4
    0x12 salta a <palabra>       3          0x14 vuelve                1      0x16 nada                       1
    0x18 repite <n>              2          0x1A fin de repeticion     1      0x1C fin de repeticion y salta  3

Las envolventes son tablas de bytes (pasos con signo) que acaban en 0x80 (vuelta al principio) o 0x81 (fin).

recorre(m, entradas) -> (bytes de guion {dir: entrada}, tablas {dir: fin}, ordenes [(dir, texto)])
"""

LARGO = {0x00: 1, 0x02: 3, 0x04: 5, 0x06: 2, 0x08: 1, 0x0A: 1, 0x0C: 2, 0x0E: 4, 0x10: 4, 0x12: 3, 0x14: 1,
         0x16: 1, 0x18: 2, 0x1A: 1, 0x1C: 3}
NOMBRE = {0x00: "fin", 0x02: "llama", 0x04: "nota", 0x06: "volumen", 0x08: "ruido encendido",
          0x0A: "ruido apagado", 0x0C: "frecuencia de ruido", 0x0E: "envolvente de volumen",
          0x10: "envolvente de tono", 0x12: "salta", 0x14: "vuelve", 0x16: "nada", 0x18: "repite",
          0x1A: "fin de repeticion", 0x1C: "fin de repeticion y salta"}


def recorre(m, entradas):
    def w(a):
        return m[a] | m[a + 1] << 8
    guion, tablas, ordenes = {}, {}, []
    pend = list(entradas)
    vistas = set()
    while pend:
        a = pend.pop()
        ent = a
        while a not in vistas:
            vistas.add(a)
            op = m[a]
            if op not in LARGO:
                raise ValueError("orden 0x%02X desconocida en 0x%04X (guion de 0x%04X)" % (op, a, ent))
            n = LARGO[op]
            for k in range(n):
                guion[a + k] = ent
            txt = NOMBRE[op]
            if op == 0x04:
                txt += " periodo %d, %d cuadros" % (w(a + 1), w(a + 3))
            elif op in (0x06, 0x0C, 0x18):
                txt += " %d" % m[a + 1]
            elif op in (0x0E, 0x10):
                t = w(a + 2)
                txt += " cada %d, tabla 0x%04X" % (m[a + 1] + 1, t)
                b = t
                while m[b] not in (0x80, 0x81):
                    b += 1
                tablas[t] = b + 1
            elif op in (0x02, 0x12, 0x1C):
                txt += " 0x%04X" % w(a + 1)
                pend.append(w(a + 1))
            ordenes.append((a, txt))
            if op in (0x00, 0x12, 0x14):
                break
            a += n
    return guion, tablas, sorted(ordenes)
