#!/usr/bin/env python3
"""Las directivas D (y F, el ancho de fila) de los datos de una parte, sacadas de su estructura y de quien los usa:

  - el banco de dibujos (tools/dibujos.py): la tabla por tipo, la tabla de cada tipo, cada dibujo (en filas de su
    ancho), cada compuesto y cada lista de piezas;
  - el nivel: el mapa de bloques, los bloques y sus variantes, los decorados y el letrero;
  - los guiones de musica y sus envolventes (tools/guiones.py);
  - las tablas del juego, partidas por las direcciones que cita el codigo (tools/citas.py): cada trozo con la
    rutina que lo usa;
  - y la zona de RAM, que en la cinta es relleno de 0xFF y el juego borra al arrancar.

Escribe src/<m>.datos, que tools/anota.py junta con las notas.

Uso: datos.py p1
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from dibujos import banco  # noqa: E402
from guiones import recorre, NOMBRE  # noqa: E402
from citas import citas  # noqa: E402


ESPECIALES = {
    0x7F5B: ("tiros", "Los 6 tiros del jugador (6 bytes: dy, dx, vy, vx, tipo, dibujo): derecha, izquierda, "
             "arriba-derecha, arriba-izquierda, abajo-derecha y abajo-izquierda"),
    0x7FEF: ("pasos_sube", "Los pasos (dy, dx) del objeto que sube en tres saltos (0x5535)"),
    0x80F6: ("objetos_pres", "Los 8 objetos de la presentacion (6 bytes, como los que se sueltan)"),
    0x8140: ("trozos_vel", "Las velocidades (dy, dx) de los 4 trozos de lo que estalla (0x51AE)"),
}


def p1():
    m = open(os.path.join(RAIZ, "work", "mem_a.bin"), "rb").read()

    def w(a):
        return m[a] | m[a + 1] << 8
    D, F = [], []

    def d(a, b, nom, txt):
        D.append((a, b, nom, txt))
    # ------------------------------------------------ el banco de dibujos
    r = banco(m, 0x41B, 63, 0x06ED)
    d(0x041B, 0x0499, "dibujos_por_tipo", "Los dibujos de cada tipo de objeto: 63 palabras, cada una a la tabla de su tipo")
    tablas = sorted(set(r["tipos"]))
    usan = {}
    for k, t in enumerate(r["tipos"]):
        usan.setdefault(t, []).append(k)
    for i, t in enumerate(tablas):
        fin = tablas[i + 1] if i + 1 < len(tablas) else 0x06ED
        d(t, fin, "dibujos_t%02d" % usan[t][0], "Los dibujos del tipo %s: %d palabras (bit 15: se pinta girado)"
          % (", ".join(str(x) for x in usan[t]), (fin - t) // 2))
        F.append((t, "w8"))
    d(0x06ED, 0x070F, "camino_visor", "El camino del visor: tramos (pasos, dy, dx) hasta 0xFF y dos palabras: el mismo "
      "camino (mientras queden vueltas) y el siguiente; dos zigzags, 0x06ED y 0x06FE, que se alternan")
    F.append((0x06ED, "3,3,3,3,1,w2,3"))
    items = sorted([(a, f[2], "dib", f) for a, f in r["dibujos"].items()]
                   + [(a, f[2], "comp", f) for a, f in r["compuestos"].items()])
    inicios = sorted(set([x[0] for x in items] + list(r["listas"])))
    for a, fin, k, f in items:
        if k == "dib":
            ancho, alto = f[0], f[1]            # la cabecera: ancho (bytes de 4 puntos) y alto
            d(a, fin, "dib_%04x" % a, "Dibujo de %d x %d puntos (%d filas de %d bytes: dibujo y mascara de 4 puntos)"
              % (ancho * 4, alto, alto, ancho))
            F.append((a, "2,%d" % ancho))
        elif f[0] == "piezas":
            d(a, fin, "comp_%04x" % a, "Dibujo compuesto de %d piezas (dy, dx, dx girado, dibujo)" % f[1])
            F.append((a, "2,5"))
        else:
            d(a, fin, "comp_%04x" % a, "Dibujo compuesto: el dibujo 0x%04X y la lista de piezas 0x%04X (tantas como "
              "diga el objeto en +6)" % (f[1], w(a + 3)))
    for l in sorted(r["listas"]):
        sig = min(x for x in inicios if x > l)
        d(l, sig, "piezas_%04x" % l, "Lista de piezas (5 bytes: dy, dx, dx girado, dibujo) del compuesto 0x%04X"
          % r["listas"][l])
        F.append((l, "5"))
    # ------------------------------------------------ tablas pequenas junto al codigo
    d(0x4418, 0x4420, "bit_de_columna", "El bit de cada columna en el byte de variantes (0x80 ... 0x01)")
    d(0x450C, 0x46AC, "filas_vram", "La direccion en la VRAM de cada fila de puntos de la pantalla (192 palabras)")
    F.append((0x450C, "w8"))
    d(0x46AC, 0x47AC, "volteo", "Cada byte con sus dos mitades de 4 puntos dadas la vuelta: la usa 0x404E con el "
      "byte como desplazamiento de (ix+d) desde 0x472C, de -128 a +127")
    F.append((0x46AC, "16"))
    d(0x47AC, 0x47AE, "media_col", "0x47AC: 0xFF si el dibujo cae en media columna impar (y 0x47AD sin uso)")
    # ------------------------------------------------ el nivel
    d(0x57D7, 0x67D7, "mapa", "El nivel: 8 filas de 0x200 bloques de 16 x 16 puntos (el bloque, de 0x67D7)")
    F.append((0x57D7, "32"))
    d(0x67D7, 0x6BD7, "bloques", "Los 256 bloques: 4 caracteres de 0x856C (arriba izquierda, arriba derecha, abajo "
      "izquierda, abajo derecha)")
    F.append((0x67D7, "4"))
    d(0x6BD7, 0x6DAB, "bloques_variante", "Los 117 bloques que se usan en las columnas con la variante puesta (el "
      "bloque + 256)")
    F.append((0x6BD7, "4"))
    d(0x6DAB, 0x6FAB, "variantes", "Las variantes del mapa: un bit por bloque (8 filas de 0x40 bytes)")
    F.append((0x6DAB, "16"))
    d(0x6FAB, 0x7024, "delante", "Las 24 zonas del fondo que tapan a los objetos (Y, X de 16 bits, alto, ancho): "
      "despues de pintar los objetos se repinta ahi el fondo; 0xFF acaba")
    F.append((0x6FAB, "5"))
    d(0x7024, 0x70D0, "texto_letrero", "El letrero de la presentacion: PULSA ENTER PARA COMENZAR JUEGO, PULSA BS "
      "PARA COMENZAR DEMO, y las teclas (Q A O P, SPC DISPARO, ENTER y TAB MAZA, BS ABANDONAR, STOP PARADA)")
    # ------------------------------------------------ tablas del juego
    d(0x79BD, 0x7B76, "descriptores", "Los 63 tipos de objeto, 7 bytes: marca (0xFF siempre activo, 0 solo en "
      "pantalla, n margen), manejador de cada cuadro, de arranque y tabla de estados")
    F.append((0x79BD, "1,w3"))
    d(0x7B76, 0x7C0A, "estados", "Las tablas de estados: una palabra por estado (el 1 primero)")
    F.append((0x7B76, "w8"))
    d(0x7C0A, 0x7C1B, "teclas_juego", "Las 8 teclas del juego (mascara y fila): BS, STOP, ENTER, espacio, P, O, A, Q")
    d(0x7C1B, 0x7C3B, "puntos_control", "Los puntos de control: X del fondo, Y, bandas y numero (5 bytes); 0xFFFF acaba")
    F.append((0x7C1B, "5"))
    d(0x7C3B, 0x7CB9, "tamanos", "Alto y ancho de cada tipo de objeto, para los choques (el del jugador cambia al "
      "agacharse)")
    F.append((0x7C3B, "2"))
    d(0x7CB9, 0x7E06, "objetos_nivel", "Los 83 objetos del nivel: tipo, Y y X de 16 bits; 0xFF acaba")
    F.append((0x7CB9, "4"))
    d(0x7E06, 0x7E67, "texto_final", "El letrero del final de la parte 1: AEROMOTO M 6147 IX LOCALIZADA. PROXIMO "
      "OBJETIVO: DESTRUIR JEFE MUTANTE Y LOCALIZAR CIENTIFICOS")
    d(0x7E67, 0x7E80, "movimientos", "Los movimientos del jugador sin disparo: direccion pulsada y rutina; 0xFF acaba")
    F.append((0x7E67, "1,w1"))
    d(0x7E80, 0x7E9C, "disparos", "Los disparos del jugador segun la direccion: direccion y rutina; 0xFF acaba")
    F.append((0x7E80, "1,w1"))
    d(0x81D5, 0x822F, "grupos", "Los 9 grupos de objetos que sueltan los generadores (10 bytes: cuantos, separacion, "
      "fichas, objeto)")
    F.append((0x81D5, "10"))
    d(0x822F, 0x823C, "teclas_charly", "El truco: C, H, A, R, L, Y (mascara y fila)")
    d(0x823C, 0x8245, "teclas_egos", "El truco: E, G, O, S (mascara y fila)")
    fin_col = 0x8265
    d(0x8245, fin_col, "columnas_choque", "Los bloques de choque de cada tramo de 128 puntos del nivel: 16 palabras")
    F.append((0x8245, "w8"))
    listas = sorted(set(w(0x8245 + 2 * i) for i in range(16)))
    rects = set()
    for i, l in enumerate(listas):
        n = m[l]
        fin = l + 1 + 2 * n
        d(l, fin, "choque_%04x" % l, "Los %d bloques de choque del tramo (palabras)" % n)
        for k in range(n):
            rects.add(w(l + 1 + 2 * k))
    ult = max(l + 1 + 2 * m[l] for l in listas)
    rr = sorted(rects)
    d(ult, 0x856C, "bloques_choque", "Los %d bloques de choque: X izquierda y derecha (16 bits), Y de arriba y de "
      "abajo, y su clase (0x40 suelo, 0x80 techo, 0x10/0x20 lados; bits 0-3: 1 mortal)" % len(rr))
    F.append((ult, "w2,3"))
    d(0x856C, 0x8D6D, "caracteres", "Los 256 caracteres del fondo (8 bytes cada uno); el 0 es el blanco")
    F.append((0x856C, "8"))
    # trozos citados por el codigo entre las tablas de movimiento y los grupos
    cs = citas(os.path.join(RAIZ, "src", "p1.asm"), os.path.join(RAIZ, "work", "p1.trace.json"))
    por = {}
    for v, ad, ins, rut in cs:
        por.setdefault(v, []).append((ad, ins, rut))
    corte = sorted(v for v in por if 0x7E9C <= v < 0x81D5)
    for i, v in enumerate(corte):
        fin = corte[i + 1] if i + 1 < len(corte) else 0x81D5
        usos = por[v]
        ins = usos[0][1]
        if v in ESPECIALES:
            nom, que = ESPECIALES[v]
            d(v, fin, nom, que)
            continue
        if ins.startswith("ld iy"):
            que = "Animacion (velocidad, dibujos por lado y tramos de movimiento)"
            nom = "anim_%04x" % v
        else:
            que = "Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo)"
            nom = "obj_%04x" % v
        rutinas = sorted(set(u[2] for u in usos))
        d(v, fin, nom, "%s: la usa %s" % (que, ", ".join(rutinas[:3])))
    # ------------------------------------------------ la presentacion
    d(0x94D5, 0x9645, "letras_titulo", "Las letras del titulo grande (8 bytes, desde '0')")
    F.append((0x94D5, "8"))
    d(0x9645, 0x97B5, "colores_titulo", "Los colores de las letras del titulo (8 bytes)")
    F.append((0x9645, "8"))
    d(0x97B5, 0x9805, "cifras", "Las cifras 0-9 de los textos (8 bytes)")
    F.append((0x97B5, "8"))
    d(0x9805, 0x98D5, "letras", "Las letras A-Z de los textos (8 bytes)")
    F.append((0x9805, "8"))
    d(0x98D5, 0x996F, "texto_titulo", "El titulo grande: 11 filas de 14 letras de 0x94D5 (MUTAN ZONE y el rotulo)")
    F.append((0x98D5, "14"))
    d(0x996F, 0x997D, "texto_tiempo", "0xFF, fila 0, columna 0x12, 'TIEMPO 120' y 0: el texto del minijuego")
    d(0x997D, 0x998A, "objetos_presentacion_l", "Los objetos de la presentacion (tipo, Y, X): el cursor y dos mas")
    d(0x998A, 0x9990, "anims_presentacion", "Dos animaciones de la presentacion (0x998A y 0x998D)")
    # ------------------------------------------------ musica
    entradas = [0xA441, 0xA460, 0xA477, 0xA4AC, 0xA543, 0xA6CC, 0xA746, 0xA74D, 0xA767, 0xA777, 0xA791]
    guion, tablas_env, ordenes = recorre(m, entradas)
    ini = sorted(set(entradas))
    for i, e in enumerate(ini):
        fin = ini[i + 1] if i + 1 < len(ini) else 0xA7A7
        # dentro del tramo, las envolventes van aparte
        trozos = [e] + sorted(t for t in tablas_env if e < t < fin) + [fin]
        partes = []
        a = e
        for t in sorted(t for t in tablas_env if e <= t < fin):
            if t > a:
                partes.append((a, t, "g"))
            partes.append((t, tablas_env[t], "e"))
            a = tablas_env[t]
        if a < fin:
            partes.append((a, fin, "g"))
        for x, y, k in partes:
            if k == "g":
                d(x, y, "guion_%04x" % x, "Guion de musica o efecto de 0x%04X (ordenes del interprete 0xA2B7)" % e)
            else:
                d(x, y, "env_%04x" % x, "Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81 acaba")
    d(0xA05E, 0xA07C, "ordenes_musica", "Las 15 ordenes del interprete de musica (0x00, 0x02 ... 0x1C)")
    F.append((0xA05E, "w8"))
    d(0xA07C, 0xA07D, "env_vacia", "La envolvente vacia (0x80): la que tiene un canal recien preparado")
    # ------------------------------------------------ RAM y graficos del marco
    d(0xA7A7, 0xAB0D, "ram", "Las variables y las fichas de objetos (0xA7A7-0xAB5D): en la cinta, relleno de 0xFF; "
      "el juego lo borra al arrancar")
    d(0xAB0D, 0xAF0D, "dibujos_marcador", "Los dibujos del tercio de abajo de la pantalla (el marcador), 0x400 "
      "bytes que van a la VRAM 0x1400 antes de que esta memoria pase a ser fichas y bufer")
    F.append((0xAB0D, "8"))
    d(0xAF0D, 0xB30D, "colores_marcador", "Los colores del marcador (VRAM 0x3400)")
    F.append((0xAF0D, "8"))
    d(0xB30D, 0xB76D, "dibujos_marco", "Los dibujos de los caracteres del marco (desde '0', 8 bytes)")
    F.append((0xB30D, "8"))
    d(0xB76D, 0xBBCD, "colores_marco", "Los colores de los caracteres del marco")
    F.append((0xB76D, "8"))
    d(0xBBCD, 0xBBCF, "tamano_marco", "0x20 y 0x14: el ancho y el alto del mapa del marco (el codigo los pone a mano)")
    d(0xBBCF, 0xBE4F, "mapa_marco", "El mapa del marco: 20 filas de 32 caracteres ('0' + numero; por debajo de '0', "
      "nada)")
    F.append((0xBBCF, "32"))
    d(0xBE4F, 0xBFFF, "relleno_final", "Relleno de 0xFF hasta el final del bloque (es el bufer de la zona de juego)")
    return D, F


def nombres_mano(mod):
    """Nombre y descripcion de cada rutina (lineas L de src/<mod>.mano)."""
    out = {}
    for ln in open(os.path.join(RAIZ, "src", mod + ".mano"), encoding="utf-8"):
        q = ln.split(None, 3)
        if len(q) >= 3 and q[0] == "L":
            out[q[2]] = q[3].strip() if len(q) > 3 else ""
    return out


def por_citas(mod, D, zona, especiales, usados):
    """Parte la zona [a, b) por las direcciones que cita el codigo: cada trozo, con la rutina que lo usa."""
    a0, a1 = zona
    cs = citas(os.path.join(RAIZ, "src", mod + ".asm"), os.path.join(RAIZ, "work", mod + ".trace.json"))
    nom = nombres_mano(mod)
    por = {}
    for v, ad, ins, rut in cs:
        por.setdefault(v, []).append((ad, ins, rut))
    cortes = sorted(set([v for v in por if a0 <= v < a1] + [v for v in especiales if a0 <= v < a1]
                        + [a0]))
    for i, v in enumerate(cortes):
        fin = cortes[i + 1] if i + 1 < len(cortes) else a1
        if any(x <= v < y for x, y in usados):
            continue
        if v in especiales:
            n, t = especiales[v]
            D.append((v, fin, n, t))
            continue
        usos = por.get(v, [])
        if not usos:
            D.append((v, fin, "datos_%04x" % v, "Datos detras de la tabla anterior (los lee la misma rutina)"))
            continue
        ins = usos[0][1]
        rut = sorted(set(u[2] for u in usos))
        que = "; ".join("%s (%s)" % (r, nom.get(r, "")[:60]) if not r.startswith("L_") else r for r in rut[:2])
        if ins.startswith("ld iy"):
            n = "anim_%04x" % v
            t = "Animacion o tabla que recorre IY: la usa %s" % que
        elif ins.startswith(("ld hl", "ld de")):
            n = "tabla_%04x" % v
            t = "Tabla o objeto que se suelta: lo usa %s" % que
        else:
            n = "dato_%04x" % v
            t = "Lo usa %s" % que
        D.append((v, fin, n, t))


def p2():
    m = open(os.path.join(RAIZ, "work", "mem_b.bin"), "rb").read()

    def w(a):
        return m[a] | m[a + 1] << 8
    D, F = [], []

    def d(a, b, nom, txt):
        D.append((a, b, nom, txt))
    d(0x0100, 0x0103, "jp_cargador", "jp 0xC000: los tres primeros bytes del bloque; el cargador salta a 0x0103")
    d(0x0465, 0x0466, "ret_suelto", "Un ret (0xC9) que no ejecuta nadie, detras de la ultima rutina de la pagina 0")
    r = banco(m, 0x466, 48, 0x06B8)
    d(0x0466, 0x04C6, "dibujos_por_tipo", "Los dibujos de cada tipo de objeto: 48 palabras, cada una a la tabla de su tipo")
    tablas = sorted(set(r["tipos"]))
    usan = {}
    for k, t in enumerate(r["tipos"]):
        usan.setdefault(t, []).append(k)
    for i, t in enumerate(tablas):
        fin = tablas[i + 1] if i + 1 < len(tablas) else 0x06B8
        d(t, fin, "dibujos_t%02d" % usan[t][0], "Los dibujos del tipo %s: %d palabras (bit 15: se pinta girado)"
          % (", ".join(str(x) for x in usan[t]), (fin - t) // 2))
        F.append((t, "w8"))
    d(0x06B8, 0x06DA, "camino_visor", "El camino del visor: tramos (pasos, dy, dx) hasta 0xFF y dos palabras (el mismo "
      "camino y el siguiente); dos zigzags, 0x06B8 y 0x06C9")
    for a, f in r["dibujos"].items():
        d(a, f[2], "dib_%04x" % a, "Dibujo de %d x %d puntos (%d filas de %d bytes: dibujo y mascara de 4 puntos)"
          % (f[0] * 4, f[1], f[1], f[0]))
        F.append((a, "2,%d" % f[0]))
    for a, f in r["compuestos"].items():
        if f[0] == "piezas":
            d(a, f[2], "comp_%04x" % a, "Dibujo compuesto de %d piezas (dy, dx, dx girado, dibujo)" % f[1])
            F.append((a, "2,5"))
        else:
            d(a, f[2], "comp_%04x" % a, "Dibujo compuesto: el dibujo 0x%04X y la lista de piezas 0x%04X" % (f[1], w(a + 3)))
    d(0x436F, 0x4377, "bit_de_columna", "Los bits de columna (0x80 ... 0x01) de las variantes del mapa: la parte 2 no "
      "tiene variantes y no los lee nadie")
    d(0x4463, 0x4603, "filas_vram", "La direccion en la VRAM de cada fila de puntos de la pantalla")
    F.append((0x4463, "w8"))
    d(0x4603, 0x4703, "volteo", "Cada byte con sus dos mitades de 4 puntos dadas la vuelta (desde 0x4683, de -128 a +127)")
    F.append((0x4603, "16"))
    d(0x4703, 0x4803, "siluetas", "La tabla de 0x4783 (de -128 a +127) que usa el pintado de los dibujos girados")
    F.append((0x4703, "16"))
    d(0x4803, 0x4805, "media_col", "0x4803: 0xFF si el dibujo cae en media columna impar (y 0x4804 sin uso)")
    d(0x4E72, 0x5E72, "mapa", "El nivel: 8 filas de 0x200 bloques de 16 x 16 puntos (el bloque, de 0x5E72)")
    F.append((0x4E72, "32"))
    d(0x5E72, 0x624A, "bloques", "Los 246 bloques: 4 caracteres de 0x76AF (arriba izquierda, arriba derecha, abajo "
      "izquierda, abajo derecha)")
    F.append((0x5E72, "4"))
    d(0x624A, 0x624B, "decorados", "La lista de decorados fijos, vacia: 0xFF")
    d(0x624B, 0x62BE, "texto_letrero", "El letrero de la presentacion: PULSA RETURN PARA COMENZAR, y las teclas (Q "
      "ARRIBA, A BOMBAS, O IZQUIERDA, P DERECHA, SPC MISILES, BS COMENZAR, STOP PARADA)")
    d(0x62BE, 0x649E, "mapa_final", "La pantalla del final: 16 filas de 30 caracteres (de 0x7D3F)")
    F.append((0x62BE, "30"))
    d(0x649E, 0x64A9, "restos_final", "11 bytes que no lee nadie: 0x1E y 0x10 (el ancho y el alto del mapa del final, "
      "que el codigo pone a mano) y nueve mas")
    d(0x64A9, 0x65F9, "descriptores", "Los 48 tipos de objeto, 7 bytes: marca, manejador de cada cuadro, de arranque "
      "y tabla de estados")
    F.append((0x64A9, "1,w3"))
    d(0x65F9, 0x6627, "estados", "Las tablas de estados: una palabra por estado")
    F.append((0x65F9, "w8"))
    d(0x6627, 0x66A0, "sucios", "Los rectangulos sucios del cuadro (cuantos y 30 de 4 bytes): variables en medio "
      "del programa")
    d(0x6E6A, 0x6ECA, "tamanos", "Alto y ancho de cada tipo de objeto, para los choques")
    F.append((0x6E6A, "2"))
    d(0x6ECA, 0x6EDB, "teclas_juego", "Las 8 teclas del juego (mascara y fila): BS, STOP, ENTER, espacio, P, O, A, Q")
    a = 0x6EDB
    while m[a] != 0xFF:
        a += 4
    d(0x6EDB, a + 1, "objetos_nivel", "Los %d objetos del nivel: tipo, Y y X de 16 bits; 0xFF acaba" % ((a - 0x6EDB) // 4))
    F.append((0x6EDB, "4"))
    usados = [(x, y) for x, y, n, t in D]
    especiales = {
        0x6FEC: ("texto_final", "El texto del final: OPERA SOFT y MCMLXXXVIII (0xFF fila columna delante de cada uno)"),
        0x7004: ("fin_texto_final", "El final del texto del final ('VIII' y el 0): el codigo busca los puntos de control "
                 "desde aqui, 5 bytes antes del primero"),
        0x7009: ("puntos_control", "Los puntos de control: X del fondo, Y, bandas y numero (5 bytes); 0xFFFF acaba"),
        0x7029: ("movimientos", "Los movimientos de la aeromoto: direccion pulsada y rutina; 0xFF acaba"),
        0x7161: ("interruptores", "Los 9 interruptores: encendido (0/1) y su X (3 bytes)"),
        0x7181: ("puertas", "Las puertas: cuantos interruptores, X de la puerta y la lista de sus interruptores (5 bytes)"),
        0x7272: ("grupos", "Los grupos que sueltan los generadores (palabras a cada grupo)"),
        0x72BA: ("teclas_charly", "El truco: C, H, A, R, L, Y (mascara y fila)"),
        0x72C7: ("teclas_egos", "El truco: E, G, O, S (mascara y fila)"),
        0x72D0: ("choque_interruptores", "Los bloques de los interruptores de cada tramo de 128 puntos: 16 palabras"),
        0x7358: ("columnas_choque", "Los bloques de choque de cada tramo de 128 puntos: 16 palabras"),
        0x76AF: ("caracteres", "Los caracteres del fondo (8 bytes cada uno); el 0 es el blanco"),
        0x7D3F: ("caracteres_final", "Los caracteres de la pantalla del final (8 bytes)"),
        0x804F: ("colores_final", "Los colores de los caracteres de la pantalla del final (8 bytes)"),
    }
    por_citas("p2", D, (0x6EDB, 0x84CF), especiales, usados)
    usados = [(x, y) for x, y, n, t in D]
    esp2 = {
        0x8C96: ("brujulas_dir", "Las 4 direcciones del laberinto: la tabla de lo que se ve en cada una"),
        0x8C9E: ("pasos_dir", "El paso (fila, columna) de cada direccion"),
        0x8CDE: ("vidas_laberinto", "Las 10 casillas del laberinto con vida (fila, columna; bit 7: cogida)"),
        0x8D01: ("caracteres_vista", "Los caracteres de la vista del pasillo"),
        0x8D31: ("mapa_vista", "La vista del pasillo: 11 filas de 17 caracteres"),
        0x8E21: ("mapa_laberinto", "El laberinto: 32 x 32 casillas, un bit cada una (1 = pared)"),
        0x8EA1: ("rosas", "Las 4 rosas de los vientos de la brujula, una por direccion"),
        0x8F6B: ("cifras", "Las cifras 0-9 de los textos (8 bytes)"),
        0x8FBB: ("letras", "Las letras A-Z de los textos (8 bytes)"),
        0x908B: ("texto_tiempo", "0xFF, fila 0, columna 0x12, 'TIEMPO 240' y 0: el texto del laberinto"),
    }
    por_citas("p2", D, (0x8C96, 0x9099), esp2, usados)
    d(0x90FF, 0x9100, "byte_90ff", "Un byte suelto entre dos rutinas (0xF5, como en la parte 1): no lo lee nadie")
    d(0x935E, 0x9366, "bits_direccion", "GTSTCK 1-8 a bits: arriba 1, arriba-der 9, der 8, abajo-der 0x0A, abajo 2, "
      "abajo-izq 6, izq 4, arriba-izq 5")
    d(0x95C2, 0x95CB, "colores_teclas", "Los colores de las teclas 1-9")
    d(0x95CB, 0x95DE, "teclas_color", "9 teclas: del 9 al 1 (mascara y fila del teclado)")
    d(0x95DE, 0x95DF, "color_zona", "El color de la zona de juego")
    d(0x960F, 0x9633, "rayas_brujula", "Las 12 rayas de la brujula: direccion de VRAM y mascara (3 bytes)")
    F.append((0x960F, "w1,1"))
    d(0x9703, 0x970B, "mascaras_fundido", "Las 8 mascaras del fundido a negro del final")
    d(0x98B2, 0x9991, "relleno_aparcados", "Relleno de 0xFF: la cola de la lista de aparcados, que empieza en 0x97B1 "
      "encima del codigo de arranque (que solo se usa una vez)")
    d(0x9991, 0x99AF, "ordenes_musica", "Las 15 ordenes del interprete de musica (0x00, 0x02 ... 0x1C)")
    F.append((0x9991, "w8"))
    d(0x99AF, 0x99B0, "env_vacia", "La envolvente vacia (0x80)")
    cs = citas(os.path.join(RAIZ, "src", "p2.asm"), os.path.join(RAIZ, "work", "p2.trace.json"))
    entradas = sorted(set(v for v, ad, ins, rut in cs if 0x9D74 <= v < 0x9FD6))
    guion, tablas_env, ordenes = recorre(m, entradas)
    ini = entradas
    for i, e in enumerate(ini):
        fin = ini[i + 1] if i + 1 < len(ini) else 0x9FD6
        a = e
        for t in sorted(t for t in tablas_env if e <= t < fin):
            if t > a:
                d(a, t, "guion_%04x" % a, "Guion de musica o efecto de 0x%04X (ordenes del interprete 0x9BEA)" % e)
            d(t, tablas_env[t], "env_%04x" % t, "Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81 acaba")
            a = tablas_env[t]
        if a < fin:
            d(a, fin, "guion_%04x" % a, "Guion de musica o efecto de 0x%04X (ordenes del interprete 0x9BEA)" % e)
    d(0x9FD6, 0xA7C6, "ram", "Las variables y las fichas de objetos: en la cinta, relleno; el juego lo borra al arrancar")
    d(0xA7C6, 0xABC6, "dibujos_marcador", "Los dibujos del tercio de abajo de la pantalla (VRAM 0x1400)")
    F.append((0xA7C6, "8"))
    d(0xABC6, 0xAFC6, "colores_marcador", "Los colores del marcador (VRAM 0x3400)")
    F.append((0xABC6, "8"))
    d(0xAFC6, 0xB426, "dibujos_marco", "Los dibujos de los caracteres del marco (desde '0', 8 bytes)")
    F.append((0xAFC6, "8"))
    d(0xB426, 0xB886, "colores_marco", "Los colores de los caracteres del marco")
    F.append((0xB426, "8"))
    d(0xB886, 0xB888, "tamano_marco", "El ancho y el alto del mapa del marco (el codigo los pone a mano)")
    d(0xB888, 0xBB08, "mapa_marco", "El mapa del marco: 20 filas de 32 caracteres")
    F.append((0xB888, "32"))
    d(0xBB08, 0xBFFF, "relleno_final", "Relleno hasta el final del bloque (es el bufer de la zona de juego)")
    return D, F


def main():
    mod = sys.argv[1]
    D, F = {"p1": p1, "p2": p2}[mod]()
    D.sort()
    # comprueba que no se pisan
    for (a, b, n, t), (c, e, n2, t2) in zip(D, D[1:]):
        if c < b:
            raise SystemExit("se pisan %s 0x%04X-0x%04X y %s 0x%04X" % (n, a, b, n2, c))
    with open(os.path.join(RAIZ, "src", mod + ".datos"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# Generado por tools/datos.py: no tocar a mano\n")
        for a, b, n, t in D:
            f.write("D 0x%04X 0x%04X %s  %s\n" % (a, b, n, t))
        for a, s in sorted(F):
            f.write("F 0x%04X %s\n" % (a, s))
    print(mod, len(D), "zonas de datos,", len(F), "anchos de fila")


if __name__ == "__main__":
    main()
