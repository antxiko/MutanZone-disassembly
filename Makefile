# Mutan Zone (Opera Soft, 1989, MSX) - desensamblado
#
# La cinta tiene dos caras, una por parte del juego, y cada una lleva lo mismo: el cargador (un BIN de 1 KB en
# 0xC000), una pantalla de carga de 0x1800 bytes y la parte entera en dos bloques sin cabecera (0x3F00 bytes que van
# a 0x0100, con RAM en la pagina 0, y 0x7FFF que van a 0x4000). El cargador es el mismo en las dos caras.
#
# `make` extrae los bloques, traza el codigo, genera los listados y comprueba que al ensamblarlos y montar las
# cintas salen EXACTAMENTE las dos originales, byte a byte.
#
# Las cintas no se distribuyen: hacen falta en la raiz como mutanzone_a.tsx y mutanzone_b.tsx.

TSX_A := mutanzone_a.tsx
TSX_B := mutanzone_b.tsx
SHA_A := 940b5ea2c86ee0236bc784a4036bd2cfcf5ebb5a8452344bb6b2465dd967b9df
SHA_B := 008ff28a1aa52831ff7295c00be0fbb51c75e8ec14c8135aa81ea90643898c39
SYMS  := work/msx.sym
PY    ?= python3
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe

.PHONY: all cinta extract trazado listados notas verify sanity test densidad clean imagenes musica gif web

all: verify sanity test

cinta:
	@for f in "$(TSX_A) $(SHA_A)" "$(TSX_B) $(SHA_B)"; do set -- $$f; \
	  if [ ! -f "$$1" ]; then \
	    echo ""; echo "  Falta la cinta $$1, que este repositorio NO distribuye."; \
	    echo "  Es Mutan Zone (Opera Soft, 1989) para MSX, una cara por fichero TSX; sha256:"; \
	    echo "      $$2"; echo ""; exit 1; fi; \
	  echo "$$2  $$1" | shasum -a 256 -c - >/dev/null 2>&1 || echo "  AVISO: $$1 no da el sha256 esperado"; \
	done

extract: work/.extraido
work/.extraido: tools/tsx_parse.py tools/prepara.py | cinta
	@mkdir -p work
	$(PY) tools/tsx_parse.py $(TSX_A) extracted/a --manifest >/dev/null
	$(PY) tools/tsx_parse.py $(TSX_B) extracted/b --manifest >/dev/null
	$(PY) tools/prepara.py
	@touch $@

# ------------------------------------------------------------------ trazado
# Los puntos de entrada de cada parte salen de las tablas del juego (tools/entradas.py): descriptores de objeto,
# tablas de estados, comandos de musica y movimientos del jugador, que se saltan con jp (hl).
work/%.trace.json: src/%.entries src/%.nocode tools/z80trace.py work/.extraido
	$(PY) tools/z80trace.py work/$*.raw $(ORG_$*) src/$*.entries work/$* src/$*.nocode >/dev/null

ORG_cargador   := 0xBFFA
ORG_pantalla_a := 0xA000
ORG_pantalla_b := 0xA000
ORG_p1         := 0x0100
ORG_p2         := 0x0100

trazado: work/cargador.trace.json work/pantalla_a.trace.json work/pantalla_b.trace.json work/p1.trace.json work/p2.trace.json

# ----------------------------------------------------------------- listados
src/%.asm: work/%.trace.json src/%.notes tools/mkasm.py
	$(PY) tools/mkasm.py work/$*.raw $(ORG_$*) work/$*.trace.json src/$*.notes $(SYMS) $@ "$(TIT_$*)"

TIT_cargador   := MUTAN ZONE - MSX - el cargador de la cinta (igual en las dos caras)
TIT_pantalla_a := MUTAN ZONE - MSX - la pantalla de carga de la cara A
TIT_pantalla_b := MUTAN ZONE - MSX - la pantalla de carga de la cara B
TIT_p1         := MUTAN ZONE - MSX - parte 1 (cara A)
TIT_p2         := MUTAN ZONE - MSX - parte 2 (cara B)

listados: src/cargador.asm src/pantalla_a.asm src/pantalla_b.asm src/p1.asm src/p2.asm

# Las notas de cada modulo: lo escrito a mano (src/<m>.mano), los datos sacados de su estructura (src/<m>.datos,
# tools/datos.py) y los comentarios automaticos (tools/anota.py: nombres de rutina, variables, campos de ficha y de
# canal). Se rehacen con `make notas` (necesitan el listado ya generado, que va en el repositorio).
notas:
	$(PY) tools/datos.py p1
	$(PY) tools/datos.py p2
	$(PY) tools/anota.py

# La prueba que decide si el desensamblado es fiable: cada listado da su binario, y con ellos se montan las dos
# cintas, que tienen que salir identicas a las originales.
verify: listados
	@sh tools/verify_build.sh src/cargador.asm   work/cargador.raw   0xBFFA
	@sh tools/verify_build.sh src/pantalla_a.asm work/pantalla_a.raw 0xA000
	@sh tools/verify_build.sh src/pantalla_b.asm work/pantalla_b.raw 0xA000
	@sh tools/verify_build.sh src/p1.asm         work/p1.raw         0x0100
	@sh tools/verify_build.sh src/p2.asm         work/p2.raw         0x0100
	$(PY) tools/monta_cintas.py

sanity: trazado
	@echo "=================================================================="
	@echo " ningun byte declarado como datos puede salir como codigo"
	@echo "=================================================================="
	@for m in cargador p1 p2; do $(PY) tools/check_trace.py work/$$m.trace.json src/$$m.nocode || exit 1; done
	@$(PY) tools/check_datos_como_codigo.py work src
	@echo "=================================================================="
	@echo " ningun punto de entrada puede caer dentro de una zona de datos"
	@echo "=================================================================="
	@for m in cargador p1 p2; do $(PY) tools/check_entradas.py src/$$m.entries src/$$m.notes src/$$m.nocode || exit 1; done
	@echo "=================================================================="
	@echo " ni un byte de las cintas sin asignar"
	@echo "=================================================================="
	@$(PY) tools/presupuesto.py work src

densidad:
	@for m in cargador p1 p2; do echo "== $$m"; $(PY) tools/densidad.py src/$$m.asm; done

test:
	@$(PY) -m unittest discover -s tests -v

clean:
	rm -rf extracted work/*.trace.json work/*.blocks work/*.raw work/.extraido

# ---------------------------------------------------------------------------
# Lo que sale de ejecutar la cinta, y la web
# ---------------------------------------------------------------------------
# Las imagenes, los GIF y las MP3 salen del emulador propio y de los datos (necesitan numpy, PIL y lameenc: el python
# de Programs). En el repositorio solo van las paginas en markdown; GitHub Pages las convierte con Jekyll
# (tools/jekyll.py escribe su configuracion y plantillas) y la portada la monta make_web.py.
imagenes: work/.extraido
	$(PYIMG) tools/imagenes.py docs/imagenes

gif: work/.extraido
	$(PYIMG) tools/gifs.py docs/imagenes

musica: work/.extraido
	$(PYIMG) tools/musica.py docs/musica

JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf work/_site
	$(JEKYLL) build -s docs -d work/_site
	python3 tools/check_enlaces.py work/_site
