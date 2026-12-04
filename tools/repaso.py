#!/usr/bin/env python3
"""El repaso, medido en el emulador (tools/mz_run.py): cada afirmacion de la pagina de secretos con su prueba.

  vidas_minijuego   la partida empieza con las vidas que deja la presentacion (parte 1 y parte 2)
  charly            C+H+A+R+L+Y en la presentacion: morir no quita vidas
  egos              E+G+O+S en la partida: el choque con un enemigo no mata
  colores           las teclas 1-9 cambian el color de la zona de juego (0x9F3F)
  tab               TAB empieza la partida como ENTER

Uso: repaso.py [prueba ...]      (imprime cada medida; sale con error si alguna no se cumple)
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mz_run import MutanZone, pulsa  # noqa: E402

P1 = dict(vidas=0xA7CE, por_muerte=0xA7AC, tocado=0xA7A9, color=0x9F3F, estado_j=0xA87F, inicio_juego=0x013D,
          titulo_cuadro=0x91FE)
P2 = dict(vidas=0x9FFE, por_muerte=0x9FDB, tocado=0x9FD8, color=0x95DE, inicio_juego=0x013D)


def entra(g, tecla="ret", inicio=0x013D, tope=1500):
    """Mantiene la tecla hasta que empieza el bucle de juego; devuelve las vidas que hay en ese momento."""
    visto = []
    g.ganchos[inicio] = lambda m: visto.append(m.mem[P1["vidas"]] if m.cara == "a" else m.mem[P2["vidas"]])
    n = 0
    while not visto and n < tope:
        pulsa(g, [tecla] if (n // 10) % 2 == 0 else [])
        g.un_cuadro()
        n += 1
    del g.ganchos[inicio]
    pulsa(g, [])
    return visto[0] if visto else None


def a_la_partida(g, teclas_pres=None, cuadros_pres=600, semilla=1, arranque=("ret",)):
    """Juega la presentacion al azar (o con teclas fijas) y entra en la partida; devuelve las vidas al salir de la
    presentacion y al empezar el bucle de juego."""
    r = random.Random(semilla)
    acc = [["espacio"], ["q"], ["a"], ["o"], ["p"], ["q", "espacio"], ["p", "espacio"], []]
    for i in range(cuadros_pres):
        if teclas_pres is not None:
            pulsa(g, teclas_pres)
        elif i % 10 == 0:
            pulsa(g, r.choice(acc))
        g.un_cuadro()
    return g


def vidas_minijuego():
    ok = True
    for semilla in (1, 2, 3):
        g = MutanZone("a")
        g.carga()
        a_la_partida(g, semilla=semilla, cuadros_pres=900)
        antes = g.mem[P1["vidas"]]
        v = entra(g)
        print("  parte 1, semilla %d: %d vidas en el minijuego, %s al empezar la partida" % (semilla, antes, v))
        ok &= v == antes
    return ok


def charly():
    g = MutanZone("a")
    g.carga()
    g.cuadros(150)
    pulsa(g, ["c", "h", "a", "r", "l", "y"])
    g.cuadros(8)
    pulsa(g, [])
    por = g.mem[P1["por_muerte"]]
    print("  0xA7AC tras C+H+A+R+L+Y en la presentacion: %d" % por)
    # a la partida y a morir: sin tocar nada el jugador acaba cayendo o tocado
    entra(g)
    v0 = None
    muertes = []
    g.ganchos[0x3A1A] = lambda m: muertes.append((m.cuadro, m.mem[P1["vidas"]]))
    for _ in range(3000):
        g.un_cuadro()
        if v0 is None and g.pc != 0:
            v0 = g.mem[P1["vidas"]]
    print("  muertes (cuadro, vidas): %s; vidas al final: %d" % (muertes[:5], g.mem[P1["vidas"]]))
    return por == 0 and len(muertes) > 0 and all(v == muertes[0][1] for _, v in muertes)


def egos():
    g = MutanZone("a")
    g.carga()
    g.cuadros(150)
    entra(g)
    g.cuadros(30)
    pulsa(g, ["e", "g", "o", "s"])
    g.cuadros(10)
    pulsa(g, [])
    tocado = g.mem[P1["tocado"]]
    con_truco, mata = [], []
    g.ganchos[0x4C48] = lambda m: con_truco.append(m.cuadro) if m.mem[P1["tocado"]] == 0xFF else None
    g.ganchos[0x4C62] = lambda m: mata.append(m.cuadro)
    r = random.Random(5)
    for i in range(3000):
        if i % 20 == 0:
            pulsa(g, r.choice([["p"], ["o"], ["p", "espacio"], []]))
        g.un_cuadro()
    print("  0xA7A9 tras E+G+O+S: 0x%02X; choques con el truco puesto: %d; muertes por choque: %d (cuadros %s)" % (
        tocado, len(con_truco), len(mata), mata[:3]))
    return tocado == 0xFF and len(con_truco) > 0 and not any(c in con_truco for c in mata)


def colores():
    g = MutanZone("a")
    g.carga()
    g.cuadros(150)
    entra(g)
    g.cuadros(30)
    vistos = []
    for k in "123456789":
        pulsa(g, [k])
        g.cuadros(12)
        pulsa(g, [])
        g.cuadros(6)
        vistos.append(g.mem[P1["color"]])
    print("  0x9F3F tras las teclas 1-9: %s" % " ".join("%02X" % v for v in vistos))
    tabla = [g.mem[0x9F23 + k] & 0xF0 for k in range(9)]      # la entrada 0 es la tecla 1
    print("  esperados (0x9F23, del 1 al 9): %s" % " ".join("%02X" % v for v in tabla))
    return [v & 0xF0 for v in vistos] == tabla


def tab():
    g = MutanZone("a")
    g.carga()
    g.cuadros(150)
    v = entra(g, "tab")
    print("  TAB en la presentacion: la partida empieza con %s vidas" % v)
    return v is not None


def tecla2(g, t):
    """Una pulsacion en el laberinto: hasta que cambia la posicion o la direccion (o 40 cuadros), y se suelta."""
    antes = bytes(g.mem[0xA2EA:0xA2EB]) + bytes(g.mem[0xA2F0:0xA2F2]) + bytes([g.mem[P2["vidas"]]])
    pulsa(g, [t])
    for _ in range(40):
        g.un_cuadro()
        if bytes(g.mem[0xA2EA:0xA2EB]) + bytes(g.mem[0xA2F0:0xA2F2]) + bytes([g.mem[P2["vidas"]]]) != antes:
            break
    pulsa(g, [])
    g.cuadros(12)


def p2_vida_laberinto():
    from laberinto import camino, carga
    g = MutanZone("b")
    g.carga()
    g.cuadros(200)
    v0 = g.mem[P2["vidas"]]
    vidas = carga()[1]
    pos, d = (5, 18), 1
    cogidas = 0
    for v in vidas[:2]:
        for t in camino(pos, d, v):
            tecla2(g, t)
        pos, d = (g.mem[0xA2F0], g.mem[0xA2F1]), g.mem[0xA2EA]
        tecla2(g, "espacio")
        cogidas += 1
    v1 = g.mem[P2["vidas"]]
    tecla2(g, "espacio")                  # otra vez en la misma: nada
    v2 = g.mem[P2["vidas"]]
    v = entra(g, "ret")
    print("  parte 2: %d vidas al llegar; tras coger %d en el laberinto %d (repetir no suma: %d); la partida empieza "
          "con %s" % (v0, cogidas, v1, v2, v))
    return v1 == v0 + cogidas and v2 == v1 and v == v1


def p2_trucos():
    g = MutanZone("b")
    g.carga()
    g.cuadros(200)
    pulsa(g, ["c", "h", "a", "r", "l", "y"])
    g.cuadros(20)
    pulsa(g, [])
    ch = g.mem[P2["por_muerte"]]
    entra(g, "ret")
    g.cuadros(30)
    pulsa(g, ["e", "g", "o", "s"])
    g.cuadros(10)
    pulsa(g, [])
    eg = g.mem[P2["tocado"]]
    print("  parte 2: 0x9FDB tras C+H+A+R+L+Y en el laberinto = %d; 0x9FD8 tras E+G+O+S en la partida = 0x%02X" % (ch, eg))
    return ch == 0 and eg == 0xFF


def continua():
    """Con un punto de control (0xA7AB puesto a mano, el 2: X 0x021E) y una vida, al morir sale la cuenta de 9 a 0 y
    BS vuelve a la presentacion sin perder el punto, y la partida siguiente empieza en el (0x01C6)."""
    g = MutanZone("a")
    g.carga()
    g.cuadros(150)
    entra(g)
    g.cuadros(20)
    g.mem[0xA7AB] = 10
    g.mem[P1["vidas"]] = 0                   # sin vidas: la siguiente muerte acaba la partida
    cuenta, empieza = [], []
    g.ganchos[0x02E1] = lambda m: cuenta.append(m.a)
    for _ in range(4000):
        g.un_cuadro()
        if cuenta:
            break
    pulsa(g, ["bs"])
    g.ganchos[0x01C6] = lambda m: empieza.append(m.mem[0xA7AB])
    g.cuadros(30)
    pulsa(g, [])
    entra(g)                                  # BS lleva a la presentacion; con ENTER, a la partida
    x = g.mem[0xA889] | g.mem[0xA88A] << 8
    print("  cuenta: %s; con BS la partida coloca al jugador desde el punto %s (X del fondo 0x%04X)" % (
        [chr(c) for c in cuenta[:2]], empieza[:1], g.mem[0xA7EB] | g.mem[0xA7EC] << 8))
    return bool(cuenta) and empieza[:1] == [10]


PRUEBAS = {"vidas_minijuego": vidas_minijuego, "charly": charly, "egos": egos, "colores": colores, "tab": tab,
           "p2_vida_laberinto": p2_vida_laberinto, "continua": continua, "p2_trucos": p2_trucos}


def main():
    malas = []
    for n in (sys.argv[1:] or list(PRUEBAS)):
        print(n)
        ok = PRUEBAS[n]()
        print("  ->", "SE CUMPLE" if ok else "NO SE CUMPLE")
        if not ok:
            malas.append(n)
    sys.exit(1 if malas else 0)


if __name__ == "__main__":
    main()
