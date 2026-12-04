; ==========================================================================
; MUTAN ZONE - MSX - parte 1 (cara A)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00100


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l0400h:	equ 0x00400
la058h:	equ 0x0a058

; ----------------------------------------------------------------------
; DATOS jp_cargador: jp 0xC000: los tres primeros bytes del bloque; el
;   cargador salta a 0x0103, no a 0x0100
;   0x0100..0x0103  (3 bytes)
DATA_jp_cargador:
	defb 0c3h,000h,0c0h	; 0100

; ======================================================================
; CODIGO 0x0103..0x041b  (792 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE Y BUCLE PRINCIPAL =====
; ----------------------------------------------------------------------
arranque:		; Entrada desde el cargador: pila propia en 0xC500 y todo el sistema en marcha (0xA020)
	di			;0103   ; sin interrupciones hasta que el juego ponga las suyas
	ld sp,0c500h		;0104   ; la pila baja desde 0xC500, justo encima del cargador
	call inicia		;0107   ; inicia: Variables a cero, interrupcion, pantalla, marco y zona de juego en bla
partida_nueva:		; Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambien tras BS o el fin)
	ld sp,0c500h		;010a   ; 0xC500 la tira de caracteres del fondo
	call borra_bufer		;010d   ; la zona de juego (el bufer de 0xB000) a cero
	call vidas_iniciales		;0110   ; 5 vidas y 1 vida por muerte
	call dibuja_marcador		;0113   ; marcador: cifra de la barra, vidas y puntos
	call musica_presentacion		;0116   ; la musica de la presentacion
	call color_zona_inicial		;0119   ; la zona de juego en blanco sobre negro mientras se monta
	call presentacion		;011c   ; la presentacion: vuelve al pulsar ENTER (partida) o BS (demo)
	call color_zona		;011f   ; la zona de juego con el color elegido (teclas 1-9)
	call variables_partida		;0122   ; variables de la partida
	call bandas_fondo		;0125   ; las tres bandas del fondo
	call vacia_objetos		;0128   ; la tabla de objetos vacia
	call crea_objetos		;012b   ; los objetos de la fase, desde la lista de 0x7CB9
	call coloca_jugador		;012e   ; el jugador, en el arranque o en el ultimo punto de control
	call inicia_mira		;0131   ; la mira del principio
	call llena_tira		;0134   ; llena_tira: Llena la tira de caracteres con las 33 columnas que se ven
	call pinta_fondo		;0137   ; el fondo de la pantalla
	call vuelca_zona		;013a   ; la zona de juego, del bufer a la VRAM
bucle_juego:		; Un cuadro de juego: teclas, trucos, pausa, la mira, el reloj y todos los objetos; cada 3 interrupciones
	ld a,(0a7a7h)		;013d   ; las teclas del cuadro anterior, para ver que se acaba de pulsar
	ld (0a7a8h),a		;0140   ; 0xA7A8 teclas del cuadro anterior
	call teclas_demo		;0143   ; las teclas del cuadro (o las de la demo)
	call truco_egos		;0146   ; el truco E+G+O+S
	call teclas_de_color		;0149   ; las teclas 1-9: color de la zona de juego
	call teclas_partida		;014c   ; BS (abandonar) y STOP (pausa)
	call mira_y_reloj		;014f   ; la mira y el reloj
	call cuadro_juego		;0152   ; el cuadro del juego: objetos, pintado y volcado
	ld e,003h		;0155   ; a 50/3 cuadros por segundo
	call espera_cuadros		;0157   ; espera_cuadros: Espera a que el contador de interrupciones 0xA7E2 llegue a E, y lo pon
	jr bucle_juego		;015a
espera_cuadros:		; Espera a que el contador de interrupciones 0xA7E2 llegue a E, y lo pone a cero
	ld a,(0a7e2h)		;015c   ; 0xA7E2 sube en cada interrupcion (0xA044)
	cp e			;015f
	jr c,espera_cuadros		;0160
	xor a			;0162
	ld (0a7e2h),a		;0163   ; 0xA7E2 contador de interrupciones
	ret			;0166
vidas_iniciales:		; 5 vidas (0xA7CE) y 1 vida por muerte (0xA7AC; el truco C+H+A+R+L+Y la pone a 0)
	ld a,005h		;0167
	ld (0a7ceh),a		;0169   ; 0xA7CE las vidas
	ld a,001h		;016c
	ld (0a7ach),a		;016e   ; 0xA7AC vidas que quita una muerte (1; 0 con el truco CHARLY)
variables_partida:		; Pone a su valor de arranque las variables de una partida
	ld bc,00620h		;0171   ; 0x0620: el contador que usa el choque con el jugador (0x4C5F lo baja a 0x20)
	ld (07c3bh),bc		;0174   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
	xor a			;0178   ; 0x9F40: tecla de color sin pulsar
	ld (09f40h),a		;0179   ; 0x9F40 rectangulos sucios del cuadro
	set 2,a		;017c   ; 0xA7F7 = 4
	ld (0a7f7h),a		;017e   ; 0xA7F7 topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	ld hl,00000h		;0181   ; el desplazamiento del fondo (0xA7EB) y los puntos (0xA7CF) a cero
	ld (0a7ebh),hl		;0184   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld (0a7cfh),hl		;0187   ; 0xA7CF los puntos
	ld a,032h		;018a   ; 0xA7CB: 50 cuadros por segmento de la barra
	ld (0a7cbh),a		;018c   ; 0xA7CB cuadros hasta el siguiente segmento (50)
	ld a,009h		;018f   ; la cifra de la barra empieza en 9
	ld (0a7cah),a		;0191   ; 0xA7CA la cifra de la barra (9)
	ld a,014h		;0194   ; y 20 segmentos
	ld (0a7c9h),a		;0196   ; 0xA7C9 segmentos de la barra (20)
	ld hl,l0400h		;0199   ; 0xA7CC = 0x0400
	ld (0a7cch),hl		;019c   ; 0xA7CC barras vacias
	ret			;019f
bandas_fondo:		; Las tres bandas del fondo empiezan en 0x0000, 0x0040 y 0x0080
	ld hl,00000h		;01a0
	ld (0a7e5h),hl		;01a3   ; 0xA7E5 origen de las bandas (fila, columna)
	ld hl,00040h		;01a6
	ld (0a7e7h),hl		;01a9   ; 0xA7E7 ancho de lo que se ve
	ld hl,00080h		;01ac
	ld (0a7e9h),hl		;01af   ; 0xA7E9 alto de lo que se ve
	ret			;01b2
coloca_jugador:		; El jugador (objeto de 0xA87D): en el arranque, o en el punto de control 0xA7AB (tabla 0x7C1B)
	ld ix,0a87dh		;01b3   ; 0xA87D la ficha del jugador
	ld a,(0a7abh)		;01b7   ; 0xA7AB: el ultimo punto de control (0 = ninguno)
	or a			;01ba
	jr nz,L_01C6		;01bb
	ld (ix+002h),003h		;01bd   ; sin punto de control: estado 3 (arranque)
	res 2,(ix+001h)		;01c1   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret			;01c5
L_01C6:
	ld iy,07c1bh		;01c6   ; con punto de control: su posicion en el fondo sale de la tabla de 0x7C1B
	ld e,a			;01ca
	ld d,000h		;01cb
	add iy,de		;01cd
	ld l,(iy+000h)		;01cf
	ld h,(iy+001h)		;01d2
	ld (0a889h),hl		;01d5   ; la del jugador y la de su copia
	ld (0a899h),hl		;01d8   ; 0xA899 la X de la ficha del visor
	call reaparece		;01db   ; el jugador listo para moverse
	jp musica_partida		;01de   ; y la musica de la partida
crea_objetos:		; Recorre la lista de objetos de la fase (0x7CB9: tipo, Y, X de 16 bits) y los pone en la tabla de 0xA88D
	ld iy,07cb9h		;01e1
	ld ix,0a87dh		;01e5   ; 0xA87D la ficha del jugador
crea_objetos_desde:		; Crea los objetos de la lista IY a partir de la ficha IX
	ld hl,0ab5eh		;01e9   ; 0xAB5E: la lista de los que quedan fuera de la pantalla
L_01EC:
	ld a,(iy+000h)		;01ec   ; 0xFF acaba la lista
	cp 0ffh		;01ef
	jr z,fin_aparcados		;01f1
	push hl			;01f3
	push iy		;01f4
	ld l,a			;01f6   ; el descriptor del tipo (0x8E71)
	call descriptor_l		;01f7   ; descriptor_l: IY = el descriptor del tipo L (0x79BD + 7*L), A = su marca
	cp 0ffh		;01fa   ; tipo sin descriptor de pantalla (0xFF): se crea ya
	jr z,L_021A		;01fc
	pop iy		;01fe
	ld l,(iy+002h)		;0200   ; la X del objeto
	ld h,(iy+003h)		;0203
	call a_la_vista		;0206   ; esta en la pantalla?
	pop hl			;0209
	jr nc,L_0213		;020a
	ld c,080h		;020c   ; fuera por la izquierda: se aparca con la marca 0x80
	call aparca		;020e   ; aparca: Copia la entrada de la lista a la de aparcados (HL): marca C, numero d
	jr siguiente_de_lista		;0211
L_0213:
	ld c,040h		;0213   ; fuera por la derecha: se aparca con la marca 0x40 y se apunta en el objeto
	call aparca_derecha		;0215   ; aparca_derecha: Aparca un objeto por la derecha: lo apunta en su ficha (0x0E/0x0F) y l
	jr crea_objeto		;0218
L_021A:
	pop iy		;021a
	pop hl			;021c
crea_objeto:		; Llena la ficha de 16 bytes del objeto IX con la entrada IY de la lista
	set 7,(ix+000h)		;021d   ; en uso y por arrancar
	set 6,(ix+000h)		;0221   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld a,(iy+000h)		;0225   ; tipo, Y y X
	ld (ix+00ah),a		;0228   ; ficha +0x0A el tipo
	ld a,(iy+001h)		;022b
	ld (ix+00bh),a		;022e   ; ficha +0x0B la Y
	ld a,(iy+002h)		;0231
	ld (ix+00ch),a		;0234   ; ficha +0x0C la X (baja)
	ld a,(iy+003h)		;0237
	ld (ix+00dh),a		;023a   ; ficha +0x0D la X (alta)
	ld de,00010h		;023d   ; siguiente ficha
	add ix,de		;0240
siguiente_de_lista:		; Siguiente entrada de la lista de objetos (4 bytes)
	ld de,00004h		;0242
	add iy,de		;0245
	jr L_01EC		;0247
fin_aparcados:		; Cierra la lista de aparcados con 0xFF
	ld (hl),0ffh		;0249
	ret			;024b
aparca_derecha:		; Aparca un objeto por la derecha: lo apunta en su ficha (0x0E/0x0F) y lo copia
	set 0,(ix+000h)		;024c   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld (ix+00eh),l		;0250   ; ficha +0x0E su entrada de aparcados (baja)
	ld (ix+00fh),h		;0253   ; ficha +0x0F su entrada de aparcados (alta)
aparca:		; Copia la entrada de la lista a la de aparcados (HL): marca C, numero de ficha y los 4 bytes
	ld (hl),c			;0256   ; la marca (0x80 izquierda, 0x40 derecha)
	inc hl			;0257
	ld (hl),a			;0258   ; el numero de ficha
	inc hl			;0259
	ld a,(iy+000h)		;025a   ; tipo
	ld (hl),a			;025d
	inc hl			;025e
	ld a,(iy+001h)		;025f   ; Y
	ld (hl),a			;0262
	inc hl			;0263
	ld a,(iy+002h)		;0264   ; X
	ld (hl),a			;0267
	inc hl			;0268
	ld a,(iy+003h)		;0269
	ld (hl),a			;026c
	inc hl			;026d
	ret			;026e
vacia_objetos:		; Las fichas de objetos (0xA86D-0xAB5D) a cero y las dos marcas de fin 0xFF
	ld hl,0a86dh		;026f   ; 0xA86D la marca de fin de las fichas (0xFF)
	ld de,0a86eh		;0272
	ld (hl),000h		;0275
	ld bc,002f0h		;0277
	ldir		;027a
	ld a,0ffh		;027c
	ld (0a86dh),a		;027e   ; 0xA86D la marca de fin de las fichas (0xFF)
	ld (0ab5dh),a		;0281   ; 0xAB5D la marca de fin de las fichas (0xFF)
	ret			;0284
teclas_partida:		; BS abandona la partida (sin punto de control); STOP la para hasta otra pulsacion
	ld a,(0a7a7h)		;0285   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 7,a		;0288   ; bit 7: BS
	jr z,L_0293		;028a
	xor a			;028c   ; sin punto de control: la proxima partida empieza de cero
	ld (0a7abh),a		;028d   ; 0xA7AB el ultimo punto de control (0 = ninguno)
	jp partida_nueva		;0290   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
L_0293:
	bit 6,a		;0293   ; bit 6: STOP
	ret z			;0295
	call espera_suelta_stop		;0296   ; espera a que se suelte y a que se vuelva a pulsar
	call espera_pulsa_stop		;0299   ; espera_pulsa_stop: Espera a que se pulse STOP
espera_suelta_stop:		; Espera a que se suelte STOP
	call lee_mandos		;029c   ; lee_mandos: 0xA7A7 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	ld a,(0a7a7h)		;029f   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 6,a		;02a2
	jr nz,espera_suelta_stop		;02a4
	ret			;02a6
espera_pulsa_stop:		; Espera a que se pulse STOP
	call lee_mandos		;02a7   ; lee_mandos: 0xA7A7 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	ld a,(0a7a7h)		;02aa   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 6,a		;02ad
	jr z,espera_pulsa_stop		;02af
	ret			;02b1
inicia_mira:		; La mira: en (0x34, 0), siguiendo el camino de 0x06EA, cada 4 cuadros, 24 vueltas
	ld hl,00034h		;02b2   ; 0xA7C1/0xA7C2: su posicion
	ld (0a7c1h),hl		;02b5   ; 0xA7C1 visor: columna
	xor a			;02b8
	ld (0a7c5h),a		;02b9   ; 0xA7C5 = 0: va por el camino; 0xA7C8: pasos que quedan del tramo
	ld (0a7c8h),a		;02bc   ; un paso cada 4 cuadros
	ld a,004h		;02bf
	ld (0a7c6h),a		;02c1   ; 24 vueltas al camino
	ld a,018h		;02c4
	ld (0a7c7h),a		;02c6   ; el camino: tramos de 3 bytes (pasos, dy, dx)
	ld hl,006eah		;02c9
	ld (0a7c3h),hl		;02cc   ; y la pinta
	ld de,0b000h		;02cf
	jp dibuja_barra		;02d2   ; dibuja_barra: La barra: si el reloj corre (0x4EB3), sus 20 caracteres desde DE; si n
fin_de_partida:		; Sin vidas: sin punto de control, partida nueva; con el, cuenta de 9 a 0 y BS sigue desde el
	ld a,(0a7abh)		;02d5   ; sin punto de control no hay nada que seguir
	or a			;02d8
	jp z,partida_nueva		;02d9   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
	call borra_barra		;02dc   ; borra la barra
	ld a,039h		;02df   ; la cuenta empieza en '9'
L_02E1:
	push af			;02e1
	ld b,098h		;02e2   ; la cifra, en el marcador
	ld c,01eh		;02e4
	call escribe_letra		;02e6   ; escribe_letra: Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufe
	call lee_mandos		;02e9   ; lee_mandos: 0xA7A7 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	ld e,019h		;02ec   ; medio segundo por cifra
	call espera_cuadros		;02ee   ; espera_cuadros: Espera a que el contador de interrupciones 0xA7E2 llegue a E, y lo pon
	pop af			;02f1
	ld de,(0a7a7h)		;02f2   ; BS: sigue desde el punto de control
	bit 7,e		;02f6
	jp nz,partida_nueva		;02f8   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
	cp 030h		;02fb   ; al llegar a '0' se pierde el punto de control
	jr z,L_0302		;02fd
	dec a			;02ff
	jr L_02E1		;0300
L_0302:
	xor a			;0302
	ld (0a7abh),a		;0303   ; 0xA7AB el ultimo punto de control (0 = ninguno)
	jp partida_nueva		;0306   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
dibuja_marcador:		; La cifra de la barra, las vidas y los puntos
	call dibuja_cifra_barra		;0309   ; dibuja_cifra_barra: La cifra de la barra (0xA7CA) en el marcador, columna 0x2E, fila 0x98
	call dibuja_vidas		;030c   ; dibuja_vidas: Las vidas (0xA7CE) en el marcador, en dos cifras
	jp dibuja_puntos		;030f   ; dibuja_puntos: Los puntos (0xA7CF) en el marcador, en (0x32, 0x98)
mira_y_reloj:		; Mueve la mira y descuenta el reloj de la barra
	call mueve_mira		;0312   ; mueve_mira: Cada 4 cuadros: la mira sigue su camino o, si tiene destino (0xA7C5),
	jp reloj		;0315   ; reloj: Cada 50 cuadros quita un segmento de la barra; con 20 gastados baja la
mueve_mira:		; Cada 4 cuadros: la mira sigue su camino o, si tiene destino (0xA7C5), va hacia el
	ld hl,0a7c6h		;0318   ; 0xA7C6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	dec (hl)			;031b
	ret nz			;031c
	ld (hl),004h		;031d   ; 0xFF: la mira ya no se mueve
	ld a,(0a7c5h)		;031f   ; 0xA7C5 visor: la fila del jugador a la que va (0xFF quieto)
	cp 0ffh		;0322
	ret z			;0324
	or a			;0325
	jr nz,mira_a_destino		;0326   ; tiene destino: va derecha a el
	call visor_ve_jugador		;0328   ; si el jugador la tapa, espera
	ret c			;032b
	ld iy,(0a7c3h)		;032c   ; el tramo del camino
	ld a,(0a7c8h)		;0330   ; 0xA7C8 visor: pasos que quedan del tramo
	or a			;0333   ; quedan pasos del tramo
	jr nz,paso_de_mira		;0334
	ld de,00003h		;0336   ; el siguiente tramo (3 bytes)
	add iy,de		;0339
	ld (0a7c3h),iy		;033b   ; 0xA7C3 visor: el tramo del camino
	ld a,(iy+000h)		;033f   ; 0xFF acaba el camino
	cp 0ffh		;0342
	jr z,fin_de_camino		;0344   ; los pasos del tramo nuevo
	ld (0a7c8h),a		;0346   ; 0xA7C8 visor: pasos que quedan del tramo
paso_de_mira:		; Un paso: suma dy y dx del tramo a la posicion de la mira
	ld a,(0a7c2h)		;0349   ; 0xA7C2 visor: fila
	add a,(iy+001h)		;034c
	ld (0a7c2h),a		;034f   ; 0xA7C2 visor: fila
	ld a,(0a7c1h)		;0352   ; 0xA7C1 visor: columna
	add a,(iy+002h)		;0355
	ld (0a7c1h),a		;0358   ; 0xA7C1 visor: columna
	ld a,(0a7c8h)		;035b   ; 0xA7C8 visor: pasos que quedan del tramo
	dec a			;035e
	ld (0a7c8h),a		;035f   ; 0xA7C8 visor: pasos que quedan del tramo
	ret			;0362
fin_de_camino:		; Al acabar el camino vuelve a empezar; tras 24 vueltas pasa al siguiente (los 2 bytes de detras)
	ld a,(0a7c7h)		;0363   ; 0xA7C7 visor: vueltas al camino
	dec a			;0366
	jr nz,camino_nuevo		;0367
	ld a,018h		;0369
	inc iy		;036b
	inc iy		;036d
camino_nuevo:		; Pone el camino de la palabra IY+1: su primer tramo y la cuenta de vueltas
	ld l,(iy+001h)		;036f
	ld h,(iy+002h)		;0372
	ld (0a7c3h),hl		;0375   ; 0xA7C3 visor: el tramo del camino
	ld (0a7c7h),a		;0378   ; 0xA7C7 visor: vueltas al camino
	ld a,(hl)			;037b
	ld (0a7c8h),a		;037c   ; 0xA7C8 visor: pasos que quedan del tramo
	ret			;037f
mira_a_destino:		; La mira va a la columna 0x13 y luego a la fila 0xA7C6; al llegar se para y salta 0x54F9
	ld a,(0a7c1h)		;0380   ; 0xA7C1 visor: columna
	cp 013h		;0383   ; primero la columna
	jr z,L_0392		;0385
	ld e,001h		;0387
	jr c,L_038D		;0389
	ld e,0ffh		;038b
L_038D:
	add a,e			;038d
	ld (0a7c1h),a		;038e   ; 0xA7C1 visor: columna
	ret			;0391
L_0392:
	ld de,(0a7c5h)		;0392   ; luego la fila
	ld a,(0a7c2h)		;0396   ; 0xA7C2 visor: fila
	cp e			;0399
	jr z,L_03A7		;039a
	ld e,001h		;039c
	jr c,L_03A2		;039e
	ld e,0ffh		;03a0
L_03A2:
	add a,e			;03a2
	ld (0a7c2h),a		;03a3   ; 0xA7C2 visor: fila
	ret			;03a6
L_03A7:
	ld a,0ffh		;03a7   ; en su sitio: quieta para siempre y avisa
	ld (0a7c5h),a		;03a9   ; 0xA7C5 visor: la fila del jugador a la que va (0xFF quieto)
	jp visor_llega		;03ac   ; visor_llega: El visor llega a su sitio: suelta 0x7FF5 en las fichas de 0xA89D, en l
reloj:		; Cada 50 cuadros quita un segmento de la barra; con 20 gastados baja la cifra y la rellena
	call queda_tiempo		;03af   ; en pausa o sin jugador no cuenta
	ret z			;03b2
	ld a,(0a7cbh)		;03b3   ; 0xA7CB: lo baja la interrupcion
	or a			;03b6
	ret nz			;03b7
	ld a,032h		;03b8   ; otros 50 cuadros
	ld (0a7cbh),a		;03ba   ; 0xA7CB cuadros hasta el siguiente segmento (50)
	ld hl,0a7c9h		;03bd   ; 0xA7C9 segmentos de la barra (20)
	dec (hl)			;03c0   ; un segmento menos
	jp nz,pinta_barra		;03c1   ; pinta_barra: Pinta la barra: los segmentos gastados (20 - 0xA7C9) con 0x9F y los qu
	ld a,(0a7cah)		;03c4   ; con la cifra a 0 la barra se queda vacia
	or a			;03c7
	ret z			;03c8
	dec a			;03c9
	ld (0a7cah),a		;03ca   ; 0xA7CA la cifra de la barra (9)
	ld (hl),014h		;03cd   ; barra llena otra vez
	call dibuja_cifra_barra		;03cf   ; dibuja_cifra_barra: La cifra de la barra (0xA7CA) en el marcador, columna 0x2E, fila 0x98
	jp pinta_barra		;03d2   ; pinta_barra: Pinta la barra: los segmentos gastados (20 - 0xA7C9) con 0x9F y los qu
dibuja_cifra_barra:		; La cifra de la barra (0xA7CA) en el marcador, columna 0x2E, fila 0x98
	ld a,(0a7cah)		;03d5   ; 0xA7CA la cifra de la barra (9)
	add a,030h		;03d8
	ld c,02eh		;03da
	ld b,098h		;03dc
	jp escribe_letra		;03de   ; escribe_letra: Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufe
dibuja_vidas:		; Las vidas (0xA7CE) en el marcador, en dos cifras
	push ix		;03e1
	ld hl,(0a7ceh)		;03e3   ; 0xA7CE las vidas
	ld h,000h		;03e6
	call a_cifras		;03e8   ; a cifras en 0xA7D4
	ld ix,0a7d4h		;03eb   ; 0xA7D4 las dos ultimas cifras
	ld c,00ch		;03ef
	ld b,0a0h		;03f1   ; en (0x0C, 0xA0)
	call escribe_cifras		;03f3   ; escribe_cifras: Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
	pop ix		;03f6
	ret			;03f8
dibuja_puntos:		; Los puntos (0xA7CF) en el marcador, en (0x32, 0x98)
	ld hl,(0a7cfh)		;03f9   ; 0xA7CF los puntos
	ld c,032h		;03fc
	ld b,098h		;03fe
L_0400:
	jp escribe_numero		;0400   ; escribe_numero: Escribe el numero HL en (C, B)
musica_partida:		; La musica de la partida: los tres canales con el guion de 0xA746
	ld hl,0a746h		;0403
musica_hl:		; Toca la musica con el guion HL en el canal 0 y el de 0xA746 en los otros dos
	ld de,0a746h		;0406
	ld bc,0a746h		;0409
	jp toca_musica		;040c   ; toca_musica: Toca una musica: los guiones HL, DE y BC en los canales 0, 1 y 2 (borr
musica_presentacion:		; La musica de la presentacion: canales en 0xA543, 0xA4AC y 0xA746
	ld hl,0a543h		;040f
	ld de,0a4ach		;0412
	ld bc,0a746h		;0415
	jp toca_musica		;0418   ; toca_musica: Toca una musica: los guiones HL, DE y BC en los canales 0, 1 y 2 (borr

; ----------------------------------------------------------------------
; DATOS dibujos_por_tipo: Los dibujos de cada tipo de objeto: 63 palabras,
;   cada una a la tabla de su tipo
;   0x041b..0x0499  (126 bytes)
DATA_dibujos_por_tipo:
	defb 099h,004h,027h,005h,03bh,005h,04dh,005h,04dh,005h,04fh,005h,053h,005h,05bh,005h	; 041b  ..'.;.M.M.O.S.[.
	defb 06bh,005h,07fh,005h,087h,005h,08fh,005h,04dh,005h,04dh,005h,093h,005h,09bh,005h	; 042b  k.......M.M.....
	defb 0a3h,005h,0a7h,005h,0abh,005h,0b9h,005h,0c3h,005h,0c9h,005h,0cfh,005h,0d5h,005h	; 043b  ................
	defb 0d9h,005h,0ebh,005h,0fdh,005h,021h,006h,025h,006h,039h,006h,03dh,006h,03fh,006h	; 044b  ......!.%.9.=.?.
	defb 047h,006h,04fh,006h,05fh,006h,04dh,005h,067h,006h,06fh,006h,073h,006h,075h,006h	; 045b  G.O._.M.g.o.s.u.
	defb 07dh,006h,0cbh,006h,085h,006h,0a1h,006h,04dh,005h,0a3h,006h,04dh,005h,0a7h,006h	; 046b  }.......M...M...
	defb 0b7h,006h,0b9h,006h,0c1h,006h,04dh,005h,04dh,005h,04dh,005h,0c3h,006h,0cbh,006h	; 047b  ......M.M.M.....
	defb 0d3h,006h,04dh,005h,0d5h,006h,0ddh,006h,04dh,005h,0e1h,006h,0e9h,006h	; 048b  ..M.....M.....

; ----------------------------------------------------------------------
; DATOS dibujos_t00: Los dibujos del tipo 0: 71 palabras (bit 15: se pinta
;   girado)
;   0x0499..0x0527  (142 bytes)
DATA_dibujos_t00:
	defw 00a0ch,00aceh,00b90h,00c52h,00b90h,00aceh,08a0ch,08aceh	; 0499
	defw 08b90h,08c52h,08b90h,08aceh,00d14h,08d14h,00dd6h,08dd6h	; 04a9
	defw 00e98h,08e98h,0070fh,0101ch,0870fh,0901ch,01100h,09100h	; 04b9
	defw 011c2h,091c2h,0127eh,0927eh,011c2h,01100h,01328h,00716h	; 04c9
	defw 091c2h,09100h,09328h,08716h,01618h,00741h,00748h,00748h	; 04d9
	defw 00748h,00748h,00748h,0071dh,00729h,00735h,00729h,0071dh	; 04e9
	defw 0871dh,08729h,08735h,08729h,0871dh,0101ch,0108eh,0901ch	; 04f9
	defw 0908eh,01950h,0198eh,019cch,01850h,01870h,01890h,018b0h	; 0509
	defw 0087fh,00890h,008a1h,008b2h,01a0ah,01a24h,09a0ah	; 0519

; ----------------------------------------------------------------------
; DATOS dibujos_t01: Los dibujos del tipo 1: 10 palabras (bit 15: se pinta
;   girado)
;   0x0527..0x053b  (20 bytes)
DATA_dibujos_t01:
	defw 01a3eh,01a8ch,01adah,01b28h,09adah,09a8ch,01a3eh,01a8ch	; 0527
	defw 01adah,01a8ch	; 0537  -> DATA_dib_1ada DATA_dib_1a8c

; ----------------------------------------------------------------------
; DATOS dibujos_t02: Los dibujos del tipo 2: 9 palabras (bit 15: se pinta
;   girado)
;   0x053b..0x054d  (18 bytes)
DATA_dibujos_t02:
	defw 01b84h,09b84h,01b76h,09b76h,01b92h,09b92h,01ba0h,01bc6h	; 053b
	defw 01ba0h	; 054b  -> DATA_dib_1ba0

; ----------------------------------------------------------------------
; DATOS dibujos_t03: Los dibujos del tipo 3, 4, 12, 13, 35, 44, 46, 51, 52,
;   53, 57, 60: 1 palabras (bit 15: se pinta girado)
;   0x054d..0x054f  (2 bytes)
DATA_dibujos_t03:
	defw 036a1h	; 054d  -> DATA_dib_36a1

; ----------------------------------------------------------------------
; DATOS dibujos_t05: Los dibujos del tipo 5: 2 palabras (bit 15: se pinta
;   girado)
;   0x054f..0x0553  (4 bytes)
DATA_dibujos_t05:
	defw 01bech,01c46h	; 054f  -> DATA_dib_1bec DATA_dib_1c46

; ----------------------------------------------------------------------
; DATOS dibujos_t06: Los dibujos del tipo 6: 4 palabras (bit 15: se pinta
;   girado)
;   0x0553..0x055b  (8 bytes)
DATA_dibujos_t06:
	defw 01e72h,01f14h,09e72h,09f14h	; 0553  -> DATA_dib_1e72 DATA_dib_1f14 mete_media_letra 0x9f14

; ----------------------------------------------------------------------
; DATOS dibujos_t07: Los dibujos del tipo 7: 8 palabras (bit 15: se pinta
;   girado)
;   0x055b..0x056b  (16 bytes)
DATA_dibujos_t07:
	defw 01fb6h,02017h,02078h,02017h,09fb6h,0a017h,0a078h,0a017h	; 055b

; ----------------------------------------------------------------------
; DATOS dibujos_t08: Los dibujos del tipo 8: 10 palabras (bit 15: se pinta
;   girado)
;   0x056b..0x057f  (20 bytes)
DATA_dibujos_t08:
	defw 00828h,0082fh,00836h,0082fh,00828h,08828h,0882fh,08836h	; 056b
	defw 0882fh,08828h	; 057b

; ----------------------------------------------------------------------
; DATOS dibujos_t09: Los dibujos del tipo 9: 4 palabras (bit 15: se pinta
;   girado)
;   0x057f..0x0587  (8 bytes)
DATA_dibujos_t09:
	defw 020d9h,0210bh,0a0d9h,0a10bh	; 057f  -> DATA_dib_20d9 DATA_dib_210b 0xa0d9 0xa10b

; ----------------------------------------------------------------------
; DATOS dibujos_t10: Los dibujos del tipo 10: 4 palabras (bit 15: se pinta
;   girado)
;   0x0587..0x058f  (8 bytes)
DATA_dibujos_t10:
	defw 0213dh,02166h,0a13dh,0a166h	; 0587  -> DATA_dib_213d DATA_dib_2166 0xa13d 0xa166

; ----------------------------------------------------------------------
; DATOS dibujos_t11: Los dibujos del tipo 11: 2 palabras (bit 15: se pinta
;   girado)
;   0x058f..0x0593  (4 bytes)
DATA_dibujos_t11:
	defw 01e54h,09e54h	; 058f  -> DATA_dib_1e54 0x9e54

; ----------------------------------------------------------------------
; DATOS dibujos_t14: Los dibujos del tipo 14: 4 palabras (bit 15: se pinta
;   girado)
;   0x0593..0x059b  (8 bytes)
DATA_dibujos_t14:
	defw 0218fh,021b5h,0a18fh,0a1b5h	; 0593  -> DATA_dib_218f DATA_dib_21b5 0xa18f 0xa1b5

; ----------------------------------------------------------------------
; DATOS dibujos_t15: Los dibujos del tipo 15: 4 palabras (bit 15: se pinta
;   girado)
;   0x059b..0x05a3  (8 bytes)
DATA_dibujos_t15:
	defw 021dbh,021fdh,0a1dbh,0a1fdh	; 059b  -> DATA_dib_21db DATA_dib_21fd 0xa1db 0xa1fd

; ----------------------------------------------------------------------
; DATOS dibujos_t16: Los dibujos del tipo 16: 2 palabras (bit 15: se pinta
;   girado)
;   0x05a3..0x05a7  (4 bytes)
DATA_dibujos_t16:
	defw 0074fh,00754h	; 05a3  -> DATA_comp_074f DATA_comp_0754

; ----------------------------------------------------------------------
; DATOS dibujos_t17: Los dibujos del tipo 17: 2 palabras (bit 15: se pinta
;   girado)
;   0x05a7..0x05ab  (4 bytes)
DATA_dibujos_t17:
	defw 0221fh,02259h	; 05a7  -> DATA_dib_221f DATA_dib_2259

; ----------------------------------------------------------------------
; DATOS dibujos_t18: Los dibujos del tipo 18: 7 palabras (bit 15: se pinta
;   girado)
;   0x05ab..0x05b9  (14 bytes)
DATA_dibujos_t18:
	defw 0077ch,00783h,0078ah,0079bh,0078ah,00783h,0077ch	; 05ab

; ----------------------------------------------------------------------
; DATOS dibujos_t19: Los dibujos del tipo 19: 5 palabras (bit 15: se pinta
;   girado)
;   0x05b9..0x05c3  (10 bytes)
DATA_dibujos_t19:
	defw 0077ch,00783h,0078ah,00783h,0077ch	; 05b9

; ----------------------------------------------------------------------
; DATOS dibujos_t20: Los dibujos del tipo 20: 3 palabras (bit 15: se pinta
;   girado)
;   0x05c3..0x05c9  (6 bytes)
DATA_dibujos_t20:
	defw 0077ch,00783h,0077ch	; 05c3  -> DATA_comp_077c DATA_comp_0783 DATA_comp_077c

; ----------------------------------------------------------------------
; DATOS dibujos_t21: Los dibujos del tipo 21: 3 palabras (bit 15: se pinta
;   girado)
;   0x05c9..0x05cf  (6 bytes)
DATA_dibujos_t21:
	defw 01ba0h,01bc6h,01ba0h	; 05c9  -> DATA_dib_1ba0 DATA_dib_1bc6 DATA_dib_1ba0

; ----------------------------------------------------------------------
; DATOS dibujos_t22: Los dibujos del tipo 22: 3 palabras (bit 15: se pinta
;   girado)
;   0x05cf..0x05d5  (6 bytes)
DATA_dibujos_t22:
	defw 023c3h,02429h,0248fh	; 05cf  -> DATA_dib_23c3 DATA_dib_2429 DATA_dib_248f

; ----------------------------------------------------------------------
; DATOS dibujos_t23: Los dibujos del tipo 23: 2 palabras (bit 15: se pinta
;   girado)
;   0x05d5..0x05d9  (4 bytes)
DATA_dibujos_t23:
	defw 02f30h,02f30h	; 05d5  -> DATA_dib_2f30 DATA_dib_2f30

; ----------------------------------------------------------------------
; DATOS dibujos_t24: Los dibujos del tipo 24: 9 palabras (bit 15: se pinta
;   girado)
;   0x05d9..0x05eb  (18 bytes)
DATA_dibujos_t24:
	defw 024f5h,007b1h,007bdh,007ceh,007e4h,007ceh,007bdh,007b1h	; 05d9
	defw 024f5h	; 05e9  -> DATA_dib_24f5

; ----------------------------------------------------------------------
; DATOS dibujos_t25: Los dibujos del tipo 25: 9 palabras (bit 15: se pinta
;   girado)
;   0x05eb..0x05fd  (18 bytes)
DATA_dibujos_t25:
	defw 0a4f5h,087b1h,087bdh,087ceh,087e4h,087ceh,087bdh,087b1h	; 05eb
	defw 0a4f5h	; 05fb

; ----------------------------------------------------------------------
; DATOS dibujos_t26: Los dibujos del tipo 26: 18 palabras (bit 15: se pinta
;   girado)
;   0x05fd..0x0621  (36 bytes)
DATA_dibujos_t26:
	defw 007fah,007ffh,026d7h,00813h,0081ah,00821h,0081ah,00813h	; 05fd
	defw 026d7h,087fah,087ffh,0a6d7h,08813h,0881ah,08821h,0881ah	; 060d
	defw 08813h,0a6d7h	; 061d

; ----------------------------------------------------------------------
; DATOS dibujos_t27: Los dibujos del tipo 27: 2 palabras (bit 15: se pinta
;   girado)
;   0x0621..0x0625  (4 bytes)
DATA_dibujos_t27:
	defw 02784h,02784h	; 0621  -> DATA_dib_2784 DATA_dib_2784

; ----------------------------------------------------------------------
; DATOS dibujos_t28: Los dibujos del tipo 28: 10 palabras (bit 15: se pinta
;   girado)
;   0x0625..0x0639  (20 bytes)
DATA_dibujos_t28:
	defw 0083dh,00849h,00855h,00849h,0883dh,08849h,08855h,08849h	; 0625
	defw 0289ah,0a89ah	; 0635  -> DATA_dib_289a 0xa89a

; ----------------------------------------------------------------------
; DATOS dibujos_t29: Los dibujos del tipo 29: 2 palabras (bit 15: se pinta
;   girado)
;   0x0639..0x063d  (4 bytes)
DATA_dibujos_t29:
	defw 00861h,08861h	; 0639  -> DATA_comp_0861 0x8861

; ----------------------------------------------------------------------
; DATOS dibujos_t30: Los dibujos del tipo 30: 1 palabras (bit 15: se pinta
;   girado)
;   0x063d..0x063f  (2 bytes)
DATA_dibujos_t30:
	defw 02a49h	; 063d  -> DATA_dib_2a49

; ----------------------------------------------------------------------
; DATOS dibujos_t31: Los dibujos del tipo 31: 4 palabras (bit 15: se pinta
;   girado)
;   0x063f..0x0647  (8 bytes)
DATA_dibujos_t31:
	defw 008c3h,008d9h,088c3h,088d9h	; 063f  -> DATA_comp_08c3 DATA_comp_08d9 0x88c3 0x88d9

; ----------------------------------------------------------------------
; DATOS dibujos_t32: Los dibujos del tipo 32: 4 palabras (bit 15: se pinta
;   girado)
;   0x0647..0x064f  (8 bytes)
DATA_dibujos_t32:
	defw 02b82h,02bach,02bd6h,0abd6h	; 0647  -> DATA_dib_2b82 DATA_dib_2bac DATA_dib_2bd6 0xabd6

; ----------------------------------------------------------------------
; DATOS dibujos_t33: Los dibujos del tipo 33: 8 palabras (bit 15: se pinta
;   girado)
;   0x064f..0x065f  (16 bytes)
DATA_dibujos_t33:
	defw 02bf6h,00917h,00923h,00934h,0abf6h,08917h,08923h,08934h	; 064f

; ----------------------------------------------------------------------
; DATOS dibujos_t34: Los dibujos del tipo 34: 4 palabras (bit 15: se pinta
;   girado)
;   0x065f..0x0667  (8 bytes)
DATA_dibujos_t34:
	defw 008efh,008f4h,088efh,088f4h	; 065f  -> DATA_comp_08ef DATA_comp_08f4 0x88ef 0x88f4

; ----------------------------------------------------------------------
; DATOS dibujos_t36: Los dibujos del tipo 36: 4 palabras (bit 15: se pinta
;   girado)
;   0x0667..0x066f  (8 bytes)
DATA_dibujos_t36:
	defw 035dfh,03621h,03663h,0b663h	; 0667  -> DATA_dib_35df DATA_dib_3621 DATA_dib_3663 0xb663

; ----------------------------------------------------------------------
; DATOS dibujos_t37: Los dibujos del tipo 37: 2 palabras (bit 15: se pinta
;   girado)
;   0x066f..0x0673  (4 bytes)
DATA_dibujos_t37:
	defw 00964h,00969h	; 066f  -> DATA_comp_0964 DATA_comp_0969

; ----------------------------------------------------------------------
; DATOS dibujos_t38: Los dibujos del tipo 38: 1 palabras (bit 15: se pinta
;   girado)
;   0x0673..0x0675  (2 bytes)
DATA_dibujos_t38:
	defw 03505h	; 0673  -> DATA_dib_3505

; ----------------------------------------------------------------------
; DATOS dibujos_t39: Los dibujos del tipo 39: 4 palabras (bit 15: se pinta
;   girado)
;   0x0675..0x067d  (8 bytes)
DATA_dibujos_t39:
	defw 03495h,034a1h,009f4h,00a00h	; 0675  -> DATA_dib_3495 DATA_dib_34a1 DATA_comp_09f4 DATA_comp_0a00

; ----------------------------------------------------------------------
; DATOS dibujos_t40: Los dibujos del tipo 40: 4 palabras (bit 15: se pinta
;   girado)
;   0x067d..0x0685  (8 bytes)
DATA_dibujos_t40:
	defw 02d4eh,02db4h,0ad4eh,0adb4h	; 067d  -> DATA_dib_2d4e DATA_dib_2db4 0xad4e 0xadb4

; ----------------------------------------------------------------------
; DATOS dibujos_t42: Los dibujos del tipo 42: 14 palabras (bit 15: se pinta
;   girado)
;   0x0685..0x06a1  (28 bytes)
DATA_dibujos_t42:
	defw 031d3h,00987h,00993h,009a4h,00993h,00987h,031d3h,0b1d3h	; 0685
	defw 08987h,08993h,089a4h,08993h,08987h,0b1d3h	; 0695

; ----------------------------------------------------------------------
; DATOS dibujos_t43: Los dibujos del tipo 43: 1 palabras (bit 15: se pinta
;   girado)
;   0x06a1..0x06a3  (2 bytes)
DATA_dibujos_t43:
	defw 009b5h	; 06a1  -> DATA_comp_09b5

; ----------------------------------------------------------------------
; DATOS dibujos_t45: Los dibujos del tipo 45: 2 palabras (bit 15: se pinta
;   girado)
;   0x06a3..0x06a7  (4 bytes)
DATA_dibujos_t45:
	defw 03157h,03195h	; 06a3  -> DATA_dib_3157 DATA_dib_3195

; ----------------------------------------------------------------------
; DATOS dibujos_t47: Los dibujos del tipo 47: 8 palabras (bit 15: se pinta
;   girado)
;   0x06a7..0x06b7  (16 bytes)
DATA_dibujos_t47:
	defw 00945h,00945h,0094ch,00958h,08945h,08945h,0894ch,08958h	; 06a7

; ----------------------------------------------------------------------
; DATOS dibujos_t48: Los dibujos del tipo 48: 1 palabras (bit 15: se pinta
;   girado)
;   0x06b7..0x06b9  (2 bytes)
DATA_dibujos_t48:
	defw 0350ah	; 06b7  -> DATA_dib_350a

; ----------------------------------------------------------------------
; DATOS dibujos_t49: Los dibujos del tipo 49: 4 palabras (bit 15: se pinta
;   girado)
;   0x06b9..0x06c1  (8 bytes)
DATA_dibujos_t49:
	defw 03425h,03431h,009dch,009e8h	; 06b9  -> DATA_dib_3425 DATA_dib_3431 DATA_comp_09dc DATA_comp_09e8

; ----------------------------------------------------------------------
; DATOS dibujos_t50: Los dibujos del tipo 50: 1 palabras (bit 15: se pinta
;   girado)
;   0x06c1..0x06c3  (2 bytes)
DATA_dibujos_t50:
	defw 03363h	; 06c1  -> DATA_dib_3363

; ----------------------------------------------------------------------
; DATOS dibujos_t54: Los dibujos del tipo 54: 4 palabras (bit 15: se pinta
;   girado)
;   0x06c3..0x06cb  (8 bytes)
DATA_dibujos_t54:
	defw 02c32h,02cb6h,0ac32h,0acb6h	; 06c3  -> DATA_dib_2c32 DATA_dib_2cb6 0xac32 0xacb6

; ----------------------------------------------------------------------
; DATOS dibujos_t41: Los dibujos del tipo 41, 55: 4 palabras (bit 15: se pinta
;   girado)
;   0x06cb..0x06d3  (8 bytes)
DATA_dibujos_t41:
	defw 02f6ah,0077ch,00783h,0077ch	; 06cb  -> DATA_dib_2f6a DATA_comp_077c DATA_comp_0783 DATA_comp_077c

; ----------------------------------------------------------------------
; DATOS dibujos_t56: Los dibujos del tipo 56: 1 palabras (bit 15: se pinta
;   girado)
;   0x06d3..0x06d5  (2 bytes)
DATA_dibujos_t56:
	defw 02f7ch	; 06d3  -> DATA_dib_2f7c

; ----------------------------------------------------------------------
; DATOS dibujos_t58: Los dibujos del tipo 58: 4 palabras (bit 15: se pinta
;   girado)
;   0x06d5..0x06dd  (8 bytes)
DATA_dibujos_t58:
	defw 02e1ah,02e9ch,0ae1ah,0ae9ch	; 06d5  -> DATA_dib_2e1a DATA_dib_2e9c 0xae1a 0xae9c

; ----------------------------------------------------------------------
; DATOS dibujos_t59: Los dibujos del tipo 59: 2 palabras (bit 15: se pinta
;   girado)
;   0x06dd..0x06e1  (4 bytes)
DATA_dibujos_t59:
	defw 02f1eh,0af1eh	; 06dd  -> DATA_dib_2f1e 0xaf1e

; ----------------------------------------------------------------------
; DATOS dibujos_t61: Los dibujos del tipo 61: 4 palabras (bit 15: se pinta
;   girado)
;   0x06e1..0x06e9  (8 bytes)
DATA_dibujos_t61:
	defw 009c4h,009d0h,089c4h,089d0h	; 06e1  -> DATA_comp_09c4 DATA_comp_09d0 0x89c4 0x89d0

; ----------------------------------------------------------------------
; DATOS dibujos_t62: Los dibujos del tipo 62: 2 palabras (bit 15: se pinta
;   girado)
;   0x06e9..0x06ed  (4 bytes)
DATA_dibujos_t62:
	defw 0352dh,0352dh	; 06e9  -> DATA_dib_352d DATA_dib_352d

; ----------------------------------------------------------------------
; DATOS camino_visor: El camino del visor: tramos (pasos, dy, dx) hasta 0xFF y
;   dos palabras: el mismo camino (mientras queden vueltas) y el siguiente;
;   dos zigzags, 0x06ED y 0x06FE, que se alternan
;   0x06ed..0x070f  (34 bytes)
DATA_camino_visor:
	defb 00dh,008h,000h	; 06ed
	defb 001h,000h,0feh	; 06f0
	defb 00dh,0f8h,000h	; 06f3
	defb 001h,000h,0feh	; 06f6
	defb 0ffh	; 06f9
	defw 006edh,006feh	; 06fa  -> DATA_camino_visor 0x06fe
	defb 00dh,008h,000h	; 06fe
	defb 001h,000h,002h	; 0701
	defb 00dh,0f8h,000h	; 0704
	defb 001h,000h,002h	; 0707
	defb 0ffh,0feh,006h	; 070a
	defb 0edh,006h	; 070d

; ----------------------------------------------------------------------
; DATOS comp_070f: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x070f..0x0716  (7 bytes)
DATA_comp_070f:
	defb 080h,001h	; 070f
	defb 0eeh,000h,000h,05ah,00fh	; 0711

; ----------------------------------------------------------------------
; DATOS comp_0716: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0716..0x071d  (7 bytes)
DATA_comp_0716:
	defb 080h,001h	; 0716
	defb 000h,000h,000h,05ah,00fh	; 0718

; ----------------------------------------------------------------------
; DATOS comp_071d: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x071d..0x0729  (12 bytes)
DATA_comp_071d:
	defb 080h,002h	; 071d
	defb 000h,000h,000h,0d2h,013h	; 071f
	defb 016h,0ffh,003h,0b6h,017h	; 0724

; ----------------------------------------------------------------------
; DATOS comp_0729: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0729..0x0735  (12 bytes)
DATA_comp_0729:
	defb 080h,002h	; 0729
	defb 000h,000h,000h,094h,014h	; 072b
	defb 015h,005h,0feh,0e8h,017h	; 0730

; ----------------------------------------------------------------------
; DATOS comp_0735: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0735..0x0741  (12 bytes)
DATA_comp_0735:
	defb 080h,002h	; 0735
	defb 000h,001h,0ffh,056h,015h	; 0737
	defb 00ah,007h,0f7h,00eh,018h	; 073c

; ----------------------------------------------------------------------
; DATOS comp_0741: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0741..0x0748  (7 bytes)
DATA_comp_0741:
	defb 080h,001h	; 0741
	defb 009h,000h,000h,0dah,016h	; 0743

; ----------------------------------------------------------------------
; DATOS comp_0748: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0748..0x074f  (7 bytes)
DATA_comp_0748:
	defb 080h,001h	; 0748
	defb 013h,000h,000h,066h,017h	; 074a

; ----------------------------------------------------------------------
; DATOS comp_074f: Dibujo compuesto: el dibujo 0x221F y la lista de piezas
;   0x0759 (tantas como diga el objeto en +6)
;   0x074f..0x0754  (5 bytes)
DATA_comp_074f:
	defb 081h,01fh,022h,059h,007h	; 074f

; ----------------------------------------------------------------------
; DATOS comp_0754: Dibujo compuesto: el dibujo 0x2259 y la lista de piezas
;   0x0759 (tantas como diga el objeto en +6)
;   0x0754..0x0759  (5 bytes)
DATA_comp_0754:
	defb 081h,059h,022h,059h,007h	; 0754

; ----------------------------------------------------------------------
; DATOS piezas_0759: Lista de piezas (5 bytes: dy, dx, dx girado, dibujo) del
;   compuesto 0x0754
;   0x0759..0x077c  (35 bytes)
DATA_piezas_0759:
	defb 00eh,001h,000h,093h,022h	; 0759
	defb 01ah,001h,000h,093h,022h	; 075e
	defb 026h,001h,000h,093h,022h	; 0763
	defb 032h,001h,000h,093h,022h	; 0768
	defb 03eh,001h,000h,093h,022h	; 076d
	defb 04ah,001h,000h,093h,022h	; 0772
	defb 056h,001h,000h,093h,022h	; 0777

; ----------------------------------------------------------------------
; DATOS comp_077c: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x077c..0x0783  (7 bytes)
DATA_comp_077c:
	defb 080h,001h	; 077c
	defb 000h,000h,000h,095h,023h	; 077e

; ----------------------------------------------------------------------
; DATOS comp_0783: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0783..0x078a  (7 bytes)
DATA_comp_0783:
	defb 080h,001h	; 0783
	defb 0fch,0ffh,000h,021h,023h	; 0785

; ----------------------------------------------------------------------
; DATOS comp_078a: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x078a..0x079b  (17 bytes)
DATA_comp_078a:
	defb 080h,003h	; 078a
	defb 0f9h,0feh,000h,021h,023h	; 078c
	defb 0f9h,000h,000h,0adh,022h	; 0791
	defb 000h,0ffh,000h,0adh,022h	; 0796

; ----------------------------------------------------------------------
; DATOS comp_079b: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x079b..0x07b1  (22 bytes)
DATA_comp_079b:
	defb 080h,004h	; 079b
	defb 0f4h,0fdh,000h,0adh,022h	; 079d
	defb 0f4h,001h,000h,021h,023h	; 07a2
	defb 004h,0fdh,000h,021h,023h	; 07a7
	defb 004h,001h,000h,0adh,022h	; 07ac

; ----------------------------------------------------------------------
; DATOS comp_07b1: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x07b1..0x07bd  (12 bytes)
DATA_comp_07b1:
	defb 080h,002h	; 07b1
	defb 000h,002h,0feh,0f5h,024h	; 07b3
	defb 009h,000h,005h,03bh,026h	; 07b8

; ----------------------------------------------------------------------
; DATOS comp_07bd: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x07bd..0x07ce  (17 bytes)
DATA_comp_07bd:
	defb 080h,003h	; 07bd
	defb 008h,004h,0fch,0f5h,024h	; 07bf
	defb 011h,002h,003h,03bh,026h	; 07c4
	defb 009h,000h,005h,04dh,026h	; 07c9

; ----------------------------------------------------------------------
; DATOS comp_07ce: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x07ce..0x07e4  (22 bytes)
DATA_comp_07ce:
	defb 080h,004h	; 07ce
	defb 008h,006h,0fah,0f5h,024h	; 07d0
	defb 011h,004h,001h,03bh,026h	; 07d5
	defb 009h,002h,003h,04dh,026h	; 07da
	defb 009h,000h,005h,03bh,026h	; 07df

; ----------------------------------------------------------------------
; DATOS comp_07e4: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x07e4..0x07fa  (22 bytes)
DATA_comp_07e4:
	defb 080h,004h	; 07e4
	defb 008h,006h,0fah,098h,025h	; 07e6
	defb 011h,004h,001h,03bh,026h	; 07eb
	defb 009h,002h,003h,04dh,026h	; 07f0
	defb 009h,000h,005h,03bh,026h	; 07f5

; ----------------------------------------------------------------------
; DATOS comp_07fa: Dibujo compuesto: el dibujo 0x266F y la lista de piezas
;   0x0804 (tantas como diga el objeto en +6)
;   0x07fa..0x07ff  (5 bytes)
DATA_comp_07fa:
	defb 081h,06fh,026h,004h,008h	; 07fa

; ----------------------------------------------------------------------
; DATOS comp_07ff: Dibujo compuesto: el dibujo 0x26A5 y la lista de piezas
;   0x0804 (tantas como diga el objeto en +6)
;   0x07ff..0x0804  (5 bytes)
DATA_comp_07ff:
	defb 081h,0a5h,026h,004h,008h	; 07ff

; ----------------------------------------------------------------------
; DATOS piezas_0804: Lista de piezas (5 bytes: dy, dx, dx girado, dibujo) del
;   compuesto 0x07FF
;   0x0804..0x0813  (15 bytes)
DATA_piezas_0804:
	defb 003h,0fch,004h,054h,01eh	; 0804
	defb 003h,0f8h,008h,054h,01eh	; 0809
	defb 003h,0f4h,00ch,054h,01eh	; 080e

; ----------------------------------------------------------------------
; DATOS comp_0813: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0813..0x081a  (7 bytes)
DATA_comp_0813:
	defb 080h,001h	; 0813
	defb 0feh,001h,0ffh,000h,027h	; 0815

; ----------------------------------------------------------------------
; DATOS comp_081a: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x081a..0x0821  (7 bytes)
DATA_comp_081a:
	defb 080h,001h	; 081a
	defb 0feh,001h,0ffh,024h,027h	; 081c

; ----------------------------------------------------------------------
; DATOS comp_0821: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0821..0x0828  (7 bytes)
DATA_comp_0821:
	defb 080h,001h	; 0821
	defb 0feh,001h,0ffh,050h,027h	; 0823

; ----------------------------------------------------------------------
; DATOS comp_0828: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0828..0x082f  (7 bytes)
DATA_comp_0828:
	defb 080h,001h	; 0828
	defb 00ah,000h,000h,0a0h,01ch	; 082a

; ----------------------------------------------------------------------
; DATOS comp_082f: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x082f..0x0836  (7 bytes)
DATA_comp_082f:
	defb 080h,001h	; 082f
	defb 005h,001h,001h,02ah,01dh	; 0831

; ----------------------------------------------------------------------
; DATOS comp_0836: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0836..0x083d  (7 bytes)
DATA_comp_0836:
	defb 080h,001h	; 0836
	defb 000h,001h,001h,0b0h,01dh	; 0838

; ----------------------------------------------------------------------
; DATOS comp_083d: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x083d..0x0849  (12 bytes)
DATA_comp_083d:
	defb 080h,002h	; 083d
	defb 000h,000h,000h,0dbh,027h	; 083f
	defb 01bh,000h,000h,075h,029h	; 0844

; ----------------------------------------------------------------------
; DATOS comp_0849: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0849..0x0855  (12 bytes)
DATA_comp_0849:
	defb 080h,002h	; 0849
	defb 000h,000h,000h,0dbh,027h	; 084b
	defb 01bh,000h,000h,0afh,029h	; 0850

; ----------------------------------------------------------------------
; DATOS comp_0855: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0855..0x0861  (12 bytes)
DATA_comp_0855:
	defb 080h,002h	; 0855
	defb 000h,000h,000h,0dbh,027h	; 0857
	defb 01bh,000h,000h,0e9h,029h	; 085c

; ----------------------------------------------------------------------
; DATOS comp_0861: Dibujo compuesto: el dibujo 0x2A23 y la lista de piezas
;   0x0866 (tantas como diga el objeto en +6)
;   0x0861..0x0866  (5 bytes)
DATA_comp_0861:
	defb 081h,023h,02ah,066h,008h	; 0861

; ----------------------------------------------------------------------
; DATOS piezas_0866: Lista de piezas (5 bytes: dy, dx, dx girado, dibujo) del
;   compuesto 0x0861
;   0x0866..0x087f  (25 bytes)
DATA_piezas_0866:
	defb 001h,0fch,002h,033h,02ah	; 0866
	defb 001h,0f8h,006h,033h,02ah	; 086b
	defb 001h,0f4h,00ah,033h,02ah	; 0870
	defb 001h,0f0h,00eh,033h,02ah	; 0875
	defb 001h,0ech,012h,033h,02ah	; 087a

; ----------------------------------------------------------------------
; DATOS comp_087f: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x087f..0x0890  (17 bytes)
DATA_comp_087f:
	defb 080h,003h	; 087f
	defb 000h,002h,002h,050h,018h	; 0881
	defb 006h,000h,006h,0d0h,018h	; 0886
	defb 004h,004h,004h,030h,019h	; 088b

; ----------------------------------------------------------------------
; DATOS comp_0890: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x0890..0x08a1  (17 bytes)
DATA_comp_0890:
	defb 080h,003h	; 0890
	defb 000h,002h,002h,070h,018h	; 0892
	defb 006h,000h,006h,0f0h,018h	; 0897
	defb 004h,004h,004h,010h,019h	; 089c

; ----------------------------------------------------------------------
; DATOS comp_08a1: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x08a1..0x08b2  (17 bytes)
DATA_comp_08a1:
	defb 080h,003h	; 08a1
	defb 000h,002h,002h,090h,018h	; 08a3
	defb 006h,000h,006h,010h,019h	; 08a8
	defb 004h,004h,004h,0f0h,018h	; 08ad

; ----------------------------------------------------------------------
; DATOS comp_08b2: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x08b2..0x08c3  (17 bytes)
DATA_comp_08b2:
	defb 080h,003h	; 08b2
	defb 000h,002h,002h,0b0h,018h	; 08b4
	defb 006h,000h,006h,030h,019h	; 08b9
	defb 004h,004h,004h,0d0h,018h	; 08be

; ----------------------------------------------------------------------
; DATOS comp_08c3: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x08c3..0x08d9  (22 bytes)
DATA_comp_08c3:
	defb 080h,004h	; 08c3
	defb 000h,000h,000h,090h,02ah	; 08c5
	defb 011h,000h,001h,067h,02ah	; 08ca
	defb 013h,003h,0ffh,002h,02bh	; 08cf
	defb 01eh,0ffh,001h,0d6h,02ah	; 08d4

; ----------------------------------------------------------------------
; DATOS comp_08d9: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x08d9..0x08ef  (22 bytes)
DATA_comp_08d9:
	defb 080h,004h	; 08d9
	defb 000h,000h,000h,090h,02ah	; 08db
	defb 011h,000h,001h,067h,02ah	; 08e0
	defb 013h,003h,0ffh,002h,02bh	; 08e5
	defb 01eh,0ffh,001h,0ech,02ah	; 08ea

; ----------------------------------------------------------------------
; DATOS comp_08ef: Dibujo compuesto: el dibujo 0x2B18 y la lista de piezas
;   0x08F9 (tantas como diga el objeto en +6)
;   0x08ef..0x08f4  (5 bytes)
DATA_comp_08ef:
	defb 081h,018h,02bh,0f9h,008h	; 08ef

; ----------------------------------------------------------------------
; DATOS comp_08f4: Dibujo compuesto: el dibujo 0x2B42 y la lista de piezas
;   0x08F9 (tantas como diga el objeto en +6)
;   0x08f4..0x08f9  (5 bytes)
DATA_comp_08f4:
	defb 081h,042h,02bh,0f9h,008h	; 08f4

; ----------------------------------------------------------------------
; DATOS piezas_08f9: Lista de piezas (5 bytes: dy, dx, dx girado, dibujo) del
;   compuesto 0x08F4
;   0x08f9..0x0917  (30 bytes)
DATA_piezas_08f9:
	defb 002h,0fch,004h,06ch,02bh	; 08f9
	defb 002h,0f8h,008h,06ch,02bh	; 08fe
	defb 002h,0f4h,00ch,06ch,02bh	; 0903
	defb 002h,0f0h,010h,06ch,02bh	; 0908
	defb 002h,0ech,014h,06ch,02bh	; 090d
	defb 002h,0e8h,018h,06ch,02bh	; 0912

; ----------------------------------------------------------------------
; DATOS comp_0917: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0917..0x0923  (12 bytes)
DATA_comp_0917:
	defb 080h,002h	; 0917
	defb 000h,000h,000h,0f6h,02bh	; 0919
	defb 002h,0feh,003h,016h,02ch	; 091e

; ----------------------------------------------------------------------
; DATOS comp_0923: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x0923..0x0934  (17 bytes)
DATA_comp_0923:
	defb 080h,003h	; 0923
	defb 000h,000h,000h,0f6h,02bh	; 0925
	defb 002h,0feh,003h,016h,02ch	; 092a
	defb 004h,0fch,005h,026h,02ch	; 092f

; ----------------------------------------------------------------------
; DATOS comp_0934: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x0934..0x0945  (17 bytes)
DATA_comp_0934:
	defb 080h,003h	; 0934
	defb 000h,000h,000h,0f6h,02bh	; 0936
	defb 001h,0feh,003h,016h,02ch	; 093b
	defb 003h,0fch,005h,026h,02ch	; 0940

; ----------------------------------------------------------------------
; DATOS comp_0945: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0945..0x094c  (7 bytes)
DATA_comp_0945:
	defb 080h,001h	; 0945
	defb 006h,000h,000h,08ah,02fh	; 0947

; ----------------------------------------------------------------------
; DATOS comp_094c: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x094c..0x0958  (12 bytes)
DATA_comp_094c:
	defb 080h,002h	; 094c
	defb 000h,000h,000h,0e0h,02fh	; 094e
	defb 012h,000h,002h,02ah,030h	; 0953

; ----------------------------------------------------------------------
; DATOS comp_0958: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0958..0x0964  (12 bytes)
DATA_comp_0958:
	defb 080h,002h	; 0958
	defb 000h,000h,000h,0e0h,02fh	; 095a
	defb 012h,001h,000h,03eh,030h	; 095f

; ----------------------------------------------------------------------
; DATOS comp_0964: Dibujo compuesto: el dibujo 0x305B y la lista de piezas
;   0x096E (tantas como diga el objeto en +6)
;   0x0964..0x0969  (5 bytes)
DATA_comp_0964:
	defb 081h,05bh,030h,06eh,009h	; 0964

; ----------------------------------------------------------------------
; DATOS comp_0969: Dibujo compuesto: el dibujo 0x30D0 y la lista de piezas
;   0x096E (tantas como diga el objeto en +6)
;   0x0969..0x096e  (5 bytes)
DATA_comp_0969:
	defb 081h,0d0h,030h,06eh,009h	; 0969

; ----------------------------------------------------------------------
; DATOS piezas_096e: Lista de piezas (5 bytes: dy, dx, dx girado, dibujo) del
;   compuesto 0x0969
;   0x096e..0x0987  (25 bytes)
DATA_piezas_096e:
	defb 0f0h,002h,002h,045h,031h	; 096e
	defb 0e0h,002h,002h,045h,031h	; 0973
	defb 0d0h,002h,002h,045h,031h	; 0978
	defb 0c0h,002h,002h,045h,031h	; 097d
	defb 0b0h,002h,002h,045h,031h	; 0982

; ----------------------------------------------------------------------
; DATOS comp_0987: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0987..0x0993  (12 bytes)
DATA_comp_0987:
	defb 080h,002h	; 0987
	defb 0fah,000h,000h,0d3h,031h	; 0989
	defb 000h,000h,000h,0fdh,031h	; 098e

; ----------------------------------------------------------------------
; DATOS comp_0993: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x0993..0x09a4  (17 bytes)
DATA_comp_0993:
	defb 080h,003h	; 0993
	defb 0f4h,000h,000h,0d3h,031h	; 0995
	defb 0fah,000h,000h,0fdh,031h	; 099a
	defb 000h,000h,000h,02fh,032h	; 099f

; ----------------------------------------------------------------------
; DATOS comp_09a4: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x09a4..0x09b5  (17 bytes)
DATA_comp_09a4:
	defb 080h,003h	; 09a4
	defb 0f4h,000h,000h,04fh,032h	; 09a6
	defb 0fah,000h,000h,079h,032h	; 09ab
	defb 000h,000h,000h,02fh,032h	; 09b0

; ----------------------------------------------------------------------
; DATOS comp_09b5: Dibujo compuesto: el dibujo 0x32AB y la lista de piezas
;   0x09BA (tantas como diga el objeto en +6)
;   0x09b5..0x09ba  (5 bytes)
DATA_comp_09b5:
	defb 081h,0abh,032h,0bah,009h	; 09b5

; ----------------------------------------------------------------------
; DATOS piezas_09ba: Lista de piezas (5 bytes: dy, dx, dx girado, dibujo) del
;   compuesto 0x09B5
;   0x09ba..0x09c4  (10 bytes)
DATA_piezas_09ba:
	defb 00ah,000h,000h,0c1h,032h	; 09ba
	defb 012h,000h,000h,0c1h,032h	; 09bf

; ----------------------------------------------------------------------
; DATOS comp_09c4: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09c4..0x09d0  (12 bytes)
DATA_comp_09c4:
	defb 080h,002h	; 09c4
	defb 000h,000h,000h,0d3h,032h	; 09c6
	defb 006h,0fdh,004h,01dh,033h	; 09cb

; ----------------------------------------------------------------------
; DATOS comp_09d0: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09d0..0x09dc  (12 bytes)
DATA_comp_09d0:
	defb 080h,002h	; 09d0
	defb 000h,000h,000h,0d3h,032h	; 09d2
	defb 006h,0fdh,004h,040h,033h	; 09d7

; ----------------------------------------------------------------------
; DATOS comp_09dc: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09dc..0x09e8  (12 bytes)
DATA_comp_09dc:
	defb 080h,002h	; 09dc
	defb 000h,000h,000h,07dh,034h	; 09de
	defb 000h,002h,002h,07dh,0b4h	; 09e3

; ----------------------------------------------------------------------
; DATOS comp_09e8: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09e8..0x09f4  (12 bytes)
DATA_comp_09e8:
	defb 080h,002h	; 09e8
	defb 000h,000h,000h,04bh,034h	; 09ea
	defb 000h,003h,003h,04bh,0b4h	; 09ef

; ----------------------------------------------------------------------
; DATOS comp_09f4: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09f4..0x0a00  (12 bytes)
DATA_comp_09f4:
	defb 080h,002h	; 09f4
	defb 000h,000h,000h,0edh,034h	; 09f6
	defb 000h,002h,002h,0edh,0b4h	; 09fb

; ----------------------------------------------------------------------
; DATOS comp_0a00: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0a00..0x0a0c  (12 bytes)
DATA_comp_0a00:
	defb 080h,002h	; 0a00
	defb 000h,000h,000h,0bbh,034h	; 0a02
	defb 000h,003h,003h,0bbh,0b4h	; 0a07

; ----------------------------------------------------------------------
; DATOS dib_0a0c: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0a0c..0x0ace  (194 bytes)
DATA_dib_0a0c:
	defb 006h,020h	; 0a0c
	defb 000h,000h,000h,069h,0c2h,000h,000h,000h,001h,0f0h,069h,000h,000h,000h,012h,0f0h,0b4h,008h,000h,003h,01eh,078h,0b4h,008h,000h,034h,0d2h,0d2h,0a5h,000h,000h,078h	; 0a0e  ...i......i..........x...4.....x
	defb 0e1h,0a5h,0c2h,000h,001h,096h,0f0h,078h,02dh,008h,000h,04bh,0f0h,03ch,0d2h,084h,001h,0a5h,069h,0c3h,096h,0c2h,012h,05ah,00fh,01eh,02dh,04ah,003h,0e1h,01eh,0e1h	; 0a2e  .......x-..K.<....i....Z..-J....
	defb 0f0h,00ch,034h,04bh,05ah,0f0h,078h,008h,034h,085h,0e1h,0f0h,069h,084h,003h,00dh,0b4h,00fh,096h,084h,012h,084h,05ah,0f0h,0d2h,04ah,001h,04ah,078h,096h,085h,0c2h	; 0a4e  ..4KZ.x.4...i.........Z..J.Jx...
	defb 001h,084h,034h,078h,01ah,00eh,012h,0c2h,04bh,0f0h,01ah,0c2h,034h,0c3h,0f0h,00fh,025h,0e1h,003h,00dh,0b4h,0e1h,002h,05ah,000h,000h,05ah,0a5h,000h,005h,000h,000h	; 0a6e  ..4x....K...4...%......Z..Z.....
	defb 025h,0c2h,000h,000h,000h,000h,012h,0e1h,000h,000h,000h,000h,025h,069h,000h,000h,000h,000h,03ch,03ch,008h,000h,000h,001h,0e1h,034h,009h,008h,000h,016h,04ah,069h	; 0a8e  %...........%i....<<.....4....Ji
	defb 012h,084h,000h,078h,084h,016h,03ch,04ah,001h,0f0h,084h,034h,0e1h,084h,001h,078h,04ah,012h,0d2h,008h,000h,03ch,0e1h,003h,0a5h,000h,000h,007h,00fh,001h,00eh,000h	; 0aae  ...x..<J...4...xJ....<..........

; ----------------------------------------------------------------------
; DATOS dib_0ace: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0ace..0x0b90  (194 bytes)
DATA_dib_0ace:
	defb 006h,020h	; 0ace
	defb 000h,000h,000h,078h,04ah,000h,000h,000h,001h,0f0h,0a5h,000h,000h,000h,012h,0f0h,0d2h,008h,000h,000h,012h,0b4h,0d2h,008h,000h,000h,012h,0e1h,0d2h,008h,000h,000h	; 0ad0  ...xJ...........................
	defb 00fh,0d2h,069h,000h,000h,001h,0f0h,03ch,087h,000h,000h,012h,0f0h,0b4h,0e1h,000h,000h,034h,0f0h,0c3h,0c2h,000h,000h,025h,03ch,0b4h,069h,000h,000h,012h,096h,00fh	; 0af0  ..i....<.........4.....%<.i.....
	defb 0a5h,000h,000h,025h,0c3h,0f0h,04ah,000h,000h,05ah,087h,0f0h,0a5h,000h,000h,069h,01eh,078h,0a5h,000h,000h,05ah,03ch,087h,04ah,000h,000h,034h,02dh,0f0h,084h,000h	; 0b10  ...%..J..Z.....i.x...Z<.J..4-...
	defb 000h,003h,0b4h,069h,008h,000h,000h,012h,00fh,05ah,008h,000h,000h,034h,096h,087h,008h,000h,000h,078h,03ch,0e1h,084h,000h,000h,007h,05ah,0a5h,0c2h,000h,000h,000h	; 0b30  ...i.....Z...4.....x<.....Z.....
	defb 034h,0b4h,00ch,000h,000h,000h,012h,0d2h,008h,000h,000h,000h,001h,0c3h,008h,000h,000h,000h,001h,0e1h,000h,000h,000h,000h,003h,0e1h,000h,000h,000h,000h,025h,04ah	; 0b50  4.............................%J
	defb 000h,000h,000h,000h,069h,0a5h,000h,000h,000h,001h,0e1h,0e1h,00eh,000h,000h,001h,0d2h,0d2h,0e1h,000h,000h,001h,01eh,078h,0e1h,000h,000h,000h,003h,00fh,00fh,000h	; 0b70  ....i..................x........

; ----------------------------------------------------------------------
; DATOS dib_0b90: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0b90..0x0c52  (194 bytes)
DATA_dib_0b90:
	defb 006h,020h	; 0b90
	defb 000h,000h,000h,078h,086h,000h,000h,000h,001h,0f0h,0c3h,000h,000h,000h,012h,0f0h,0e1h,008h,000h,000h,012h,0d2h,0e1h,008h,000h,000h,012h,0f0h,069h,008h,000h,000h	; 0b92  ...x........................i...
	defb 02dh,0e1h,0b4h,008h,000h,001h,0f0h,05ah,0c3h,000h,000h,012h,087h,03ch,0e1h,000h,000h,034h,078h,087h,0c2h,000h,000h,025h,0f0h,0d2h,00ch,000h,000h,025h,0f0h,0d2h	; 0bb2  -......Z.....<...4x....%.....%..
	defb 084h,000h,000h,012h,04bh,01eh,0c2h,000h,000h,012h,01eh,0a5h,0c2h,000h,000h,001h,0a5h,0d2h,00ch,000h,000h,000h,05ah,0d2h,084h,000h,000h,001h,05ah,0c3h,084h,000h	; 0bd2  ....K.................Z.....Z...
	defb 000h,016h,02dh,0b4h,00ch,000h,000h,078h,04bh,02dh,0c2h,000h,000h,007h,0f0h,0d2h,0e1h,000h,000h,001h,0b4h,0d2h,05ah,008h,000h,000h,05ah,0a5h,00dh,000h,000h,000h	; 0bf2  ..-....xK-............Z...Z.....
	defb 034h,0b4h,008h,000h,000h,000h,034h,0b4h,008h,000h,000h,000h,034h,03ch,008h,000h,000h,000h,078h,069h,000h,000h,000h,001h,0e1h,0c2h,000h,000h,000h,001h,04bh,087h	; 0c12  4.....4.....4<....xi..........K.
	defb 000h,000h,000h,001h,087h,078h,00eh,000h,000h,001h,0e1h,01eh,0e1h,000h,000h,012h,0f0h,0e1h,0e1h,000h,000h,012h,078h,0e1h,00fh,000h,000h,003h,00fh,00fh,000h,000h	; 0c32  .....x................x.........

; ----------------------------------------------------------------------
; DATOS dib_0c52: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0c52..0x0d14  (194 bytes)
DATA_dib_0c52:
	defb 006h,020h	; 0c52
	defb 000h,000h,000h,078h,0c2h,000h,000h,000h,001h,0f0h,0e1h,000h,000h,000h,012h,0f0h,0f0h,008h,000h,000h,01eh,0e1h,0f0h,008h,000h,003h,0d2h,0f0h,0b4h,008h,000h,034h	; 0c54  ...x...........................4
	defb 087h,0f0h,05ah,008h,000h,078h,078h,069h,0e1h,000h,000h,069h,0e1h,01eh,0e1h,000h,000h,025h,0d2h,0e1h,04ah,000h,000h,05ah,0b4h,0f0h,02dh,000h,001h,096h,0b4h,087h	; 0c74  ..Z..xxi...i.....%..J..Z..-.....
	defb 069h,000h,001h,0d2h,0b4h,03ch,04ah,000h,000h,069h,0d2h,069h,084h,000h,000h,007h,0a5h,05ah,086h,000h,000h,034h,078h,0b4h,069h,000h,000h,03ch,078h,04bh,0f0h,00ch	; 0c94  i....<J..i.i.....Z...4x.i..<xK..
	defb 001h,0e1h,034h,0b4h,00fh,0c2h,000h,04ah,04bh,078h,01ah,0e1h,000h,005h,0f0h,087h,025h,03ch,000h,001h,0b4h,0c2h,002h,003h,000h,001h,0b4h,02dh,000h,000h,000h,000h	; 0cb4  ..4....JKx......%<.........-....
	defb 069h,078h,008h,000h,000h,000h,069h,034h,084h,000h,000h,001h,02dh,003h,084h,000h,000h,012h,0e1h,012h,084h,000h,000h,012h,0c2h,012h,084h,00ch,000h,02dh,084h,034h	; 0cd4  ix....i4....-................-.4
	defb 009h,0c2h,001h,0f0h,008h,003h,096h,0a5h,012h,0f0h,00ch,012h,0b4h,04ah,003h,0e1h,0c2h,001h,0e1h,084h,001h,078h,0e1h,001h,05ah,008h,000h,00fh,00fh,000h,00fh,000h	; 0cf4  .............J.......x..Z.......

; ----------------------------------------------------------------------
; DATOS dib_0d14: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0d14..0x0dd6  (194 bytes)
DATA_dib_0d14:
	defb 006h,020h	; 0d14
	defb 000h,000h,078h,0c2h,000h,000h,000h,001h,0f0h,0e1h,000h,000h,000h,012h,0f0h,0f0h,008h,000h,000h,012h,0e1h,0f0h,008h,000h,000h,012h,0f0h,0b4h,008h,000h,000h,007h	; 0d16  ..x.............................
	defb 0f0h,05ah,008h,000h,000h,078h,069h,0e1h,000h,000h,001h,0e1h,01eh,0e1h,000h,001h,001h,0d2h,0e1h,04ah,002h,012h,012h,0b4h,0f0h,02dh,025h,03ch,012h,0b4h,087h,069h	; 0d36  .Z...xi............J.....-%<...i
	defb 078h,0f0h,012h,0b4h,03ch,04bh,078h,03ch,001h,0d2h,069h,087h,087h,096h,001h,0a5h,05ah,0b4h,0f0h,009h,000h,078h,0b4h,05ah,069h,084h,000h,034h,04bh,0e1h,096h,008h	; 0d56  x...<Kx<..i.....Z....x.Zi..4K...
	defb 000h,012h,0b4h,00eh,069h,000h,000h,001h,03ch,04ah,006h,000h,000h,012h,0c3h,084h,000h,000h,000h,012h,078h,0c2h,000h,000h,000h,001h,0b4h,02dh,000h,000h,000h,000h	; 0d76  ....i...<J..........x......-....
	defb 069h,078h,008h,000h,000h,000h,069h,034h,084h,000h,000h,001h,02dh,003h,084h,000h,000h,012h,0e1h,012h,084h,000h,000h,034h,0c2h,012h,084h,000h,000h,05ah,084h,034h	; 0d96  ix....i4....-..........4.....Z.4
	defb 00ch,000h,000h,069h,008h,007h,084h,000h,001h,0f0h,00eh,012h,0c3h,00ch,012h,0e1h,0e1h,012h,0f0h,0c2h,012h,078h,0e1h,012h,078h,0c2h,003h,00fh,00fh,003h,00fh,00eh	; 0db6  ...i.................x..x.......

; ----------------------------------------------------------------------
; DATOS dib_0dd6: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0dd6..0x0e98  (194 bytes)
DATA_dib_0dd6:
	defb 006h,020h	; 0dd6
	defb 000h,012h,0f0h,008h,000h,04ah,000h,034h,0f0h,084h,000h,069h,000h,078h,0f0h,0c2h,000h,078h,000h,078h,0b4h,0c2h,00bh,087h,000h,078h,0e1h,0c3h,0b4h,008h,001h,03ch	; 0dd8  .....J.4...i.x...x.x.....x.....<
	defb 0d2h,04ah,078h,084h,012h,0d2h,0b4h,085h,0c3h,084h,034h,00fh,03ch,084h,03ch,008h,025h,078h,087h,008h,070h,084h,069h,0f0h,03ch,00dh,078h,04ah,069h,0f0h,078h,05ah	; 0df8  .Jx.......4.<.<.%x..p.i.<.xJi.xZ
	defb 087h,084h,069h,069h,069h,0d2h,078h,008h,034h,00fh,01eh,0a5h,087h,000h,012h,0f0h,0a5h,0c2h,008h,000h,001h,069h,0c3h,00ch,000h,000h,000h,034h,078h,00ch,000h,000h	; 0e18  ..iii.x.4............i.....4x...
	defb 000h,012h,0e1h,0c2h,000h,000h,000h,001h,01eh,0c2h,000h,000h,000h,012h,0e1h,00ch,000h,000h,000h,012h,078h,0c2h,000h,000h,000h,001h,0b4h,02dh,000h,000h,000h,001h	; 0e38  ....................x......-....
	defb 0e1h,069h,000h,000h,000h,000h,069h,034h,008h,000h,000h,001h,0e1h,012h,008h,000h,000h,012h,0c2h,012h,084h,000h,000h,034h,084h,012h,084h,000h,000h,016h,084h,034h	; 0e58  .i....i4...............4.......4
	defb 00ch,000h,000h,04bh,008h,003h,084h,000h,001h,0f0h,00eh,034h,0c3h,008h,012h,0e1h,0e1h,034h,0f0h,084h,012h,078h,0e1h,025h,0f0h,084h,003h,00fh,00fh,007h,00fh,00ch	; 0e78  ...K.......4.....4...x.%........

; ----------------------------------------------------------------------
; DATOS dib_0e98: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0e98..0x0f5a  (194 bytes)
DATA_dib_0e98:
	defb 006h,020h	; 0e98
	defb 000h,000h,078h,0c2h,000h,000h,000h,001h,0f0h,0e1h,000h,000h,000h,012h,0f0h,0f0h,008h,000h,000h,012h,0e1h,0f0h,008h,000h,000h,012h,0f0h,0b4h,008h,000h,000h,007h	; 0e9a  ..x.............................
	defb 0f0h,05ah,008h,000h,000h,078h,069h,0e1h,000h,000h,001h,0e1h,01eh,0e1h,000h,000h,001h,0d2h,0e1h,04ah,000h,000h,012h,0b4h,0f0h,02dh,000h,000h,012h,0b4h,087h,069h	; 0eba  .Z...xi............J.....-.....i
	defb 000h,000h,012h,0b4h,03ch,04ah,000h,000h,001h,0d2h,069h,084h,000h,000h,001h,0a5h,05ah,0c2h,009h,000h,000h,078h,0b4h,069h,096h,008h,000h,034h,04bh,0d2h,0b4h,009h	; 0eda  ....<J....i.....Z....x.i...4K...
	defb 000h,012h,0b4h,03ch,0d2h,096h,000h,001h,03ch,03ch,0b4h,0f0h,000h,012h,0c3h,087h,069h,069h,000h,012h,078h,0d2h,086h,069h,000h,001h,0b4h,02dh,008h,006h,000h,000h	; 0efa  ...<....<<......ii..x..i...-....
	defb 069h,078h,008h,000h,000h,000h,069h,034h,084h,000h,000h,001h,02dh,003h,084h,000h,000h,012h,0e1h,012h,084h,000h,000h,034h,0c2h,012h,084h,000h,000h,016h,084h,034h	; 0f1a  ix....i4....-..........4.......4
	defb 00ch,000h,000h,04bh,008h,007h,084h,000h,001h,0f0h,00eh,034h,0c3h,008h,012h,0e1h,0e1h,034h,0f0h,084h,012h,078h,0e1h,025h,0f0h,084h,003h,00fh,00fh,007h,00fh,00ch	; 0f3a  ...K.......4.....4...x.%........

; ----------------------------------------------------------------------
; DATOS dib_0f5a: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0f5a..0x101c  (194 bytes)
DATA_dib_0f5a:
	defb 006h,020h	; 0f5a
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0f5c  ................................
	defb 001h,00fh,000h,000h,000h,000h,012h,0d2h,008h,000h,000h,000h,034h,0e1h,084h,000h,000h,000h,078h,0f0h,04ah,000h,000h,00fh,069h,0f0h,04ah,000h,001h,0f0h,078h,0b4h	; 0f7c  ............4.....x.J...i.J...x.
	defb 04ah,000h,012h,0f0h,0b4h,05ah,084h,000h,034h,0f0h,0c3h,0e1h,008h,000h,025h,03ch,0b4h,078h,084h,000h,012h,096h,00fh,0b4h,008h,000h,025h,0c3h,0f0h,04bh,003h,000h	; 0f9c  J....Z..4.....%<.x........%..K..
	defb 05ah,087h,0f0h,0a5h,034h,008h,069h,01eh,078h,0a5h,05ah,084h,05ah,03ch,087h,04ah,069h,084h,034h,02dh,0f0h,0a5h,0a5h,008h,003h,0b4h,069h,069h,0c2h,000h,012h,04bh	; 0fbc  Z...4.i.x.Z.Z<.Ji.4-......ii...K
	defb 01eh,00fh,084h,000h,001h,0e1h,069h,0f0h,008h,000h,001h,0d2h,0d2h,0e1h,084h,000h,012h,069h,0c3h,01eh,084h,000h,003h,007h,0c2h,012h,008h,000h,034h,01ah,0c2h,034h	; 0fdc  ......i..........i..........4..4
	defb 00ch,000h,078h,085h,0c2h,007h,084h,000h,078h,0c3h,0c2h,034h,0c3h,008h,069h,0b4h,084h,034h,0f0h,084h,034h,03ch,084h,025h,0f0h,084h,003h,003h,008h,007h,00fh,00ch	; 0ffc  ..x.....x..4..i..4..4<.%........

; ----------------------------------------------------------------------
; DATOS dib_101c: Dibujo de 56 x 8 puntos (8 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x101c..0x108e  (114 bytes)
DATA_dib_101c:
	defb 008h,00eh	; 101c
	defb 000h,000h,000h,000h,000h,000h,00fh,008h,000h,000h,000h,000h,000h,001h	; 101e  ..............
	defb 0e1h,084h,000h,000h,000h,000h,000h,012h,0f0h,04ah,000h,000h,000h,000h	; 102c  .........J....
	defb 001h,01eh,0f0h,0a5h,000h,00ch,000h,000h,012h,0e1h,078h,0a5h,003h,0c2h	; 103a  ..........x...
	defb 000h,000h,034h,0f0h,05ah,0a5h,034h,069h,000h,003h,078h,0f0h,02dh,0c2h	; 1048  ..4.Z.4i..x.-.
	defb 034h,096h,008h,034h,04bh,078h,078h,00ch,078h,0c3h,087h,078h,0b4h,02dh	; 1056  4..4Kxx.x..x.-
	defb 0b4h,0c2h,078h,0a5h,078h,078h,078h,096h,0d2h,084h,069h,078h,087h,0e1h	; 1064  ..x.xxx...ix..
	defb 0a5h,01eh,00fh,04ah,069h,016h,0f0h,0e1h,0d2h,0a5h,0e1h,02dh,069h,001h	; 1072  ...Ji......-i.
	defb 0f0h,0a5h,0b4h,0d2h,078h,00fh,00eh,000h,00fh,00bh,00bh,00fh,007h,008h	; 1080  ....x.........

; ----------------------------------------------------------------------
; DATOS dib_108e: Dibujo de 56 x 8 puntos (8 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x108e..0x1100  (114 bytes)
DATA_dib_108e:
	defb 008h,00eh	; 108e
	defb 000h,000h,000h,000h,000h,000h,00fh,008h,000h,000h,000h,000h,000h,001h	; 1090  ..............
	defb 0f0h,084h,000h,000h,000h,000h,000h,012h,0f0h,0c2h,000h,000h,000h,000h	; 109e  ..............
	defb 000h,007h,0f0h,0e1h,000h,000h,000h,000h,000h,078h,05ah,0e1h,003h,006h	; 10ac  .........xZ...
	defb 000h,000h,001h,0f0h,0b4h,069h,034h,069h,000h,003h,016h,0f0h,0c3h,0a5h	; 10ba  .....i4i......
	defb 069h,0f0h,008h,034h,05ah,087h,0d2h,0c2h,05ah,0f0h,084h,078h,096h,069h	; 10c8  i..4Z...Z..x.i
	defb 05ah,0c0h,05ah,0f0h,04ah,078h,04bh,05ah,02dh,084h,05ah,0c3h,0e1h,078h	; 10d6  Z.Z.JxKZ-.Z..x
	defb 05ah,04bh,00fh,00ch,05ah,085h,0e1h,0e1h,0e1h,0b4h,05ah,0c2h,016h,084h	; 10e4  ZK..Z.....Z...
	defb 03ch,0c3h,078h,03ch,0a5h,0a5h,003h,008h,003h,00ch,007h,003h,00fh,00bh	; 10f2  <.x<..........

; ----------------------------------------------------------------------
; DATOS dib_1100: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1100..0x11c2  (194 bytes)
DATA_dib_1100:
	defb 006h,020h	; 1100
	defb 000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,04bh,000h,000h,000h,000h,001h,0b4h,000h,000h,000h,000h,012h,069h,000h,000h,000h,003h,00fh,0c2h,000h,000h	; 1102  ...........K...........i........
	defb 000h,034h,0c3h,0e1h,000h,000h,000h,078h,0d2h,00eh,000h,000h,001h,0f0h,0d2h,084h,000h,000h,001h,0d2h,0c3h,084h,000h,000h,001h,0f0h,03ch,008h,000h,000h,007h,00fh	; 1122  .4.....x..................<.....
	defb 05ah,008h,000h,000h,078h,096h,0e1h,000h,000h,001h,0f0h,0b4h,05ah,008h,000h,001h,0f0h,096h,0a5h,000h,000h,001h,0f0h,0d2h,0a5h,000h,000h,001h,078h,087h,04ah,000h	; 1142  Z...x.......Z...............x.J.
	defb 000h,001h,087h,078h,0a5h,000h,000h,001h,0f0h,078h,0d2h,008h,000h,001h,0d2h,0b4h,0c3h,008h,000h,000h,069h,0c3h,01eh,008h,000h,000h,078h,0c3h,0e1h,084h,000h,000h	; 1162  ...x.....x..........i.....x.....
	defb 078h,096h,0f0h,04ah,000h,001h,087h,078h,0f0h,04ah,000h,012h,0f0h,0f0h,069h,084h,000h,012h,078h,0e1h,0e1h,084h,000h,001h,0b4h,096h,0c3h,008h,000h,000h,00fh,009h	; 1182  x..J...x.J....i...x.............
	defb 096h,008h,000h,000h,000h,001h,04bh,03ch,000h,000h,000h,012h,0f0h,0d2h,000h,000h,000h,012h,0f0h,0c3h,000h,000h,000h,012h,0e1h,00eh,000h,000h,000h,003h,00eh,000h	; 11a2  ......K<........................

; ----------------------------------------------------------------------
; DATOS dib_11c2: Dibujo de 124 x 6 puntos (6 filas de 31 bytes: mascara y
;   dibujo de 4 puntos)
;   0x11c2..0x127e  (188 bytes)
DATA_dib_11c2:
	defb 006h,01fh	; 11c2
	defb 000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,04bh,000h,000h,000h,000h,001h,0b4h,000h,000h,000h,000h,012h,069h,000h,000h,000h,003h,00fh,0c2h,000h	; 11c4  ...........K...........i.......
	defb 000h,000h,034h,0c3h,0e1h,000h,000h,000h,078h,0d2h,00eh,000h,000h,001h,0f0h,0d2h,084h,000h,000h,001h,0d2h,0c3h,084h,000h,000h,001h,0f0h,03ch,008h,000h,000h	; 11e3  ..4.....x..................<...
	defb 007h,00fh,05ah,008h,000h,000h,078h,096h,0e1h,000h,000h,001h,0f0h,0b4h,05ah,008h,000h,001h,0f0h,096h,0a5h,000h,000h,001h,0f0h,0d2h,0a5h,000h,000h,001h,078h	; 1202  ..Z...x.......Z...............x
	defb 087h,04ah,000h,000h,001h,087h,078h,0a5h,000h,000h,001h,0f0h,078h,0d2h,008h,000h,001h,0d2h,0b4h,0d2h,008h,000h,000h,069h,0c3h,02dh,000h,000h,000h,078h,0d2h	; 1221  .J....x.....x..........i.-...x.
	defb 086h,000h,000h,00ch,034h,0b4h,008h,000h,001h,0c2h,04bh,0e1h,000h,000h,012h,069h,0f0h,02dh,000h,000h,034h,0a5h,0b4h,087h,000h,000h,016h,0c3h,078h,04ah,000h	; 1240  ....4.....K....i.-..4.......xJ.
	defb 000h,078h,0c3h,078h,04ah,000h,000h,068h,05ah,069h,084h,000h,000h,068h,034h,0e1h,084h,000h,000h,068h,012h,0d2h,008h,000h,000h,00eh,001h,00fh,000h,000h,000h	; 125f  .x.xJ..hZi...h4....h...........

; ----------------------------------------------------------------------
; DATOS dib_127e: Dibujo de 112 x 6 puntos (6 filas de 28 bytes: mascara y
;   dibujo de 4 puntos)
;   0x127e..0x1328  (170 bytes)
DATA_dib_127e:
	defb 006h,01ch	; 127e
	defb 000h,000h,012h,0f0h,008h,000h,000h,000h,034h,0f0h,084h,000h,000h,000h,078h,0f0h,0c2h,000h,000h,000h,078h,0b4h,0c2h,000h,000h,000h,078h,0e1h	; 1280  ........4.....x.....x.....x.
	defb 0c2h,000h,000h,007h,03ch,0d2h,04ah,000h,000h,078h,00fh,0b4h,084h,000h,001h,0f0h,0a5h,078h,084h,001h,012h,0f0h,096h,01eh,00eh,012h,012h,0e1h	; 129c  ....<.J..x.......x..........
	defb 01eh,0c3h,0a5h,03ch,001h,0d2h,087h,05ah,078h,0f0h,000h,03ch,05ah,0a5h,078h,03ch,001h,0a5h,0c3h,087h,087h,096h,000h,05ah,0b4h,078h,078h,009h	; 12b8  ...<...Zx..<Z.x<.......Z.xx.
	defb 000h,069h,078h,0a5h,0e1h,084h,000h,034h,087h,05ah,01eh,008h,000h,078h,078h,00fh,0c3h,000h,000h,00fh,0c3h,0e1h,0e1h,000h,001h,0f0h,01eh,0f0h	; 12d4  .ix....4.Z...xx.............
	defb 069h,000h,001h,0d2h,0f0h,03ch,04ah,000h,000h,069h,0c3h,078h,04ah,000h,000h,007h,00dh,0e1h,00eh,000h,000h,000h,000h,069h,0e1h,00ch,000h,000h	; 12f0  i....<J..i.xJ..........i....
	defb 001h,087h,01eh,0c2h,000h,000h,001h,0d2h,0e1h,0c2h,000h,000h,001h,0f0h,0e1h,00eh,000h,000h,001h,0e1h,00fh,000h,000h,000h,001h,00eh,000h,000h	; 130c  ............................

; ----------------------------------------------------------------------
; DATOS dib_1328: Dibujo de 112 x 6 puntos (6 filas de 28 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1328..0x13d2  (170 bytes)
DATA_dib_1328:
	defb 006h,01ch	; 1328
	defb 000h,000h,000h,001h,0f0h,00ch,000h,000h,000h,012h,0f0h,086h,000h,000h,000h,034h,0f0h,0c3h,000h,000h,000h,034h,0b4h,0c3h,000h,000h,000h,034h	; 132a  ...............4.....4.....4
	defb 0e1h,0c3h,000h,000h,000h,00fh,0d2h,069h,000h,000h,001h,0f0h,03ch,086h,000h,000h,012h,087h,03ch,0c2h,000h,000h,034h,078h,087h,084h,000h,000h	; 1346  .......i....<.....<...4x....
	defb 025h,0f0h,0d2h,00ch,000h,000h,025h,0f0h,0d2h,084h,000h,000h,012h,04bh,01eh,0c2h,000h,000h,012h,01eh,0a5h,0c2h,000h,000h,001h,0a5h,0d2h,00ch	; 1362  %.....%......K..............
	defb 000h,000h,000h,05ah,01eh,084h,000h,000h,000h,05ah,0c3h,086h,000h,000h,000h,007h,0b4h,02dh,000h,000h,000h,025h,02dh,0c2h,000h,000h,000h,078h	; 137e  ...Z.....Z.......-...%-....x
	defb 0d2h,0e1h,000h,000h,001h,0f0h,0d2h,05ah,000h,000h,001h,0b4h,087h,00dh,000h,00eh,000h,078h,03ch,086h,001h,0e1h,00ch,078h,03ch,0e1h,012h,078h	; 139a  .......Z.........x<....x<..x
	defb 0c3h,0e1h,078h,0e1h,012h,0f0h,0b4h,069h,078h,086h,034h,0d2h,0d2h,0c2h,078h,008h,034h,085h,069h,00ch,007h,000h,012h,084h,006h,000h,000h,000h	; 13b6  ..x....ix.4...x.4.i.........

; ----------------------------------------------------------------------
; DATOS dib_13d2: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x13d2..0x1494  (194 bytes)
DATA_dib_13d2:
	defb 006h,020h	; 13d2
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,00ch,000h,000h,000h,000h,078h,0c2h,000h,000h,000h,001h,0f0h,0e1h,000h,000h,000h,012h,0f0h,0f0h,008h,000h,003h	; 13d4  ...............x................
	defb 01eh,0e1h,0f0h,008h,000h,034h,0d2h,0f0h,0b4h,008h,000h,078h,0e1h,0f0h,05ah,008h,001h,096h,0f0h,069h,0e1h,008h,001h,00fh,0f0h,01eh,0e1h,084h,000h,069h,069h,0c3h	; 13f4  .....4.....x..Z....i.........ii.
	defb 05ah,0c2h,000h,05ah,00fh,01eh,02dh,04ah,001h,0e1h,01eh,0e1h,0f0h,00ch,012h,0a5h,05ah,0f0h,078h,008h,012h,0c3h,0e1h,0f0h,069h,000h,001h,00fh,0b4h,00fh,096h,008h	; 1414  Z..Z..-J........Z.x.....i.......
	defb 001h,0c3h,05ah,0f0h,05ah,008h,000h,02dh,069h,04bh,0e1h,000h,000h,05ah,096h,0b4h,04ah,000h,000h,034h,0b4h,0d2h,084h,000h,000h,025h,04bh,0c3h,008h,000h,000h,002h	; 1434  ..Z.Z..-iK...Z..J..4.....%K.....
	defb 04bh,00fh,000h,000h,000h,000h,016h,0f0h,008h,000h,000h,000h,007h,03ch,084h,000h,000h,000h,034h,01ah,084h,000h,000h,000h,03ch,03ch,008h,000h,000h,001h,0e1h,034h	; 1454  K............<....4.....<<.....4
	defb 008h,000h,000h,016h,00eh,007h,084h,000h,000h,078h,087h,034h,0c3h,008h,001h,0f0h,078h,03ch,0f0h,084h,001h,0b4h,0f0h,02dh,0f0h,084h,001h,00fh,00fh,00fh,00fh,00ch	; 1474  .........x.4....x<.....-........

; ----------------------------------------------------------------------
; DATOS dib_1494: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1494..0x1556  (194 bytes)
DATA_dib_1494:
	defb 006h,020h	; 1494
	defb 000h,000h,000h,078h,0c2h,000h,000h,000h,001h,0f0h,0e1h,000h,000h,000h,012h,0f0h,0f0h,008h,000h,000h,012h,0e1h,0f0h,008h,000h,000h,012h,0f0h,0b4h,008h,000h,000h	; 1496  ...x............................
	defb 00fh,0f0h,05ah,008h,000h,001h,0f0h,02dh,0e1h,000h,000h,012h,0f0h,096h,0e1h,000h,000h,034h,0f0h,0c3h,04ah,000h,000h,025h,03ch,0b4h,02dh,000h,000h,007h,0d2h,00fh	; 14b6  ..Z....-.........4..J..%<.-.....
	defb 0a5h,000h,000h,012h,069h,0f0h,04ah,000h,000h,003h,0c3h,0f0h,0a5h,000h,000h,001h,0b4h,078h,0a5h,000h,000h,000h,069h,087h,04bh,000h,000h,000h,01eh,0a5h,096h,008h	; 14d6  ....i.J..........x....i.K.......
	defb 000h,001h,0e1h,05ah,03ch,008h,000h,001h,02dh,03ch,0d2h,008h,000h,012h,0c3h,096h,0c3h,084h,000h,012h,078h,0c3h,0b4h,008h,000h,001h,0f0h,0e1h,069h,000h,000h,000h	; 14f6  ...Z<...-<..........x.......i...
	defb 01eh,0f0h,04ah,000h,000h,000h,04bh,03ch,084h,000h,000h,001h,02dh,003h,084h,000h,000h,012h,0e1h,012h,084h,000h,000h,034h,0c2h,012h,084h,000h,000h,05ah,084h,034h	; 1516  ..J...K<....-..........4.....Z.4
	defb 00ch,000h,000h,069h,008h,003h,084h,000h,000h,078h,087h,034h,0c3h,008h,001h,0f0h,078h,03ch,0f0h,084h,001h,0b4h,0f0h,02dh,0f0h,084h,001h,00fh,00fh,00fh,00fh,00ch	; 1536  ...i.....x.4....x<.....-........

; ----------------------------------------------------------------------
; DATOS dib_1556: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1556..0x1618  (194 bytes)
DATA_dib_1556:
	defb 006h,020h	; 1556
	defb 000h,034h,0e1h,000h,000h,000h,000h,078h,0f0h,008h,000h,000h,001h,0f0h,0f0h,084h,000h,000h,001h,0f0h,078h,084h,000h,000h,001h,0f0h,0d2h,084h,000h,000h,007h,078h	; 1558  .4.....x............x..........x
	defb 0a5h,084h,000h,000h,078h,00fh,04bh,008h,000h,000h,0e1h,0f0h,0b4h,084h,000h,000h,0d2h,0b4h,078h,0c2h,000h,000h,0b4h,069h,0f0h,0c2h,000h,000h,03ch,069h,0f0h,0a5h	; 1578  ....x.K...........x....i....<i..
	defb 000h,00ch,034h,0f0h,078h,0b4h,00bh,0c2h,034h,0f0h,096h,05ah,0b4h,069h,012h,0b4h,087h,03ch,05ah,069h,012h,078h,04bh,025h,0e1h,0c3h,001h,0a5h,0c2h,002h,00eh,00eh	; 1598  ..4.x...4..Z.i...<Zi.xK%........
	defb 001h,0f0h,084h,000h,000h,000h,001h,01eh,008h,000h,000h,000h,012h,0e1h,084h,000h,000h,000h,012h,078h,0c2h,000h,000h,000h,001h,0f0h,0e1h,000h,000h,000h,000h,01eh	; 15b8  ...................x............
	defb 0f0h,008h,000h,000h,000h,04bh,034h,084h,000h,000h,001h,02dh,003h,084h,000h,000h,012h,0e1h,012h,084h,000h,000h,034h,0c2h,012h,084h,000h,000h,052h,084h,034h,00ch	; 15d8  .....K4....-..........4.....R.4.
	defb 000h,000h,061h,008h,007h,084h,000h,000h,078h,087h,034h,0c3h,008h,000h,0f0h,078h,03ch,0f0h,084h,000h,0b4h,0f0h,02dh,0f0h,084h,000h,00fh,00fh,00fh,00fh,00ch,000h	; 15f8  ..a.....x.4....x<.....-.........

; ----------------------------------------------------------------------
; DATOS dib_1618: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1618..0x16da  (194 bytes)
DATA_dib_1618:
	defb 006h,020h	; 1618
	defb 000h,000h,078h,084h,000h,000h,000h,001h,0b4h,0c2h,000h,000h,000h,012h,069h,02dh,000h,000h,000h,012h,0e1h,069h,000h,000h,000h,012h,0b4h,0c2h,002h,000h,000h,001h	; 161a  ..x...........i-.....i..........
	defb 0c3h,0e1h,025h,008h,000h,002h,03ch,04ah,069h,084h,000h,025h,01ah,0c3h,096h,084h,001h,078h,087h,01eh,009h,084h,012h,00fh,03ch,03ch,008h,04ah,012h,085h,087h,04bh	; 163a  ..%...<Ji..%.....x......<<.J...K
	defb 000h,025h,012h,01ah,05ah,0a5h,000h,025h,025h,025h,03ch,096h,008h,078h,069h,01ah,0d2h,069h,001h,0a5h,016h,0a5h,02dh,0d2h,009h,096h,001h,096h,0c3h,0a5h,000h,009h	; 165a  .%..Z..%%%<..xi..i....-.........
	defb 003h,04bh,01eh,00ah,000h,000h,034h,0c2h,069h,084h,000h,000h,003h,0a5h,096h,04ah,000h,000h,012h,00ah,04bh,0a5h,000h,000h,001h,001h,0b4h,04ah,000h,000h,000h,012h	; 167a  .K....4.i......J....K......J....
	defb 00bh,025h,000h,000h,000h,025h,000h,012h,008h,000h,000h,069h,008h,012h,084h,000h,000h,04bh,084h,012h,04ah,000h,000h,016h,084h,001h,0c2h,000h,000h,001h,084h,000h	; 169a  .%...%.....i.....K..J...........
	defb 04ah,004h,000h,000h,04ah,000h,04ah,04ah,000h,007h,069h,000h,069h,0a5h,000h,078h,0a5h,000h,05ah,04ah,000h,034h,086h,000h,034h,0a5h,000h,04bh,008h,000h,012h,00ah	; 16ba  J...J.JJ..i.i..x..ZJ.4..4..K....

; ----------------------------------------------------------------------
; DATOS dib_16da: Dibujo de 92 x 6 puntos (6 filas de 23 bytes: mascara y
;   dibujo de 4 puntos)
;   0x16da..0x1766  (140 bytes)
DATA_dib_16da:
	defb 006h,017h	; 16da
	defb 000h,000h,007h,008h,000h,000h,000h,000h,078h,084h,000h,008h,000h,001h,0b4h,0c2h,001h,084h,000h,012h,069h,02dh,012h	; 16dc  ........x...........i-.
	defb 008h,000h,012h,0e1h,069h,025h,000h,000h,012h,0b4h,0c2h,069h,000h,002h,001h,0c3h,0e1h,025h,000h,025h,000h,03ch,04ah	; 16f3  ....i%.....i.....%.%.<J
	defb 002h,000h,078h,00ah,012h,0c2h,008h,000h,007h,0a5h,009h,00dh,086h,000h,000h,069h,085h,008h,069h,000h,004h,016h,05ah	; 170a  ..x............i..i...Z
	defb 085h,016h,008h,04ah,025h,03ch,096h,009h,000h,004h,012h,0d2h,02dh,084h,004h,000h,025h,02dh,00bh,04ah,04ah,000h,01ah	; 1721  ...J%<......-...%-.JJ..
	defb 0c3h,096h,084h,004h,001h,085h,00ch,05ah,009h,000h,001h,0c3h,0c3h,085h,012h,008h,012h,02dh,04bh,0c3h,025h,000h,001h	; 1738  .......Z.........-K.%..
	defb 006h,016h,096h,00ah,000h,000h,04ah,02dh,01ah,086h,000h,001h,0c3h,0c2h,012h,02dh,000h,000h,02dh,04ah,001h,002h,000h	; 174f  ......J-.......-..-J...

; ----------------------------------------------------------------------
; DATOS dib_1766: Dibujo de 52 x 6 puntos (6 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1766..0x17b6  (80 bytes)
DATA_dib_1766:
	defb 006h,00dh	; 1766
	defb 000h,001h,000h,000h,000h,000h,000h,012h,008h,000h,000h,000h,000h	; 1768  .............
	defb 034h,008h,000h,000h,000h,000h,012h,00fh,008h,000h,000h,001h,009h	; 1775  4............
	defb 078h,084h,000h,000h,012h,085h,0b4h,0c2h,000h,000h,025h,01ah,069h	; 1782  x.........%.i
	defb 02dh,006h,000h,04bh,096h,0e1h,069h,069h,000h,05ah,01eh,0b4h,0c3h	; 178f  -..K..ii.Z...
	defb 096h,008h,025h,04bh,0c3h,0e1h,02dh,002h,04bh,085h,03ch,04ah,069h	; 179c  ..%K..-.K.<Ji
	defb 025h,034h,01ah,096h,0c3h,0d2h,069h,003h,025h,009h,00ch,00dh,086h	; 17a9  %4....i.%....

; ----------------------------------------------------------------------
; DATOS dib_17b6: Dibujo de 48 x 4 puntos (4 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x17b6..0x17e8  (50 bytes)
DATA_dib_17b6:
	defb 004h,00ch	; 17b6
	defb 000h,000h,012h,0c2h,000h,000h,034h,084h,000h,000h,078h,008h	; 17b8  ......4...x.
	defb 000h,001h,0e1h,000h,001h,01eh,0c2h,000h,012h,05ah,084h,000h	; 17c4  .........Z..
	defb 025h,0f0h,00ch,000h,016h,0f0h,084h,000h,034h,0f0h,084h,000h	; 17d0  %.......4...
	defb 025h,0f0h,008h,000h,012h,0e1h,000h,000h,001h,00eh,000h,000h	; 17dc  %...........

; ----------------------------------------------------------------------
; DATOS dib_17e8: Dibujo de 48 x 3 puntos (3 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x17e8..0x180e  (38 bytes)
DATA_dib_17e8:
	defb 003h,00ch	; 17e8
	defb 084h,000h,000h,0c2h,000h,000h,069h,000h,000h,078h,008h,000h	; 17ea  ......i..x..
	defb 034h,085h,00ch,012h,0d2h,0c2h,001h,03ch,0e1h,000h,078h,0f0h	; 17f6  4......<..x.
	defb 000h,03ch,0f0h,000h,05ah,0a5h,000h,025h,0c2h,000h,003h,00ch	; 1802  .<..Z..%....

; ----------------------------------------------------------------------
; DATOS dib_180e: Dibujo de 32 x 8 puntos (8 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x180e..0x1850  (66 bytes)
DATA_dib_180e:
	defb 008h,008h	; 180e
	defb 000h,000h,000h,000h,000h,000h,003h,008h	; 1810  ........
	defb 002h,000h,000h,000h,000h,000h,034h,084h	; 1818  ......4.
	defb 02dh,00fh,00fh,00fh,00fh,00eh,078h,0c2h	; 1820  -.....x.
	defb 0a5h,0f0h,0f0h,0f0h,0f0h,0e1h,0f0h,0e1h	; 1828  ........
	defb 0a5h,02dh,0a5h,0a5h,0a5h,087h,0b4h,0e1h	; 1830  .-......
	defb 02dh,00fh,00fh,00fh,00fh,00eh,05ah,04ah	; 1838  -.....ZJ
	defb 002h,000h,000h,000h,000h,000h,025h,084h	; 1840  ......%.
	defb 000h,000h,000h,000h,000h,000h,003h,008h	; 1848  ........

; ----------------------------------------------------------------------
; DATOS dib_1850: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1850..0x1870  (32 bytes)
DATA_dib_1850:
	defb 003h,00ah	; 1850
	defb 000h,00fh,000h,001h,0f0h,008h,012h,078h,084h,025h	; 1852  .......x.%
	defb 0c3h,04ah,034h,0c3h,0c2h,034h,078h,084h,012h,096h	; 185c  .J4..4x...
	defb 0c2h,001h,069h,084h,000h,034h,084h,000h,003h,008h	; 1866  ..i..4....

; ----------------------------------------------------------------------
; DATOS dib_1870: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1870..0x1890  (32 bytes)
DATA_dib_1870:
	defb 003h,00ah	; 1870
	defb 000h,00dh,000h,001h,0d2h,00ch,012h,078h,0c2h,034h	; 1872  .......x.4
	defb 03ch,04ah,034h,02dh,0c2h,034h,0e1h,084h,025h,0d2h	; 187c  <J4-.4..%.
	defb 008h,012h,078h,008h,001h,0e1h,000h,000h,00eh,000h	; 1886  ..x.......

; ----------------------------------------------------------------------
; DATOS dib_1890: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1890..0x18b0  (32 bytes)
DATA_dib_1890:
	defb 003h,00ah	; 1890
	defb 001h,00ch,000h,012h,0c2h,000h,012h,069h,008h,034h	; 1892  .......i.4
	defb 096h,084h,012h,0e1h,0c2h,034h,03ch,0c2h,025h,03ch	; 189c  .....4<.%<
	defb 04ah,012h,0e1h,084h,001h,0f0h,008h,000h,00fh,000h	; 18a6  J.........

; ----------------------------------------------------------------------
; DATOS dib_18b0: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x18b0..0x18d0  (32 bytes)
DATA_dib_18b0:
	defb 003h,00ah	; 18b0
	defb 000h,007h,000h,000h,078h,008h,001h,0e1h,084h,001h	; 18b2  ....x.....
	defb 0b4h,04ah,012h,078h,0c2h,034h,04bh,0c2h,025h,0c3h	; 18bc  .J.x.4K.%.
	defb 0c2h,034h,0e1h,084h,003h,0d2h,008h,000h,00dh,000h	; 18c6  .4........

; ----------------------------------------------------------------------
; DATOS dib_18d0: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x18d0..0x18f0  (32 bytes)
DATA_dib_18d0:
	defb 003h,00ah	; 18d0
	defb 000h,012h,00ch,000h,012h,0c2h,000h,012h,0e1h,000h	; 18d2  ..........
	defb 025h,04ah,000h,069h,004h,001h,0c2h,000h,016h,084h	; 18dc  %J.i......
	defb 000h,078h,008h,000h,034h,008h,000h,003h,000h,000h	; 18e6  .x..4.....

; ----------------------------------------------------------------------
; DATOS dib_18f0: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x18f0..0x1910  (32 bytes)
DATA_dib_18f0:
	defb 003h,00ah	; 18f0
	defb 012h,096h,008h,001h,0f0h,084h,000h,078h,008h,000h	; 18f2  .......x..
	defb 025h,000h,000h,069h,000h,000h,025h,000h,000h,061h	; 18fc  %..i..%..a
	defb 000h,000h,025h,000h,000h,069h,000h,001h,0b4h,008h	; 1906  ..%..i....

; ----------------------------------------------------------------------
; DATOS dib_1910: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1910..0x1930  (32 bytes)
DATA_dib_1910:
	defb 003h,00ah	; 1910
	defb 012h,008h,000h,034h,084h,000h,034h,008h,000h,078h	; 1912  ...4..4..x
	defb 00ch,000h,007h,0c2h,000h,000h,069h,000h,000h,034h	; 191c  ......i..4
	defb 00ch,000h,012h,0c2h,000h,001h,0c2h,000h,001h,084h	; 1926  ..........

; ----------------------------------------------------------------------
; DATOS dib_1930: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1930..0x1950  (32 bytes)
DATA_dib_1930:
	defb 003h,00ah	; 1930
	defb 000h,000h,000h,004h,000h,000h,04ah,000h,001h,0e1h	; 1932  ......J...
	defb 00fh,01eh,069h,0f0h,0f0h,078h,02dh,0a5h,025h,002h	; 193c  ..i..x-.%.
	defb 02dh,002h,000h,002h,000h,000h,000h,000h,000h,000h	; 1946  -.........

; ----------------------------------------------------------------------
; DATOS dib_1950: Dibujo de 48 x 5 puntos (5 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1950..0x198e  (62 bytes)
DATA_dib_1950:
	defb 005h,00ch	; 1950
	defb 002h,000h,001h,008h,002h,025h,000h,012h,084h,025h,05ah,008h	; 1952  .....%...%Z.
	defb 025h,04ah,002h,025h,00eh,04ah,0a5h,000h,003h,0e1h,04ah,025h	; 195e  %J.%.J....J%
	defb 00ch,012h,01eh,02dh,04bh,0c2h,025h,025h,096h,096h,02dh,025h	; 196a  ...-K.%%..-%
	defb 003h,085h,01eh,025h,025h,001h,096h,0c3h,0c2h,012h,01eh,02dh	; 1976  ...%%......-
	defb 02dh,00ch,000h,069h,006h,052h,008h,000h,006h,069h,004h,000h	; 1982  -..i.R...i..

; ----------------------------------------------------------------------
; DATOS dib_198e: Dibujo de 48 x 5 puntos (5 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x198e..0x19cc  (62 bytes)
DATA_dib_198e:
	defb 005h,00ch	; 198e
	defb 000h,000h,00ch,002h,000h,000h,001h,0c2h,025h,000h,000h,012h	; 1990  ........%...
	defb 02dh,003h,008h,001h,025h,01eh,01ah,084h,012h,02dh,0e1h,025h	; 199c  -...%....-.%
	defb 04ah,025h,096h,01eh,02ch,04ah,012h,02dh,025h,096h,084h,001h	; 19a8  J%..,J.-%...
	defb 025h,003h,085h,008h,000h,025h,001h,087h,008h,000h,016h,01eh	; 19b4  %....%......
	defb 03ch,084h,000h,04bh,0e1h,04bh,008h,000h,004h,00fh,084h,000h	; 19c0  <..K.K......

; ----------------------------------------------------------------------
; DATOS dib_19cc: Dibujo de 48 x 5 puntos (5 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x19cc..0x1a0a  (62 bytes)
DATA_dib_19cc:
	defb 005h,00ch	; 19cc
	defb 000h,000h,000h,003h,000h,000h,00ch,004h,034h,008h,001h,0c2h	; 19ce  ........4...
	defb 04ah,04bh,084h,012h,02dh,004h,049h,084h,025h,05ah,00bh,03ch	; 19da  JK..-.I.%Z.<
	defb 008h,025h,016h,03ch,087h,000h,012h,02dh,04bh,04bh,008h,001h	; 19e6  .%.<...-KK..
	defb 0c3h,084h,0b4h,084h,012h,02dh,084h,04bh,04ah,001h,003h,085h	; 19f2  .....-.KJ...
	defb 085h,084h,000h,025h,04bh,084h,008h,000h,002h,025h,04ah,000h	; 19fe  ...%K....%J.

; ----------------------------------------------------------------------
; DATOS dib_1a0a: Dibujo de 48 x 2 puntos (2 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1a0a..0x1a24  (26 bytes)
DATA_dib_1a0a:
	defb 002h,00ch	; 1a0a
	defb 002h,008h,025h,084h,012h,0c2h,016h,084h,04bh,008h,004h,000h	; 1a0c  ..%.....K...
	defb 003h,000h,034h,008h,012h,008h,001h,004h,000h,04ah,000h,004h	; 1a18  ..4......J..

; ----------------------------------------------------------------------
; DATOS dib_1a24: Dibujo de 48 x 2 puntos (2 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1a24..0x1a3e  (26 bytes)
DATA_dib_1a24:
	defb 002h,00ch	; 1a24
	defb 000h,00ch,001h,0c2h,012h,0c2h,001h,084h,002h,008h,025h,008h	; 1a26  ..........%.
	defb 003h,084h,012h,084h,001h,008h,001h,000h,012h,008h,001h,000h	; 1a32  ............

; ----------------------------------------------------------------------
; DATOS dib_1a3e: Dibujo de 76 x 4 puntos (4 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1a3e..0x1a8c  (78 bytes)
DATA_dib_1a3e:
	defb 004h,013h	; 1a3e
	defb 000h,000h,00ch,000h,000h,016h,0c3h,000h,000h,069h,03ch,008h,001h,087h,00fh,084h,012h,00fh,00fh	; 1a40  .........i<........
	defb 04ah,025h,00fh,00fh,02dh,025h,00fh,00fh,02dh,04bh,01eh,0c3h,01eh,04bh,03ch,069h,01eh,04bh,02dh	; 1a53  J%..-%..-K...K<i.K-
	defb 0a5h,01eh,04bh,03ch,069h,01eh,04bh,01eh,0c3h,01eh,025h,00fh,00fh,02dh,025h,00fh,00fh,02dh,012h	; 1a66  ..K<i.K...%..-%..-.
	defb 00fh,00fh,04ah,001h,087h,00fh,084h,000h,069h,03ch,008h,000h,016h,0c3h,000h,000h,001h,00ch,000h	; 1a79  ..J.....i<.........

; ----------------------------------------------------------------------
; DATOS dib_1a8c: Dibujo de 76 x 4 puntos (4 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1a8c..0x1ada  (78 bytes)
DATA_dib_1a8c:
	defb 004h,013h	; 1a8c
	defb 000h,000h,00eh,000h,000h,003h,0e1h,000h,000h,034h,0d2h,008h,000h,078h,0c3h,084h,001h,0f0h,087h	; 1a8e  .........4...x.....
	defb 084h,012h,0f0h,00fh,04ah,012h,0f0h,00fh,04ah,034h,0f0h,04bh,04ah,034h,0f0h,069h,00eh,034h,0f0h	; 1aa1  ....J...J4.KJ4.i.4.
	defb 05ah,0e1h,025h,0f0h,069h,00eh,034h,078h,04bh,04ah,012h,0f0h,00fh,04ah,012h,078h,00fh,04ah,001h	; 1ab4  Z.%.i.4xKJ...J.x.J.
	defb 0b4h,087h,084h,000h,05ah,087h,084h,000h,034h,0d2h,008h,000h,003h,0e1h,000h,000h,000h,00eh,000h	; 1ac7  ....Z...4..........

; ----------------------------------------------------------------------
; DATOS dib_1ada: Dibujo de 76 x 4 puntos (4 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1ada..0x1b28  (78 bytes)
DATA_dib_1ada:
	defb 004h,013h	; 1ada
	defb 000h,000h,00eh,000h,000h,003h,0e1h,000h,000h,034h,0f0h,008h,000h,078h,0f0h,084h,001h,0f0h,0f0h	; 1adc  .........4...x.....
	defb 084h,012h,0f0h,0f0h,0c2h,012h,0f0h,0f0h,0c2h,025h,0f0h,0f0h,0c2h,016h,078h,0f0h,0c3h,034h,078h	; 1aef  .........%....x..4x
	defb 0f0h,0d2h,016h,078h,0f0h,0c3h,025h,0e1h,0f0h,0c2h,012h,0d2h,0f0h,0c2h,012h,0e1h,0f0h,0c2h,001h	; 1b02  ...x..%............
	defb 0f0h,078h,084h,000h,078h,0f0h,084h,000h,034h,0f0h,008h,000h,003h,0e1h,000h,000h,000h,00eh,000h	; 1b15  .x..x...4..........

; ----------------------------------------------------------------------
; DATOS dib_1b28: Dibujo de 76 x 4 puntos (4 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1b28..0x1b76  (78 bytes)
DATA_dib_1b28:
	defb 004h,013h	; 1b28
	defb 000h,001h,00ch,000h,000h,016h,0c3h,000h,000h,078h,0f0h,008h,001h,0f0h,0f0h,084h,012h,0f0h,0f0h	; 1b2a  .........x.........
	defb 0c2h,034h,0f0h,0f0h,0e1h,034h,0f0h,0f0h,0e1h,078h,0e1h,03ch,0f0h,078h,0d2h,0d2h,0f0h,078h,0d2h	; 1b3d  .4...4...x.<.x...x.
	defb 05ah,0f0h,078h,0d2h,0d2h,0d2h,078h,0e1h,03ch,0b4h,034h,0f0h,0f0h,0e1h,034h,0f0h,0f0h,0a5h,012h	; 1b50  Z.x...x.<.4...4....
	defb 0f0h,0f0h,04ah,001h,0f0h,0e1h,084h,000h,078h,0f0h,008h,000h,016h,0c3h,000h,000h,001h,00ch,000h	; 1b63  ..J.....x..........

; ----------------------------------------------------------------------
; DATOS dib_1b76: Dibujo de 24 x 2 puntos (2 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1b76..0x1b84  (14 bytes)
DATA_dib_1b76:
	defb 002h,006h	; 1b76
	defb 001h,00eh,012h,069h,012h,0e1h	; 1b78
	defb 025h,0e1h,05ah,00eh,005h,000h	; 1b7e

; ----------------------------------------------------------------------
; DATOS dib_1b84: Dibujo de 24 x 2 puntos (2 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1b84..0x1b92  (14 bytes)
DATA_dib_1b84:
	defb 002h,006h	; 1b84
	defb 000h,00ch,007h,086h,078h,069h	; 1b86
	defb 016h,0a5h,04bh,0c2h,004h,00ch	; 1b8c

; ----------------------------------------------------------------------
; DATOS dib_1b92: Dibujo de 24 x 2 puntos (2 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1b92..0x1ba0  (14 bytes)
DATA_dib_1b92:
	defb 002h,006h	; 1b92
	defb 005h,000h,05ah,00eh,025h,0e1h	; 1b94
	defb 012h,0e1h,012h,069h,001h,00eh	; 1b9a

; ----------------------------------------------------------------------
; DATOS dib_1ba0: Dibujo de 48 x 3 puntos (3 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1ba0..0x1bc6  (38 bytes)
DATA_dib_1ba0:
	defb 003h,00ch	; 1ba0
	defb 000h,000h,000h,000h,00dh,008h,003h,0d2h,084h,034h,0f0h,04ah	; 1ba2  .........4.J
	defb 078h,02dh,0e1h,069h,007h,0c2h,04bh,069h,069h,034h,00eh,069h	; 1bae  x-.i..Kii4.i
	defb 078h,04bh,0a5h,025h,0f0h,0c2h,012h,0b4h,00ch,001h,00bh,000h	; 1bba  xK.%........

; ----------------------------------------------------------------------
; DATOS dib_1bc6: Dibujo de 48 x 3 puntos (3 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1bc6..0x1bec  (38 bytes)
DATA_dib_1bc6:
	defb 003h,00ch	; 1bc6
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,000h	; 1bc8  ............
	defb 000h,078h,008h,001h,0d2h,084h,000h,04bh,084h,001h,0f0h,084h	; 1bd4  .x.....K....
	defb 000h,05ah,008h,000h,005h,000h,000h,000h,000h,000h,000h,000h	; 1be0  .Z..........

; ----------------------------------------------------------------------
; DATOS dib_1bec: Dibujo de 44 x 8 puntos (8 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1bec..0x1c46  (90 bytes)
DATA_dib_1bec:
	defb 008h,00bh	; 1bec
	defb 000h,003h,00fh,00fh,00fh,00fh,008h,000h,000h,03ch,096h	; 1bee  .........<.
	defb 0b4h,0f0h,078h,087h,008h,003h,0f0h,069h,0f0h,078h,0e1h	; 1bf9  ..x....i.x.
	defb 078h,086h,03ch,0f0h,0f0h,0f0h,0f0h,0d2h,0b4h,0e1h,012h	; 1c04  x.<........
	defb 0c3h,0f0h,0c3h,0f0h,0d2h,0b4h,0c2h,001h,0b4h,078h,0b4h	; 1c0f  .........x.
	defb 078h,0e1h,078h,084h,000h,078h,0f0h,0b4h,078h,0f0h,0f0h	; 1c1a  x.x..x..x..
	defb 008h,000h,016h,0d2h,0c3h,0f0h,03ch,0c3h,000h,000h,001h	; 1c25  ......<....
	defb 01eh,0f0h,0e1h,0d2h,00ch,000h,000h,000h,001h,0d2h,0f0h	; 1c30  ...........
	defb 0e1h,000h,000h,000h,000h,000h,00fh,00fh,00eh,000h,000h	; 1c3b  ...........

; ----------------------------------------------------------------------
; DATOS dib_1c46: Dibujo de 44 x 8 puntos (8 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1c46..0x1ca0  (90 bytes)
DATA_dib_1c46:
	defb 008h,00bh	; 1c46
	defb 000h,003h,00fh,00fh,00fh,00fh,008h,000h,000h,03ch,069h	; 1c48  .........<i
	defb 0d2h,0f0h,0b4h,087h,008h,003h,0b4h,069h,0f0h,0d2h,0f0h	; 1c53  .......i...
	defb 0f0h,086h,03ch,0f0h,096h,0f0h,0f0h,0e1h,078h,0e1h,034h	; 1c5e  ..<.....x.4
	defb 0f0h,0f0h,0f0h,0f0h,0d2h,0b4h,0c2h,012h,0c3h,0f0h,0c3h	; 1c69  ...........
	defb 0f0h,03ch,0f0h,084h,001h,0f0h,0f0h,0b4h,069h,0d2h,069h	; 1c74  .<......i.i
	defb 008h,000h,03ch,0d2h,0f0h,0e1h,0d2h,0c2h,000h,000h,003h	; 1c7f  ..<........
	defb 01eh,0f0h,0f0h,02dh,00ch,000h,000h,000h,001h,069h,0e1h	; 1c8a  ...-.....i.
	defb 00eh,000h,000h,000h,000h,000h,007h,00eh,000h,000h,000h	; 1c95  ...........

; ----------------------------------------------------------------------
; DATOS dib_1ca0: Dibujo de 68 x 8 puntos (8 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1ca0..0x1d2a  (138 bytes)
DATA_dib_1ca0:
	defb 008h,011h	; 1ca0
	defb 000h,000h,000h,00fh,008h,000h,000h,000h,000h,000h,001h,0a5h,086h,002h,000h,000h,000h	; 1ca2  .................
	defb 000h,012h,05ah,0e1h,025h,000h,000h,000h,000h,003h,0b4h,0f0h,05ah,008h,000h,000h,000h	; 1cb3  ..Z.%.......Z....
	defb 012h,078h,03ch,02dh,000h,000h,000h,000h,012h,0e1h,0d2h,00ah,000h,000h,000h,001h,01eh	; 1cc4  .x<-.............
	defb 0e1h,0d2h,087h,000h,000h,000h,01eh,0d2h,0f0h,03ch,0b4h,00fh,000h,001h,0f0h,0b4h,0f0h	; 1cd5  .........<.......
	defb 0f0h,0d2h,0b4h,008h,012h,069h,069h,0f0h,0f0h,0f0h,078h,084h,012h,0d2h,0f0h,0c3h,0f0h	; 1ce6  .....ii...x......
	defb 0f0h,0b4h,084h,001h,0e1h,078h,0b4h,078h,0e1h,078h,008h,000h,078h,0a5h,078h,0f0h,05ah	; 1cf7  .....x.x.x..x.x.Z
	defb 0e1h,000h,000h,016h,0f0h,0a5h,04bh,0f0h,086h,000h,000h,001h,03ch,0f0h,0f0h,0e1h,008h	; 1d08  ......K.....<....
	defb 000h,000h,000h,003h,0b4h,0f0h,00eh,000h,000h,000h,000h,000h,00fh,00fh,000h,000h,000h	; 1d19  .................

; ----------------------------------------------------------------------
; DATOS dib_1d2a: Dibujo de 88 x 6 puntos (6 filas de 22 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1d2a..0x1db0  (134 bytes)
DATA_dib_1d2a:
	defb 006h,016h	; 1d2a
	defb 000h,008h,001h,00ch,000h,000h,001h,084h,016h,0c2h,000h,000h,012h,04ah,078h,0a5h,000h,000h,001h,084h,078h,0b4h	; 1d2c  .............Jx.....x.
	defb 008h,000h,000h,009h,0b4h,05ah,008h,008h,000h,001h,04bh,0c3h,085h,084h,001h,001h,0a5h,0d2h,04ah,008h,012h,00bh	; 1d42  .....Z....K.......J...
	defb 0b4h,0b4h,084h,004h,001h,016h,0b4h,069h,008h,04ah,000h,012h,01eh,05ah,085h,0a5h,000h,001h,096h,0b4h,084h,04ah	; 1d58  .......i.J...Z.......J
	defb 000h,007h,096h,03ch,00ah,004h,001h,05ah,02dh,04bh,00bh,008h,016h,096h,04bh,096h,02dh,086h,078h,069h,0a5h,0a5h	; 1d6e  ...<...Z-K....K.-.xi..
	defb 02dh,069h,03ch,0f0h,01eh,02dh,078h,0c3h,034h,0a5h,0d2h,0c3h,0f0h,0e1h,012h,0e1h,0b4h,0b4h,0f0h,0c2h,001h,078h	; 1d84  -i<..-x.4............x
	defb 0d2h,078h,0b4h,00ch,000h,03ch,0f0h,0f0h,0c3h,000h,000h,003h,069h,0e1h,00ch,000h,000h,000h,007h,00eh,000h,000h	; 1d9a  .x...<......i.........

; ----------------------------------------------------------------------
; DATOS dib_1db0: Dibujo de 108 x 6 puntos (6 filas de 27 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1db0..0x1e54  (164 bytes)
DATA_dib_1db0:
	defb 006h,01bh	; 1db0
	defb 001h,084h,00fh,000h,000h,000h,008h,04bh,0b4h,00ah,000h,000h,084h,016h,05ah,0a5h,001h,008h,04ah,025h,0b4h,0a5h,016h,084h,025h,016h,069h	; 1db2  .......K......Z...J%....%.i
	defb 01eh,069h,04ah,034h,02dh,087h,087h,0d2h,0c2h,012h,096h,069h,05ah,0f0h,0e1h,012h,04bh,0b4h,0b4h,0e1h,05ah,001h,0a5h,05ah,0e1h,096h,00dh	; 1dcd  .iJ4-......iZ...K...Z..Z...
	defb 001h,096h,0b4h,0c2h,04bh,000h,001h,0b4h,069h,084h,004h,000h,001h,0a5h,069h,084h,004h,000h,012h,05ah,0b4h,04bh,04bh,004h,012h,085h,0d2h	; 1de8  ....K...i.....i....Z.KK....
	defb 0f0h,096h,04ah,001h,01ah,069h,078h,0f0h,084h,000h,012h,0f0h,087h,0e1h,008h,000h,016h,0d2h,0c3h,00eh,000h,000h,05ah,0e1h,0d2h,02dh,000h	; 1e03  ..J..ix...............Z..-.
	defb 003h,0a5h,0b4h,0e1h,05ah,00ch,034h,078h,069h,069h,0d2h,0c2h,016h,0f0h,0d2h,0f0h,0b4h,0c2h,034h,0a5h,0e1h,069h,078h,04ah,012h,0e1h,0b4h	; 1e1e  ....Z.4xii........4..ixJ...
	defb 0b4h,0f0h,084h,001h,0b4h,0d2h,078h,0e1h,008h,000h,03ch,0f0h,0d2h,086h,000h,000h,003h,05ah,0c3h,008h,000h,000h,000h,007h,00ch,000h,000h	; 1e39  ......x...<......Z.........

; ----------------------------------------------------------------------
; DATOS dib_1e54: Dibujo de 28 x 4 puntos (4 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1e54..0x1e72  (30 bytes)
DATA_dib_1e54:
	defb 004h,007h	; 1e54
	defb 000h,000h,003h,000h,000h,00ch,03ch	; 1e56
	defb 00ch,007h,0c3h,0d2h,086h,078h,0b4h	; 1e5d
	defb 0f0h,069h,007h,02dh,0a5h,0c2h,000h	; 1e64
	defb 003h,05ah,00ch,000h,000h,007h,000h	; 1e6b

; ----------------------------------------------------------------------
; DATOS dib_1e72: Dibujo de 80 x 8 puntos (8 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1e72..0x1f14  (162 bytes)
DATA_dib_1e72:
	defb 008h,014h	; 1e72
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,000h,000h	; 1e74  ....................
	defb 000h,000h,004h,000h,000h,034h,00ch,000h,003h,001h,04ah,000h,000h,078h,0c2h,000h,034h,01ah,0a5h,006h	; 1e88  .....4....J..x..4...
	defb 003h,0c3h,069h,000h,04bh,0a5h,05ah,069h,03ch,084h,034h,00fh,00fh,00bh,03ch,087h,0d2h,0c3h,034h,0b4h	; 1e9c  ..i.K.Zi<.4...<...4.
	defb 0b4h,0b4h,096h,0f0h,078h,0f0h,01ah,078h,078h,0d2h,0c3h,01eh,0e1h,01eh,03ch,0e1h,0c3h,0c3h,04ah,003h	; 1eb0  ....x..xx.....<...J.
	defb 00eh,001h,069h,02dh,0c3h,0d2h,00ch,000h,000h,000h,078h,05ah,078h,0b4h,0c2h,000h,000h,000h,034h,078h	; 1ec4  ..i-......xZx.....4x
	defb 087h,069h,069h,000h,000h,000h,034h,05ah,0f0h,0f0h,0e1h,000h,000h,000h,012h,0b4h,0f0h,087h,04ah,000h	; 1ed8  .ii...4Z..........J.
	defb 000h,000h,001h,0c3h,0e1h,078h,00ch,000h,000h,000h,000h,078h,00fh,00fh,000h,000h,000h,000h,000h,034h	; 1eec  .....x.....x.......4
	defb 087h,069h,000h,000h,000h,000h,000h,003h,0f0h,086h,000h,000h,000h,000h,000h,000h,00fh,008h,000h,000h	; 1f00  .i..................

; ----------------------------------------------------------------------
; DATOS dib_1f14: Dibujo de 80 x 8 puntos (8 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1f14..0x1fb6  (162 bytes)
DATA_dib_1f14:
	defb 008h,014h	; 1f14
	defb 000h,000h,000h,000h,004h,000h,004h,000h,000h,000h,000h,000h,04bh,001h,04ah,000h,000h,001h,008h,000h	; 1f16  ............K.J.....
	defb 034h,01ah,084h,000h,000h,012h,086h,007h,00fh,0a5h,008h,000h,000h,034h,0e1h,078h,0b4h,00fh,084h,000h	; 1f2a  4............4.x....
	defb 000h,069h,078h,0f0h,078h,0d2h,0c2h,000h,000h,04ah,016h,0e1h,0e1h,04bh,02dh,006h,003h,0c2h,069h,02dh	; 1f3e  .ix.x....J...K-...i-
	defb 0e1h,05ah,01eh,069h,034h,084h,078h,05ah,078h,0b4h,0d2h,096h,05ah,0c2h,034h,078h,087h,069h,069h,0e1h	; 1f52  .Z.i4.xZx...Z.4x.ii.
	defb 0b4h,0e1h,034h,05ah,0f0h,0f0h,0e1h,03ch,069h,03ch,01ah,0b4h,0f0h,087h,04ah,003h,0c2h,003h,012h,087h	; 1f66  ..4Z...<i<....J.....
	defb 0e1h,078h,00ch,000h,00ch,000h,012h,087h,00fh,00fh,000h,000h,000h,000h,012h,087h,00fh,04ah,000h,000h	; 1f7a  .x...............J..
	defb 000h,000h,001h,0c3h,00fh,02dh,000h,000h,000h,000h,001h,0c3h,0c3h,0a5h,000h,000h,000h,000h,000h,078h	; 1f8e  .....-.............x
	defb 00fh,04ah,000h,000h,000h,000h,000h,034h,0f0h,084h,000h,000h,000h,000h,000h,003h,00fh,008h,000h,000h	; 1fa2  .J.....4............

; ----------------------------------------------------------------------
; DATOS dib_1fb6: Dibujo de 76 x 5 puntos (5 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1fb6..0x2017  (97 bytes)
DATA_dib_1fb6:
	defb 005h,013h	; 1fb6
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,000h,000h,000h,001h	; 1fb8  ...................
	defb 0c2h,001h,000h,003h,001h,02dh,012h,00eh,034h,01ah,0c2h,00bh,0e1h,04bh,03ch,0a5h,0b4h,05ah,03ch	; 1fcb  .....-..4....K<..Z<
	defb 0b4h,0a5h,078h,0b4h,078h,05ah,0e1h,05ah,02dh,0f0h,05ah,0e1h,078h,02dh,0b4h,0d2h,04ah,02dh,01eh	; 1fde  ..x.xZ.Z-.Z.x-..J-.
	defb 078h,0a5h,0a5h,069h,01eh,087h,04bh,069h,025h,00fh,0c3h,0f0h,0e1h,025h,00fh,03ch,00fh,04ah,05ah	; 1ff1  x..i..Ki%....%.<.JZ
	defb 01eh,0e1h,0c3h,084h,005h,0c3h,03ch,03ch,00ch,012h,03ch,0d2h,0d2h,084h,001h,003h,00fh,078h,008h	; 2004  ......<<..<......x.

; ----------------------------------------------------------------------
; DATOS dib_2017: Dibujo de 76 x 5 puntos (5 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2017..0x2078  (97 bytes)
DATA_dib_2017:
	defb 005h,013h	; 2017
	defb 000h,000h,000h,000h,000h,000h,000h,004h,000h,002h,000h,000h,04bh,008h,02dh,000h,004h,03ch,085h	; 2019  ............K.-..<.
	defb 0c3h,001h,04bh,00fh,05ah,00fh,012h,03ch,03ch,0a5h,0c3h,001h,0f0h,078h,05ah,0a5h,016h,069h,0f0h	; 202c  ..K.Z..<<....xZ..i.
	defb 05ah,0a5h,05ah,0a5h,0b4h,0d2h,0c2h,025h,096h,078h,0b4h,086h,034h,01eh,087h,04bh,069h,034h,00fh	; 203f  Z.Z....%.x..4..Ki4.
	defb 078h,0f0h,0a5h,025h,00fh,00fh,00fh,02dh,05ah,01eh,0e1h,0c3h,05ah,016h,02dh,078h,069h,04bh,025h	; 2052  x..%...-Z...Z.-xiK%
	defb 087h,03ch,069h,084h,002h,069h,01eh,0e1h,04ah,001h,096h,0e1h,00fh,004h,000h,009h,00fh,00ch,000h	; 2065  .<i..i..J..........

; ----------------------------------------------------------------------
; DATOS dib_2078: Dibujo de 76 x 5 puntos (5 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2078..0x20d9  (97 bytes)
DATA_dib_2078:
	defb 005h,013h	; 2078
	defb 000h,001h,0c3h,00ch,006h,000h,012h,03ch,0c2h,069h,000h,001h,078h,0a5h,01eh,001h,007h,0b4h,0a5h	; 207a  .......<.i..x......
	defb 0c3h,012h,069h,0f0h,0e1h,0a5h,001h,0e1h,0d2h,0e1h,0a5h,016h,0a5h,0b4h,0d2h,0c2h,05ah,0f0h,069h	; 208d  ..i.............Z.i
	defb 0b4h,084h,02dh,0f0h,087h,04bh,00eh,0b4h,0e1h,0f0h,0f0h,0a5h,01eh,0f0h,00fh,00fh,0c2h,034h,04bh	; 20a0  ..-..K...........4K
	defb 069h,087h,04ah,034h,087h,078h,04bh,04ah,05ah,087h,096h,0a5h,02dh,016h,00fh,069h,0d2h,069h,012h	; 20b3  i.J4.xKJZ...-..i.i.
	defb 03ch,0f0h,05ah,04ah,001h,0e1h,0f0h,069h,0a5h,012h,01eh,0d2h,0b4h,086h,001h,001h,00fh,00bh,008h	; 20c6  <.ZJ...i...........

; ----------------------------------------------------------------------
; DATOS dib_20d9: Dibujo de 48 x 4 puntos (4 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x20d9..0x210b  (50 bytes)
DATA_dib_20d9:
	defb 004h,00ch	; 20d9
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,00dh,004h	; 20db  ............
	defb 000h,04bh,0d2h,04ah,001h,0e1h,00fh,069h,016h,02dh,0e1h,0b4h	; 20e7  .K.J...i.-..
	defb 078h,01eh,0a5h,00fh,016h,03ch,05ah,084h,001h,025h,0e1h,0c2h	; 20f3  x....<Z..%..
	defb 000h,012h,00fh,084h,000h,001h,0f0h,008h,000h,000h,00fh,000h	; 20ff  ............

; ----------------------------------------------------------------------
; DATOS dib_210b: Dibujo de 48 x 4 puntos (4 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x210b..0x213d  (50 bytes)
DATA_dib_210b:
	defb 004h,00ch	; 210b
	defb 000h,000h,008h,000h,000h,001h,085h,000h,000h,00fh,05ah,008h	; 210d  ..........Z.
	defb 001h,0c3h,00fh,00ch,003h,0e1h,0e1h,0c2h,012h,096h,0a5h,069h	; 2119  ...........i
	defb 034h,03ch,05ah,0b4h,05ah,02dh,0e1h,0c2h,005h,025h,01eh,00ch	; 2125  4<Z.Z-...%..
	defb 000h,012h,00fh,084h,000h,001h,0f0h,008h,000h,000h,00fh,000h	; 2131  ............

; ----------------------------------------------------------------------
; DATOS dib_213d: Dibujo de 52 x 3 puntos (3 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x213d..0x2166  (41 bytes)
DATA_dib_213d:
	defb 003h,00dh	; 213d
	defb 000h,000h,000h,000h,003h,001h,002h,034h,01ah,025h,00fh,0a5h,01ah	; 213f  .......4.%...
	defb 0b4h,04bh,0b4h,069h,0a5h,05ah,078h,0a5h,04bh,0b4h,04ah,04bh,04bh	; 214c  .K.i.Zx.K.JKK
	defb 0e1h,034h,0b4h,0a5h,05ah,0c3h,04ah,069h,078h,0a5h,006h,007h,00ah	; 2159  .4..Z.Jix....

; ----------------------------------------------------------------------
; DATOS dib_2166: Dibujo de 52 x 3 puntos (3 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2166..0x218f  (41 bytes)
DATA_dib_2166:
	defb 003h,00dh	; 2166
	defb 000h,004h,002h,000h,04bh,025h,001h,0b4h,05ah,000h,069h,0a5h,005h	; 2168  ....K%..Z.i..
	defb 078h,0a5h,05ah,05ah,0a5h,034h,0b4h,04ah,025h,0c3h,0c2h,069h,03ch	; 2175  x.ZZ.4.J%..i<
	defb 084h,025h,0c3h,04ah,05ah,0a5h,02dh,005h,0f0h,00ah,000h,00fh,000h	; 2182  .%.JZ.-......

; ----------------------------------------------------------------------
; DATOS dib_218f: Dibujo de 36 x 4 puntos (4 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x218f..0x21b5  (38 bytes)
DATA_dib_218f:
	defb 004h,009h	; 218f
	defb 000h,000h,000h,000h,000h,000h,004h,000h,000h	; 2191  .........
	defb 001h,04ah,000h,000h,012h,00fh,004h,000h,00bh	; 219a  .J.......
	defb 078h,04ah,003h,0a5h,0e1h,084h,025h,02dh,0e1h	; 21a3  xJ....%-.
	defb 0c2h,002h,002h,00eh,02dh,000h,000h,000h,002h	; 21ac  ....-....

; ----------------------------------------------------------------------
; DATOS dib_21b5: Dibujo de 36 x 4 puntos (4 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x21b5..0x21db  (38 bytes)
DATA_dib_21b5:
	defb 004h,009h	; 21b5
	defb 000h,001h,004h,000h,000h,012h,04ah,000h,000h	; 21b7  ......J..
	defb 025h,0a5h,000h,000h,012h,00fh,004h,000h,003h	; 21c0  %........
	defb 078h,04ah,000h,02dh,0e1h,084h,003h,0a5h,0e1h	; 21c9  xJ.-.....
	defb 0c2h,025h,00ah,00eh,02dh,002h,000h,000h,002h	; 21d2  .%..-....

; ----------------------------------------------------------------------
; DATOS dib_21db: Dibujo de 32 x 4 puntos (4 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x21db..0x21fd  (34 bytes)
DATA_dib_21db:
	defb 004h,008h	; 21db
	defb 000h,069h,000h,001h,000h,05ah,008h,016h	; 21dd  .i...Z..
	defb 003h,0a5h,086h,05ah,025h,0d2h,069h,0a5h	; 21e5  ...Z%.i.
	defb 003h,0a5h,0e1h,0e1h,016h,05ah,0d2h,04ah	; 21ed  .....Z.J
	defb 069h,005h,02dh,004h,006h,000h,002h,000h	; 21f5  i.-.....

; ----------------------------------------------------------------------
; DATOS dib_21fd: Dibujo de 32 x 4 puntos (4 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x21fd..0x221f  (34 bytes)
DATA_dib_21fd:
	defb 004h,008h	; 21fd
	defb 000h,006h,000h,000h,000h,069h,000h,001h	; 21ff  .....i..
	defb 003h,096h,00eh,016h,025h,0c3h,069h,05ah	; 2207  ....%.iZ
	defb 003h,0a5h,0e1h,0a5h,016h,05ah,0d2h,069h	; 220f  .....Z.i
	defb 069h,005h,02dh,04ah,006h,000h,002h,004h	; 2217  i.-J....

; ----------------------------------------------------------------------
; DATOS dib_221f: Dibujo de 56 x 4 puntos (4 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x221f..0x2259  (58 bytes)
DATA_dib_221f:
	defb 004h,00eh	; 221f
	defb 000h,003h,00ch,000h,000h,025h,0c2h,000h,000h,05ah,0e1h,000h,001h,0b4h	; 2221  .....%...Z....
	defb 0f0h,008h,001h,069h,078h,008h,001h,04bh,03ch,008h,001h,0a5h,078h,008h	; 222f  ...ix..K<...x.
	defb 000h,05ah,0e1h,000h,000h,025h,0c2h,000h,000h,003h,00ch,000h,000h,016h	; 223d  .Z...%........
	defb 086h,000h,000h,05ah,0a5h,000h,001h,087h,01eh,008h,001h,078h,0e1h,008h	; 224b  ...Z.......x..

; ----------------------------------------------------------------------
; DATOS dib_2259: Dibujo de 56 x 4 puntos (4 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2259..0x2293  (58 bytes)
DATA_dib_2259:
	defb 004h,00eh	; 2259
	defb 000h,003h,00ch,000h,000h,025h,0c2h,000h,000h,05ah,0e1h,000h,007h,0b4h	; 225b  .....%...Z....
	defb 0f0h,00eh,069h,078h,0f0h,069h,069h,078h,0f0h,069h,007h,0b4h,0f0h,00eh	; 2269  ..ix.iix.i....
	defb 000h,05ah,0e1h,000h,000h,025h,0c2h,000h,000h,003h,00ch,000h,000h,016h	; 2277  .Z...%........
	defb 086h,000h,000h,05ah,0a5h,000h,001h,087h,01eh,008h,001h,078h,0e1h,008h	; 2285  ...Z.......x..

; ----------------------------------------------------------------------
; DATOS dib_2293: Dibujo de 48 x 2 puntos (2 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2293..0x22ad  (26 bytes)
DATA_dib_2293:
	defb 002h,00ch	; 2293
	defb 007h,00eh,016h,0c2h,04bh,02dh,03ch,0c3h,007h,00eh,016h,0c2h	; 2295  ....K-<.....
	defb 04bh,02dh,03ch,0c3h,007h,00eh,016h,0c2h,04bh,02dh,03ch,0c3h	; 22a1  K-<.....K-<.

; ----------------------------------------------------------------------
; DATOS dib_22ad: Dibujo de 76 x 6 puntos (6 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x22ad..0x2321  (116 bytes)
DATA_dib_22ad:
	defb 006h,013h	; 22ad
	defb 000h,00ch,00eh,000h,000h,000h,001h,0c3h,0e1h,008h,003h,002h,012h,0b4h,0f0h,084h,034h,02dh,034h	; 22af  ................4-4
	defb 078h,0f0h,0c2h,05ah,0c2h,034h,01eh,0f0h,0e1h,03ch,0e1h,03ch,0c3h,0f0h,0a5h,03ch,0e1h,05ah,0f0h	; 22c2  x..Z.4...<.<...<.Z.
	defb 0f0h,04ah,016h,0c2h,025h,0f0h,0f0h,04ah,003h,00ch,003h,096h,0e1h,084h,000h,000h,001h,009h,078h	; 22d5  .J..%..J..........x
	defb 00fh,007h,00ch,000h,000h,007h,078h,01ah,0c2h,000h,000h,012h,0f0h,0b4h,0e1h,003h,002h,025h,0f0h	; 22e8  ......x..........%.
	defb 0d2h,0e1h,034h,02dh,05ah,0f0h,0f0h,0e1h,05ah,0c2h,03ch,0f0h,0c3h,0c2h,03ch,0e1h,016h,078h,00fh	; 22fb  ..4-Z...Z.<...<..x.
	defb 00ch,03ch,0e1h,003h,0e1h,034h,008h,016h,0c2h,000h,00eh,003h,000h,003h,00ch,000h,000h,000h,000h	; 230e  .<...4.............

; ----------------------------------------------------------------------
; DATOS dib_2321: Dibujo de 76 x 6 puntos (6 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2321..0x2395  (116 bytes)
DATA_dib_2321:
	defb 006h,013h	; 2321
	defb 003h,00ch,000h,000h,006h,00ch,034h,0c2h,001h,00ch,069h,0c2h,078h,0e1h,016h,0c3h,0f0h,0e1h,078h	; 2323  ......4...i.x.....x
	defb 0c2h,078h,0e1h,0b4h,0e1h,034h,00dh,0f0h,0e1h,05ah,0e1h,003h,003h,078h,0c3h,01eh,0c2h,000h,016h	; 2336  .x...4...Z...x.....
	defb 0b4h,0b4h,085h,00ch,003h,03ch,0c3h,078h,0c2h,04ah,034h,03ch,0d2h,0f0h,0c3h,0e1h,078h,03ch,0d2h	; 2349  .....<.x.J4<....x<.
	defb 0f0h,0a5h,0e1h,025h,016h,0e1h,0f0h,0a5h,04ah,006h,04bh,0f0h,0f0h,0a5h,00ch,069h,078h,069h,0f0h	; 235c  ...%....J.K....ixi.
	defb 05ah,0c2h,04ah,03ch,0c3h,0f0h,0d2h,0e1h,007h,01ah,0a5h,03ch,0b4h,0e1h,034h,087h,078h,087h,078h	; 236f  Z.J<.......<..4.x.x
	defb 0c2h,034h,0c2h,078h,096h,0b4h,0c2h,012h,084h,034h,009h,078h,084h,001h,008h,003h,000h,007h,008h	; 2382  .4.x.....4.x.......

; ----------------------------------------------------------------------
; DATOS dib_2395: Dibujo de 44 x 4 puntos (4 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2395..0x23c3  (46 bytes)
DATA_dib_2395:
	defb 004h,00bh	; 2395
	defb 000h,00ch,00eh,000h,001h,0c3h,0e1h,008h,012h,0b4h,0f0h	; 2397  ...........
	defb 084h,034h,078h,0f0h,0c2h,034h,01eh,0f0h,0e1h,03ch,0c3h	; 23a2  .4x..4...<.
	defb 0f0h,0a5h,05ah,0f0h,0f0h,04ah,025h,0f0h,0f0h,04ah,012h	; 23ad  ..Z..J%..J.
	defb 01eh,0e1h,084h,001h,009h,078h,008h,000h,000h,007h,000h	; 23b8  .....x.....

; ----------------------------------------------------------------------
; DATOS dib_23c3: Dibujo de 80 x 5 puntos (5 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x23c3..0x2429  (102 bytes)
DATA_dib_23c3:
	defb 005h,014h	; 23c3
	defb 001h,00ch,000h,000h,000h,012h,0c2h,001h,00ch,000h,025h,02dh,012h,0c2h,000h,05ah,01ah,02dh,02dh,000h	; 23c5  ..........%-...Z.--.
	defb 04bh,012h,05ah,01ah,008h,04ah,003h,04bh,012h,008h,025h,03ch,086h,02dh,00ch,003h,0c3h,069h,0d2h,0c2h	; 23d9  K.Z..J.K..%<.-...i..
	defb 012h,00ch,016h,02dh,02dh,025h,04ah,001h,0a5h,025h,025h,0a5h,001h,0a5h,02dh,04ah,04ah,000h,05ah,0c2h	; 23ed  ...--%J..%%...-JJ.Z.
	defb 04ah,004h,000h,04bh,00ch,025h,000h,000h,00dh,0c2h,025h,000h,001h,0d2h,02dh,012h,00ch,016h,02dh,02dh	; 2401  J..K.%....%...-...--
	defb 025h,0c3h,05ah,02dh,0c2h,05ah,03ch,085h,0c2h,00ch,025h,003h,008h,00ch,000h,002h,000h,000h,000h,000h	; 2415  %.Z-.Z<...%.........

; ----------------------------------------------------------------------
; DATOS dib_2429: Dibujo de 80 x 5 puntos (5 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2429..0x248f  (102 bytes)
DATA_dib_2429:
	defb 005h,014h	; 2429
	defb 000h,007h,000h,003h,008h,000h,078h,008h,034h,084h,001h,087h,084h,04bh,04ah,012h,04ah,00fh,0a5h,025h	; 242b  ......x.4....KJ.J..%
	defb 012h,00fh,0e1h,00ah,025h,012h,03ch,01eh,085h,04ah,001h,04bh,001h,05ah,084h,001h,096h,008h,007h,008h	; 243f  ....%.<..J.K.Z......
	defb 001h,0a5h,084h,078h,008h,012h,01ah,009h,087h,084h,012h,009h,001h,085h,084h,001h,084h,001h,087h,084h	; 2453  ...x................
	defb 003h,084h,000h,078h,008h,025h,04bh,000h,007h,084h,05ah,03ch,00dh,04bh,084h,025h,003h,0d2h,0b4h,008h	; 2467  ...x.%K...Z<.K.%....
	defb 002h,000h,02dh,04bh,000h,000h,000h,025h,04ah,000h,000h,000h,012h,084h,000h,000h,000h,001h,008h,000h	; 247b  ..-K...%J...........

; ----------------------------------------------------------------------
; DATOS dib_248f: Dibujo de 80 x 5 puntos (5 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x248f..0x24f5  (102 bytes)
DATA_dib_248f:
	defb 005h,014h	; 248f
	defb 000h,000h,001h,00ch,000h,000h,003h,01ah,0c2h,000h,000h,034h,0a5h,02dh,000h,000h,04bh,04bh,01ah,008h	; 2491  ...........4.-..KK..
	defb 001h,0a5h,03ch,096h,008h,001h,087h,0c3h,069h,000h,001h,096h,00ch,016h,008h,000h,02dh,04ah,00fh,084h	; 24a5  ..<.....i.......-J..
	defb 002h,025h,0a5h,0e1h,084h,025h,04ah,05ah,01eh,04ah,05ah,04ah,016h,01ah,04ah,025h,025h,012h,01eh,00ch	; 24b9  .%...%JZ.JZJ..J%%...
	defb 002h,025h,001h,0e1h,084h,000h,016h,00ch,01eh,008h,000h,069h,0c3h,069h,008h,001h,096h,03ch,096h,084h	; 24cd  .%.........i.i...<..
	defb 001h,096h,00bh,02dh,04ah,000h,069h,000h,025h,04ah,000h,006h,000h,012h,084h,000h,000h,000h,001h,008h	; 24e1  ...-J.i.%J..........

; ----------------------------------------------------------------------
; DATOS dib_24f5: Dibujo de 92 x 7 puntos (7 filas de 23 bytes: mascara y
;   dibujo de 4 puntos)
;   0x24f5..0x2598  (163 bytes)
DATA_dib_24f5:
	defb 007h,017h	; 24f5
	defb 000h,003h,00eh,00ch,000h,000h,000h,000h,034h,0e1h,04bh,000h,000h,000h,007h,05ah,096h,03ch,008h,000h,000h,078h,069h	; 24f7  ........4.K....Z.<...xi
	defb 078h,096h,084h,000h,000h,0c3h,0d2h,0e1h,04bh,00eh,000h,000h,087h,0b4h,087h,0e1h,069h,000h,000h,0c3h,0a5h,03ch,0b4h	; 250e  x.......K.......i....<.
	defb 069h,000h,000h,078h,04bh,05ah,01eh,04ah,000h,000h,034h,0b4h,01eh,0a5h,00fh,003h,004h,025h,0d2h,0c3h,05ah,0c3h,03ch	; 2525  i..xKZ.J..4......%..Z.<
	defb 04ah,012h,0d2h,0e1h,03ch,0b4h,078h,0a5h,025h,0e1h,096h,078h,0f0h,0e1h,05ah,05ah,0f0h,069h,0f0h,0f0h,0d2h,05ah,02dh	; 253c  J...<.x.%..x..ZZ.i...Z-
	defb 0f0h,0d2h,0a5h,087h,0f0h,0e1h,05ah,078h,0b4h,05ah,0f0h,00fh,04ah,0a5h,0b4h,0b4h,0f0h,0f0h,0f0h,084h,096h,05ah,01eh	; 2553  ......Zx.Z..J........Z.
	defb 0d2h,096h,0c3h,008h,04bh,0b4h,03ch,0e1h,009h,00ch,000h,004h,069h,0c3h,00eh,000h,000h,000h,001h,086h,01eh,008h,000h	; 256a  ....K.<.....i..........
	defb 000h,000h,001h,084h,012h,008h,000h,000h,000h,000h,04ah,001h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h	; 2581  ..........J............

; ----------------------------------------------------------------------
; DATOS dib_2598: Dibujo de 92 x 7 puntos (7 filas de 23 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2598..0x263b  (163 bytes)
DATA_dib_2598:
	defb 007h,017h	; 2598
	defb 000h,003h,00eh,00ch,000h,000h,000h,000h,034h,0e1h,04bh,000h,000h,000h,007h,05ah,096h,03ch,008h,000h,000h,078h,069h	; 259a  ........4.K....Z.<...xi
	defb 069h,01eh,00ch,007h,000h,0c3h,0d2h,0d2h,0c3h,0c2h,078h,008h,087h,0b4h,02dh,0e1h,069h,0e1h,084h,0c3h,0a5h,03ch,0b4h	; 25b1  i.........x...-.i....<.
	defb 04bh,0f0h,04ah,078h,04bh,05ah,01eh,01eh,0c3h,0a5h,034h,0b4h,01eh,0a5h,069h,0a5h,087h,025h,0d2h,0c3h,05ah,0f0h,0f0h	; 25c8  K.JxKZ....4...i..%..Z..
	defb 04ah,012h,0d2h,0e1h,03ch,0b4h,00fh,084h,025h,0e1h,096h,078h,04bh,087h,000h,05ah,0f0h,069h,0f0h,096h,094h,000h,02dh	; 25df  J...<...%..xK..Z.i....-
	defb 0f0h,0d2h,0a5h,087h,080h,000h,05ah,078h,0b4h,05ah,00eh,000h,000h,0a5h,0b4h,0b4h,05ah,069h,000h,000h,096h,05ah,01eh	; 25f6  ......Zx.Z......Zi...Z.
	defb 0e1h,087h,002h,000h,04bh,0b4h,03ch,069h,087h,02dh,000h,004h,069h,0c3h,034h,0c3h,086h,000h,001h,086h,01eh,01ah,0b4h	; 260d  ....K.<i.-..i.4........
	defb 02dh,000h,001h,084h,025h,001h,069h,0e1h,000h,012h,008h,002h,000h,016h,0c2h,000h,001h,000h,000h,000h,001h,00ch,000h	; 2624  -...%.i................

; ----------------------------------------------------------------------
; DATOS dib_263b: Dibujo de 32 x 2 puntos (2 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x263b..0x264d  (18 bytes)
DATA_dib_263b:
	defb 002h,008h	; 263b
	defb 00eh,00eh,0e1h,0e1h,0d2h,0d2h,0d2h,0d2h	; 263d  ........
	defb 078h,078h,0a5h,0a5h,05ah,05ah,005h,005h	; 2645  xx..ZZ..

; ----------------------------------------------------------------------
; DATOS dib_264d: Dibujo de 64 x 2 puntos (2 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x264d..0x266f  (34 bytes)
DATA_dib_264d:
	defb 002h,010h	; 264d
	defb 00eh,000h,0e1h,008h,0d2h,084h,0b4h,04ah,0e1h,0c2h,0b4h,0a5h,078h,069h,096h,0e1h	; 264f  .......J....xi..
	defb 078h,096h,05ah,0e1h,034h,0d2h,025h,0f0h,012h,078h,001h,0d2h,000h,03ch,000h,003h	; 265f  x.Z.4.%..x...<..

; ----------------------------------------------------------------------
; DATOS dib_266f: Dibujo de 52 x 4 puntos (4 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x266f..0x26a5  (54 bytes)
DATA_dib_266f:
	defb 004h,00dh	; 266f
	defb 000h,001h,00ch,000h,000h,01eh,0c3h,000h,001h,0c3h,0b4h,008h,004h	; 2671  .............
	defb 01eh,0f0h,084h,04bh,0e1h,0f0h,04ah,034h,078h,0d2h,0a5h,069h,0e1h	; 267e  ...K..J4x..i.
	defb 069h,0e1h,016h,05ah,0d2h,086h,001h,03ch,078h,04ah,012h,00fh,0a5h	; 268b  i..Z...<xJ...
	defb 084h,001h,00ah,05ah,008h,000h,025h,0c3h,000h,000h,002h,00ch,000h	; 2698  ...Z..%......

; ----------------------------------------------------------------------
; DATOS dib_26a5: Dibujo de 48 x 4 puntos (4 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x26a5..0x26d7  (50 bytes)
DATA_dib_26a5:
	defb 004h,00ch	; 26a5
	defb 000h,000h,000h,000h,000h,000h,006h,000h,000h,001h,069h,008h	; 26a7  ..........i.
	defb 000h,01ah,0b4h,084h,001h,0b4h,0f0h,04ah,003h,069h,0f0h,0a5h	; 26b3  .......J.i..
	defb 034h,096h,0b4h,0e1h,003h,0e1h,069h,086h,000h,05ah,0b4h,04ah	; 26bf  4.....i..Z.J
	defb 000h,016h,02dh,084h,000h,001h,0d2h,008h,000h,000h,00fh,000h	; 26cb  ..-.........

; ----------------------------------------------------------------------
; DATOS dib_26d7: Dibujo de 52 x 3 puntos (3 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x26d7..0x2700  (41 bytes)
DATA_dib_26d7:
	defb 003h,00dh	; 26d7
	defb 012h,00fh,002h,003h,069h,02dh,025h,01eh,086h,003h,0c3h,0c2h,004h	; 26d9  ....i-%......
	defb 02dh,0a5h,04ah,01eh,069h,007h,0e1h,0c2h,025h,01eh,069h,002h,005h	; 26e6  -.J.i...%.i..
	defb 0a5h,008h,04bh,0c3h,085h,096h,086h,009h,069h,02dh,012h,00fh,002h	; 26f3  ..K.....i-...

; ----------------------------------------------------------------------
; DATOS dib_2700: Dibujo de 68 x 2 puntos (2 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2700..0x2724  (36 bytes)
DATA_dib_2700:
	defb 002h,011h	; 2700
	defb 004h,008h,04bh,084h,025h,00ch,012h,04ah,016h,084h,04bh,0c2h,016h,069h,003h,0a5h,034h	; 2702  ..K.%..J..K..i..4
	defb 04bh,003h,0e1h,016h,04ah,04bh,0c2h,016h,084h,012h,008h,025h,000h,05ah,008h,005h,000h	; 2713  K...JK.....%.Z...

; ----------------------------------------------------------------------
; DATOS dib_2724: Dibujo de 84 x 2 puntos (2 filas de 21 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2724..0x2750  (44 bytes)
DATA_dib_2724:
	defb 002h,015h	; 2724
	defb 002h,000h,025h,004h,003h,04ah,012h,00ch,01ah,084h,085h,084h,00ah,04ah,025h,0c2h,003h,069h,016h,0c3h,069h	; 2726  ..%..J.......J%..i..i
	defb 0e1h,034h,04bh,016h,0e1h,04bh,04ah,007h,0c2h,034h,02dh,05ah,086h,016h,008h,012h,00ch,003h,04ah,025h,004h	; 273b  .4K..KJ..4-Z......J%.

; ----------------------------------------------------------------------
; DATOS dib_2750: Dibujo de 100 x 2 puntos (2 filas de 25 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2750..0x2784  (52 bytes)
DATA_dib_2750:
	defb 002h,019h	; 2750
	defb 000h,008h,001h,084h,004h,04ah,04ah,04ah,025h,0e1h,034h,04bh,003h,0a5h,012h,069h,009h,069h,086h,04bh,02dh,0e1h,016h,0a5h,078h	; 2752  .....JJJ%.4K...i.i.K-...x
	defb 069h,007h,0c3h,001h,069h,016h,0c3h,04bh,069h,007h,0a5h,012h,0e1h,025h,0a5h,04bh,0e1h,016h,04ah,001h,04ah,000h,04ah,001h,084h	; 276b  i...i..Ki....%.K..J.J.J..

; ----------------------------------------------------------------------
; DATOS dib_2784: Dibujo de 68 x 5 puntos (5 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2784..0x27db  (87 bytes)
DATA_dib_2784:
	defb 005h,011h	; 2784
	defb 000h,003h,00fh,008h,000h,000h,03ch,0b4h,086h,000h,001h,0c3h,04bh,069h,000h,012h,00ch	; 2786  ......<.....Ki...
	defb 04ah,016h,008h,025h,002h,004h,009h,084h,025h,025h,005h,085h,084h,04ah,012h,05ah,008h	; 2797  J..%....%%...J.Z.
	defb 04ah,04bh,001h,0a5h,001h,04ah,03ch,01ah,01eh,01ah,086h,04bh,001h,0a5h,001h,04ah,04ah	; 27a8  JK...J<....K...JJ
	defb 012h,05ah,008h,04ah,025h,025h,005h,085h,084h,025h,002h,004h,009h,084h,012h,00ch,04ah	; 27b9  .Z.J%%...%......J
	defb 016h,008h,001h,0c3h,04bh,069h,000h,000h,03ch,0b4h,086h,000h,000h,003h,00fh,008h,000h	; 27ca  ....Ki..<........

; ----------------------------------------------------------------------
; DATOS dib_27db: Dibujo de 108 x 7 puntos (7 filas de 27 bytes: mascara y
;   dibujo de 4 puntos)
;   0x27db..0x289a  (191 bytes)
DATA_dib_27db:
	defb 007h,01bh	; 27db
	defb 000h,000h,000h,000h,00eh,000h,000h,000h,000h,000h,003h,0e1h,00eh,000h,000h,000h,000h,034h,0d2h,0e1h,000h,000h,000h,000h,078h,0f0h,078h	; 27dd  .................4......x.x
	defb 008h,000h,000h,001h,0b4h,0c3h,02dh,000h,000h,000h,012h,0b4h,096h,086h,000h,000h,000h,03ch,078h,02dh,069h,008h,000h,003h,0d2h,0f0h,03ch	; 27f8  ......-..........<x-i.....<
	defb 0f0h,086h,000h,025h,069h,0f0h,087h,078h,069h,000h,012h,0a5h,0b4h,0b4h,096h,0e1h,000h,001h,078h,0c3h,0b4h,009h,00eh,000h,000h,007h,078h	; 2813  ...%i..xi.........x.......x
	defb 087h,001h,0c2h,000h,000h,034h,01eh,0c2h,000h,00ch,000h,000h,05ah,087h,069h,000h,000h,000h,001h,0b4h,0d2h,00eh,000h,000h,000h,001h,078h	; 282e  .....4......Z.i...........x
	defb 0d2h,0c2h,000h,000h,002h,012h,0b4h,087h,0e1h,00fh,00eh,025h,003h,078h,00fh,00fh,078h,0a5h,034h,03ch,0c3h,0e1h,069h,096h,0a5h,034h,0a5h	; 2849  ...........%.x..x.4<..i..4.
	defb 0b4h,0e1h,0d2h,069h,0a5h,034h,096h,0f0h,0d2h,0b4h,0e1h,00eh,025h,0a5h,078h,0d2h,02dh,0d2h,084h,016h,00fh,00fh,0f0h,00fh,03ch,008h,025h	; 2864  ...i.4......%.x.-.......<.%
	defb 012h,087h,01eh,096h,087h,000h,002h,003h,0d2h,069h,01eh,008h,000h,000h,007h,078h,0b4h,0c3h,000h,000h,000h,04bh,0b4h,069h,0c2h,000h,000h	; 287f  .........i.....x.....K.i...

; ----------------------------------------------------------------------
; DATOS dib_289a: Dibujo de 124 x 7 puntos (7 filas de 31 bytes: mascara y
;   dibujo de 4 puntos)
;   0x289a..0x2975  (219 bytes)
DATA_dib_289a:
	defb 007h,01fh	; 289a
	defb 000h,000h,000h,000h,00eh,000h,000h,000h,000h,000h,003h,0e1h,00eh,000h,000h,000h,000h,034h,0d2h,0e1h,000h,000h,000h,000h,078h,0f0h,078h,008h,000h,000h,001h	; 289c  .................4......x.x....
	defb 0b4h,0c3h,02dh,000h,000h,000h,012h,0b4h,096h,086h,000h,000h,000h,03ch,078h,02dh,069h,008h,000h,001h,0d2h,0f0h,03ch,0f0h,086h,000h,001h,069h,0f0h,087h,078h	; 28bb  ..-..........<x-i.....<....i..x
	defb 069h,000h,012h,0a5h,0b4h,0b4h,096h,0e1h,000h,034h,04bh,0c3h,0b4h,009h,00eh,000h,003h,02dh,01eh,087h,001h,0c2h,000h,000h,05ah,087h,04ah,000h,00ch,000h,001h	; 28da  i........4K......-......Z.J....
	defb 0b4h,0d2h,00eh,000h,000h,000h,001h,078h,0d2h,0c2h,000h,000h,002h,012h,0b4h,087h,0e1h,00fh,00eh,025h,003h,078h,00fh,00fh,078h,0a5h,034h,03ch,0c3h,0e1h,069h	; 28f9  .......x...........%.x..x.4<..i
	defb 096h,0a5h,034h,0a5h,0b4h,0e1h,0d2h,069h,0a5h,034h,0d2h,0f0h,0d2h,0b4h,0e1h,00eh,025h,0a5h,078h,0d2h,02dh,0d2h,084h,016h,00fh,087h,078h,04bh,03ch,00ch,025h	; 2918  ..4....i.4......%.x.-.....xK<.%
	defb 012h,0a5h,01eh,096h,0c3h,0c2h,002h,01eh,0f0h,04bh,078h,02dh,0a5h,001h,0e1h,078h,0f0h,0e1h,069h,0e1h,012h,0b4h,01eh,0b4h,087h,05ah,04ah,003h,0c3h,003h,01ah	; 2937  .........Kx-...x..i......ZJ....
	defb 00fh,0f0h,00ch,012h,04ah,000h,012h,03ch,0e1h,000h,001h,0e1h,008h,001h,03ch,086h,000h,000h,03ch,084h,000h,034h,008h,000h,000h,003h,008h,000h,003h,000h,000h	; 2956  ....J..<......<...<..4.........

; ----------------------------------------------------------------------
; DATOS dib_2975: Dibujo de 32 x 7 puntos (7 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2975..0x29af  (58 bytes)
DATA_dib_2975:
	defb 007h,008h	; 2975
	defb 000h,069h,04bh,0f0h,069h,000h,000h,001h	; 2977  .iK.i...
	defb 0a5h,078h,0b4h,0c3h,000h,000h,012h,0c2h	; 297f  .x......
	defb 03ch,078h,0a5h,000h,000h,025h,085h,078h	; 2987  <x...%.x
	defb 0d2h,0c2h,000h,000h,078h,00bh,0e1h,02dh	; 298f  ....x..-
	defb 00eh,000h,000h,0c3h,034h,01eh,0f0h,0c3h	; 2997  ....4...
	defb 000h,000h,00ch,003h,034h,0b4h,096h,008h	; 299f  ....4...
	defb 000h,000h,000h,003h,00fh,00fh,008h,000h	; 29a7  ........

; ----------------------------------------------------------------------
; DATOS dib_29af: Dibujo de 32 x 7 puntos (7 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x29af..0x29e9  (58 bytes)
DATA_dib_29af:
	defb 007h,008h	; 29af
	defb 012h,069h,00fh,0f0h,0c3h,000h,000h,034h	; 29b1  .i.....4
	defb 096h,05ah,078h,0b4h,008h,000h,034h,04bh	; 29b9  .Zx...4K
	defb 0e1h,0b4h,0a5h,084h,000h,069h,034h,078h	; 29c1  .....i4x
	defb 02dh,078h,084h,000h,02dh,034h,087h,01ah	; 29c9  -x..-4..
	defb 0f0h,008h,000h,0c2h,012h,0f0h,01ah,0c3h	; 29d1  ........
	defb 000h,000h,084h,001h,0f0h,096h,084h,000h	; 29d9  ........
	defb 000h,008h,000h,00fh,009h,008h,000h,000h	; 29e1  ........

; ----------------------------------------------------------------------
; DATOS dib_29e9: Dibujo de 32 x 7 puntos (7 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x29e9..0x2a23  (58 bytes)
DATA_dib_29e9:
	defb 007h,008h	; 29e9
	defb 012h,069h,0f0h,0d2h,0e1h,008h,000h,034h	; 29eb  .i.....4
	defb 096h,078h,0a5h,0d2h,084h,000h,034h,01eh	; 29f3  .x....4.
	defb 0f0h,04bh,0d2h,04ah,000h,069h,069h,0d2h	; 29fb  .K.J.ii.
	defb 01eh,03ch,0c2h,000h,02dh,078h,00fh,009h	; 2a03  .<..-x..
	defb 0f0h,084h,000h,0c2h,034h,0e1h,001h,0e1h	; 2a0b  ....4...
	defb 008h,000h,084h,012h,0f0h,009h,0c2h,000h	; 2a13  ........
	defb 000h,008h,001h,00fh,000h,00ch,000h,000h	; 2a1b  ........

; ----------------------------------------------------------------------
; DATOS dib_2a23: Dibujo de 28 x 2 puntos (2 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a23..0x2a33  (16 bytes)
DATA_dib_2a23:
	defb 002h,007h	; 2a23
	defb 001h,00ch,01ah,0c2h,0b4h,0e1h,096h	; 2a25
	defb 0e1h,0a5h,0a5h,01ah,04ah,001h,00ch	; 2a2c

; ----------------------------------------------------------------------
; DATOS dib_2a33: Dibujo de 20 x 4 puntos (4 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a33..0x2a49  (22 bytes)
DATA_dib_2a33:
	defb 004h,005h	; 2a33
	defb 003h,000h,003h,000h,034h	; 2a35
	defb 00bh,034h,00bh,04bh,0b4h	; 2a3a
	defb 04bh,0b4h,034h,00bh,034h	; 2a3f
	defb 00bh,003h,000h,003h,000h	; 2a44

; ----------------------------------------------------------------------
; DATOS dib_2a49: Dibujo de 56 x 2 puntos (2 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a49..0x2a67  (30 bytes)
DATA_dib_2a49:
	defb 002h,00eh	; 2a49
	defb 003h,00ch,012h,084h,016h,086h,04bh,02dh,03ch,0e1h,05ah,0e1h,03ch,0e1h	; 2a4b  ......K-<.Z.<.
	defb 05ah,0e1h,03ch,0e1h,05ah,0e1h,03ch,0e1h,05ah,0e1h,034h,0c2h,003h,00ch	; 2a59  Z.<.Z.<.Z.4...

; ----------------------------------------------------------------------
; DATOS dib_2a67: Dibujo de 52 x 3 puntos (3 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a67..0x2a90  (41 bytes)
DATA_dib_2a67:
	defb 003h,00dh	; 2a67
	defb 000h,03ch,00ch,000h,05ah,0c3h,001h,0b4h,0b4h,012h,078h,0f0h,025h	; 2a69  .<..Z.....x.%
	defb 0e1h,0d2h,034h,0f0h,0a5h,05ah,0d2h,0a5h,02dh,0f0h,0e1h,05ah,0d2h	; 2a76  ..4..Z..-..Z.
	defb 0e1h,034h,0e1h,0f0h,025h,0f0h,0b4h,012h,078h,0e1h,001h,0d2h,078h	; 2a83  .4..%...x...x

; ----------------------------------------------------------------------
; DATOS dib_2a90: Dibujo de 68 x 4 puntos (4 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a90..0x2ad6  (70 bytes)
DATA_dib_2a90:
	defb 004h,011h	; 2a90
	defb 034h,00ch,000h,000h,05ah,0c3h,000h,000h,078h,03ch,008h,000h,03ch,05ah,084h,000h,069h	; 2a92  4...Z...x<..<Z..i
	defb 0c3h,008h,004h,03ch,04bh,008h,04ah,078h,0b4h,00fh,084h,016h,0a5h,02dh,084h,025h,0c3h	; 2aa3  ...<K.Jx.....-.%.
	defb 0a5h,084h,012h,0d2h,069h,0c2h,003h,069h,03ch,04ah,001h,0d2h,00fh,025h,001h,0b4h,096h	; 2ab4  ....i..i<J...%...
	defb 00ah,000h,069h,069h,000h,000h,034h,00eh,000h,000h,069h,084h,000h,001h,087h,04ah,000h	; 2ac5  ..ii..4...i....J.

; ----------------------------------------------------------------------
; DATOS dib_2ad6: Dibujo de 20 x 4 puntos (4 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2ad6..0x2aec  (22 bytes)
DATA_dib_2ad6:
	defb 004h,005h	; 2ad6
	defb 002h,012h,02dh,0c3h,025h	; 2ad8
	defb 01eh,0c3h,00ch,012h,0f0h	; 2add
	defb 00ch,000h,001h,00fh,000h	; 2ae2
	defb 000h,000h,000h,000h,000h	; 2ae7

; ----------------------------------------------------------------------
; DATOS dib_2aec: Dibujo de 20 x 4 puntos (4 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2aec..0x2b02  (22 bytes)
DATA_dib_2aec:
	defb 004h,005h	; 2aec
	defb 000h,012h,02dh,0c3h,000h	; 2aee
	defb 012h,0c3h,00ch,000h,03ch	; 2af3
	defb 00ch,000h,001h,0e1h,000h	; 2af8
	defb 000h,012h,00eh,000h,000h	; 2afd

; ----------------------------------------------------------------------
; DATOS dib_2b02: Dibujo de 40 x 2 puntos (2 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2b02..0x2b18  (22 bytes)
DATA_dib_2b02:
	defb 002h,00ah	; 2b02
	defb 008h,008h,085h,084h,01eh,04ah,01eh,00ch,05ah,084h	; 2b04  .....J..Z.
	defb 078h,00eh,03ch,0a5h,00fh,04ah,084h,004h,084h,000h	; 2b0e  x.<..J....

; ----------------------------------------------------------------------
; DATOS dib_2b18: Dibujo de 40 x 4 puntos (4 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2b18..0x2b42  (42 bytes)
DATA_dib_2b18:
	defb 004h,00ah	; 2b18
	defb 003h,0c2h,000h,000h,034h,087h,008h,000h,078h,078h	; 2b1a  ....4...xx
	defb 00fh,00eh,069h,0e1h,0b4h,0e1h,0a5h,03ch,078h,096h	; 2b24  ..i....<x.
	defb 0f0h,00fh,0c3h,0d2h,0b4h,096h,0b4h,02dh,069h,0f0h	; 2b2e  .......-i.
	defb 0f0h,0c2h,016h,0e1h,05ah,00ch,001h,00eh,005h,000h	; 2b38  ....Z.....

; ----------------------------------------------------------------------
; DATOS dib_2b42: Dibujo de 40 x 4 puntos (4 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2b42..0x2b6c  (42 bytes)
DATA_dib_2b42:
	defb 004h,00ah	; 2b42
	defb 003h,0c2h,016h,0c2h,034h,00fh,078h,02dh,069h,0f0h	; 2b44  ....4.x-i.
	defb 078h,0a5h,069h,0e1h,0a5h,04ah,0a5h,03ch,04ah,004h	; 2b4e  x.i..J.<J.
	defb 0f0h,00fh,084h,000h,0b4h,096h,087h,004h,069h,0f0h	; 2b58  ........i.
	defb 0c3h,04ah,016h,0c3h,0f0h,0c2h,001h,00ch,03ch,084h	; 2b62  .J......<.

; ----------------------------------------------------------------------
; DATOS dib_2b6c: Dibujo de 20 x 4 puntos (4 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2b6c..0x2b82  (22 bytes)
DATA_dib_2b6c:
	defb 004h,005h	; 2b6c
	defb 001h,00ch,001h,00ch,012h	; 2b6e
	defb 0c3h,012h,0c3h,02dh,03ch	; 2b73
	defb 02dh,03ch,0c2h,003h,0c2h	; 2b78
	defb 003h,00ch,000h,00ch,000h	; 2b7d

; ----------------------------------------------------------------------
; DATOS dib_2b82: Dibujo de 40 x 4 puntos (4 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2b82..0x2bac  (42 bytes)
DATA_dib_2b82:
	defb 004h,00ah	; 2b82
	defb 000h,000h,003h,00ch,000h,000h,034h,0c2h,006h,000h	; 2b84  ......4...
	defb 078h,0e1h,069h,003h,0b4h,0c3h,0f0h,03ch,087h,0a5h	; 2b8e  x.i....<..
	defb 0e1h,078h,04bh,0c2h,0c3h,0d2h,084h,00ch,078h,0a5h	; 2b98  .xK.....x.
	defb 008h,000h,016h,04ah,000h,000h,001h,00ch,000h,000h	; 2ba2  ...J......

; ----------------------------------------------------------------------
; DATOS dib_2bac: Dibujo de 40 x 4 puntos (4 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2bac..0x2bd6  (42 bytes)
DATA_dib_2bac:
	defb 004h,00ah	; 2bac
	defb 000h,000h,00fh,000h,000h,001h,0f0h,008h,001h,01eh	; 2bae  ..........
	defb 0f0h,084h,012h,0d2h,0f0h,00ch,034h,0b4h,02dh,084h	; 2bb8  ......4.-.
	defb 034h,03ch,01eh,008h,034h,069h,085h,000h,012h,0d2h	; 2bc2  4<..4i....
	defb 008h,000h,001h,069h,000h,000h,000h,006h,000h,000h	; 2bcc  ...i......

; ----------------------------------------------------------------------
; DATOS dib_2bd6: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2bd6..0x2bf6  (32 bytes)
DATA_dib_2bd6:
	defb 003h,00ah	; 2bd6
	defb 000h,000h,001h,007h,000h,012h,078h,008h,02dh,0f0h	; 2bd8  ......x.-.
	defb 085h,0e1h,0f0h,01eh,0c2h,0e1h,078h,0a5h,05ah,0d2h	; 2be2  ......x.Z.
	defb 0c2h,025h,0a5h,02dh,003h,00eh,012h,000h,000h,001h	; 2bec  .%.-......

; ----------------------------------------------------------------------
; DATOS dib_2bf6: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2bf6..0x2c16  (32 bytes)
DATA_dib_2bf6:
	defb 003h,00ah	; 2bf6
	defb 003h,04ah,00ch,034h,0a5h,0c2h,069h,0d2h,02dh,05ah	; 2bf8  .J.4..i.-Z
	defb 069h,04ah,03ch,0b4h,00eh,0b4h,069h,0c2h,01eh,0b4h	; 2c02  iJ<...i...
	defb 086h,069h,078h,02dh,034h,087h,086h,003h,0b4h,00ch	; 2c0c  .ix-4.....

; ----------------------------------------------------------------------
; DATOS dib_2c16: Dibujo de 28 x 2 puntos (2 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2c16..0x2c26  (16 bytes)
DATA_dib_2c16:
	defb 002h,007h	; 2c16
	defb 000h,007h,006h,078h,069h,0e1h,0d2h	; 2c18
	defb 0a5h,096h,069h,04bh,096h,006h,00dh	; 2c1f

; ----------------------------------------------------------------------
; DATOS dib_2c26: Dibujo de 20 x 2 puntos (2 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2c26..0x2c32  (12 bytes)
DATA_dib_2c26:
	defb 002h,005h	; 2c26
	defb 000h,00eh,003h,0a5h,02dh	; 2c28
	defb 02dh,086h,002h,008h,000h	; 2c2d

; ----------------------------------------------------------------------
; DATOS dib_2c32: Dibujo de 104 x 5 puntos (5 filas de 26 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2c32..0x2cb6  (132 bytes)
DATA_dib_2c32:
	defb 005h,01ah	; 2c32
	defb 000h,000h,000h,001h,00ch,000h,000h,001h,01eh,0c2h,000h,000h,01eh,0b4h,02dh,000h,001h,0d2h,069h,0c2h,001h,01ah,0b4h,05ah,069h,012h	; 2c34  ..............-...i....Zi.
	defb 096h,0e1h,0d2h,096h,025h,04bh,0f0h,0b4h,00fh,04ah,016h,05ah,096h,01eh,04ah,003h,0d2h,03ch,087h,025h,009h,02dh,0a5h,0c2h,012h,086h	; 2c4e  ....%K...J.Z..J..<.%.-....
	defb 007h,05ah,0a5h,001h,069h,000h,02dh,04ah,000h,016h,008h,016h,084h,000h,003h,086h,003h,008h,000h,025h,0a5h,000h,000h,000h,03ch,078h	; 2c68  .Z..i.-J...........%....<x
	defb 008h,000h,000h,05ah,0f0h,008h,000h,000h,025h,0b4h,00ch,000h,000h,012h,04bh,04ah,000h,000h,001h,00fh,0c2h,000h,000h,000h,012h,086h	; 2c82  ...Z....%.....KJ..........
	defb 000h,000h,000h,001h,069h,000h,000h,000h,000h,04ah,000h,000h,000h,008h,00ch,000h,000h,001h,087h,084h,000h,000h,000h,02dh,008h,000h	; 2c9c  ....i....J.............-..

; ----------------------------------------------------------------------
; DATOS dib_2cb6: Dibujo de 120 x 5 puntos (5 filas de 30 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2cb6..0x2d4e  (152 bytes)
DATA_dib_2cb6:
	defb 005h,01eh	; 2cb6
	defb 000h,000h,000h,001h,00ch,000h,000h,001h,01eh,0c2h,000h,000h,01eh,0b4h,02dh,000h,001h,0d2h,069h,0c2h,000h,012h,0b4h,05ah,069h,000h,01eh,0e1h,0d2h,096h	; 2cb8  ..............-...i....Zi.....
	defb 001h,0c3h,0f0h,0b4h,00fh,012h,01eh,05ah,096h,01eh,025h,003h,0d2h,03ch,087h,025h,001h,02dh,0a5h,0c2h,025h,000h,007h,05ah,0a5h,012h,008h,000h,02dh,04ah	; 2cd6  .......Z..%..<.%.-..%..Z....-J
	defb 001h,086h,000h,016h,084h,000h,069h,000h,003h,008h,000h,016h,008h,000h,000h,000h,003h,086h,000h,000h,000h,025h,0a5h,000h,000h,000h,03ch,078h,008h,000h	; 2cf4  ......i..............%....<x..
	defb 000h,05ah,0f0h,008h,000h,000h,025h,0b4h,008h,000h,000h,012h,04bh,084h,000h,000h,001h,01eh,084h,000h,000h,000h,034h,008h,000h,000h,000h,003h,084h,000h	; 2d12  .Z....%.....K.........4.......
	defb 000h,000h,034h,008h,000h,000h,000h,003h,000h,000h,000h,000h,025h,000h,000h,000h,000h,006h,000h,000h,000h,001h,04ah,000h,000h,000h,012h,00ch,000h,000h	; 2d30  ..4.........%.........J.......

; ----------------------------------------------------------------------
; DATOS dib_2d4e: Dibujo de 80 x 5 puntos (5 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2d4e..0x2db4  (102 bytes)
DATA_dib_2d4e:
	defb 005h,014h	; 2d4e
	defb 000h,007h,000h,000h,000h,002h,05ah,00ch,007h,000h,025h,0a5h,0c2h,05ah,00ch,05ah,05ah,0a5h,0a5h,0c2h	; 2d50  ......Z...%..Z.ZZ...
	defb 05ah,0b4h,02dh,05ah,0a5h,05ah,0b4h,05ah,0b4h,02dh,025h,0d2h,096h,0b4h,04ah,012h,00dh,009h,0d2h,084h	; 2d64  Z.-Z.Z.Z.-%...J.....
	defb 001h,084h,012h,00dh,008h,000h,04bh,00fh,008h,000h,001h,02dh,0e1h,008h,000h,003h,096h,078h,084h,000h	; 2d78  ......K....-.....x..
	defb 012h,0c3h,078h,084h,000h,007h,0f0h,0f0h,04ah,000h,016h,0d2h,087h,0c2h,000h,02dh,0f0h,05ah,0c2h,000h	; 2d8c  ..x.....J......-.Z..
	defb 05ah,078h,0e1h,0e1h,000h,03ch,0d2h,0f0h,0f0h,00ch,04bh,0e1h,078h,087h,0c2h,00ch,00eh,007h,008h,00ch	; 2da0  Zx...<....K.x.......

; ----------------------------------------------------------------------
; DATOS dib_2db4: Dibujo de 80 x 5 puntos (5 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2db4..0x2e1a  (102 bytes)
DATA_dib_2db4:
	defb 005h,014h	; 2db4
	defb 000h,000h,000h,007h,000h,000h,007h,000h,05ah,00ch,002h,05ah,00dh,0a5h,0c2h,025h,0a5h,0d2h,05ah,0a5h	; 2db6  ........Z..Z...%..Z.
	defb 05ah,05ah,0a5h,0b4h,02dh,05ah,0b4h,02dh,0b4h,04ah,05ah,0b4h,04bh,0d2h,084h,025h,0d2h,096h,00dh,008h	; 2dca  ZZ..-Z.-.JZ.K..%....
	defb 025h,00dh,01ah,008h,000h,012h,086h,00fh,008h,000h,001h,069h,0e1h,008h,000h,001h,096h,078h,084h,000h	; 2dde  %..........i.....x..
	defb 003h,0c3h,078h,0c2h,000h,012h,069h,0e1h,0c2h,000h,007h,0f0h,0c3h,02dh,000h,016h,078h,01eh,0e1h,000h	; 2df2  ..x...i......-..x...
	defb 025h,0b4h,0e1h,0f0h,008h,01eh,078h,0f0h,0b4h,086h,03ch,01eh,0f0h,069h,069h,00fh,001h,00fh,006h,006h	; 2e06  %.....x...<..ii.....

; ----------------------------------------------------------------------
; DATOS dib_2e1a: Dibujo de 64 x 8 puntos (8 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2e1a..0x2e9c  (130 bytes)
DATA_dib_2e1a:
	defb 008h,010h	; 2e1a
	defb 000h,069h,000h,000h,007h,000h,000h,00fh,001h,0f0h,00ch,008h,078h,008h,00bh,0f0h	; 2e1c  .i..........x...
	defb 016h,0f0h,0c3h,086h,025h,087h,0b4h,0c3h,078h,096h,078h,0e1h,012h,0e1h,069h,02ch	; 2e2c  ....%...x.x...i,
	defb 078h,02dh,087h,03ch,01ah,078h,02ch,000h,04bh,012h,01ah,04bh,087h,0a5h,00ch,000h	; 2e3c  x-.<.x,.K..K....
	defb 084h,001h,001h,0f0h,05ah,01eh,084h,000h,008h,000h,003h,01eh,0e1h,0b4h,04ah,000h	; 2e4c  ....Z.........J.
	defb 000h,000h,016h,069h,0c3h,05ah,0c2h,000h,000h,000h,02dh,0b4h,084h,04bh,0e1h,000h	; 2e5c  ...i.Z....-..K..
	defb 000h,003h,069h,05ah,04bh,025h,069h,000h,001h,03ch,0c3h,087h,03ch,01ah,025h,000h	; 2e6c  ..iZK%i..<..<.%.
	defb 012h,0c3h,00eh,05ah,0c3h,085h,002h,000h,025h,00ch,000h,025h,0a5h,04ah,000h,000h	; 2e7c  ...Z....%..%.J..
	defb 04ah,000h,000h,002h,05ah,00ch,000h,000h,025h,000h,000h,000h,04bh,000h,000h,000h	; 2e8c  J...Z...%...K...

; ----------------------------------------------------------------------
; DATOS dib_2e9c: Dibujo de 64 x 8 puntos (8 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2e9c..0x2f1e  (130 bytes)
DATA_dib_2e9c:
	defb 008h,010h	; 2e9c
	defb 000h,000h,000h,000h,003h,008h,000h,000h,000h,000h,004h,000h,034h,084h,000h,000h	; 2e9e  ............4...
	defb 000h,000h,04ah,000h,012h,04ah,000h,000h,000h,003h,0c3h,004h,001h,0e1h,000h,008h	; 2eae  ..J..J..........
	defb 000h,034h,0f0h,04ah,012h,078h,009h,084h,000h,078h,0f0h,0c3h,007h,0a5h,01ah,0c2h	; 2ebe  .4.J.x...x......
	defb 001h,0f0h,087h,078h,05ah,01eh,0b4h,069h,012h,0c3h,0a5h,01eh,0e1h,0b4h,02dh,096h	; 2ece  ...xZ..i......-.
	defb 012h,04ah,01eh,069h,0c3h,05ah,0c2h,009h,012h,00ch,025h,096h,085h,05ah,0c2h,000h	; 2ede  .J.i.Z....%..Z..
	defb 025h,001h,069h,05ah,01eh,0a5h,0c2h,000h,002h,012h,0c3h,04bh,0e1h,02dh,0c2h,000h	; 2eee  %.iZ.......K.-..
	defb 006h,025h,00ch,034h,05ah,00ah,04ah,000h,069h,04ah,000h,003h,025h,084h,004h,000h	; 2efe  .%.4Z.J.iJ..%...
	defb 096h,084h,000h,000h,025h,008h,000h,000h,009h,008h,000h,000h,002h,000h,000h,000h	; 2f0e  ....%...........

; ----------------------------------------------------------------------
; DATOS dib_2f1e: Dibujo de 32 x 2 puntos (2 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2f1e..0x2f30  (18 bytes)
DATA_dib_2f1e:
	defb 002h,008h	; 2f1e
	defb 003h,000h,034h,00ch,05ah,0c2h,03ch,0e1h	; 2f20  ..4.Z.<.
	defb 05ah,069h,025h,0e1h,012h,04ah,001h,00ch	; 2f28  Zi%..J..

; ----------------------------------------------------------------------
; DATOS dib_2f30: Dibujo de 56 x 4 puntos (4 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2f30..0x2f6a  (58 bytes)
DATA_dib_2f30:
	defb 004h,00eh	; 2f30
	defb 004h,003h,00ch,002h,04ah,03ch,0c3h,025h,025h,0b4h,0f0h,04ah,012h,078h	; 2f32  ....J<.%%..J.x
	defb 0e1h,084h,025h,0f0h,0f0h,04ah,016h,078h,0f0h,0c2h,02dh,0f0h,0f0h,0e1h	; 2f40  ..%..J.x..-...
	defb 05ah,0f0h,0f0h,0e1h,025h,0f0h,0f0h,0c2h,025h,0b4h,0f0h,04ah,012h,078h	; 2f4e  Z...%...%..J.x
	defb 0e1h,084h,025h,0a5h,0f0h,04ah,04ah,01eh,04bh,025h,004h,003h,00ch,002h	; 2f5c  ..%..JJ.K%....

; ----------------------------------------------------------------------
; DATOS dib_2f6a: Dibujo de 32 x 2 puntos (2 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2f6a..0x2f7c  (18 bytes)
DATA_dib_2f6a:
	defb 002h,008h	; 2f6a
	defb 001h,008h,012h,084h,025h,0c2h,078h,0e1h	; 2f6c  ....%.x.
	defb 05ah,0e1h,025h,0c2h,012h,084h,001h,008h	; 2f74  Z.%.....

; ----------------------------------------------------------------------
; DATOS dib_2f7c: Dibujo de 24 x 2 puntos (2 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2f7c..0x2f8a  (14 bytes)
DATA_dib_2f7c:
	defb 002h,006h	; 2f7c
	defb 001h,008h,012h,084h,034h,0c2h	; 2f7e
	defb 025h,0c2h,012h,084h,001h,008h	; 2f84

; ----------------------------------------------------------------------
; DATOS dib_2f8a: Dibujo de 84 x 4 puntos (4 filas de 21 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2f8a..0x2fe0  (86 bytes)
DATA_dib_2f8a:
	defb 004h,015h	; 2f8a
	defb 012h,008h,001h,084h,001h,084h,012h,008h,001h,084h,012h,008h,012h,04ah,007h,00ch,012h,069h,078h,04ah,001h	; 2f8c  .............J...ixJ.
	defb 0b4h,02dh,0a5h,000h,05ah,0a5h,0a5h,002h,04bh,096h,00eh,025h,034h,00fh,069h,012h,00fh,05ah,0b4h,005h,0c3h	; 2fa1  .-..Z...K..%4.i..Z...
	defb 0b4h,04bh,05ah,078h,069h,0c2h,025h,0f0h,0b4h,00ch,016h,078h,087h,008h,02dh,02dh,0c3h,084h,05ah,0d2h,04bh	; 2fb6  .KZxi.%....x..--..Z.K
	defb 084h,078h,0d2h,069h,04ah,034h,03ch,0b4h,02dh,05ah,0c3h,01eh,0c3h,034h,0a5h,0c3h,02dh,003h,00ah,00ch,002h	; 2fcb  .x.iJ4<.-Z...4..-....

; ----------------------------------------------------------------------
; DATOS dib_2fe0: Dibujo de 72 x 4 puntos (4 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2fe0..0x302a  (74 bytes)
DATA_dib_2fe0:
	defb 004h,012h	; 2fe0
	defb 025h,000h,025h,000h,012h,008h,012h,008h,001h,084h,012h,008h,012h,04ah,007h,00ch,012h,069h	; 2fe2  %.%..........J...i
	defb 078h,04ah,001h,0b4h,02dh,0a5h,000h,05ah,0a5h,0a5h,002h,04bh,096h,00eh,025h,034h,00fh,069h	; 2ff4  xJ..-..Z...K..%4.i
	defb 012h,00fh,05ah,087h,005h,0c3h,0b4h,03ch,04bh,078h,069h,04bh,016h,078h,0b4h,086h,05ah,0d2h	; 3006  ..Z....<KxiK.x..Z.
	defb 0c3h,02dh,02dh,0a5h,04bh,01ah,05ah,0d2h,03ch,085h,034h,0b4h,087h,04ah,034h,069h,008h,004h	; 3018  .--.K.Z.<.4..J4i..

; ----------------------------------------------------------------------
; DATOS dib_302a: Dibujo de 36 x 2 puntos (2 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x302a..0x303e  (20 bytes)
DATA_dib_302a:
	defb 002h,009h	; 302a
	defb 069h,00fh,069h,069h,04bh,0c2h,0c3h,084h,084h	; 302c  i.iiK....
	defb 04ah,04ah,04ah,04bh,0e1h,0e1h,05ah,05ah,00dh	; 3035  JJJK..ZZ.

; ----------------------------------------------------------------------
; DATOS dib_303e: Dibujo de 36 x 3 puntos (3 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x303e..0x305b  (29 bytes)
DATA_dib_303e:
	defb 003h,009h	; 303e
	defb 03ch,02dh,000h,012h,096h,008h,001h,096h,008h	; 3040  <-.......
	defb 001h,085h,084h,000h,04bh,084h,000h,04bh,084h	; 3049  ....K..K.
	defb 000h,05ah,0c2h,001h,0e1h,0a5h,000h,05ah,00ah	; 3052  .Z.....Z.

; ----------------------------------------------------------------------
; DATOS dib_305b: Dibujo de 92 x 5 puntos (5 filas de 23 bytes: mascara y
;   dibujo de 4 puntos)
;   0x305b..0x30d0  (117 bytes)
DATA_dib_305b:
	defb 005h,017h	; 305b
	defb 000h,000h,003h,008h,000h,000h,000h,034h,084h,000h,000h,000h,007h,084h,000h,000h,001h,05ah,00ch,000h,000h,012h,0b4h	; 305d  .......4.........Z.....
	defb 0c2h,000h,000h,025h,0f0h,0e1h,000h,000h,034h,078h,0e1h,000h,000h,04bh,0e1h,0f0h,008h,000h,016h,0f0h,05ah,008h,000h	; 3074  ...%....4x...K......Z..
	defb 034h,0d2h,069h,000h,000h,069h,0a5h,0e1h,000h,001h,0d2h,05ah,0f0h,008h,001h,0b4h,0e1h,0f0h,008h,000h,03ch,0d2h,0e1h	; 308b  4.i..i.....Z........<..
	defb 000h,001h,078h,0d2h,0c2h,000h,012h,0f0h,0e1h,0c2h,000h,034h,078h,05ah,084h,000h,025h,0b4h,0b4h,04ah,000h,012h,078h	; 30a2  ..x........4xZ..%..J..x
	defb 0b4h,0e1h,000h,001h,0b4h,0d2h,0c2h,000h,000h,069h,069h,084h,000h,000h,007h,0c2h,008h,000h,000h,001h,084h,000h,000h	; 30b9  .........ii............

; ----------------------------------------------------------------------
; DATOS dib_30d0: Dibujo de 92 x 5 puntos (5 filas de 23 bytes: mascara y
;   dibujo de 4 puntos)
;   0x30d0..0x3145  (117 bytes)
DATA_dib_30d0:
	defb 005h,017h	; 30d0
	defb 000h,000h,003h,008h,000h,000h,000h,034h,084h,000h,000h,000h,007h,084h,000h,000h,001h,05ah,00ch,000h,000h,012h,0b4h	; 30d2  .......4.........Z.....
	defb 0c2h,000h,000h,025h,0f0h,0e1h,000h,000h,034h,078h,0e1h,000h,000h,04bh,0e1h,0f0h,008h,000h,01eh,0f0h,03ch,008h,001h	; 30e9  ...%....4x...K......<..
	defb 078h,05ah,0c3h,000h,012h,0a5h,087h,0e1h,000h,034h,05ah,009h,078h,008h,025h,0e1h,096h,0b4h,008h,003h,0e1h,00fh,03ch	; 3100  xZ.......4Z.x.%.......<
	defb 084h,016h,0d2h,069h,078h,084h,078h,0f0h,086h,034h,084h,0d2h,0d2h,00eh,012h,00eh,0a5h,0e1h,0c2h,016h,0e1h,05ah,0e1h	; 3117  ...ix.x..4...........Z.
	defb 00ch,069h,0c2h,025h,0f0h,00ah,006h,00ch,012h,096h,0a5h,000h,000h,001h,03ch,00ah,000h,000h,000h,025h,000h,000h,000h	; 312e  .i.%..........<....%...

; ----------------------------------------------------------------------
; DATOS dib_3145: Dibujo de 64 x 1 puntos (1 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3145..0x3157  (18 bytes)
DATA_dib_3145:
	defb 001h,010h	; 3145
	defb 034h,034h,069h,086h,0c2h,069h,034h,016h,069h,069h,0c2h,084h,04ah,069h,034h,034h	; 3147  44i..i4.ii..Ji44

; ----------------------------------------------------------------------
; DATOS dib_3157: Dibujo de 60 x 4 puntos (4 filas de 15 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3157..0x3195  (62 bytes)
DATA_dib_3157:
	defb 004h,00fh	; 3157
	defb 000h,016h,086h,000h,000h,069h,069h,000h,001h,086h,016h,008h,012h,008h,04bh	; 3159  .....ii.......K
	defb 084h,012h,009h,0a5h,084h,025h,008h,04ah,04ah,025h,000h,004h,04ah,025h,008h	; 3168  .....%.JJ%..J%.
	defb 000h,04ah,025h,000h,000h,04ah,025h,008h,000h,04ah,012h,00dh,001h,084h,012h	; 3177  .J%..J%..J.....
	defb 00ah,00bh,084h,001h,087h,016h,008h,000h,069h,069h,000h,000h,016h,086h,000h	; 3186  ........ii.....

; ----------------------------------------------------------------------
; DATOS dib_3195: Dibujo de 60 x 4 puntos (4 filas de 15 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3195..0x31d3  (62 bytes)
DATA_dib_3195:
	defb 004h,00fh	; 3195
	defb 000h,003h,00ch,000h,000h,03ch,0c3h,000h,001h,0c3h,03ch,008h,012h,00ch,003h	; 3197  .....<....<....
	defb 084h,025h,008h,025h,04ah,025h,000h,05ah,04ah,04ah,008h,025h,025h,04bh,000h	; 31a6  .%.%J%.ZJJ.%%K.
	defb 002h,025h,04ah,008h,000h,025h,025h,005h,000h,04ah,025h,00ah,00ah,04ah,012h	; 31b5  .%J..%%..J%..J.
	defb 00dh,007h,084h,001h,0c3h,03ch,008h,000h,03ch,0c3h,000h,000h,003h,00ch,000h	; 31c4  .....<..<......

; ----------------------------------------------------------------------
; DATOS dib_31d3: Dibujo de 32 x 5 puntos (5 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x31d3..0x31fd  (42 bytes)
DATA_dib_31d3:
	defb 005h,008h	; 31d3
	defb 000h,000h,006h,000h,000h,000h,001h,04ah	; 31d5  .......J
	defb 008h,000h,000h,007h,087h,00ch,000h,000h	; 31dd  ........
	defb 03ch,0c3h,086h,000h,001h,078h,0f0h,04bh	; 31e5  <....x.K
	defb 000h,003h,02dh,0e1h,0e1h,008h,016h,0d2h	; 31ed  ..-.....
	defb 078h,03ch,00ch,03ch,02dh,0b4h,0d2h,00ch	; 31f5  x<.<-...

; ----------------------------------------------------------------------
; DATOS dib_31fd: Dibujo de 32 x 6 puntos (6 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x31fd..0x322f  (50 bytes)
DATA_dib_31fd:
	defb 006h,008h	; 31fd
	defb 003h,0a5h,0a5h,078h,0b4h,086h,003h,0d2h	; 31ff  ...x....
	defb 04bh,0f0h,078h,086h,001h,069h,01eh,0e1h	; 3207  K.x..i..
	defb 0b4h,00ch,001h,03ch,0f0h,0f0h,078h,00ch	; 320f  ...<..x.
	defb 003h,087h,0f0h,0d2h,078h,086h,016h,0e1h	; 3217  ....x...
	defb 078h,0a5h,0e1h,086h,016h,0d2h,078h,0d2h	; 321f  x.....x.
	defb 0f0h,04bh,016h,0e1h,0f0h,096h,0e1h,087h	; 3227  .K......

; ----------------------------------------------------------------------
; DATOS dib_322f: Dibujo de 20 x 6 puntos (6 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x322f..0x324f  (32 bytes)
DATA_dib_322f:
	defb 006h,005h	; 322f
	defb 01eh,0f0h,0f0h,069h,0e1h	; 3231
	defb 00eh,02dh,0f0h,0e1h,096h	; 3236
	defb 0f0h,00fh,078h,069h,078h	; 323b
	defb 078h,0e1h,0a5h,069h,0d2h	; 3240
	defb 0b4h,0f0h,05ah,05ah,096h	; 3245
	defb 0c3h,0d2h,0e1h,0a5h,0a5h	; 324a

; ----------------------------------------------------------------------
; DATOS dib_324f: Dibujo de 32 x 5 puntos (5 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x324f..0x3279  (42 bytes)
DATA_dib_324f:
	defb 005h,008h	; 324f
	defb 000h,001h,00ch,000h,000h,000h,003h,086h	; 3251  ........
	defb 000h,000h,000h,01eh,00ch,000h,000h,001h	; 3259  ........
	defb 078h,087h,001h,00ch,003h,0f0h,0e1h,00bh	; 3261  x.......
	defb 086h,003h,02dh,0c3h,01eh,00ch,016h,0d2h	; 3269  ..-.....
	defb 069h,01eh,086h,03ch,02dh,0b4h,087h,0c3h	; 3271  i..<-...

; ----------------------------------------------------------------------
; DATOS dib_3279: Dibujo de 32 x 6 puntos (6 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3279..0x32ab  (50 bytes)
DATA_dib_3279:
	defb 006h,008h	; 3279
	defb 003h,0a5h,0a5h,078h,00dh,069h,003h,0d2h	; 327b  ...x.i..
	defb 04bh,0e1h,00bh,0a5h,003h,069h,01eh,0f0h	; 3283  K....i..
	defb 01eh,0c3h,001h,03ch,0f0h,0e1h,00bh,086h	; 328b  ...<....
	defb 003h,087h,0f0h,0e1h,01eh,0c3h,016h,0e1h	; 3293  ........
	defb 078h,087h,03ch,04bh,016h,0d2h,078h,00fh	; 329b  x.<K..x.
	defb 03ch,0a5h,016h,0e1h,0e1h,096h,0f0h,04bh	; 32a3  <......K

; ----------------------------------------------------------------------
; DATOS dib_32ab: Dibujo de 40 x 2 puntos (2 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x32ab..0x32c1  (22 bytes)
DATA_dib_32ab:
	defb 002h,00ah	; 32ab
	defb 004h,000h,04ah,00ch,0a5h,0c2h,01ah,0a5h,012h,00ah	; 32ad  ..J.......
	defb 034h,084h,025h,0c2h,012h,00ch,001h,084h,012h,008h	; 32b7  4.%.......

; ----------------------------------------------------------------------
; DATOS dib_32c1: Dibujo de 32 x 2 puntos (2 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x32c1..0x32d3  (18 bytes)
DATA_dib_32c1:
	defb 002h,008h	; 32c1
	defb 001h,000h,012h,008h,034h,008h,003h,084h	; 32c3  ....4...
	defb 025h,008h,003h,000h,012h,008h,001h,000h	; 32cb  %.......

; ----------------------------------------------------------------------
; DATOS dib_32d3: Dibujo de 72 x 4 puntos (4 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x32d3..0x331d  (74 bytes)
DATA_dib_32d3:
	defb 004h,012h	; 32d3
	defb 000h,007h,000h,000h,003h,078h,00eh,000h,034h,087h,0a5h,000h,05ah,069h,04bh,008h,069h,087h	; 32d5  .....x..4...ZiK.i.
	defb 01eh,084h,0b4h,03ch,0b4h,04ah,0e1h,05ah,05ah,0a5h,0a5h,0e1h,0a5h,0c3h,02dh,0d2h,04bh,0a5h	; 32e7  ...<.J.ZZ.....-.K.
	defb 069h,0a5h,0a5h,04ah,0b4h,05ah,05ah,084h,078h,03ch,087h,04ah,0a5h,0c3h,069h,0a5h,05ah,096h	; 32f9  i..J.ZZ.x<.J..i.Z.
	defb 0f0h,02dh,034h,05ah,078h,086h,003h,0c3h,0a5h,02dh,000h,00ch,00eh,002h,000h,000h,04ah,000h	; 330b  .-4Zx....-......J.

; ----------------------------------------------------------------------
; DATOS dib_331d: Dibujo de 44 x 3 puntos (3 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x331d..0x3340  (35 bytes)
DATA_dib_331d:
	defb 003h,00bh	; 331d
	defb 000h,012h,009h,000h,001h,085h,000h,01ah,04bh,001h,085h	; 331f  ........K..
	defb 0b4h,001h,05ah,069h,012h,03ch,04bh,003h,0b4h,069h,025h	; 332a  ..Zi.<K..i%
	defb 0d2h,0a5h,016h,02dh,01eh,04bh,04ah,04bh,004h,001h,084h	; 3335  ...-.KJK...

; ----------------------------------------------------------------------
; DATOS dib_3340: Dibujo de 44 x 3 puntos (3 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3340..0x3363  (35 bytes)
DATA_dib_3340:
	defb 003h,00bh	; 3340
	defb 000h,016h,009h,001h,04bh,085h,016h,05ah,04bh,04bh,085h	; 3342  ....K..ZKK.
	defb 0b4h,016h,05ah,069h,025h,0b4h,04bh,003h,0b4h,069h,000h	; 334d  ..Zi%.K..i.
	defb 01eh,0a5h,000h,069h,01eh,000h,006h,04ah,000h,001h,084h	; 3358  ...i...J...

; ----------------------------------------------------------------------
; DATOS dib_3363: Dibujo de 64 x 12 puntos (12 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3363..0x3425  (194 bytes)
DATA_dib_3363:
	defb 00ch,010h	; 3363
	defb 040h,000h,080h,080h,080h,0f0h,0e0h,010h,0e0h,030h,080h,0f0h,0a0h,010h,0d0h,080h	; 3365  @........0......
	defb 0d0h,0f0h,0f0h,020h,0f0h,010h,0c0h,070h,070h,030h,0d0h,080h,0d0h,0b0h,0b0h,050h	; 3375  ... ...pp0.....P
	defb 030h,0b0h,0e0h,070h,0b0h,0f0h,0c0h,0d0h,0c0h,050h,0c0h,030h,0f0h,090h,070h,0f0h	; 3385  0..p.....P.0..p.
	defb 050h,0e0h,0d0h,070h,0c0h,0b0h,0e0h,050h,030h,0b0h,030h,0f0h,0c0h,0c0h,080h,0a0h	; 3395  P..p...P0.0.....
	defb 080h,050h,040h,020h,010h,030h,090h,070h,040h,000h,000h,000h,000h,000h,000h,000h	; 33a5  .P@ .0.p@.......
	defb 000h,000h,000h,0f0h,0c0h,0f0h,0f0h,0e0h,010h,0c0h,070h,090h,0e0h,0f0h,0e0h,0b0h	; 33b5  ..........p.....
	defb 050h,0f0h,0f0h,0f0h,020h,0e0h,050h,0c0h,0e0h,0a0h,060h,070h,0d0h,060h,0b0h,0f0h	; 33c5  P... .P...`p.`..
	defb 050h,0f0h,030h,0e0h,060h,070h,000h,050h,040h,0c0h,070h,0c0h,020h,0f0h,060h,070h	; 33d5  P.0.`p.P@.p. .`p
	defb 0e0h,0b0h,000h,030h,0c0h,010h,0f0h,000h,050h,070h,030h,030h,0e0h,060h,060h,030h	; 33e5  ...0....Pp00.``0
	defb 040h,070h,0c0h,000h,020h,0a0h,050h,090h,0e0h,0b0h,0e0h,010h,090h,0f0h,000h,000h	; 33f5  @p.. .P.........
	defb 000h,000h,000h,000h,000h,000h,000h,010h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 3405  ........`.......
	defb 0f0h,0f0h,0f0h,090h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,040h	; 3415  ....PPPPPPPPPPP@

; ----------------------------------------------------------------------
; DATOS dib_3425: Dibujo de 20 x 2 puntos (2 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3425..0x3431  (12 bytes)
DATA_dib_3425:
	defb 002h,005h	; 3425
	defb 001h,008h,012h,084h,016h	; 3427
	defb 086h,04bh,02dh,004h,002h	; 342c

; ----------------------------------------------------------------------
; DATOS dib_3431: Dibujo de 32 x 3 puntos (3 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3431..0x344b  (26 bytes)
DATA_dib_3431:
	defb 003h,008h	; 3431
	defb 000h,006h,000h,001h,069h,008h,012h,096h	; 3433  ....i...
	defb 084h,001h,0f0h,008h,016h,00fh,086h,069h	; 343b  .......i
	defb 000h,069h,069h,000h,069h,006h,000h,006h	; 3443  .ii.i...

; ----------------------------------------------------------------------
; DATOS dib_344b: Dibujo de 64 x 3 puntos (3 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x344b..0x347d  (50 bytes)
DATA_dib_344b:
	defb 003h,010h	; 344b
	defb 000h,000h,003h,000h,000h,034h,001h,000h,007h,012h,00eh,078h,001h,0e1h,0c3h,000h	; 344d  .....4.....x....
	defb 05ah,087h,000h,016h,00fh,000h,012h,0f0h,000h,003h,0e1h,000h,025h,04bh,003h,069h	; 345d  Z...........%K.i
	defb 007h,034h,0c2h,034h,04bh,04ah,003h,04bh,0c2h,000h,034h,084h,000h,003h,008h,000h	; 346d  .4.4KJ.K..4.....

; ----------------------------------------------------------------------
; DATOS dib_347d: Dibujo de 44 x 2 puntos (2 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x347d..0x3495  (24 bytes)
DATA_dib_347d:
	defb 002h,00bh	; 347d
	defb 000h,012h,000h,003h,001h,034h,012h,04bh,001h,078h,000h	; 347f  .....4.K.x.
	defb 02dh,007h,087h,078h,01ah,096h,009h,069h,000h,006h,000h	; 348a  -..x...i...

; ----------------------------------------------------------------------
; DATOS dib_3495: Dibujo de 20 x 2 puntos (2 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3495..0x34a1  (12 bytes)
DATA_dib_3495:
	defb 002h,005h	; 3495
	defb 016h,086h,04bh,02dh,0d2h	; 3497
	defb 0b4h,01eh,087h,001h,008h	; 349c

; ----------------------------------------------------------------------
; DATOS dib_34a1: Dibujo de 32 x 3 puntos (3 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x34a1..0x34bb  (26 bytes)
DATA_dib_34a1:
	defb 003h,008h	; 34a1
	defb 000h,006h,000h,004h,069h,002h,04ah,007h	; 34a3  ....i.J.
	defb 025h,0e1h,069h,078h,04bh,0f0h,02dh,005h	; 34ab  %.ixK.-.
	defb 0f0h,00ah,000h,069h,000h,000h,006h,000h	; 34b3  ...i....

; ----------------------------------------------------------------------
; DATOS dib_34bb: Dibujo de 64 x 3 puntos (3 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x34bb..0x34ed  (50 bytes)
DATA_dib_34bb:
	defb 003h,010h	; 34bb
	defb 000h,000h,001h,000h,001h,01ah,000h,012h,0b4h,000h,001h,02dh,003h,008h,01ah,034h	; 34bd  ...........-...4
	defb 085h,085h,078h,0d2h,01ah,0b4h,0e1h,003h,078h,0e1h,034h,0b4h,0e1h,078h,05ah,0c3h	; 34cd  ..x.....x.4..xZ.
	defb 0b4h,025h,0a5h,078h,003h,00bh,0b4h,000h,000h,05ah,000h,000h,025h,000h,000h,003h	; 34dd  .%.x.....Z..%...

; ----------------------------------------------------------------------
; DATOS dib_34ed: Dibujo de 44 x 2 puntos (2 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x34ed..0x3505  (24 bytes)
DATA_dib_34ed:
	defb 002h,00bh	; 34ed
	defb 000h,005h,000h,05ah,006h,01eh,069h,087h,0f0h,01eh,0b4h	; 34ef  ...Z..i....
	defb 03ch,069h,078h,006h,05ah,000h,025h,000h,012h,000h,001h	; 34fa  <ix.Z.%....

; ----------------------------------------------------------------------
; DATOS dib_3505: Dibujo de 12 x 1 puntos (1 filas de 3 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3505..0x350a  (5 bytes)
DATA_dib_3505:
	defb 001h,003h	; 3505
	defb 004h,04ah,004h	; 3507

; ----------------------------------------------------------------------
; DATOS dib_350a: Dibujo de 44 x 3 puntos (3 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x350a..0x352d  (35 bytes)
DATA_dib_350a:
	defb 003h,00bh	; 350a
	defb 000h,02dh,008h,001h,0a5h,084h,012h,00ah,04ah,025h,025h	; 350c  .-......J%%
	defb 025h,006h,05ah,00bh,061h,085h,0b4h,006h,05ah,00bh,025h	; 3517  %.Z.a...Z.%
	defb 025h,025h,012h,00ah,04ah,001h,0a5h,084h,000h,02dh,008h	; 3522  %%..J....-.

; ----------------------------------------------------------------------
; DATOS dib_352d: Dibujo de 88 x 8 puntos (8 filas de 22 bytes: mascara y
;   dibujo de 4 puntos)
;   0x352d..0x35df  (178 bytes)
DATA_dib_352d:
	defb 008h,016h	; 352d
	defb 000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,001h,084h,000h,000h,000h,000h,000h,000h,000h	; 352f  ......................
	defb 04ah,000h,000h,000h,000h,000h,000h,000h,069h,000h,000h,000h,000h,000h,000h,001h,078h,008h,000h,000h,000h,000h	; 3545  J.......i.......x.....
	defb 000h,012h,0f0h,084h,000h,000h,000h,000h,000h,001h,0f0h,086h,002h,000h,000h,000h,000h,000h,078h,02dh,025h,008h	; 355b  ..................x-%.
	defb 000h,000h,000h,00ch,034h,078h,012h,084h,000h,000h,001h,0c2h,034h,0a5h,001h,0c2h,000h,000h,000h,02dh,078h,0c2h	; 3571  ....4x......4......-x.
	defb 001h,0e1h,00fh,008h,000h,00fh,0f0h,084h,003h,01eh,0f0h,084h,001h,0f0h,0e1h,084h,034h,0a5h,04bh,008h,01eh,0f0h	; 3587  ................4.K...
	defb 0d2h,008h,069h,01eh,087h,00fh,0d2h,0d2h,069h,000h,0d2h,05ah,078h,0f0h,0e1h,0a5h,086h,000h,02dh,0e1h,0f0h,0c3h	; 359d  ..i.....i..Zx.....-...
	defb 0e1h,00fh,008h,000h,012h,04bh,00fh,0f0h,0c3h,04ah,000h,000h,001h,085h,05ah,00fh,01eh,084h,000h,000h,000h,009h	; 35b3  .....K...J....Z.......
	defb 0b4h,0f0h,0f0h,008h,000h,000h,000h,000h,05ah,078h,0c3h,000h,000h,000h,000h,000h,007h,00fh,00eh,000h,000h,000h	; 35c9  ........Zx............

; ----------------------------------------------------------------------
; DATOS dib_35df: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x35df..0x3621  (66 bytes)
DATA_dib_35df:
	defb 004h,010h	; 35df
	defb 000h,006h,000h,000h,000h,069h,008h,000h,001h,0d2h,087h,000h,001h,0b4h,05ah,008h	; 35e1  .....i........Z.
	defb 012h,02dh,0e1h,084h,012h,096h,096h,084h,025h,03ch,069h,0c2h,034h,02dh,0f0h,04ah	; 35f1  .-......%<i.4-.J
	defb 003h,025h,096h,04ah,034h,00bh,069h,00ch,003h,01ah,01eh,008h,001h,085h,069h,000h	; 3601  .%.J4.i.......i.
	defb 012h,00ch,006h,008h,001h,04ah,00bh,084h,000h,005h,0a5h,008h,000h,000h,00ah,000h	; 3611  .....J..........

; ----------------------------------------------------------------------
; DATOS dib_3621: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3621..0x3663  (66 bytes)
DATA_dib_3621:
	defb 004h,010h	; 3621
	defb 000h,005h,000h,000h,001h,05ah,00ah,000h,012h,00dh,025h,008h,001h,006h,003h,084h	; 3623  .....Z....%.....
	defb 000h,069h,01ah,008h,001h,087h,085h,00ch,003h,069h,00dh,0c2h,025h,096h,04ah,00ch	; 3633  .i.......i..%.J.
	defb 025h,0f0h,04bh,0c2h,034h,069h,0c3h,04ah,012h,096h,096h,084h,012h,078h,04bh,084h	; 3643  %.K.4i.J.....xK.
	defb 001h,0a5h,0d2h,008h,000h,01eh,0b4h,008h,000h,001h,069h,000h,000h,000h,006h,000h	; 3653  ..........i.....

; ----------------------------------------------------------------------
; DATOS dib_3663: Dibujo de 40 x 6 puntos (6 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3663..0x36a1  (62 bytes)
DATA_dib_3663:
	defb 006h,00ah	; 3663
	defb 000h,000h,000h,000h,007h,000h,000h,000h,000h,001h	; 3665  ..........
	defb 078h,008h,000h,000h,000h,012h,0c3h,00ch,000h,000h	; 366f  x.........
	defb 000h,025h,0b4h,04ah,000h,000h,000h,01eh,069h,0a5h	; 3679  .%.J....i.
	defb 008h,000h,00bh,0b4h,069h,0a5h,086h,00bh,0a5h,0d2h	; 3683  ....i.....
	defb 0b4h,00eh,02dh,0a5h,0b4h,069h,0c3h,04ah,002h,00ah	; 368d  ..-..i.J..
	defb 00bh,006h,078h,00ch,000h,000h,000h,000h,007h,000h	; 3697  ..x.......

; ----------------------------------------------------------------------
; DATOS dib_36a1: Dibujo de 4 x 1 puntos (1 filas de 1 bytes: mascara y dibujo
;   de 4 puntos)
;   0x36a1..0x36a4  (3 bytes)
DATA_dib_36a1:
	defb 001h,001h	; 36a1
	defb 000h	; 36a3

; ======================================================================
; CODIGO 0x36a4..0x4418  (3444 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL JUGADOR =====
; ----------------------------------------------------------------------
jugador_teclas:		; Arranque del jugador (tipo 0): segun lo pulsado elige movimiento de la lista 0x7E67 (sin disparo) o 0x7E80 (con disparo)
	res 3,(ix+001h)		;36a4   ; deja de estar en una secuencia
	ld a,(0a7a7h)		;36a8   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	or a			;36ab   ; nada pulsado: quieto
	jp z,jugador_quieto		;36ac   ; jugador_quieto: Quieto: sin impulso, dibujo 1 (derecha) o 7 (izquierda)
	bit 4,a		;36af   ; bit 4: disparo
	jp nz,jugador_con_disparo		;36b1   ; jugador_con_disparo: Con el disparo pulsado: lista 0x7E80 (direccion -> rutina de disparo)
	bit 5,a		;36b4   ; bit 5: ENTER, el arma especial
	jp nz,jugador_especial		;36b6   ; jugador_especial: ENTER: el arma especial (estado 9) con el dibujo de 0x7EE9 segun el la
	res 4,a		;36b9   ; la direccion sola
	ld iy,07e67h		;36bb   ; lista sin disparo
	jp busca_en_lista		;36bf   ; busca_en_lista: Busca A en la lista IY (clave, direccion; 0xFF acaba) y salta a su rut
jugador_con_disparo:		; Con el disparo pulsado: lista 0x7E80 (direccion -> rutina de disparo)
	res 4,a		;36c2
	ld iy,07e80h		;36c4
	jp busca_en_lista		;36c8   ; busca_en_lista: Busca A en la lista IY (clave, direccion; 0xFF acaba) y salta a su rut
busca_en_lista:		; Busca A en la lista IY (clave, direccion; 0xFF acaba) y salta a su rutina
	ld e,a			;36cb
L_36CC:
	ld a,(iy+000h)		;36cc
	cp 0ffh		;36cf
	ret z			;36d1
	cp e			;36d2   ; encontrada
	jr z,salta_lista		;36d3
	inc iy		;36d5   ; 3 bytes por entrada
	inc iy		;36d7
	inc iy		;36d9
	jr L_36CC		;36db
salta_lista:		; Salta a la direccion de la entrada IY
	ld l,(iy+001h)		;36dd
	ld h,(iy+002h)		;36e0
	jp (hl)			;36e3
jugador_derecha:		; Derecha: mira a la derecha y anda con la animacion 0x7E9C; sin suelo cae (estado 3), con suelo coge impulso
	res 2,(ix+001h)		;36e4   ; mira a la derecha
	ld iy,07e9ch		;36e8
	call anda		;36ec   ; el paso de la animacion
	ret nc			;36ef
	call choca_suelo		;36f0   ; cae o pisa
	bit 6,(ix+001h)		;36f3   ; sin suelo debajo: cae
	jr nz,jugador_pisa		;36f7
	ld (ix+002h),003h		;36f9   ; estado 3: cayendo
	ret			;36fd
jugador_pisa:		; Con suelo debajo: mas impulso para el salto y mira si el bloque es mortal
	call mas_impulso		;36fe   ; mas_impulso: Sube el impulso del salto (0xA7DD) de 2 en 2 hasta 8
	jp bloque_mortal		;3701   ; bloque_mortal: Si el bloque que pisa (0xA7BB) es mortal (tipo 1): sonido, estado A (g
jugador_izquierda:		; Izquierda: mira a la izquierda y anda con la animacion 0x7EA1; sin suelo cae (estado 4)
	set 2,(ix+001h)		;3704   ; mira a la izquierda
	ld iy,07ea1h		;3708
	call anda		;370c   ; anda: Anima con IY y se mueve (dy, dx de la animacion); choques de lado si s
	ret nc			;370f
	call choca_suelo		;3710   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	bit 6,(ix+001h)		;3713   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,jugador_pisa		;3717
	ld (ix+002h),004h		;3719   ; estado 4: cayendo
	ret			;371d
jugador_cae_salto:		; Salto de la animacion IY: un paso y, al tocar suelo, quieto (estado 0)
	jr jugador_cae		;371e
jugador_cae:		; Un paso de la animacion IY; al tocar suelo, quieto y mira el bloque que pisa
	call anda		;3720   ; anda: Anima con IY y se mueve (dy, dx de la animacion); choques de lado si s
	call choca_suelo		;3723   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	bit 6,(ix+001h)		;3726   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret z			;372a
	ld (ix+002h),000h		;372b   ; al tocar suelo: estado 0
	call jugador_quieto		;372f   ; jugador_quieto: Quieto: sin impulso, dibujo 1 (derecha) o 7 (izquierda)
	jp bloque_mortal		;3732   ; bloque_mortal: Si el bloque que pisa (0xA7BB) es mortal (tipo 1): sonido, estado A (g
mas_impulso:		; Sube el impulso del salto (0xA7DD) de 2 en 2 hasta 8
	ld a,(0a7ddh)		;3735   ; 0xA7DD el impulso del salto (0-8)
	cp 008h		;3738
	ret z			;373a
	add a,002h		;373b
	ld (0a7ddh),a		;373d   ; 0xA7DD el impulso del salto (0-8)
	ret			;3740
jugador_arriba:		; Arriba: salta; con impulso (0xA7DD) estado 1, si no estado 2
	ld a,(0a7ddh)		;3741   ; 0xA7DD el impulso del salto (0-8)
	or a			;3744
	jr z,jugador_salto_corto		;3745
	ld (ix+002h),001h		;3747   ; ficha +0x02 el estado
	ret			;374b
jugador_salta:		; Estado del salto: dispara si se pulsa y sube con el impulso (0xA7DD) por la animacion IY
	call dispara_saltando		;374c   ; dispara_saltando: En el salto, con disparo: tira hacia donde mira con el dibujo que teng
	ld a,(0a7a7h)		;374f   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 4,a		;3752
	jr z,L_375A		;3754
	ld iy,07eb1h		;3756   ; con disparo, otra animacion (0x7EB1)
L_375A:
	ld a,(0a7ddh)		;375a   ; la altura del salto
	ld c,a			;375d
	call salto		;375e   ; salto: Salto de C pasos: sube con dy de la animacion y baja despues; Cy al pi
	jr nc,jugador_se_agarra		;3761
L_3763:
	ld (ix+002h),000h		;3763   ; acaba el salto: quieto
	call jugador_quieto		;3767   ; jugador_quieto: Quieto: sin impulso, dibujo 1 (derecha) o 7 (izquierda)
	bit 6,(ix+001h)		;376a   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret z			;376e
	jp bloque_mortal		;376f   ; bloque_mortal: Si el bloque que pisa (0xA7BB) es mortal (tipo 1): sonido, estado A (g
jugador_salto_corto:		; Estado 2: el salto sin impulso
	ld (ix+002h),002h		;3772   ; ficha +0x02 el estado
	ret			;3776
jugador_salta_2:		; Salto de 6 pasos (animacion IY)
	call dispara_saltando		;3777   ; dispara_saltando: En el salto, con disparo: tira hacia donde mira con el dibujo que teng
	ld c,006h		;377a
	call salto		;377c   ; salto: Salto de C pasos: sube con dy de la animacion y baja despues; Cy al pi
	jr nc,jugador_se_agarra		;377f
	jr L_3763		;3781
jugador_se_agarra:		; Si choca de lado con un bloque y esta casi a su altura, se cuelga del borde (estado 8)
	bit 5,(ix+001h)		;3783   ; choques de lado (bits 5 y 4)
	jr nz,L_378E		;3787
	bit 4,(ix+001h)		;3789   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret z			;378d
L_378E:
	ld iy,(0a7bfh)		;378e   ; el bloque del choque (0xA7BF)
	ld a,(ix+00bh)		;3792   ; ficha +0x0B la Y
	sub (iy+004h)		;3795
	jr nc,L_379C		;3798
	neg		;379a
L_379C:
	cp 003h		;379c   ; a menos de 3 puntos del borde
	ret nc			;379e
	res 3,(ix+001h)		;379f   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	xor a			;37a3
	ld (0a7ddh),a		;37a4   ; 0xA7DD el impulso del salto (0-8)
	ld (ix+004h),a		;37a7   ; ficha +0x04 cuenta
	ld (ix+002h),008h		;37aa   ; colgado: estado 8, con la Y del borde
	ld a,(iy+004h)		;37ae
	ld (ix+005h),a		;37b1   ; ficha +0x05 cuenta o limite
	ld (ix+00bh),a		;37b4   ; ficha +0x0B la Y
	ret			;37b7
jugador_sube_borde:		; Estado 6: sube al borde en tres pasos (16 arriba y luego encima)
	call anda		;37b8   ; anda: Anima con IY y se mueve (dy, dx de la animacion); choques de lado si s
	ret nc			;37bb
	or a			;37bc
	jr nz,jugador_fin_borde		;37bd
	ld a,(ix+004h)		;37bf   ; cuenta de pasos
	inc a			;37c2
	ld (ix+004h),a		;37c3   ; ficha +0x04 cuenta
	cp 003h		;37c6
	jr z,L_37D6		;37c8
	cp 002h		;37ca
	ret nz			;37cc
	ld a,(ix+00bh)		;37cd   ; ficha +0x0B la Y
	add a,0f0h		;37d0   ; paso 2: 16 puntos arriba
	ld (ix+00bh),a		;37d2   ; ficha +0x0B la Y
	ret			;37d5
L_37D6:
	call tamano_objeto		;37d6   ; paso 3: encima del bloque y un punto hacia dentro
	ld de,(0a7b9h)		;37d9   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	ld a,(ix+005h)		;37dd   ; ficha +0x05 cuenta o limite
	sub e			;37e0
	ld (ix+00bh),a		;37e1   ; ficha +0x0B la Y
	ld de,00001h		;37e4
	bit 2,(ix+001h)		;37e7   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_37F0		;37eb
	ld de,0ffffh		;37ed
L_37F0:
	ld l,(ix+00ch)		;37f0   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;37f3   ; ficha +0x0D la X (alta)
	add hl,de			;37f6
	ld (ix+00ch),l		;37f7   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;37fa   ; ficha +0x0D la X (alta)
	ret			;37fd
jugador_fin_borde:		; Acaba la subida: dibujo A y quieto
	ld (ix+009h),a		;37fe   ; ficha +0x09 el dibujo
	ld (ix+002h),000h		;3801   ; ficha +0x02 el estado
	ret			;3805
jugador_agacha:		; Abajo: se agacha (estado 5): 0x12 puntos mas abajo y la caja de choque de 0x0E de alto
	ld (ix+002h),005h		;3806   ; ficha +0x02 el estado
	ld a,(ix+00bh)		;380a   ; ficha +0x0B la Y
	add a,012h		;380d   ; la Y baja 0x12
	ld (ix+00bh),a		;380f   ; ficha +0x0B la Y
	ld a,00eh		;3812   ; el alto del jugador: 0x0E
	ld (07c3bh),a		;3814   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
	ret			;3817
jugador_agachado:		; Estado 5: agachado; al soltar abajo se levanta, con izquierda o derecha anda agachado
	bit 7,(ix+006h)		;3818   ; ficha +0x06 dato del objeto
	jr nz,L_3829		;381c   ; la primera vez, el dibujo
	call anima_o_sale		;381e   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	ld (ix+009h),a		;3821   ; ficha +0x09 el dibujo
	ld (ix+006h),0ffh		;3824   ; ficha +0x06 dato del objeto
	ret			;3828
L_3829:
	ld a,(0a7a7h)		;3829   ; sigue pulsado abajo?
	bit 1,a		;382c
	jr nz,agachado_derecha		;382e
	call jugador_quieto		;3830   ; jugador_quieto: Quieto: sin impulso, dibujo 1 (derecha) o 7 (izquierda)
	xor a			;3833
jugador_levanta:		; Se levanta: estado A, el alto 0x20 y la Y 0x12 mas arriba
	ld (ix+006h),000h		;3834   ; ficha +0x06 dato del objeto
	ld (ix+002h),a		;3838   ; ficha +0x02 el estado
	ld a,020h		;383b   ; el alto del jugador otra vez 0x20
	ld (07c3bh),a		;383d   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
	ld a,(ix+00bh)		;3840   ; ficha +0x0B la Y
	sub 012h		;3843
	ld (ix+00bh),a		;3845   ; ficha +0x0B la Y
	ret			;3848
agachado_derecha:		; Agachado y derecha: anda agachado con la animacion 0x7F3B
	bit 3,a		;3849
	jr z,agachado_izquierda		;384b
	res 2,(ix+001h)		;384d   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld iy,07f3bh		;3851
	call anda		;3855   ; anda: Anima con IY y se mueve (dy, dx de la animacion); choques de lado si s
	ret nc			;3858
	call choca_suelo		;3859   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	bit 6,(ix+001h)		;385c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,003h		;3860
	jr z,jugador_levanta		;3862
	jp bloque_mortal		;3864   ; bloque_mortal: Si el bloque que pisa (0xA7BB) es mortal (tipo 1): sonido, estado A (g
agachado_izquierda:		; Agachado e izquierda: anda agachado con la animacion 0x7F40
	bit 2,a		;3867
	ret z			;3869
	set 2,(ix+001h)		;386a   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld iy,07f40h		;386e
	call anda		;3872   ; anda: Anima con IY y se mueve (dy, dx de la animacion); choques de lado si s
	ret nc			;3875
	call choca_suelo		;3876   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	bit 6,(ix+001h)		;3879   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,004h		;387d
	jr z,jugador_levanta		;387f
	jp bloque_mortal		;3881   ; bloque_mortal: Si el bloque que pisa (0xA7BB) es mortal (tipo 1): sonido, estado A (g
jugador_colgado:		; Estado 8: colgado del borde; arriba sube (estado 6), abajo se suelta (estado 3)
	call anima_lado		;3884   ; anima_lado: Anima con la animacion del lado al que mira
	ld a,(0a7a7h)		;3887   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 0,a		;388a
	jr z,L_3893		;388c
	ld (ix+002h),006h		;388e   ; ficha +0x02 el estado
	ret			;3892
L_3893:
	bit 1,a		;3893
	ret z			;3895
	ld (ix+002h),003h		;3896   ; ficha +0x02 el estado
	ret			;389a
jugador_especial:		; ENTER: el arma especial (estado 9) con el dibujo de 0x7EE9 segun el lado
	ld iy,07ee9h		;389b
	ld a,(iy+001h)		;389f
	bit 2,(ix+001h)		;38a2   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_38AB		;38a6
	ld a,(iy+003h)		;38a8
L_38AB:
	ld (ix+009h),a		;38ab   ; ficha +0x09 el dibujo
	ld (ix+002h),009h		;38ae   ; ficha +0x02 el estado
	ld (ix+004h),000h		;38b2   ; ficha +0x04 cuenta
	ret			;38b6
jugador_lanza:		; Estado 9: al soltar ENTER lanza el arma (efecto 0xA477) en su momento de la animacion
	bit 7,(ix+004h)		;38b7   ; ficha +0x04 cuenta
	jr nz,L_38CD		;38bb   ; la primera vez, espera a soltar ENTER
	ld a,(0a7a7h)		;38bd   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 5,a		;38c0
	ret nz			;38c2
	ld (ix+004h),0ffh		;38c3   ; ficha +0x04 cuenta
	ld hl,0a477h		;38c7
	call efecto		;38ca   ; efecto: Toca el guion HL en el primer canal libre
L_38CD:
	call anima_lado		;38cd   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;38d0
	or a			;38d1
	jr z,L_38E0		;38d2
	ld (ix+009h),a		;38d4   ; ficha +0x09 el dibujo
	ld (ix+002h),000h		;38d7   ; ficha +0x02 el estado
	ld (ix+004h),000h		;38db   ; ficha +0x04 cuenta
	ret			;38df
L_38E0:
	ld a,(iy+001h)		;38e0   ; el dibujo en el que sale el arma (lado izquierdo o derecho)
	ld hl,07f45h		;38e3
	bit 2,(ix+001h)		;38e6   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_38F2		;38ea
	ld hl,07f4bh		;38ec
	ld a,(iy+003h)		;38ef
L_38F2:
	add a,002h		;38f2   ; en ese dibujo, el objeto en una ficha libre de 0xA9FD (8)
	cp (ix+009h)		;38f4   ; ficha +0x09 el dibujo
	ret nz			;38f7
	ld iy,0a9fdh		;38f8   ; 0xA9FD las 8 fichas de los tiros del jugador
	ld b,008h		;38fc
	jp dispara_objeto		;38fe   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
jugador_espera:		; Espera (ix+4) cuadros y pasa al estado guardado en (ix+6)
	call anima_o_sale		;3901   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	dec (ix+004h)		;3904   ; ficha +0x04 cuenta
	ret nz			;3907
	ld a,(ix+006h)		;3908   ; ficha +0x06 dato del objeto
	ld (ix+002h),a		;390b   ; ficha +0x02 el estado
	ret			;390e
jugador_golpe:		; Golpeado: cae con la animacion IY; al tocar suelo espera 1 cuadro y pasa al estado C
	call mueve_tramos		;390f   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;3912
	ld (ix+004h),001h		;3913   ; ficha +0x04 cuenta
	ld (ix+006h),00ch		;3917   ; ficha +0x06 dato del objeto
	ld (ix+002h),00ah		;391b   ; ficha +0x02 el estado
	ret			;391f
jugador_muere_al_caer:		; Cae con la animacion IY y, al acabar, pierde una vida
	call mueve_tramos		;3920   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;3923
	jp pierde_vida		;3924   ; pierde_vida: Pierde una vida (0xA7AC; sin vidas, fin de partida) y reaparece en el
jugador_cae_vacio:		; Cae hasta salir por abajo (Y = 0x8C): estado E
	call mueve		;3927   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	ld a,(ix+00bh)		;392a   ; ficha +0x0B la Y
	cp 08ch		;392d
	ret c			;392f
	ld (ix+002h),00eh		;3930   ; ficha +0x02 el estado
	ld (ix+005h),000h		;3934   ; ficha +0x05 cuenta o limite
	ld (ix+004h),000h		;3938   ; ficha +0x04 cuenta
	ret			;393c
jugador_muere_vacio:		; Ultima caida: al acabar la animacion, pierde una vida
	res 5,(ix+000h)		;393d   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call mueve_tramos		;3941   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;3944
	jp pierde_vida		;3945   ; pierde_vida: Pierde una vida (0xA7AC; sin vidas, fin de partida) y reaparece en el
dispara_quieto:		; Disparo sin direccion: hacia donde mira
	bit 2,(ix+001h)		;3948   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,dispara_izquierda		;394c
dispara_derecha:		; Disparo a la derecha (dibujo 0x0C, tiro 0)
	res 2,(ix+001h)		;394e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,00ch		;3952
	ld c,000h		;3954
	jr dispara		;3956
dispara_izquierda:		; Disparo a la izquierda (dibujo 0x0D, tiro 1)
	set 2,(ix+001h)		;3958   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,00dh		;395c
	ld c,001h		;395e
	jr dispara		;3960
dispara_arriba:		; Disparo arriba: arriba-derecha o arriba-izquierda segun hacia donde mira
	bit 2,(ix+001h)		;3962   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,dispara_arriba_izq		;3966
dispara_arriba_der:		; Disparo arriba-derecha (dibujo 0x0E, tiro 2)
	res 2,(ix+001h)		;3968   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,00eh		;396c
	ld c,002h		;396e
	jr dispara		;3970
dispara_arriba_izq:		; Disparo arriba-izquierda (dibujo 0x0F, tiro 3)
	set 2,(ix+001h)		;3972   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,00fh		;3976
	ld c,003h		;3978
	jr dispara		;397a
dispara_abajo:		; Disparo abajo: abajo-derecha o abajo-izquierda segun hacia donde mira
	bit 2,(ix+001h)		;397c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,dispara_abajo_izq		;3980
dispara_abajo_der:		; Disparo abajo-derecha (dibujo 0x10, tiro 4)
	res 2,(ix+001h)		;3982   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,010h		;3986
	ld c,004h		;3988
	jr dispara		;398a
dispara_abajo_izq:		; Disparo abajo-izquierda (dibujo 0x11, tiro 5)
	set 2,(ix+001h)		;398c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,011h		;3990
	ld c,005h		;3992
	jr dispara		;3994
dispara_saltando:		; En el salto, con disparo: tira hacia donde mira con el dibujo que tenga
	ld a,(0a7a7h)		;3996   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 4,a		;3999
	ret z			;399b
	push iy		;399c
	ld a,(ix+009h)		;399e   ; ficha +0x09 el dibujo
	ld c,000h		;39a1
	bit 2,(ix+001h)		;39a3   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_39AA		;39a7
	inc c			;39a9
L_39AA:
	call dispara		;39aa   ; dispara: El tiro C con el dibujo A: con el mismo dibujo, uno cada 5 cuadros; en
	pop iy		;39ad
	ret			;39af
dispara:		; El tiro C con el dibujo A: con el mismo dibujo, uno cada 5 cuadros; en una ficha libre de 0xA9FD (8 tiros)
	ld de,(0a7deh)		;39b0   ; 0xA7DE: el ultimo dibujo y su cuenta
	cp e			;39b4
	jr nz,L_39BD		;39b5
	dec d			;39b7
	ld (0a7deh),de		;39b8   ; 0xA7DE disparo: el ultimo dibujo y su cuenta
	ret nz			;39bc
L_39BD:
	ld d,005h		;39bd   ; 5 cuadros hasta el siguiente con el mismo dibujo
	ld e,a			;39bf
	ld (0a7deh),de		;39c0   ; 0xA7DE disparo: el ultimo dibujo y su cuenta
	ld (ix+009h),a		;39c4   ; ficha +0x09 el dibujo
	ld b,008h		;39c7
	ld iy,0a9fdh		;39c9   ; las 8 fichas de los tiros
	ld de,00010h		;39cd
L_39D0:
	bit 7,(iy+000h)		;39d0
	jr z,L_39DB		;39d4
	add iy,de		;39d6
	djnz L_39D0		;39d8
	ret			;39da
L_39DB:
	ld a,c			;39db   ; el tiro: 6 bytes de la tabla de 0x7F5B
	ld de,00006h		;39dc
	call multiplica		;39df   ; multiplica: HL = A * DE
	ld de,07f5bh		;39e2
	add hl,de			;39e5
	call crea_desde		;39e6   ; crea_desde: Crea en la ficha IY un objeto con los 6 bytes de HL (dy, dx, vy, vx, t
	ld hl,0a74dh		;39e9   ; y el sonido
	jp efecto		;39ec   ; efecto: Toca el guion HL en el primer canal libre
jugador_tocado:		; Estado de los golpes: sin suelo, retrocede con la animacion IY; con suelo, pierde una vida
	bit 6,(ix+001h)		;39ef   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,jugador_tocado_suelo		;39f3
	ld (ix+007h),000h		;39f5   ; ficha +0x07 dx
	ld a,(iy+001h)		;39f9
	ld (ix+009h),a		;39fc   ; ficha +0x09 el dibujo
	ld (ix+008h),003h		;39ff   ; ficha +0x08 dy
	call mueve		;3a03   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call choca_suelo		;3a06   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	bit 6,(ix+001h)		;3a09   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret z			;3a0d
	ld hl,0a791h		;3a0e   ; con suelo debajo: el sonido 0xA791
	jp efecto		;3a11   ; efecto: Toca el guion HL en el primer canal libre
jugador_tocado_suelo:		; Tocado en el suelo: el dibujo y pierde una vida
	call anima_o_sale		;3a14   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	ld (ix+009h),a		;3a17   ; ficha +0x09 el dibujo
pierde_vida:		; Pierde una vida (0xA7AC; sin vidas, fin de partida) y reaparece en el ultimo punto de control
	ld (ix+002h),000h		;3a1a   ; ficha +0x02 el estado
	ld (ix+006h),000h		;3a1e   ; ficha +0x06 dato del objeto
	ld (ix+001h),040h		;3a22   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,(0a7ceh)		;3a26   ; sin vidas: fin de partida
	or a			;3a29
	jp z,fin_de_partida		;3a2a   ; fin_de_partida: Sin vidas: sin punto de control, partida nueva; con el, cuenta de 9 a
	ld de,(0a7ach)		;3a2d   ; menos 0xA7AC vidas (1; 0 con el truco CHARLY)
	sub e			;3a31
	ld (0a7ceh),a		;3a32   ; 0xA7CE las vidas
	call dibuja_vidas		;3a35   ; dibuja_vidas: Las vidas (0xA7CE) en el marcador, en dos cifras
	jr reaparece		;3a38
reaparece:		; El jugador en el punto de control de su X (tabla de 0x7C1B, 5 bytes: X, Y, bandas, punto), el fondo redibujado
	xor a			;3a3a   ; el choque vuelve a matar (se quita el truco EGOS)
	ld (0a7a9h),a		;3a3b   ; 0xA7A9 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	ld a,0ffh		;3a3e   ; 0xA7AA = 0xFF: corta el bucle de objetos de este cuadro
	ld (0a7aah),a		;3a40   ; 0xA7AA corte del bucle de objetos (0xFF al reaparecer)
	ld iy,07c16h		;3a43   ; la tabla de puntos de control, menos una entrada
L_3A47:
	ld l,(ix+00ch)		;3a47   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;3a4a   ; ficha +0x0D la X (alta)
L_3A4D:
	ld de,00005h		;3a4d   ; la siguiente entrada (5 bytes)
	add iy,de		;3a50
	ld e,(iy+000h)		;3a52   ; su X
	ld d,(iy+001h)		;3a55
	push hl			;3a58
	or a			;3a59
	sbc hl,de		;3a5a   ; el jugador esta antes de ella?
	pop hl			;3a5c
	jr c,L_3A4D		;3a5d
	ld e,(iy+005h)		;3a5f   ; la X de la siguiente
	ld d,(iy+006h)		;3a62
	sbc hl,de		;3a65   ; y despues de esta?
	jr nc,L_3A47		;3a67   ; el desplazamiento del fondo del punto
	ld l,(iy+000h)		;3a69   ; el fondo empieza en la X del punto
	ld h,(iy+001h)		;3a6c
	ld (0a7ebh),hl		;3a6f   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld a,(iy+003h)		;3a72
	ld (0a7f7h),a		;3a75   ; las bandas que se pueden mover
	ld a,(iy+004h)		;3a78
	ld (0a7abh),a		;3a7b   ; el punto de control
	ld de,00014h		;3a7e   ; el jugador, 0x14 mas alla del borde izquierdo
	add hl,de			;3a81
	ld (ix+00ch),l		;3a82   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;3a85   ; ficha +0x0D la X (alta)
	ld de,(07c3bh)		;3a88   ; la Y del punto menos el alto del jugador
	ld a,(iy+002h)		;3a8c   ; la Y del punto
	sub e			;3a8f
	ld (ix+00bh),a		;3a90   ; ficha +0x0B la Y
	xor a			;3a93   ; el fondo quieto, sin rectangulos sucios ni media columna
	ld (0a7f8h),a		;3a94   ; 0xA7F8 medias columnas que se ha movido el fondo
	ld (09f40h),a		;3a97   ; 0x9F40 rectangulos sucios del cuadro
	ld (0a7b5h),a		;3a9a   ; 0xA7B5 media columna del pintado del fondo
	push ix		;3a9d
	call llena_tira		;3a9f   ; el fondo y la pantalla otra vez
	call pinta_fondo		;3aa2   ; pinta_fondo: Pinta el fondo entero: la tira de 0xC501 (16 filas de 32 caracteres) e
	call vuelca_zona		;3aa5   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	pop ix		;3aa8
jugador_quieto:		; Quieto: sin impulso, dibujo 1 (derecha) o 7 (izquierda)
	xor a			;3aaa
	ld (0a7ddh),a		;3aab   ; 0xA7DD el impulso del salto (0-8)
	ld a,007h		;3aae
	bit 2,(ix+001h)		;3ab0   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_3AB8		;3ab4
	ld a,001h		;3ab6
L_3AB8:
	ld (ix+009h),a		;3ab8   ; ficha +0x09 el dibujo
	ret			;3abb
bloque_mortal:		; Si el bloque que pisa (0xA7BB) es mortal (tipo 1): sonido, estado A (golpeado) y 3 cuadros
	ld iy,(0a7bbh)		;3abc   ; 0xA7BB el bloque que pisa
	ld a,(iy+006h)		;3ac0
	and 00fh		;3ac3   ; el tipo del bloque (bits 0-3)
	cp 001h		;3ac5
	ret nz			;3ac7
	ld hl,0a441h		;3ac8
	call efecto		;3acb   ; efecto: Toca el guion HL en el primer canal libre
	call mata_jugador		;3ace   ; mata_jugador: Mata al jugador (estado 7) salvo que ya este tocado (0xA7A9 = 0xFF; el
	ld (ix+002h),00ah		;3ad1   ; ficha +0x02 el estado
	ld (ix+006h),00bh		;3ad5   ; golpeado (A) y luego estado B
	ld (ix+004h),003h		;3ad9   ; ficha +0x04 cuenta
	set 1,(ix+001h)		;3add   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,(iy+004h)		;3ae1
	sub 00ah		;3ae4
	ld (ix+00bh),a		;3ae6   ; ficha +0x0B la Y
	ret			;3ae9
jugador_cada_cuadro:		; Cada cuadro del jugador: por debajo de Y 0x78 (y no en caida) se cae al vacio (estado D)
	ld a,(ix+002h)		;3aea   ; ficha +0x02 el estado
	cp 00dh		;3aed
	ret z			;3aef
	cp 00eh		;3af0   ; ya cayendo
	ret z			;3af2
	ld a,(ix+00bh)		;3af3   ; ficha +0x0B la Y
	cp 078h		;3af6   ; Y >= 0x78 y positiva
	ret c			;3af8
	bit 7,(ix+00bh)		;3af9   ; ficha +0x0B la Y
	ret nz			;3afd
	bit 7,(ix+008h)		;3afe   ; ficha +0x08 dy
	jr z,L_3B08		;3b02
	ld (ix+008h),001h		;3b04   ; ficha +0x08 dy
L_3B08:
	ld (ix+007h),000h		;3b08   ; estado D: al vacio
	ld (ix+002h),00dh		;3b0c   ; ficha +0x02 el estado
	set 1,(ix+001h)		;3b10   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret			;3b14
arranque_tipo_2:		; Arranque del tipo 2: se mueve con su animacion hasta chocar y entonces anima 0x7F7F y se borra
	bit 3,(ix+001h)		;3b15   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_3B2E		;3b19
	set 1,(ix+000h)		;3b1b   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call mueve		;3b1f   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call mueve_choca_y		;3b22   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;3b25   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;3b28   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;3b2b
	ret z			;3b2d
L_3B2E:
	set 3,(ix+001h)		;3b2e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld iy,07f7fh		;3b32
	call anima_o_sale		;3b36   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	set 2,(ix+000h)		;3b39   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;3b3d

; ----------------------------------------------------------------------
; ===== EL CUADRO DEL JUEGO: OBJETOS, FONDO Y PINTADO =====
; ----------------------------------------------------------------------
cuadro_presentacion:		; Un cuadro de la presentacion: objetos, borra el rectangulo de 0xA86F y pinta los objetos
	call objetos		;3b3e   ; objetos: El manejador de cada objeto en uso, de 0xA87D a la marca 0xFF
	call borra_rectangulo		;3b41   ; borra_rectangulo: Borra en el bufer el rectangulo de 0xA86F (fila, columna) y 0xA871 (al
	jp pinta_objetos		;3b44   ; pinta_objetos: Pinta los objetos de atras adelante (0xAB4D hacia abajo): borra los ma
borra_rectangulo:		; Borra en el bufer el rectangulo de 0xA86F (fila, columna) y 0xA871 (alto, ancho)
	ld bc,(0a86fh)		;3b47   ; 0xA86F rectangulo a borrar: fila y columna
	call direccion_bufer		;3b4b   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	ex de,hl			;3b4e
	ld bc,(0a871h)		;3b4f   ; 0xA871 rectangulo a borrar: alto y ancho
	xor a			;3b53
	ld (09f40h),a		;3b54   ; 0x9F40 rectangulos sucios del cuadro
	jp rellena_bufer		;3b57   ; rellena_bufer: Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
cuadro_juego:		; Un cuadro: objetos, desplazamiento del fondo, restaurar fondo, pintar objetos, decorados, visor y volcar
	call objetos		;3b5a   ; el manejador de cada objeto
	call sigue_al_jugador		;3b5d   ; el fondo sigue al jugador
	call restaura_fondo		;3b60   ; el fondo de donde estaban los objetos
	call pinta_objetos		;3b63   ; los objetos encima
	call decorados		;3b66   ; los decorados fijos (0x6FAB)
	call entran_objetos		;3b69   ; los objetos que entran por los lados
	call pinta_visor		;3b6c   ; el visor del marcador
	jp vuelca_zona		;3b6f   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
sigue_al_jugador:		; El fondo sigue al jugador: lo mantiene a 0x14 del borde izquierdo, salvo en los topes (0xA7F7)
	ld hl,(0a889h)		;3b72   ; X del jugador menos el desplazamiento menos 0x14
	ld de,(0a7ebh)		;3b75   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	or a			;3b79
	sbc hl,de		;3b7a
	ld de,00014h		;3b7c
	sbc hl,de		;3b7f
	jp z,fondo_quieto		;3b81   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA7F8 = 0)
	jr c,fondo_atras		;3b84
	ld a,(0a7f7h)		;3b86   ; se va a la derecha: si se puede, el fondo avanza esa diferencia
	bit 3,a		;3b89
	jp nz,fondo_quieto		;3b8b   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA7F8 = 0)
	ld a,l			;3b8e
	ld (0a7efh),a		;3b8f   ; 0xA7EF lo que avanza el fondo en el cuadro
	xor a			;3b92
	set 5,a		;3b93
	ld (0a7f7h),a		;3b95   ; 0xA7F7 topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	jp fondo_avanza		;3b98   ; fondo_avanza: El fondo avanza 0xA7EF medias columnas: corre el bufer y mete las colu
fondo_atras:		; Se va a la izquierda: si se puede, el fondo retrocede
	ld a,(0a7f7h)		;3b9b   ; 0xA7F7 topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	bit 2,a		;3b9e
	jp nz,fondo_quieto		;3ba0   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA7F8 = 0)
	ld a,l			;3ba3
	neg		;3ba4
	ld (0a7efh),a		;3ba6   ; 0xA7EF lo que avanza el fondo en el cuadro
	xor a			;3ba9
	set 4,a		;3baa
	ld (0a7f7h),a		;3bac   ; 0xA7F7 topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	jp fondo_retrocede		;3baf   ; fondo_retrocede: El fondo retrocede: corre el bufer a la derecha y mete columnas por la
restaura_fondo:		; Repinta el fondo en los rectangulos sucios del cuadro anterior (0x9F40: cuantos, y 4 bytes cada uno)
	ld iy,09f40h		;3bb2   ; 0x9F40 rectangulos sucios del cuadro
	ld a,(iy+000h)		;3bb6
	or a			;3bb9
	ret z			;3bba
	inc iy		;3bbb
	ld b,a			;3bbd
L_3BBE:
	push bc			;3bbe
	push iy		;3bbf
	call restaura_uno		;3bc1   ; restaura_uno: Repinta el fondo de un rectangulo, corrido lo que haya avanzado el fon
	pop iy		;3bc4
	ld bc,00004h		;3bc6
	add iy,bc		;3bc9
	pop bc			;3bcb
	djnz L_3BBE		;3bcc
	xor a			;3bce
	ld (09f40h),a		;3bcf   ; 0x9F40 rectangulos sucios del cuadro
	ret			;3bd2
restaura_uno:		; Repinta el fondo de un rectangulo, corrido lo que haya avanzado el fondo (0xA7F8)
	ld a,(0a7f8h)		;3bd3   ; 0xA7F8 medias columnas que se ha movido el fondo
restaura_corrido:		; Repinta el fondo del rectangulo IY corrido A columnas
	ld e,(iy+001h)		;3bd6   ; la columna del rectangulo
	bit 7,a		;3bd9   ; el fondo avanza o retrocede
	jr nz,restaura_atras		;3bdb
	add a,e			;3bdd   ; la columna corrida
	ld c,a			;3bde   ; fuera de la zona
	cp 040h		;3bdf
	ret nc			;3be1   ; lo que se sale por la derecha
	add a,(iy+003h)		;3be2
	sub 040h		;3be5
	jr z,restaura_trozo		;3be7
	jr c,restaura_trozo		;3be9
	neg		;3beb   ; lo que queda dentro
	add a,(iy+003h)		;3bed
	ld (iy+003h),a		;3bf0
	ret z			;3bf3
	jr c,restaura_trozo		;3bf4
	ret			;3bf6
restaura_atras:		; El fondo ha retrocedido: lo que se sale por la izquierda
	add a,e			;3bf7
	ld c,a			;3bf8
	bit 7,a		;3bf9
	jr z,restaura_trozo		;3bfb   ; se sale entero?
	ld c,000h		;3bfd   ; desde la columna 0
	ld a,(0a7f8h)		;3bff   ; 0xA7F8 medias columnas que se ha movido el fondo
	add a,(iy+003h)		;3c02
	ld (iy+003h),a		;3c05
	ret nc			;3c08
	ret z			;3c09
restaura_trozo:		; Repinta del fondo el trozo del rectangulo que queda dentro (columnas, filas)
	ld a,(iy+000h)		;3c0a   ; la fila en multiplos de 8
	and 0f8h		;3c0d
	ld b,a			;3c0f
	ld a,(iy+000h)		;3c10   ; empieza a mitad de caracter: una fila de caracteres mas
	and 007h		;3c13
	jr z,restaura_desde		;3c15
	inc (iy+002h)		;3c17
restaura_desde:		; Desde la fila y columna del rectangulo, las filas que caben en las 16 de la zona
	push bc			;3c1a
	call direccion_bufer		;3c1b   ; la direccion en el bufer
	pop bc			;3c1e
	srl b		;3c1f   ; en filas de caracteres
	srl b		;3c21
	srl b		;3c23
	ld a,b			;3c25   ; las que caben
	add a,(iy+002h)		;3c26
	sub 010h		;3c29
	jr c,restaura_tira		;3c2b
	neg		;3c2d
	add a,(iy+002h)		;3c2f
	ld (iy+002h),a		;3c32
restaura_tira:		; Repinta desde la tira de caracteres del fondo (0xC501, 0x22 por fila)
	ld a,(0a7ebh)		;3c35   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	and 001h		;3c38   ; la paridad del desplazamiento del fondo
	add a,c			;3c3a
	ld c,a			;3c3b   ; media columna
	srl c		;3c3c   ; en columnas enteras
	push af			;3c3e
	push de			;3c3f
	ld l,b			;3c40   ; la fila * 34: su sitio en la tira
	ld h,000h		;3c41
	add hl,hl			;3c43
	ld e,l			;3c44
	ld d,h			;3c45
	add hl,hl			;3c46
	add hl,hl			;3c47
	add hl,hl			;3c48
	add hl,hl			;3c49
	add hl,de			;3c4a
	ld b,000h		;3c4b
	add hl,bc			;3c4d   ; + la columna
	ex de,hl			;3c4e
	ld ix,0c501h		;3c4f   ; 0xC501 la tira de caracteres del fondo
	add ix,de		;3c53   ; + la tira
	pop de			;3c55
	pop af			;3c56
	jr nc,restaura_enteras		;3c57   ; empieza en media columna?
	ld a,001h		;3c59
	ld (0a7b5h),a		;3c5b   ; empieza en media columna: una columna corrida primero
	push ix		;3c5e
	push de			;3c60
	ld a,(iy+002h)		;3c61
	call pinta_caracter_medio		;3c64   ; pinta_caracter_medio: Pinta un caracter del fondo en media columna (mascaras segun 0xA7B5 y
	pop de			;3c67
	pop ix		;3c68
	inc ix		;3c6a
	dec (iy+003h)		;3c6c   ; una columna menos
	ret z			;3c6f
	ld a,(047ach)		;3c70   ; 0x47AC media columna impar (0xFF)
	xor 0ffh		;3c73   ; cambia de media columna
	ld (047ach),a		;3c75   ; 0x47AC media columna impar (0xFF)
	jr nz,restaura_enteras		;3c78
	inc de			;3c7a
restaura_enteras:		; Sigue de dos en dos medias columnas
	xor a			;3c7b
	ld (0a7b5h),a		;3c7c   ; 0xA7B5 media columna del pintado del fondo
restaura_dos:		; Dos medias columnas del rectangulo
	ld a,(iy+003h)		;3c7f
	cp 002h		;3c82   ; queda una: la ultima, corrida
	jr c,restaura_ultima		;3c84
	push ix		;3c86
	push de			;3c88
	ld a,(iy+002h)		;3c89   ; dos medias columnas
	call pinta_columnas_dos		;3c8c   ; pinta_columnas_dos: Dos medias columnas: enteras o corridas medio caracter
	pop de			;3c8f   ; vuelve la columna y su sitio
	pop ix		;3c90
	inc de			;3c92   ; la siguiente media columna doble del bufer
	inc ix		;3c93   ; y de la tira
	ld a,(iy+003h)		;3c95
	sub 002h		;3c98   ; dos menos
	ld (iy+003h),a		;3c9a
	jr nz,restaura_dos		;3c9d
	ret			;3c9f
restaura_ultima:		; La ultima media columna
	xor a			;3ca0
	ld (0a7b5h),a		;3ca1   ; 0xA7B5 media columna del pintado del fondo
	ld a,(iy+002h)		;3ca4
	jp pinta_caracter_medio		;3ca7   ; pinta_caracter_medio: Pinta un caracter del fondo en media columna (mascaras segun 0xA7B5 y
pinta_objetos:		; Pinta los objetos de atras adelante (0xAB4D hacia abajo): borra los marcados y pinta los que estan en uso
	ld ix,0ab4dh		;3caa   ; 0xAB4D la ultima ficha
L_3CAE:
	ld a,(ix+000h)		;3cae   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	cp 0ffh		;3cb1
	ret z			;3cb3
	bit 2,a		;3cb4   ; bit 2: se borra la ficha
	jr z,L_3CBE		;3cb6
	ld (ix+000h),000h		;3cb8   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr L_3CCD		;3cbc
L_3CBE:
	bit 7,a		;3cbe
	jr z,L_3CCD		;3cc0
	bit 5,a		;3cc2   ; bit 5: no se pinta
	jr nz,L_3CCD		;3cc4
	push ix		;3cc6
	call pinta_objeto		;3cc8   ; pinta_objeto: Pinta el objeto IX: su dibujo (tipo, dibujo) y, si es compuesto, sus p
	pop ix		;3ccb
L_3CCD:
	ld de,0fff0h		;3ccd
	add ix,de		;3cd0   ; la ficha anterior (16 bytes)
	jr L_3CAE		;3cd2
pinta_objeto:		; Pinta el objeto IX: su dibujo (tipo, dibujo) y, si es compuesto, sus piezas
	ld a,(ix+00bh)		;3cd4   ; ficha +0x0B la Y
	ld (0a7fch),a		;3cd7   ; 0xA7FC la Y donde se pinta
	ld l,(ix+00ch)		;3cda   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;3cdd   ; ficha +0x0D la X (alta)
	ld (0a7fah),hl		;3ce0   ; 0xA7FA la X donde se pinta
	ld l,(ix+00ah)		;3ce3   ; ficha +0x0A el tipo
	ld c,(ix+009h)		;3ce6   ; el dibujo del tipo L, numero C
	call busca_dibujo		;3ce9   ; busca_dibujo: HL = el dibujo C del tipo L (tabla 0x041B); bit 7 de la palabra: girad
	bit 7,b		;3cec   ; bit 7 de B: dibujo compuesto
	jp z,pinta_dibujo		;3cee   ; pinta_dibujo: Pinta el dibujo HL (B alto, C ancho) en (0xA7FA, 0xA7FC): recorta, apu
	res 7,b		;3cf1
	ld a,b			;3cf3
	or a			;3cf4
	jr nz,compuesto		;3cf5
	ld b,c			;3cf7
	bit 4,(ix+000h)		;3cf8   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call nz,pieza_n		;3cfc   ; pieza_n: HL + 5*(B-1): la pieza B de la lista
	push hl			;3cff
	pop iy		;3d00   ; la ficha en HL
	ld a,(0a7f6h)		;3d02   ; 0xA7F6 dibujo girado (0x80)
	jr pinta_pieza		;3d05
pieza_n:		; HL + 5*(B-1): la pieza B de la lista
	dec b			;3d07   ; (B-1) * 5
	ld a,b			;3d08
	add a,a			;3d09
	add a,a			;3d0a
	add a,b			;3d0b
	ld e,a			;3d0c
	ld d,000h		;3d0d
	add hl,de			;3d0f   ; dentro de la lista
	inc b			;3d10
	ret			;3d11
compuesto:		; Un dibujo compuesto: el primero y luego (ix+6) piezas de 5 bytes (dy, dx, dx girado, dibujo)
	push ix		;3d12
	dec hl			;3d14
	push hl			;3d15
	pop iy		;3d16   ; la ficha en HL
	ld l,(iy+000h)		;3d18
	ld h,(iy+001h)		;3d1b
	push iy		;3d1e
	call tamano_dibujo		;3d20   ; tamano_dibujo: B = alto y C = ancho del dibujo HL (bit 7 de C: 0xA7E3)
	call pinta_dibujo		;3d23   ; pinta_dibujo: Pinta el dibujo HL (B alto, C ancho) en (0xA7FA, 0xA7FC): recorta, apu
	pop iy		;3d26
	pop ix		;3d28
	ld e,(iy+002h)		;3d2a
	ld d,(iy+003h)		;3d2d
	ld iy,00000h		;3d30
	add iy,de		;3d34
	ld a,(ix+006h)		;3d36   ; ficha +0x06 dato del objeto
	or a			;3d39
	ret z			;3d3a
	ld b,a			;3d3b
	ld a,(0a7f6h)		;3d3c   ; 0xA7F6 dibujo girado (0x80)
pinta_pieza:		; Una pieza del dibujo compuesto: su posicion relativa y su dibujo
	push bc			;3d3f
	push iy		;3d40
	push ix		;3d42
	push af			;3d44
	ld c,(iy+001h)		;3d45   ; dx, o el dx girado si el objeto mira al otro lado
	ld e,a			;3d48
	or a			;3d49
	jr z,L_3D4F		;3d4a
	ld c,(iy+002h)		;3d4c
L_3D4F:
	ld a,(iy+000h)		;3d4f   ; dy + la Y del objeto
	add a,(ix+00bh)		;3d52   ; ficha +0x0B la Y
	ld (0a7fch),a		;3d55   ; 0xA7FC la Y donde se pinta
	ld b,000h		;3d58
	bit 7,c		;3d5a
	jr z,L_3D5F		;3d5c
	dec b			;3d5e
L_3D5F:
	ld l,(ix+00ch)		;3d5f   ; dx + la X del objeto
	ld h,(ix+00dh)		;3d62   ; ficha +0x0D la X (alta)
	add hl,bc			;3d65
	ld (0a7fah),hl		;3d66   ; 0xA7FA la X donde se pinta
	ld l,(iy+003h)		;3d69   ; el dibujo de la pieza
	ld h,(iy+004h)		;3d6c
	ld a,e			;3d6f   ; girado si una y otra cosa no coinciden
	xor h			;3d70
	and 080h		;3d71
	ld (0a7f6h),a		;3d73   ; 0xA7F6 dibujo girado (0x80)
	res 7,h		;3d76
	ld b,(hl)			;3d78   ; su alto y su ancho
	inc hl			;3d79
	ld c,(hl)			;3d7a
	inc hl			;3d7b
	call pinta_dibujo		;3d7c   ; la pinta
	pop af			;3d7f
	pop ix		;3d80
	pop iy		;3d82
	ld de,00005h		;3d84   ; la siguiente (5 bytes; hacia atras si el objeto esta girado)
	bit 4,(ix+000h)		;3d87   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr z,L_3D90		;3d8b
	ld de,0fffbh		;3d8d
L_3D90:
	add iy,de		;3d90
	pop bc			;3d92
	djnz pinta_pieza		;3d93
	ret			;3d95
pinta_dibujo:		; Pinta el dibujo HL (B alto, C ancho) en (0xA7FA, 0xA7FC): recorta, apunta el rectangulo sucio y lo pinta
	ld (0a7f0h),bc		;3d96   ; 0xA7F0 alto del dibujo
	push hl			;3d9a
	call recorta		;3d9b   ; fuera de la pantalla: nada
	jr c,fuera_de_pantalla		;3d9e
	res 6,(ix+000h)		;3da0   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	bit 5,(ix+000h)		;3da4   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,L_3E15		;3da8   ; bit 5: no se pinta
	ld a,(0a7f3h)		;3daa   ; 0xA7F3 filas recortadas arriba
	ld b,a			;3dad
	ld a,(0a7f2h)		;3dae   ; 0xA7F2 columnas recortadas a la izquierda
	ld c,a			;3db1
	call direccion_banda		;3db2   ; direccion_banda: La direccion en el bufer de (B, C) mas el origen de la banda (0xA7E5)
	push de			;3db5
	call apunta_sucio		;3db6   ; apunta_sucio: Apunta el rectangulo del dibujo en la lista de 0x9F40 (30 como mucho)
	jr c,L_3E17		;3db9
	ld hl,00000h		;3dbb
	ld de,(0a7f5h)		;3dbe   ; 0xA7F5 filas que se ven
	ld a,(0a7f0h)		;3dc2   ; 0xA7F0 alto del dibujo
	sub e			;3dc5
	jr z,L_3DD9		;3dc6
	ex af,af'			;3dc8
	ld a,(0a7f3h)		;3dc9   ; 0xA7F3 filas recortadas arriba
	or a			;3dcc
	jr nz,L_3DD9		;3dcd
	ex af,af'			;3dcf
	ld de,(0a7f1h)		;3dd0   ; 0xA7F1 ancho del dibujo
	ld d,000h		;3dd4
	call multiplica		;3dd6   ; multiplica: HL = A * DE
L_3DD9:
	ld de,(0a7f4h)		;3dd9   ; 0xA7F4 columnas que se ven
	ld a,(0a7f1h)		;3ddd   ; 0xA7F1 ancho del dibujo
	ld d,a			;3de0
	dec d			;3de1
	ld bc,(0a7f6h)		;3de2   ; 0xA7F6 dibujo girado (0x80)
	bit 7,c		;3de6
	jr z,L_3DFA		;3de8
	sub e			;3dea
	jr z,L_3DF7		;3deb
	ld e,a			;3ded
	ld a,(0a7f2h)		;3dee   ; 0xA7F2 columnas recortadas a la izquierda
	or a			;3df1
	jr nz,L_3DF7		;3df2
	ld a,d			;3df4
	sub e			;3df5
	ld d,a			;3df6
L_3DF7:
	ld e,d			;3df7
	jr L_3E04		;3df8
L_3DFA:
	sub e			;3dfa
	jr z,L_3E07		;3dfb
	ld e,a			;3dfd
	ld a,(0a7f2h)		;3dfe   ; 0xA7F2 columnas recortadas a la izquierda
	or a			;3e01
	jr nz,L_3E07		;3e02
L_3E04:
	ld d,000h		;3e04
	add hl,de			;3e06
L_3E07:
	pop de			;3e07
	pop bc			;3e08
	add hl,bc			;3e09
	ld bc,(0a7f0h)		;3e0a   ; 0xA7F0 alto del dibujo
	jp pinta_recortado		;3e0e   ; pinta_recortado: Pinta en el bufer el trozo visible del dibujo, fila a fila
fuera_de_pantalla:		; Fuera: se marca con el bit 6
	set 6,(ix+000h)		;3e11   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
L_3E15:
	pop hl			;3e15
	ret			;3e16
L_3E17:
	pop hl			;3e17
	pop hl			;3e18
	ret			;3e19
apunta_sucio:		; Apunta el rectangulo del dibujo en la lista de 0x9F40 (30 como mucho)
	ld a,(09f40h)		;3e1a   ; 0x9F40 rectangulos sucios del cuadro
	cp 01eh		;3e1d
	jr z,L_3E38		;3e1f
	add a,a			;3e21
	add a,a			;3e22
	ld e,a			;3e23
	ld d,000h		;3e24
	ld iy,09f41h		;3e26
	add iy,de		;3e2a
	call rectangulo		;3e2c   ; rectangulo: Los 4 bytes del rectangulo: fila, columna, columnas y filas
	ld a,(09f40h)		;3e2f   ; 0x9F40 rectangulos sucios del cuadro
	inc a			;3e32
	ld (09f40h),a		;3e33   ; 0x9F40 rectangulos sucios del cuadro
	or a			;3e36
	ret			;3e37
L_3E38:
	scf			;3e38
	ret			;3e39
rectangulo:		; Los 4 bytes del rectangulo: fila, columna, columnas y filas
	ld a,(0a7f3h)		;3e3a   ; 0xA7F3 filas recortadas arriba
	ld (iy+000h),a		;3e3d
	ld a,(0a7f2h)		;3e40   ; 0xA7F2 columnas recortadas a la izquierda
	ld (iy+001h),a		;3e43
	ld a,(0a7f5h)		;3e46   ; 0xA7F5 filas que se ven
	srl a		;3e49
	srl a		;3e4b
	srl a		;3e4d
	ld (iy+002h),a		;3e4f
	ld a,(0a7f5h)		;3e52   ; 0xA7F5 filas que se ven
	and 007h		;3e55
	jr z,L_3E5C		;3e57
	inc (iy+002h)		;3e59
L_3E5C:
	ld a,(0a7f4h)		;3e5c   ; 0xA7F4 columnas que se ven
	ld (iy+003h),a		;3e5f
	ret			;3e62
direccion_vram:		; La direccion de VRAM de la fila B (tabla 0x450C) y la columna C (medias columnas: 0x47AC)
	ld de,0450ch		;3e63   ; la direccion de la fila del marcador (tabla de 0x450C)
	ld l,b			;3e66
	ld h,000h		;3e67
	add hl,hl			;3e69
	add hl,de			;3e6a
	ld e,(hl)			;3e6b
	inc hl			;3e6c
	ld h,(hl)			;3e6d
	ld l,e			;3e6e   ; media columna impar
	xor a			;3e6f
	srl c		;3e70
	jr nc,direccion_vram_col		;3e72
	ld a,0ffh		;3e74
direccion_vram_col:		; + 8 por columna
	ld (047ach),a		;3e76   ; 0x47AC media columna impar (0xFF)
	sla c		;3e79
	sla c		;3e7b
	sla c		;3e7d
	ld b,000h		;3e7f
	add hl,bc			;3e81
	ex de,hl			;3e82
	ret			;3e83
direccion_banda:		; La direccion en el bufer de (B, C) mas el origen de la banda (0xA7E5)
	ld hl,(0a7e5h)		;3e84   ; + el origen de la banda
	add hl,bc			;3e87
	ld c,l			;3e88
	ld b,h			;3e89
direccion_bufer:		; DE = la direccion en el bufer de la fila B y la media columna C (fila >= 0x81: en la VRAM)
	ld a,b			;3e8a   ; la fila 0x81 en adelante esta en el marcador
	cp 081h		;3e8b
	jr nc,direccion_vram		;3e8d
	ld l,b			;3e8f
	ld h,000h		;3e90   ; fila * 32
	add hl,hl			;3e92
	add hl,hl			;3e93
	add hl,hl			;3e94
	add hl,hl			;3e95
	add hl,hl			;3e96
	xor a			;3e97
	srl c		;3e98   ; la columna, en medias columnas
	jr nc,direccion_bufer_col		;3e9a   ; media columna impar: 0x47AC = 0xFF
	ld a,0ffh		;3e9c
direccion_bufer_col:		; + la columna + 0xB000
	ld (047ach),a		;3e9e   ; 0x47AC media columna impar (0xFF)
	ld b,000h		;3ea1
	add hl,bc			;3ea3
	ld bc,0b000h		;3ea4
	add hl,bc			;3ea7
	ex de,hl			;3ea8
	ret			;3ea9
decorados:		; Pinta los decorados fijos de la lista 0x6FAB (Y, X de 16 bits, alto, ancho; 0xFF acaba) que esten a la vista
	ld ix,06fabh		;3eaa
L_3EAE:
	ld a,(ix+000h)		;3eae
	ld (0a7fch),a		;3eb1   ; 0xA7FC la Y donde se pinta
	cp 0ffh		;3eb4
	ret z			;3eb6
	ld a,(ix+003h)		;3eb7
	ld (0a7f0h),a		;3eba   ; 0xA7F0 alto del dibujo
	ld a,(ix+004h)		;3ebd
	ld (0a7f1h),a		;3ec0   ; 0xA7F1 ancho del dibujo
	push ix		;3ec3
	ld l,(ix+001h)		;3ec5
	ld h,(ix+002h)		;3ec8
	ld (0a7fah),hl		;3ecb   ; 0xA7FA la X donde se pinta
	call recorta		;3ece   ; recorta: Cy si el dibujo no se ve; si no, deja en 0xA7F1-0xA7F5 lo que se ve de
	jr c,L_3EDE		;3ed1
	ld iy,0a7fdh		;3ed3   ; 0xA7FD el rectangulo del decorado
	call rectangulo		;3ed7   ; rectangulo: Los 4 bytes del rectangulo: fila, columna, columnas y filas
	xor a			;3eda
	call restaura_corrido		;3edb   ; restaura_corrido: Repinta el fondo del rectangulo IY corrido A columnas
L_3EDE:
	pop ix		;3ede
	ld de,00005h		;3ee0
	add ix,de		;3ee3
	jr L_3EAE		;3ee5
busca_dibujo:		; HL = el dibujo C del tipo L (tabla 0x041B); bit 7 de la palabra: girado (0xA7F6 = 0x80)
	xor a			;3ee7   ; sin girar
	ld (0a7f6h),a		;3ee8   ; 0xA7F6 dibujo girado (0x80)
	ld h,a			;3eeb   ; la tabla del tipo (palabra en 0x041B + 2*L)
	add hl,hl			;3eec
	ld de,0041bh		;3eed
	add hl,de			;3ef0
	ld e,(hl)			;3ef1
	inc hl			;3ef2
	ld d,(hl)			;3ef3   ; la palabra del dibujo C
	ld l,c			;3ef4
	ld h,a			;3ef5
	add hl,hl			;3ef6
	add hl,de			;3ef7
	ld a,(hl)			;3ef8
	inc hl			;3ef9
	ld h,(hl)			;3efa
	ld l,a			;3efb
	bit 7,h		;3efc   ; bit 7 de la direccion: girado
	jr z,L_3F05		;3efe
	ld a,080h		;3f00
	ld (0a7f6h),a		;3f02   ; 0xA7F6 dibujo girado (0x80)
L_3F05:
	res 7,h		;3f05
tamano_dibujo:		; B = alto y C = ancho del dibujo HL (bit 7 de C: 0xA7E3)
	ld b,(hl)			;3f07   ; el alto
	inc hl			;3f08
	ld c,(hl)			;3f09   ; el ancho, con su bit 7
	ld a,c			;3f0a
	ld (0a7e3h),a		;3f0b   ; 0xA7E3 ancho del dibujo con su bit 7
	res 7,c		;3f0e
	inc hl			;3f10   ; el dibujo empieza detras
	ret			;3f11
recorta:		; Cy si el dibujo no se ve; si no, deja en 0xA7F1-0xA7F5 lo que se ve de el
	call recorta_x		;3f12   ; recorta_x: El recorte en horizontal contra el fondo (0xA7EB, ancho 0xA7E7)
	ret c			;3f15
	jr recorta_y		;3f16
recorta_x:		; El recorte en horizontal contra el fondo (0xA7EB, ancho 0xA7E7)
	ld hl,(0a7fah)		;3f18   ; 0xA7FA la X donde se pinta
	ld de,(0a7f1h)		;3f1b   ; 0xA7F1 ancho del dibujo
	ld d,000h		;3f1f
	add hl,de			;3f21
	bit 7,h		;3f22
	jr nz,L_3F78		;3f24
	ld bc,(0a7ebh)		;3f26   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	or a			;3f2a
	sbc hl,bc		;3f2b
	ret c			;3f2d
	jr z,L_3F78		;3f2e
	ld hl,(0a7e7h)		;3f30   ; 0xA7E7 ancho de lo que se ve
	add hl,bc			;3f33
	ld de,(0a7fah)		;3f34   ; 0xA7FA la X donde se pinta
	bit 7,d		;3f38
	jr nz,L_3F55		;3f3a
	sbc hl,de		;3f3c
	ret c			;3f3e
	jr z,L_3F78		;3f3f
	ld hl,(0a7ebh)		;3f41   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ex de,hl			;3f44
	sbc hl,de		;3f45
	jr nc,L_3F58		;3f47
L_3F49:
	ld a,(0a7f1h)		;3f49   ; 0xA7F1 ancho del dibujo
	add a,l			;3f4c
	ld (0a7f4h),a		;3f4d   ; 0xA7F4 columnas que se ven
	xor a			;3f50
	ld (0a7f2h),a		;3f51   ; 0xA7F2 columnas recortadas a la izquierda
	ret			;3f54
L_3F55:
	ld l,e			;3f55
	jr L_3F49		;3f56
L_3F58:
	ld a,l			;3f58
	ld (0a7f2h),a		;3f59   ; 0xA7F2 columnas recortadas a la izquierda
	ld de,(0a7f1h)		;3f5c   ; 0xA7F1 ancho del dibujo
	ld d,000h		;3f60
	add hl,de			;3f62
	ld de,(0a7e7h)		;3f63   ; 0xA7E7 ancho de lo que se ve
	ex de,hl			;3f67
	ld a,(0a7f1h)		;3f68   ; 0xA7F1 ancho del dibujo
	sbc hl,de		;3f6b
	jr nc,L_3F73		;3f6d
	ld a,(0a7f1h)		;3f6f   ; 0xA7F1 ancho del dibujo
	add a,l			;3f72
L_3F73:
	ld (0a7f4h),a		;3f73   ; 0xA7F4 columnas que se ven
	or a			;3f76
	ret			;3f77
L_3F78:
	scf			;3f78
	ret			;3f79
recorta_y:		; El recorte en vertical (0xA7ED, alto 0xA7E9)
	ld hl,(0a7fch)		;3f7a   ; 0xA7FC la Y donde se pinta
	ld h,000h		;3f7d
	bit 7,l		;3f7f
	jr z,L_3F84		;3f81
	dec h			;3f83
L_3F84:
	ld de,(0a7f0h)		;3f84   ; 0xA7F0 alto del dibujo
	ld d,000h		;3f88
	add hl,de			;3f8a
	bit 7,h		;3f8b
	jr nz,L_3F78		;3f8d
	ld bc,(0a7edh)		;3f8f   ; 0xA7ED el desplazamiento vertical
	or a			;3f93
	sbc hl,bc		;3f94
	ret c			;3f96
	jr z,L_3F78		;3f97
	ld hl,(0a7e9h)		;3f99   ; 0xA7E9 alto de lo que se ve
	add hl,bc			;3f9c
	ld de,(0a7fch)		;3f9d   ; 0xA7FC la Y donde se pinta
	ld d,000h		;3fa1
	bit 7,e		;3fa3
	jr nz,L_3FC0		;3fa5
	sbc hl,de		;3fa7
	ret c			;3fa9
	jr z,L_3F78		;3faa
	ld hl,(0a7edh)		;3fac   ; 0xA7ED el desplazamiento vertical
	ex de,hl			;3faf
	sbc hl,de		;3fb0
	jr nc,L_3FC3		;3fb2
L_3FB4:
	ld a,(0a7f0h)		;3fb4   ; 0xA7F0 alto del dibujo
	add a,l			;3fb7
	ld (0a7f5h),a		;3fb8   ; 0xA7F5 filas que se ven
	xor a			;3fbb
	ld (0a7f3h),a		;3fbc   ; 0xA7F3 filas recortadas arriba
	ret			;3fbf
L_3FC0:
	ld l,e			;3fc0
	jr L_3FB4		;3fc1
L_3FC3:
	ld a,l			;3fc3
	ld (0a7f3h),a		;3fc4   ; 0xA7F3 filas recortadas arriba
	ld de,(0a7f0h)		;3fc7   ; 0xA7F0 alto del dibujo
	ld d,000h		;3fcb
	add hl,de			;3fcd
	ld de,(0a7e9h)		;3fce   ; 0xA7E9 alto de lo que se ve
	ex de,hl			;3fd2
	ld a,(0a7f0h)		;3fd3   ; 0xA7F0 alto del dibujo
	sbc hl,de		;3fd6
	jr nc,L_3FDE		;3fd8
	ld a,(0a7f0h)		;3fda   ; 0xA7F0 alto del dibujo
	add a,l			;3fdd
L_3FDE:
	ld (0a7f5h),a		;3fde   ; 0xA7F5 filas que se ven
	or a			;3fe1
	ret			;3fe2
pinta_recortado:		; Pinta en el bufer el trozo visible del dibujo, fila a fila
	xor a			;3fe3
	bit 4,(ix+000h)		;3fe4   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr z,L_3FEB		;3fe8
	inc a			;3fea
L_3FEB:
	ld (0a7f9h),a		;3feb   ; 0xA7F9 pieza girada
	ld a,(0a7f5h)		;3fee   ; 0xA7F5 filas que se ven
L_3FF1:
	ex af,af'			;3ff1
	push bc			;3ff2
	push hl			;3ff3
	push de			;3ff4
	ld a,(0a7f4h)		;3ff5   ; 0xA7F4 columnas que se ven
	ld b,a			;3ff8
	ex de,hl			;3ff9
	call pinta_fila		;3ffa   ; pinta_fila: Una fila del dibujo: mascara y dibujo por medias columnas (o al reves
	pop hl			;3ffd
	ld de,00020h		;3ffe
	add hl,de			;4001
	ex de,hl			;4002
	pop hl			;4003
	pop bc			;4004
	ld a,b			;4005
	add a,l			;4006
	ld l,a			;4007
	jr nc,L_400B		;4008
	inc h			;400a
L_400B:
	ex af,af'			;400b
	dec a			;400c
	jr nz,L_3FF1		;400d
	ret			;400f
pinta_fila:		; Una fila del dibujo: mascara y dibujo por medias columnas (o al reves si esta girado)
	ld a,(0a7f6h)		;4010   ; girado?
	or a			;4013
	jp nz,pinta_fila_girada		;4014   ; pinta_fila_girada: Una fila del dibujo girado: cada byte por la tabla de 0x472C, que da l
	ld a,(047ach)		;4017   ; media columna impar?
	or a			;401a
	jr nz,pinta_impar		;401b
pinta_par:		; Media columna par: la mitad baja del dibujo hace de mascara para la alta
	ld a,(de)			;401d   ; la mascara, en la mitad alta
	and 00fh		;401e
	cpl			;4020
	rlca			;4021
	rlca			;4022
	rlca			;4023
	rlca			;4024
	and (hl)			;4025   ; borra lo que tapa
	ld c,a			;4026
	ld a,(de)			;4027   ; y pone el dibujo
	and 0f0h		;4028
	or c			;402a
	ld (hl),a			;402b
	inc de			;402c
	djnz pinta_impar		;402d
	ret			;402f
pinta_impar:		; Media columna impar: la mascara y el dibujo en la mitad baja
	ld a,(de)			;4030   ; la mascara
	and 00fh		;4031
	cpl			;4033
	and (hl)			;4034   ; borra lo que tapa
	ld c,a			;4035
	ld a,(de)			;4036   ; el dibujo, a la mitad baja
	rlca			;4037
	rlca			;4038
	rlca			;4039
	rlca			;403a
	and 00fh		;403b
	or c			;403d
	ld (hl),a			;403e   ; pone el dibujo
	inc de			;403f
	inc hl			;4040
	djnz pinta_par		;4041
	ret			;4043
pinta_fila_girada:		; Una fila del dibujo girado: cada byte por la tabla de 0x472C, que da la vuelta a los 4 pixeles
	ld ix,0472ch		;4044   ; la tabla que da la vuelta a cada byte (0x472C)
	ld a,(047ach)		;4048   ; 0x47AC media columna impar (0xFF)
	or a			;404b
	jr nz,pinta_impar_girada		;404c
pinta_par_girada:		; Girada, media columna par: el byte se busca en la tabla (escribe el desplazamiento en el propio codigo)
	ld a,(de)			;404e
	ld (04057h),a		;404f   ; el byte del dibujo hace de desplazamiento de las dos instrucciones de abajo
	ld (04063h),a		;4052
	ld a,(ix+000h)		;4055   ; el byte dado la vuelta
	and 00fh		;4058
	cpl			;405a
	rlca			;405b
	rlca			;405c
	rlca			;405d
	rlca			;405e
	and (hl)			;405f
	ld c,a			;4060
	ld a,(ix+000h)		;4061
	and 0f0h		;4064
	or c			;4066
	ld (hl),a			;4067   ; hacia atras: el dibujo girado se lee del final
	dec de			;4068
	djnz pinta_impar_girada		;4069
	ret			;406b
pinta_impar_girada:		; Girada, media columna impar
	ld a,(de)			;406c
	ld (04075h),a		;406d   ; tambien aqui se escribe en el codigo
	ld (0407dh),a		;4070
	ld a,(ix+000h)		;4073   ; dado la vuelta
	and 00fh		;4076
	cpl			;4078
	and (hl)			;4079
	ld c,a			;407a
	ld a,(ix+000h)		;407b
	rlca			;407e
	rlca			;407f
	rlca			;4080
	rlca			;4081
	and 00fh		;4082
	or c			;4084
	ld (hl),a			;4085
	dec de			;4086
	inc hl			;4087
	djnz pinta_par_girada		;4088
	ret			;408a
fondo_quieto:		; El fondo no se ha movido en este cuadro (0xA7F8 = 0)
	xor a			;408b
	ld (0a7f8h),a		;408c   ; 0xA7F8 medias columnas que se ha movido el fondo
	ret			;408f
fondo_avanza:		; El fondo avanza 0xA7EF medias columnas: corre el bufer y mete las columnas nuevas por la derecha
	call tope_derecho		;4090   ; tope_derecho: No deja pasar del final (0x07C0)
	ld a,(0a7efh)		;4093   ; 0xA7EF lo que avanza el fondo en el cuadro
	neg		;4096
	ld (0a7f8h),a		;4098   ; 0xA7F8 medias columnas que se ha movido el fondo
	call corre_izquierda		;409b   ; corre_izquierda: Corre el bufer a la izquierda lo que avanza el fondo (bytes enteros y
	ld bc,(0a7eeh)		;409e   ; 0xA7EE lo que avanza el fondo
L_40A2:
	push bc			;40a2
	ld ix,0c521h		;40a3   ; 0xC521 la tira de caracteres del fondo, columna 0x20
	ld a,(0a7ebh)		;40a7   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld (0a7b5h),a		;40aa   ; 0xA7B5 media columna del pintado del fondo
	ld hl,0b000h		;40ad
	ld a,040h		;40b0
	sub b			;40b2
	ld e,a			;40b3
	ld d,000h		;40b4
	add hl,de			;40b6
	ex de,hl			;40b7
	ld a,010h		;40b8
	call pinta_columna		;40ba   ; pinta_columna: Pinta A caracteres de la columna IX del fondo en el bufer DE (enteros
	ld hl,(0a7ebh)		;40bd   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	inc hl			;40c0
	ld (0a7ebh),hl		;40c1   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	bit 0,l		;40c4
	push hl			;40c6
	call z,columna_nueva_der		;40c7   ; columna_nueva_der: La tira de caracteres del fondo (0xC500) corre una columna y se mete l
	pop hl			;40ca
	ld de,007c0h		;40cb   ; 0x07C0: el final del nivel
	or a			;40ce
	sbc hl,de		;40cf
	jr nz,L_40D9		;40d1
	xor a			;40d3   ; bit 3 de 0xA7F7: no se avanza mas
	set 3,a		;40d4
	ld (0a7f7h),a		;40d6   ; 0xA7F7 topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
L_40D9:
	pop bc			;40d9
	djnz L_40A2		;40da
	ret			;40dc
tope_derecho:		; No deja pasar del final (0x07C0)
	ld hl,(0a7ebh)		;40dd   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld de,(0a7efh)		;40e0   ; 0xA7EF lo que avanza el fondo en el cuadro
	ld d,000h		;40e4
	add hl,de			;40e6
	ld de,007c0h		;40e7
	sbc hl,de		;40ea
	ret c			;40ec
	ret z			;40ed
	ld a,(0a7efh)		;40ee   ; 0xA7EF lo que avanza el fondo en el cuadro
	sub l			;40f1
	ld (0a7efh),a		;40f2   ; 0xA7EF lo que avanza el fondo en el cuadro
	ret			;40f5
fondo_retrocede:		; El fondo retrocede: corre el bufer a la derecha y mete columnas por la izquierda
	call tope_izquierdo		;40f6   ; tope_izquierdo: No deja pasar del principio
	ld a,(0a7efh)		;40f9   ; 0xA7EF lo que avanza el fondo en el cuadro
	ld (0a7f8h),a		;40fc   ; 0xA7F8 medias columnas que se ha movido el fondo
	call corre_derecha		;40ff   ; corre_derecha: Corre el bufer a la derecha lo que retrocede el fondo
	ld bc,(0a7eeh)		;4102   ; 0xA7EE lo que avanza el fondo
L_4106:
	push bc			;4106
	ld ix,0c500h		;4107   ; 0xC500 la tira de caracteres del fondo
	ld a,(0a7ebh)		;410b   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	xor 001h		;410e
	ld (0a7b5h),a		;4110   ; 0xA7B5 media columna del pintado del fondo
	bit 0,a		;4113
	jr nz,L_4119		;4115
	inc ix		;4117
L_4119:
	ld de,0b000h		;4119
	ld a,0ffh		;411c
	add a,b			;411e
	ld e,a			;411f
	ld a,010h		;4120
	call pinta_columna		;4122   ; pinta_columna: Pinta A caracteres de la columna IX del fondo en el bufer DE (enteros
	ld hl,(0a7ebh)		;4125   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	dec hl			;4128
	ld (0a7ebh),hl		;4129   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	bit 0,l		;412c
	push hl			;412e
	call nz,columna_nueva_izq		;412f   ; columna_nueva_izq: La tira de caracteres corre a la derecha y se mete la columna nueva a
	pop hl			;4132
	ld a,l			;4133
	or h			;4134
	jr nz,L_413D		;4135
	xor a			;4137   ; en el principio: bit 2 de 0xA7F7
	set 2,a		;4138
	ld (0a7f7h),a		;413a   ; 0xA7F7 topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
L_413D:
	pop bc			;413d
	djnz L_4106		;413e
	ret			;4140
tope_izquierdo:		; No deja pasar del principio
	ld hl,(0a7ebh)		;4141   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld de,(0a7efh)		;4144   ; 0xA7EF lo que avanza el fondo en el cuadro
	ld d,000h		;4148
	or a			;414a
	sbc hl,de		;414b
	ret nc			;414d
	ret z			;414e
	ld a,(0a7efh)		;414f   ; 0xA7EF lo que avanza el fondo en el cuadro
	add a,l			;4152
	ld (0a7efh),a		;4153   ; 0xA7EF lo que avanza el fondo en el cuadro
	ret			;4156
corre_izquierda:		; Corre el bufer a la izquierda lo que avanza el fondo (bytes enteros y medio byte)
	ld a,(0a7efh)		;4157   ; de medio en medio
	cp 001h		;415a
	jr z,corre_medio_izq		;415c
	srl a		;415e   ; bytes enteros, y medio si es impar
	jr nc,corre_bytes_izq		;4160
	call corre_bytes_izq		;4162   ; corre_bytes_izq: Corre el bufer entero A bytes a la izquierda (ldir)
	jp corre_medio_izq		;4165   ; corre_medio_izq: Corre las 128 filas medio byte a la izquierda (0x4448)
corre_bytes_izq:		; Corre el bufer entero A bytes a la izquierda (ldir)
	ld c,a			;4168   ; desde 0xB000 + A
	ld b,000h		;4169
	ld hl,0b000h		;416b
	add hl,bc			;416e
	ld de,0b000h		;416f
	ld bc,01000h		;4172   ; 0x1000 - A bytes
	ld c,a			;4175   ; BC = 0x1000 - A
	xor a			;4176
	sub c			;4177
	ld c,a			;4178
	dec b			;4179
	ldir		;417a   ; el bufer entero A bytes atras
	ret			;417c
corre_medio_izq:		; Corre las 128 filas medio byte a la izquierda (0x4448)
	ld hl,0b000h		;417d   ; las 128 filas del bufer
	ld b,080h		;4180
	ld de,00020h		;4182
L_4185:
	push bc			;4185   ; desde el ultimo byte de la fila
	push hl			;4186
	ld bc,0001fh		;4187
	add hl,bc			;418a
	call medio_byte_izq		;418b   ; medio_byte_izq: Corre 32 bytes de una fila medio byte a la izquierda (HL al final de l
	pop hl			;418e
	add hl,de			;418f
	pop bc			;4190
	djnz L_4185		;4191
	ret			;4193
corre_derecha:		; Corre el bufer a la derecha lo que retrocede el fondo
	ld a,(0a7efh)		;4194   ; cuanto retrocede
	bit 7,a		;4197
	jr z,L_419D		;4199
	neg		;419b
L_419D:
	cp 001h		;419d
	jr z,corre_medio_der		;419f
	srl a		;41a1
	jr nc,corre_bytes_der		;41a3
	call corre_bytes_der		;41a5   ; corre_bytes_der: Corre el bufer entero A bytes a la derecha (lddr)
	jp corre_medio_der		;41a8   ; corre_medio_der: Corre las 128 filas medio byte a la derecha (0x44AA)
corre_bytes_der:		; Corre el bufer entero A bytes a la derecha (lddr)
	or a			;41ab   ; desde el final del bufer
	ld c,a			;41ac
	ld b,000h		;41ad
	ld hl,0bfffh		;41af
	sbc hl,bc		;41b2
	ld de,0bfffh		;41b4
	ld b,00fh		;41b7   ; 0x0F00 + (0x100 - A)
	ld a,000h		;41b9
	sub c			;41bb
	ld c,a			;41bc
	lddr		;41bd   ; hacia atras: el bufer A bytes adelante
	ret			;41bf
corre_medio_der:		; Corre las 128 filas medio byte a la derecha (0x44AA)
	ld hl,0b000h		;41c0
	ld b,080h		;41c3
	ld de,00020h		;41c5
L_41C8:
	push hl			;41c8
	call medio_byte_der		;41c9   ; medio_byte_der: Corre 32 bytes de una fila medio byte a la derecha (HL al principio)
	pop hl			;41cc
	add hl,de			;41cd
	djnz L_41C8		;41ce
	ret			;41d0
columna_nueva_der:		; La tira de caracteres del fondo (0xC500) corre una columna y se mete la nueva a la derecha
	ld de,0c500h		;41d1   ; 0xC500 la tira de caracteres del fondo
	ld hl,0c501h		;41d4   ; 0xC501 la tira de caracteres del fondo
	ld bc,0021fh		;41d7
	ldir		;41da
	ld ix,0c521h		;41dc   ; 0xC521 la tira de caracteres del fondo, columna 0x20
	ld de,00020h		;41e0
	jp columna_del_mapa		;41e3   ; columna_del_mapa: La columna DE del nivel: 8 bloques del mapa de 0x57D7 (fila cada 0x200
columna_nueva_izq:		; La tira de caracteres corre a la derecha y se mete la columna nueva a la izquierda
	ld de,0c71fh		;41e6
	ld hl,0c71eh		;41e9
	ld bc,0021fh		;41ec
	lddr		;41ef
columna_izq:		; Mete la columna de la izquierda (0xC500)
	ld de,0ffffh		;41f1
	ld ix,0c500h		;41f4   ; 0xC500 la tira de caracteres del fondo
	jp columna_del_mapa		;41f8   ; columna_del_mapa: La columna DE del nivel: 8 bloques del mapa de 0x57D7 (fila cada 0x200
pinta_caracter_medio:		; Pinta un caracter del fondo en media columna (mascaras segun 0xA7B5 y 0x47AC)
	ex af,af'			;41fb
	ld a,(0a7b5h)		;41fc   ; 0xA7B5 media columna del pintado del fondo
	bit 0,a		;41ff
	ld a,(047ach)		;4201   ; 0x47AC media columna impar (0xFF)
	ld b,0f0h		;4204
	ld c,00fh		;4206
	jr z,L_4219		;4208
	ld b,00fh		;420a
	ld c,0f0h		;420c
	bit 0,a		;420e
	jr nz,L_4225		;4210
	ld b,0f0h		;4212
	ld c,00fh		;4214
	jp L_4221		;4216
L_4219:
	bit 0,a		;4219
	jr z,L_4225		;421b
	ld b,00fh		;421d
	ld c,0f0h		;421f
L_4221:
	ex af,af'			;4221
	jp pinta_columna_girada		;4222   ; pinta_columna_girada: Los caracteres de la columna con las mitades cambiadas
L_4225:
	ex af,af'			;4225
	jp pinta_columna_entera		;4226   ; pinta_columna_entera: Los caracteres de la columna, uno debajo de otro (0x100 = 8 filas)
pinta_columna:		; Pinta A caracteres de la columna IX del fondo en el bufer DE (enteros o en media columna)
	ex af,af'			;4229   ; media columna de la tira par o impar
	ld a,(0a7b5h)		;422a   ; 0xA7B5 media columna del pintado del fondo
	bit 0,a		;422d
	ld b,0f0h		;422f
	ld c,00fh		;4231
	jr z,pinta_columna_par		;4233
	ld b,00fh		;4235
	ld c,0f0h		;4237   ; la fila: media columna en el bufer
	srl e		;4239
	jr c,L_424F		;423b
	ld b,0f0h		;423d
	ld c,00fh		;423f
	jp L_4275		;4241
pinta_columna_par:		; Columna par: entera o girada segun el bufer
	srl e		;4244
	jr nc,L_424F		;4246
	ld b,00fh		;4248
	ld c,0f0h		;424a
	jp L_4275		;424c
L_424F:
	ex af,af'			;424f
pinta_columna_entera:		; Los caracteres de la columna, uno debajo de otro (0x100 = 8 filas)
	push bc			;4250   ; el caracter de la tira
	ex af,af'			;4251
	ld l,(ix+000h)		;4252
	ld h,000h		;4255   ; 8 bytes por caracter, desde 0x856C
	add hl,hl			;4257
	add hl,hl			;4258
	add hl,hl			;4259
	ld bc,0856ch		;425a
	add hl,bc			;425d   ; lo pinta con su mascara
	pop bc			;425e
	push bc			;425f
	push de			;4260   ; el caracter de debajo en la tira (0x22)
	call pinta_8		;4261   ; pinta_8: Pinta 8 filas de DE en el bufer HL: lo de HL se queda con la mascara C
	ld bc,00022h		;4264
	add ix,bc		;4267
	pop de			;4269
	ld hl,00100h		;426a   ; 8 filas de pixeles mas abajo en el bufer
	add hl,de			;426d
	ex de,hl			;426e   ; uno menos
	pop bc			;426f
	ex af,af'			;4270
	dec a			;4271
	jr nz,pinta_columna_entera		;4272
	ret			;4274
L_4275:
	ex af,af'			;4275
pinta_columna_girada:		; Los caracteres de la columna con las mitades cambiadas
	push bc			;4276   ; el caracter de la tira
	ex af,af'			;4277
	ld l,(ix+000h)		;4278
	ld h,000h		;427b   ; desde 0x856C
	add hl,hl			;427d
	add hl,hl			;427e
	add hl,hl			;427f
	ld bc,0856ch		;4280
	add hl,bc			;4283   ; con las mitades cambiadas
	pop bc			;4284
	push bc			;4285
	push de			;4286   ; el de debajo en la tira
	call pinta_8_girado		;4287   ; pinta_8_girado: Pinta 8 filas de DE en el bufer HL con las mitades de cada byte cambia
	ld bc,00022h		;428a
	add ix,bc		;428d
	pop de			;428f
	ld hl,00100h		;4290   ; 8 filas mas abajo
	add hl,de			;4293
	ex de,hl			;4294
	pop bc			;4295
	ex af,af'			;4296
	dec a			;4297
	jr nz,pinta_columna_girada		;4298
	ret			;429a
pinta_columnas_dos:		; Dos medias columnas: enteras o corridas medio caracter
	ex af,af'			;429b   ; media columna impar: corrido
	ld a,(047ach)		;429c   ; 0x47AC media columna impar (0xFF)
	or a			;429f
	jr z,L_42A6		;42a0
	ex af,af'			;42a2
	jp pinta_columna_media		;42a3   ; pinta_columna_media: Los caracteres de la columna corridos medio caracter
L_42A6:
	ex af,af'			;42a6
pinta_columna_sin_mascara:		; Los caracteres de la columna, copiados tal cual
	ex af,af'			;42a7
	push de			;42a8   ; el caracter
	ld l,(ix+000h)		;42a9
	ld h,000h		;42ac
	add hl,hl			;42ae
	add hl,hl			;42af
	add hl,hl			;42b0
	ld bc,0856ch		;42b1   ; copiado
	add hl,bc			;42b4   ; el de debajo
	call copia_8_filas		;42b5   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
	ld bc,00022h		;42b8
	add ix,bc		;42bb
	pop de			;42bd
	ld hl,00100h		;42be   ; 8 filas mas abajo
	add hl,de			;42c1
	ex de,hl			;42c2
	ex af,af'			;42c3
	dec a			;42c4
	jr nz,pinta_columna_sin_mascara		;42c5
	ret			;42c7
pinta_columna_media:		; Los caracteres de la columna corridos medio caracter
	ex af,af'			;42c8
	push de			;42c9   ; el caracter
	ld l,(ix+000h)		;42ca
	ld h,000h		;42cd
	add hl,hl			;42cf
	add hl,hl			;42d0
	add hl,hl			;42d1
	ld bc,0856ch		;42d2   ; corrido 4 pixeles
	add hl,bc			;42d5   ; el de debajo
	call letra_media		;42d6   ; letra_media: La letra HL pintada medio caracter a la derecha: 4 pixeles en el byte
	ld bc,00022h		;42d9
	add ix,bc		;42dc
	pop de			;42de
	ld hl,00100h		;42df   ; 8 filas mas abajo
	add hl,de			;42e2
	ex de,hl			;42e3
	ex af,af'			;42e4
	dec a			;42e5
	jr nz,pinta_columna_media		;42e6
	ret			;42e8
pinta_fondo:		; Pinta el fondo entero: la tira de 0xC501 (16 filas de 32 caracteres) en el bufer
	ld ix,0c501h		;42e9   ; la tira de caracteres, desde la columna 1
	ld c,010h		;42ed   ; 16 filas de caracteres
	ld de,0b000h		;42ef
pinta_fondo_fila:		; Una fila de 32 caracteres
	ld b,020h		;42f2
	push de			;42f4
pinta_fondo_caracter:		; Un caracter de la tira al bufer
	push bc			;42f5
	push de			;42f6
	ld l,(ix+000h)		;42f7   ; el caracter de la tira
	ld h,000h		;42fa   ; sus 8 bytes
	add hl,hl			;42fc   ; * 8
	add hl,hl			;42fd
	add hl,hl			;42fe
	ld bc,0856ch		;42ff   ; + los dibujos del fondo
	add hl,bc			;4302
	inc ix		;4303   ; copiados al bufer
	call copia_8_filas		;4305   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
	pop de			;4308
	inc de			;4309   ; el siguiente byte del bufer
	pop bc			;430a
	djnz pinta_fondo_caracter		;430b
	pop hl			;430d   ; 8 filas de pixeles mas abajo
	ld de,00100h		;430e   ; 8 filas de pixeles abajo
	add hl,de			;4311
	ex de,hl			;4312
	inc ix		;4313   ; dos mas en la tira (la tira es de 34)
	inc ix		;4315   ; la tira tiene 34 caracteres por fila
	dec c			;4317
	jr nz,pinta_fondo_fila		;4318
	ret			;431a
columna_del_mapa:		; La columna DE del nivel: 8 bloques del mapa de 0x57D7 (fila cada 0x200), cada uno 2 caracteres de 0x67D7
	ld hl,(0a7ebh)		;431b   ; la columna de pantalla en medias columnas: el desplazamiento / 2 + DE
	srl h		;431e   ; / 2
	rr l		;4320
	add hl,de			;4322
	ld c,l			;4323   ; C = la columna de caracteres (su bit 0: el caracter izquierdo o derecho del bloque)
	srl h		;4324   ; / 2: la columna de bloques en L
	rr l		;4326
	ld e,l			;4328
	ld d,h			;4329   ; / 8: el byte de variantes de esa columna
	srl d		;432a   ; / 8 en DE
	rr e		;432c
	srl d		;432e
	rr e		;4330
	srl d		;4332
	rr e		;4334
	ld iy,06dabh		;4336   ; las variantes: un bit por columna de bloques en cada fila (0x40 bytes por fila)
	add iy,de		;433a
	ld a,l			;433c   ; la variante de la columna (0x6DAB y los bits de 0x4418)
	and 007h		;433d   ; el bit de la columna dentro del byte (tabla de 0x4418)
	exx			;433f
	ld e,a			;4340
	ld d,000h		;4341
	ld hl,04418h		;4343   ; la tabla de bits de 0x4418
	add hl,de			;4346
	exx			;4347
	ld de,057d7h		;4348   ; la columna en la primera fila del mapa (0x57D7)
	add hl,de			;434b
	ld b,008h		;434c
bloque_de_columna:		; Los 8 bloques de la columna, de arriba abajo: dos caracteres por bloque en la tira
	ld a,(hl)			;434e   ; 8 bloques de alto
	call bloque		;434f   ; los dos caracteres del bloque
	ld (ix+000h),e		;4352   ; el de arriba
	ld (ix+022h),d		;4355   ; el de abajo (0x22 mas alla en la tira)
	ld de,00200h		;4358   ; la fila siguiente del mapa
	add hl,de			;435b
	ld de,00044h		;435c   ; dos filas mas en la tira
	add ix,de		;435f
	ld de,00040h		;4361   ; y en las variantes
	add iy,de		;4364
	djnz bloque_de_columna		;4366
	ret			;4368
bloque:		; Los dos caracteres de la columna C del bloque A: 4 bytes en 0x67D7 (o 0x6BD7 si la columna usa la variante)
	push hl			;4369
	ld l,a			;436a   ; el bloque A
	ld h,000h		;436b
	ld a,(iy+000h)		;436d
	exx			;4370
	and (hl)			;4371
	exx			;4372
	jr z,bloque_4		;4373
	inc h			;4375   ; con la variante puesta, los bloques de 0x100 en adelante
bloque_4:		; 4 bytes por bloque: 0x67D7 + 4*A; con la columna impar, el de la derecha
	add hl,hl			;4376
	add hl,hl			;4377
	ld de,067d7h		;4378
	add hl,de			;437b   ; 0x67D7: los bloques (arriba-izq, arriba-der, abajo-izq, abajo-der)
	bit 0,c		;437c
	jr z,bloque_dos		;437e
	inc hl			;4380
bloque_dos:		; E = el caracter de arriba y D = el de abajo
	ld e,(hl)			;4381   ; el caracter de arriba
	inc hl			;4382
	inc hl			;4383
	ld d,(hl)			;4384   ; el de abajo (2 bytes mas alla)
	pop hl			;4385
	ret			;4386
llena_tira:		; Llena la tira de caracteres con las 33 columnas que se ven
	ld ix,0c501h		;4387   ; 0xC501 la tira de caracteres del fondo
	ld de,00000h		;438b
	ld b,021h		;438e
L_4390:
	push bc			;4390
	push ix		;4391
	push de			;4393
	call columna_del_mapa		;4394   ; columna_del_mapa: La columna DE del nivel: 8 bloques del mapa de 0x57D7 (fila cada 0x200
	pop de			;4397
	inc de			;4398
	pop ix		;4399
	inc ix		;439b
	pop bc			;439d
	djnz L_4390		;439e
	jp columna_izq		;43a0   ; columna_izq: Mete la columna de la izquierda (0xC500)
entran_objetos:		; Los objetos aparcados (0xAB5E, 6 bytes) que entran en la pantalla se crean en una ficha libre
	ld iy,0ab5eh		;43a3   ; 0xAB5E la lista de objetos aparcados (6 bytes)
L_43A7:
	ld a,(iy+000h)		;43a7
	cp 0ffh		;43aa
	ret z			;43ac
	bit 5,a		;43ad
	jr z,L_43C0		;43af
	call aparcado_a_la_vista		;43b1   ; aparcado_a_la_vista: Cy si la X del aparcado IY no esta a la vista
	jr nc,L_43FB		;43b4
	res 5,(iy+000h)		;43b6
	set 7,(iy+000h)		;43ba
	jr L_43FB		;43be
L_43C0:
	bit 7,a		;43c0
	jr z,L_43FB		;43c2
	call aparcado_a_la_vista		;43c4   ; aparcado_a_la_vista: Cy si la X del aparcado IY no esta a la vista
	jr c,L_43FB		;43c7
	call ficha_libre		;43c9   ; ficha_libre: IX = la primera ficha libre de las 22 de 0xA89D (Cy si no hay), a cero
	jr c,L_43FB		;43cc
	set 0,(ix+000h)		;43ce
	ld a,(iy+002h)		;43d2
	ld (ix+00ah),a		;43d5
	ld a,(iy+003h)		;43d8
	ld (ix+00bh),a		;43db
	ld l,(iy+004h)		;43de
	ld h,(iy+005h)		;43e1
	ld (ix+00ch),l		;43e4
	ld (ix+00dh),h		;43e7
	push iy		;43ea
	pop hl			;43ec   ; HL = la ficha
	ld (ix+00eh),l		;43ed
	ld (ix+00fh),h		;43f0
	ld (iy+000h),000h		;43f3
	set 6,(iy+000h)		;43f7
L_43FB:
	ld bc,00006h		;43fb
	add iy,bc		;43fe
	jr L_43A7		;4400
aparcado_a_la_vista:		; Cy si la X del aparcado IY no esta a la vista
	ld a,(iy+001h)		;4402
	ld l,(iy+004h)		;4405
	ld h,(iy+005h)		;4408
	jp a_la_vista		;440b   ; a_la_vista: Cy si la X HL esta fuera de la pantalla mas A a cada lado (0xA7EB, 0x4
pinta_visor:		; El visor del marcador: la ventana del bufer en la posicion de 0xA7C1
	ld bc,(0a7c1h)		;440e   ; 0xA7C1 visor: columna
	call direccion_bufer		;4412   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	jp dibuja_barra		;4415   ; dibuja_barra: La barra: si el reloj corre (0x4EB3), sus 20 caracteres desde DE; si n

; ----------------------------------------------------------------------
; DATOS bit_de_columna: El bit de cada columna en el byte de variantes (0x80
;   ... 0x01)
;   0x4418..0x4420  (8 bytes)
DATA_bit_de_columna:
	defb 080h,040h,020h,010h,008h,004h,002h,001h	; 4418  .@ .....

; ======================================================================
; CODIGO 0x4420..0x450c  (236 bytes)
; ======================================================================


ficha_libre:		; IX = la primera ficha libre de las 22 de 0xA89D (Cy si no hay), a cero y en uso
	ld ix,0a89dh		;4420   ; 0xA89D las 22 fichas de los objetos
	ld de,00010h		;4424
	ld b,016h		;4427
L_4429:
	bit 7,(ix+000h)		;4429   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,L_4442		;442d
	push ix		;442f
	pop hl			;4431   ; HL = la ficha
	ld (hl),000h		;4432
	ld d,h			;4434
	ld e,l			;4435
	inc de			;4436
	ld bc,0000fh		;4437
	ldir		;443a
	set 7,(ix+000h)		;443c   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	or a			;4440
	ret			;4441
L_4442:
	add ix,de		;4442
	djnz L_4429		;4444
	scf			;4446
	ret			;4447
medio_byte_izq:		; Corre 32 bytes de una fila medio byte a la izquierda (HL al final de la fila)
	xor a			;4448
	rld		;4449   ; byte 32 de la fila: su mitad alta sale a la izquierda y entra la baja del de la derecha (A empieza a 0)
	dec l			;444b
	rld		;444c   ; un byte mas
	dec l			;444e
	rld		;444f   ; un byte mas
	dec l			;4451
	rld		;4452   ; un byte mas
	dec l			;4454   ; al byte de al lado (la fila no cruza de pagina)
	rld		;4455   ; un byte mas
	dec l			;4457
	rld		;4458   ; un byte mas
	dec l			;445a
	rld		;445b   ; un byte mas
	dec l			;445d
	rld		;445e   ; un byte mas
	dec l			;4460   ; al byte de al lado (la fila no cruza de pagina)
	rld		;4461   ; un byte mas
	dec l			;4463
	rld		;4464   ; un byte mas
	dec l			;4466
	rld		;4467   ; un byte mas
	dec l			;4469
	rld		;446a   ; un byte mas
	dec l			;446c   ; al byte de al lado (la fila no cruza de pagina)
	rld		;446d   ; un byte mas
	dec l			;446f
	rld		;4470   ; un byte mas
	dec l			;4472
	rld		;4473   ; un byte mas
	dec l			;4475
	rld		;4476   ; un byte mas
	dec l			;4478   ; al byte de al lado (la fila no cruza de pagina)
	rld		;4479   ; un byte mas
	dec l			;447b
	rld		;447c   ; un byte mas
	dec l			;447e
	rld		;447f   ; un byte mas
	dec l			;4481
	rld		;4482   ; un byte mas
	dec l			;4484   ; al byte de al lado (la fila no cruza de pagina)
	rld		;4485   ; un byte mas
	dec l			;4487
	rld		;4488   ; un byte mas
	dec l			;448a
	rld		;448b   ; un byte mas
	dec l			;448d
	rld		;448e   ; un byte mas
	dec l			;4490   ; al byte de al lado (la fila no cruza de pagina)
	rld		;4491   ; un byte mas
	dec l			;4493
	rld		;4494   ; un byte mas
	dec l			;4496
	rld		;4497   ; un byte mas
	dec l			;4499
	rld		;449a   ; un byte mas
	dec l			;449c   ; al byte de al lado (la fila no cruza de pagina)
	rld		;449d   ; un byte mas
	dec l			;449f
	rld		;44a0   ; un byte mas
	dec l			;44a2
	rld		;44a3   ; un byte mas
	dec l			;44a5
	rld		;44a6   ; un byte mas
	dec l			;44a8   ; al byte de al lado (la fila no cruza de pagina)
	ret			;44a9
medio_byte_der:		; Corre 32 bytes de una fila medio byte a la derecha (HL al principio)
	xor a			;44aa
	rrd		;44ab   ; byte 1 de la fila: su mitad baja sale a la derecha y entra la alta del de la izquierda (A empieza a 0)
	inc l			;44ad
	rrd		;44ae   ; un byte mas
	inc l			;44b0
	rrd		;44b1   ; un byte mas
	inc l			;44b3
	rrd		;44b4   ; un byte mas
	inc l			;44b6   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;44b7   ; un byte mas
	inc l			;44b9
	rrd		;44ba   ; un byte mas
	inc l			;44bc
	rrd		;44bd   ; un byte mas
	inc l			;44bf
	rrd		;44c0   ; un byte mas
	inc l			;44c2   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;44c3   ; un byte mas
	inc l			;44c5
	rrd		;44c6   ; un byte mas
	inc l			;44c8
	rrd		;44c9   ; un byte mas
	inc l			;44cb
	rrd		;44cc   ; un byte mas
	inc l			;44ce   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;44cf   ; un byte mas
	inc l			;44d1
	rrd		;44d2   ; un byte mas
	inc l			;44d4
	rrd		;44d5   ; un byte mas
	inc l			;44d7
	rrd		;44d8   ; un byte mas
	inc l			;44da   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;44db   ; un byte mas
	inc l			;44dd
	rrd		;44de   ; un byte mas
	inc l			;44e0
	rrd		;44e1   ; un byte mas
	inc l			;44e3
	rrd		;44e4   ; un byte mas
	inc l			;44e6   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;44e7   ; un byte mas
	inc l			;44e9
	rrd		;44ea   ; un byte mas
	inc l			;44ec
	rrd		;44ed   ; un byte mas
	inc l			;44ef
	rrd		;44f0   ; un byte mas
	inc l			;44f2   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;44f3   ; un byte mas
	inc l			;44f5
	rrd		;44f6   ; un byte mas
	inc l			;44f8
	rrd		;44f9   ; un byte mas
	inc l			;44fb
	rrd		;44fc   ; un byte mas
	inc l			;44fe   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;44ff   ; un byte mas
	inc l			;4501
	rrd		;4502   ; un byte mas
	inc l			;4504
	rrd		;4505   ; un byte mas
	inc l			;4507
	rrd		;4508   ; un byte mas
	inc l			;450a   ; al byte de al lado (la fila no cruza de pagina)
	ret			;450b

; ----------------------------------------------------------------------
; DATOS filas_vram: La direccion en la VRAM de cada fila de puntos de la
;   pantalla (192 palabras)
;   0x450c..0x46ac  (416 bytes)
DATA_filas_vram:
	defw 00200h,00201h,00202h,00203h,00204h,00205h,00206h,00207h	; 450c
	defw 00300h,00301h,00302h,00303h,00304h,00305h,00306h,00307h	; 451c
	defw 00400h,00401h,00402h,00403h,00404h,00405h,00406h,00407h	; 452c
	defw 00500h,00501h,00502h,00503h,00504h,00505h,00506h,00507h	; 453c
	defw 00600h,00601h,00602h,00603h,00604h,00605h,00606h,00607h	; 454c
	defw 00700h,00701h,00702h,00703h,00704h,00705h,00706h,00707h	; 455c
	defw 00800h,00801h,00802h,00803h,00804h,00805h,00806h,00807h	; 456c
	defw 00900h,00901h,00902h,00903h,00904h,00905h,00906h,00907h	; 457c
	defw 00a00h,00a01h,00a02h,00a03h,00a04h,00a05h,00a06h,00a07h	; 458c
	defw 00b00h,00b01h,00b02h,00b03h,00b04h,00b05h,00b06h,00b07h	; 459c
	defw 00c00h,00c01h,00c02h,00c03h,00c04h,00c05h,00c06h,00c07h	; 45ac
	defw 00d00h,00d01h,00d02h,00d03h,00d04h,00d05h,00d06h,00d07h	; 45bc
	defw 00e00h,00e01h,00e02h,00e03h,00e04h,00e05h,00e06h,00e07h	; 45cc
	defw 00f00h,00f01h,00f02h,00f03h,00f04h,00f05h,00f06h,00f07h	; 45dc
	defw 01000h,01001h,01002h,01003h,01004h,01005h,01006h,01007h	; 45ec
	defw 01100h,01101h,01102h,01103h,01104h,01105h,01106h,01107h	; 45fc
	defw 01200h,01201h,01202h,01203h,01204h,01205h,01206h,01207h	; 460c
	defw 01300h,01301h,01302h,01303h,01304h,01305h,01306h,01307h	; 461c
	defw 01400h,01401h,01402h,01403h,01404h,01405h,01406h,01407h	; 462c
	defw 01500h,01501h,01502h,01503h,01504h,01505h,01506h,01507h	; 463c
	defw 01600h,01601h,01602h,01603h,01604h,01605h,01606h,01607h	; 464c
	defw 01700h,01701h,01702h,01703h,01704h,01705h,01706h,01707h	; 465c
	defw 01800h,01801h,01802h,01803h,01804h,01805h,01806h,01807h	; 466c
	defw 01900h,01901h,01902h,01903h,01904h,01905h,01906h,01907h	; 467c
	defw 01a00h,01a01h,01a02h,01a03h,01a04h,01a05h,01a06h,01a07h	; 468c
	defw 01b00h,01b01h,01b02h,01b03h,01b04h,01b05h,01b06h,01b07h	; 469c

; ----------------------------------------------------------------------
; DATOS volteo: Cada byte con sus dos mitades de 4 puntos dadas la vuelta: la
;   usa 0x404E con el byte como desplazamiento de (ix+d) desde 0x472C, de -128
;   a +127
;   0x46ac..0x47ac  (256 bytes)
DATA_volteo:
	defb 010h,018h,014h,01ch,012h,01ah,016h,01eh,011h,019h,015h,01dh,013h,01bh,017h,01fh	; 46ac  ................
	defb 090h,098h,094h,09ch,092h,09ah,096h,09eh,091h,099h,095h,09dh,093h,09bh,097h,09fh	; 46bc  ................
	defb 050h,058h,054h,05ch,052h,05ah,056h,05eh,051h,059h,055h,05dh,053h,05bh,057h,05fh	; 46cc  PXT\RZV^QYU]S[W_
	defb 0d0h,0d8h,0d4h,0dch,0d2h,0dah,0d6h,0deh,0d1h,0d9h,0d5h,0ddh,0d3h,0dbh,0d7h,0dfh	; 46dc  ................
	defb 030h,038h,034h,03ch,032h,03ah,036h,03eh,031h,039h,035h,03dh,033h,03bh,037h,03fh	; 46ec  084<2:6>195=3;7?
	defb 0b0h,0b8h,0b4h,0bch,0b2h,0bah,0b6h,0beh,0b1h,0b9h,0b5h,0bdh,0b3h,0bbh,0b7h,0bfh	; 46fc  ................
	defb 070h,078h,074h,07ch,072h,07ah,076h,07eh,071h,079h,075h,07dh,073h,07bh,077h,07fh	; 470c  pxt|rzv~qyu}s{w.
	defb 0f0h,0f8h,0f4h,0fch,0f2h,0fah,0f6h,0feh,0f1h,0f9h,0f5h,0fdh,0f3h,0fbh,0f7h,0ffh	; 471c  ................
	defb 000h,008h,004h,00ch,002h,00ah,006h,00eh,001h,009h,005h,00dh,003h,00bh,007h,00fh	; 472c  ................
	defb 080h,088h,084h,08ch,082h,08ah,086h,08eh,081h,089h,085h,08dh,083h,08bh,087h,08fh	; 473c  ................
	defb 040h,048h,044h,04ch,042h,04ah,046h,04eh,041h,049h,045h,04dh,043h,04bh,047h,04fh	; 474c  @HDLBJFNAIEMCKGO
	defb 0c0h,0c8h,0c4h,0cch,0c2h,0cah,0c6h,0ceh,0c1h,0c9h,0c5h,0cdh,0c3h,0cbh,0c7h,0cfh	; 475c  ................
	defb 020h,028h,024h,02ch,022h,02ah,026h,02eh,021h,029h,025h,02dh,023h,02bh,027h,02fh	; 476c   ($,"*&.!)%-#+'/
	defb 0a0h,0a8h,0a4h,0ach,0a2h,0aah,0a6h,0aeh,0a1h,0a9h,0a5h,0adh,0a3h,0abh,0a7h,0afh	; 477c  ................
	defb 060h,068h,064h,06ch,062h,06ah,066h,06eh,061h,069h,065h,06dh,063h,06bh,067h,06fh	; 478c  `hdlbjfnaiemckgo
	defb 0e0h,0e8h,0e4h,0ech,0e2h,0eah,0e6h,0eeh,0e1h,0e9h,0e5h,0edh,0e3h,0ebh,0e7h,0efh	; 479c  ................

; ----------------------------------------------------------------------
; DATOS media_col: 0x47AC: 0xFF si el dibujo cae en media columna impar (y
;   0x47AD sin uso)
;   0x47ac..0x47ae  (2 bytes)
DATA_media_col:
	defb 000h,000h	; 47ac

; ======================================================================
; CODIGO 0x47ae..0x57d7  (4137 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== CHOQUES, MOVIMIENTO Y AZAR =====
; ----------------------------------------------------------------------
multiplica:		; HL = A * DE
	push bc			;47ae
	ld hl,00000h		;47af
	ld b,008h		;47b2
L_47B4:
	rr a		;47b4
	jr nc,L_47B9		;47b6
	add hl,de			;47b8
L_47B9:
	rl e		;47b9
	rl d		;47bb
	djnz L_47B4		;47bd
	pop bc			;47bf
	ret			;47c0
azar:		; A = numero al azar (0xA7B1, multiplicador lineal)
	push hl			;47c1   ; la semilla
	push de			;47c2
	ld de,(0a7b1h)		;47c3   ; 0xA7B1 la semilla del azar
	ld h,e			;47c7
	ld l,0fdh		;47c8   ; por 0xFD... resta y arrastra
	ld a,d			;47ca
	sbc hl,de		;47cb
	sbc a,000h		;47cd
	sbc hl,de		;47cf
	sbc a,000h		;47d1
	ld e,a			;47d3
	ld d,000h		;47d4
	sbc hl,de		;47d6   ; sin desbordar
	jr nc,guarda_azar		;47d8
	inc hl			;47da
guarda_azar:		; Guarda la semilla nueva y da su byte bajo
	ld (0a7b1h),hl		;47db   ; 0xA7B1 la semilla del azar
	ld a,l			;47de
	pop de			;47df
	pop hl			;47e0
	ret			;47e1
anima:		; Un paso de la animacion: dibujos de C a B-1, uno cada E+1 cuadros (ix+3); Cy al acabar
	inc b			;47e2
	ld a,(ix+009h)		;47e3   ; ficha +0x09 el dibujo
	cp c			;47e6
	jr c,L_47EC		;47e7
	cp b			;47e9
	jr c,paso_anim		;47ea
L_47EC:
	ld (ix+009h),c		;47ec   ; ficha +0x09 el dibujo
	xor a			;47ef
	ld (ix+003h),a		;47f0   ; ficha +0x03 cuadros del dibujo
	ret			;47f3
L_47F4:
	ld a,c			;47f4
	or a			;47f5
	jr z,L_47FE		;47f6
	ld a,(ix+009h)		;47f8   ; ficha +0x09 el dibujo
	add a,c			;47fb
	jr L_4802		;47fc
L_47FE:
	ld a,(ix+009h)		;47fe   ; ficha +0x09 el dibujo
	sub b			;4801
L_4802:
	ld (ix+009h),a		;4802   ; ficha +0x09 el dibujo
	ld (ix+003h),000h		;4805   ; ficha +0x03 cuadros del dibujo
	xor a			;4809
	ret			;480a
paso_anim:		; Cuenta los cuadros del dibujo y pasa al siguiente
	ld a,(ix+003h)		;480b   ; ficha +0x03 cuadros del dibujo
	cp e			;480e
	jr nc,L_4816		;480f
	inc (ix+003h)		;4811   ; ficha +0x03 cuadros del dibujo
	xor a			;4814
	ret			;4815
L_4816:
	ld a,(ix+009h)		;4816   ; ficha +0x09 el dibujo
	inc a			;4819
	cp b			;481a
	jr nc,L_4826		;481b
	ld (ix+009h),a		;481d   ; ficha +0x09 el dibujo
	xor a			;4820
	ld (ix+003h),a		;4821   ; ficha +0x03 cuadros del dibujo
	scf			;4824
	ret			;4825
L_4826:
	dec b			;4826
	ld a,b			;4827
	ld (ix+009h),c		;4828   ; ficha +0x09 el dibujo
	ld (ix+003h),000h		;482b   ; ficha +0x03 cuadros del dibujo
	scf			;482f
	ret			;4830
distancia_x:		; HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld hl,(0a889h)		;4831   ; 0xA889 la X del jugador
	ld e,(ix+00ch)		;4834   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;4837   ; ficha +0x0D la X (alta)
	or a			;483a
	sbc hl,de		;483b
	ret nc			;483d
	ex de,hl			;483e
	ld hl,00000h		;483f
	or a			;4842
	sbc hl,de		;4843
	ret			;4845
distancia_y:		; A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ld a,(0a888h)		;4846   ; 0xA888 la Y del jugador
	sub (ix+00bh)		;4849   ; ficha +0x0B la Y
	ret nc			;484c
	neg		;484d
	scf			;484f
	ret			;4850
hacia_jugador:		; Velocidad hacia el jugador: dx = +-2 y dy segun la distancia en vertical
	ld c,0feh		;4851
	set 2,(ix+001h)		;4853   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;4857   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_4862		;485a
	ld c,002h		;485c
	res 2,(ix+001h)		;485e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_4862:
	ld (ix+007h),c		;4862   ; ficha +0x07 dx
	ld (ix+008h),000h		;4865   ; ficha +0x08 dy
	call distancia_y		;4869   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ret z			;486c
	push af			;486d
	srl a		;486e
	srl a		;4870
	srl a		;4872
	srl a		;4874
	or 001h		;4876
	ld c,a			;4878
	ld (ix+008h),a		;4879   ; ficha +0x08 dy
	pop af			;487c
	ret nc			;487d
	ld a,c			;487e
	neg		;487f
	ld (ix+008h),a		;4881   ; ficha +0x08 dy
	ret			;4884
mueve_choca_y:		; Choques en vertical segun vaya hacia arriba o abajo
	bit 7,(ix+008h)		;4885   ; ficha +0x08 dy
	jr nz,choca_techo		;4889
choca_suelo:		; Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se queda encima
	res 7,(ix+001h)		;488b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	res 6,(ix+001h)		;488f   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 1,(ix+001h)		;4893   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;4897
	bit 7,(ix+008h)		;4898   ; el tamano del objeto (0x7C3B)
	ret nz			;489c
	call tamano_objeto		;489d   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld de,00000h		;48a0
	call bloques_de_columna		;48a3   ; los bloques de su columna (0x8245)
	ret z			;48a6
	ld a,040h		;48a7   ; 0x40: bloques que son suelo
	ld (0a7b0h),a		;48a9   ; 0xA7B0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
L_48AC:
	ld e,(ix+00ch)		;48ac   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;48af   ; ficha +0x0D la X (alta)
	call siguiente_bloque		;48b2   ; siguiente_bloque: El siguiente bloque de la lista
	ret nc			;48b5
	ld a,(ix+008h)		;48b6   ; ficha +0x08 dy
	cp 004h		;48b9
	jr nc,L_48BF		;48bb
	ld a,004h		;48bd
L_48BF:
	ld e,a			;48bf
	ld a,(0a7b9h)		;48c0   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	add a,(ix+00bh)		;48c3   ; ficha +0x0B la Y
	sub (iy+004h)		;48c6
	cp e			;48c9
	jr z,L_48CE		;48ca
	jr nc,L_48AC		;48cc
L_48CE:
	set 6,(ix+001h)		;48ce   ; pisa: encima del bloque y apunta el bloque en 0xA7BB
	ld de,(0a7b9h)		;48d2   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	ld a,(iy+004h)		;48d6
	sub e			;48d9
	ld (ix+00bh),a		;48da   ; ficha +0x0B la Y
	ld (0a7bbh),iy		;48dd   ; 0xA7BB el bloque que pisa
	ret			;48e1
choca_techo:		; Subiendo: busca bloque encima; si lo hay, se para debajo (bit 7 de +1)
	res 6,(ix+001h)		;48e2   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	res 7,(ix+001h)		;48e6   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 1,(ix+001h)		;48ea   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;48ee
	bit 7,(ix+008h)		;48ef   ; ficha +0x08 dy
	ret z			;48f3
	call tamano_objeto		;48f4   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld de,00000h		;48f7
	call bloques_de_columna		;48fa   ; bloques_de_columna: La lista de bloques de la columna del objeto + DE (tabla 0x8245, una c
	ret z			;48fd
	ld a,080h		;48fe
	ld (0a7b0h),a		;4900   ; 0xA7B0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
L_4903:
	ld e,(ix+00ch)		;4903   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;4906   ; ficha +0x0D la X (alta)
	call siguiente_bloque		;4909   ; siguiente_bloque: El siguiente bloque de la lista
	ret nc			;490c
	ld a,(ix+008h)		;490d   ; ficha +0x08 dy
	neg		;4910
	cp 004h		;4912
	jr nc,L_4918		;4914
	ld a,004h		;4916
L_4918:
	ld e,a			;4918
	ld a,(iy+005h)		;4919
	sub (ix+00bh)		;491c   ; ficha +0x0B la Y
	cp e			;491f
	jr nc,L_4903		;4920
	set 7,(ix+001h)		;4922   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,(iy+005h)		;4926
	inc a			;4929
	ld (ix+00bh),a		;492a   ; ficha +0x0B la Y
	ld (0a7bdh),iy		;492d   ; 0xA7BD el bloque del techo
	ret			;4931
choca_lados:		; En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1) y lo apunta en 0xA7BF
	res 5,(ix+001h)		;4932   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	res 4,(ix+001h)		;4936   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 1,(ix+001h)		;493a   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;493e
	call tamano_objeto		;493f   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld de,(0a7bah)		;4942   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ld d,000h		;4946
	bit 2,(ix+001h)		;4948   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_494F		;494c
	ld e,d			;494e
L_494F:
	call bloques_de_columna		;494f   ; bloques_de_columna: La lista de bloques de la columna del objeto + DE (tabla 0x8245, una c
	ret z			;4952
	ld a,(0a7b9h)		;4953   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	dec a			;4956
	ld (0a7b9h),a		;4957   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	ld e,(ix+00ch)		;495a   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;495d   ; ficha +0x0D la X (alta)
	bit 2,(ix+001h)		;4960   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_4989		;4964
	ld a,001h		;4966
	ld (0a7bah),a		;4968   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ld a,010h		;496b
	ld (0a7b0h),a		;496d   ; 0xA7B0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
	call siguiente_bloque		;4970   ; siguiente_bloque: El siguiente bloque de la lista
	ret nc			;4973
	ld l,(iy+002h)		;4974
	ld h,(iy+003h)		;4977
	ld (ix+00ch),l		;497a   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;497d   ; ficha +0x0D la X (alta)
	set 4,(ix+001h)		;4980   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (0a7bfh),iy		;4984   ; 0xA7BF el bloque del choque de lado
	ret			;4988
L_4989:
	ld hl,(0a7bah)		;4989   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ld h,000h		;498c
	push hl			;498e
	dec hl			;498f
	add hl,de			;4990
	ex de,hl			;4991
	ld a,001h		;4992
	ld (0a7bah),a		;4994   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ld a,020h		;4997
	ld (0a7b0h),a		;4999   ; 0xA7B0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
	call siguiente_bloque		;499c   ; siguiente_bloque: El siguiente bloque de la lista
	pop de			;499f
	ret nc			;49a0
	ld l,(iy+000h)		;49a1
	ld h,(iy+001h)		;49a4
	or a			;49a7
	sbc hl,de		;49a8
	ld (ix+00ch),l		;49aa   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;49ad   ; ficha +0x0D la X (alta)
	set 5,(ix+001h)		;49b0   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (0a7bfh),iy		;49b4   ; 0xA7BF el bloque del choque de lado
	ret			;49b8
recorre_bloques:		; Recorre los bloques de la columna (0xA7AE) buscando uno de la clase 0xA7B0 que se cruce
	ld iy,(0a7aeh)		;49b9   ; 0xA7AE la lista de bloques de la columna
	ld c,(iy+000h)		;49bd   ; el bloque: su direccion en la lista
	ld b,(iy+001h)		;49c0
	ld iy,00000h		;49c3
	add iy,bc		;49c7
	ld a,(0a7b0h)		;49c9   ; 0xA7B0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
	and (iy+006h)		;49cc   ; no es de la clase que se busca
	jr nz,L_4A03		;49cf
	ld l,(iy+002h)		;49d1   ; su X derecha
	ld h,(iy+003h)		;49d4
	or a			;49d7
	sbc hl,de		;49d8   ; el objeto esta a su izquierda?
	jr c,L_4A03		;49da
	jr z,L_4A03		;49dc
	push de			;49de
	ld hl,(0a7bah)		;49df   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ld h,000h		;49e2
	add hl,de			;49e4
	ex de,hl			;49e5
	ld l,(iy+000h)		;49e6   ; su X izquierda
	ld h,(iy+001h)		;49e9
	sbc hl,de		;49ec   ; el objeto (mas su ancho) esta a su derecha?
	pop de			;49ee
	jr nc,L_4A03		;49ef
	ld b,(iy+004h)		;49f1   ; su Y de arriba y de abajo
	ld c,(iy+005h)		;49f4
	ld h,(ix+00bh)		;49f7   ; ficha +0x0B la Y
	ld a,(0a7b9h)		;49fa   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	add a,h			;49fd   ; la Y del objeto y la de su pie
	ld l,a			;49fe
	call se_cruzan		;49ff   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
	ret c			;4a02   ; se cruzan: este bloque
L_4A03:
	or a			;4a03
	ld hl,0a7adh		;4a04   ; 0xA7AD bloques que quedan por mirar en la columna
	dec (hl)			;4a07
	ret z			;4a08
siguiente_bloque:		; El siguiente bloque de la lista
	ld hl,(0a7aeh)		;4a09   ; 0xA7AE la lista de bloques de la columna
	inc hl			;4a0c
	inc hl			;4a0d
	ld (0a7aeh),hl		;4a0e   ; 0xA7AE la lista de bloques de la columna
	jr recorre_bloques		;4a11
bloques_de_columna:		; La lista de bloques de la columna del objeto + DE (tabla 0x8245, una cada 128 puntos)
	ld l,(ix+00ch)		;4a13   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;4a16   ; ficha +0x0D la X (alta)
	add hl,de			;4a19
	sla l		;4a1a
	rl h		;4a1c
	ld l,h			;4a1e
	ld h,000h		;4a1f
	add hl,hl			;4a21
	ld de,08245h		;4a22
	add hl,de			;4a25
	ld a,(hl)			;4a26
	inc hl			;4a27
	ld h,(hl)			;4a28
	ld l,a			;4a29
	ld a,(hl)			;4a2a
	ld (0a7adh),a		;4a2b   ; 0xA7AD bloques que quedan por mirar en la columna
	dec hl			;4a2e
	ld (0a7aeh),hl		;4a2f   ; 0xA7AE la lista de bloques de la columna
	or a			;4a32
	ret			;4a33
choque_x:		; Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	ld l,(ix+00ch)		;4a34   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;4a37   ; ficha +0x0D la X (alta)
	ld e,a			;4a3a
	ld d,000h		;4a3b
	add hl,de			;4a3d
	ld e,(iy+00ch)		;4a3e
	ld d,(iy+00dh)		;4a41
	sbc hl,de		;4a44
	jr c,L_4A54		;4a46
	ld l,c			;4a48
	ld h,000h		;4a49
	add hl,de			;4a4b
	ld e,(ix+00ch)		;4a4c   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;4a4f   ; ficha +0x0D la X (alta)
	sbc hl,de		;4a52
L_4A54:
	ccf			;4a54
	ret			;4a55
choque_y:		; Cy si se cruzan en vertical
	ld h,(ix+00bh)		;4a56   ; ficha +0x0B la Y
	add a,h			;4a59
	ld l,a			;4a5a
	ld b,(iy+00bh)		;4a5b
	ld a,c			;4a5e
	add a,b			;4a5f
	ld c,a			;4a60
	jp se_cruzan		;4a61   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
tamano_objeto:		; 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld l,(ix+00ah)		;4a64   ; ficha +0x0A el tipo
	ld h,000h		;4a67
	add hl,hl			;4a69
	ld de,07c3bh		;4a6a   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
	add hl,de			;4a6d
	ld a,(hl)			;4a6e
	ld (0a7b9h),a		;4a6f   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	inc hl			;4a72
	ld a,(hl)			;4a73
	ld (0a7bah),a		;4a74   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ret			;4a77
se_cruzan:		; Cy si los tramos (H, L) y (B, C) se cruzan
	ld a,c			;4a78
	cp h			;4a79
	jr c,L_4A7E		;4a7a
	ld a,l			;4a7c
	cp b			;4a7d
L_4A7E:
	ccf			;4a7e
	ret			;4a7f
ficha_a_cero:		; La ficha IY a cero y en uso
	push iy		;4a80   ; HL = la ficha
	exx			;4a82
	pop hl			;4a83
	ld (hl),000h		;4a84   ; el primer byte a cero
	ld d,h			;4a86   ; 16 bytes a cero
	ld e,l			;4a87
	inc de			;4a88
	ld bc,0000fh		;4a89
	ldir		;4a8c   ; y los 15 de detras
	exx			;4a8e   ; vuelve DE, HL y BC
	set 7,(iy+000h)		;4a8f   ; en uso
	ret			;4a93
crea_desde:		; Crea en la ficha IY un objeto con los 6 bytes de HL (dy, dx, vy, vx, tipo, dibujo) junto al objeto IX
	call ficha_a_cero		;4a94   ; ficha_a_cero: La ficha IY a cero y en uso
	ld a,(hl)			;4a97   ; dy: la Y del objeto + el primer byte
	add a,(ix+00bh)		;4a98   ; ficha +0x0B la Y
	ld (iy+00bh),a		;4a9b
	ld e,(ix+00ch)		;4a9e   ; la X + el segundo (con signo)
	ld d,(ix+00dh)		;4aa1   ; ficha +0x0D la X (alta)
	inc hl			;4aa4
	ld c,(hl)			;4aa5
	call extiende		;4aa6   ; extiende: BC = C con signo
	ex de,hl			;4aa9
	add hl,bc			;4aaa
	ex de,hl			;4aab   ; vy
	ld (iy+00ch),e		;4aac
	ld (iy+00dh),d		;4aaf   ; vx
	inc hl			;4ab2
	ld a,(hl)			;4ab3   ; mira a la izquierda si vx es negativa
	ld (iy+008h),a		;4ab4
	inc hl			;4ab7
	ld a,(hl)			;4ab8
	ld (iy+007h),a		;4ab9
	set 2,(iy+001h)		;4abc
	bit 7,a		;4ac0
	jr nz,crea_tipo		;4ac2
	res 2,(iy+001h)		;4ac4
crea_tipo:		; El tipo y el dibujo del objeto creado
	inc hl			;4ac8
	ld a,(hl)			;4ac9   ; tipo
	ld (iy+00ah),a		;4aca
	inc hl			;4acd   ; dibujo
	ld a,(hl)			;4ace
	ld (iy+009h),a		;4acf
	ret			;4ad2
libre_en_22:		; IY = la primera libre de las 22 fichas de 0xA89D
	ld iy,0a89dh		;4ad3   ; 0xA89D las 22 fichas de los objetos
	ld b,016h		;4ad7
libre_en_b:		; Desde IY, B fichas
	ld de,00010h		;4ad9
	or a			;4adc
libre_mira:		; Mira si la ficha esta en uso
	bit 7,(iy+000h)		;4add
	ret z			;4ae1
	add iy,de		;4ae2
	djnz libre_mira		;4ae4
	scf			;4ae6   ; ninguna libre
	ret			;4ae7
dispara_objeto:		; Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirando hacia el jugador
	call libre_en_b		;4ae8   ; libre_en_b: Desde IY, B fichas
	ret c			;4aeb
	call crea_desde		;4aec   ; crea_desde: Crea en la ficha IY un objeto con los 6 bytes de HL (dy, dx, vy, vx, t
	set 2,(iy+001h)		;4aef
	call distancia_x		;4af3   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_4AFC		;4af6
	res 2,(iy+001h)		;4af8
L_4AFC:
	or a			;4afc
	ret			;4afd
busca_tipo:		; Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	ld de,00010h		;4afe
L_4B01:
	bit 7,(iy+000h)		;4b01
	jr z,L_4B0B		;4b05
	cp (iy+00ah)		;4b07
	ret z			;4b0a
L_4B0B:
	add iy,de		;4b0b
	djnz L_4B01		;4b0d
	scf			;4b0f
	ret			;4b10
persigue:		; Velocidad hacia el jugador: dx +-1 (si esta a mas de 10) y dy +-2
	ld (ix+007h),000h		;4b11   ; ficha +0x07 dx
	call distancia_x		;4b15   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ex af,af'			;4b18
	ld de,0000ah		;4b19
	or a			;4b1c
	sbc hl,de		;4b1d
	jr c,L_4B36		;4b1f
	ex af,af'			;4b21
	jr nc,L_4B2E		;4b22
	ld (ix+007h),0ffh		;4b24   ; ficha +0x07 dx
	set 2,(ix+001h)		;4b28   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr L_4B36		;4b2c
L_4B2E:
	res 2,(ix+001h)		;4b2e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+007h),001h		;4b32   ; ficha +0x07 dx
L_4B36:
	ld (ix+008h),000h		;4b36   ; ficha +0x08 dy
	call distancia_y		;4b3a   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	jr nc,L_4B44		;4b3d
L_4B3F:
	ld (ix+008h),0feh		;4b3f   ; ficha +0x08 dy
	ret			;4b43
L_4B44:
	ld hl,0a885h		;4b44   ; 0xA885 el dy del jugador
	bit 7,(hl)		;4b47
	ret nz			;4b49
	sub 02ah		;4b4a
	ret z			;4b4c
	jr c,L_4B3F		;4b4d
	ld (ix+008h),002h		;4b4f   ; ficha +0x08 dy
	ret			;4b53
visor_ve_jugador:		; Cy si el jugador esta dentro del visor: el visor se queda con su Y (0xA7C5)
	ld h,014h		;4b54
	ld a,(07c3ch)		;4b56   ; 0x7C3C ancho del jugador
	add a,h			;4b59
	ld l,a			;4b5a
	ld a,(0a7c1h)		;4b5b   ; 0xA7C1 visor: columna
	ld b,a			;4b5e
	add a,008h		;4b5f
	ld c,a			;4b61
	call se_cruzan		;4b62   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
	ret nc			;4b65
	ld a,(0a888h)		;4b66   ; 0xA888 la Y del jugador
	ld h,a			;4b69
	ld a,(07c3bh)		;4b6a   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
	add a,h			;4b6d
	ld l,a			;4b6e
	ld a,(0a7c2h)		;4b6f   ; 0xA7C2 visor: fila
	ld b,a			;4b72
	add a,014h		;4b73
	ld c,a			;4b75
	call se_cruzan		;4b76   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
	ret nc			;4b79
	ld a,(0a888h)		;4b7a   ; 0xA888 la Y del jugador
	ld (0a7c5h),a		;4b7d   ; 0xA7C5 visor: la fila del jugador a la que va (0xFF quieto)
	scf			;4b80
	ret			;4b81
toca_jugador_ficha:		; Cy si el objeto toca al jugador (con la caja de 0xA88D)
	ld a,(0a891h)		;4b82   ; 0xA891 la cuenta del visor
	or a			;4b85
	ret z			;4b86
	bit 6,(ix+000h)		;4b87   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4b8b
	call tamano_objeto		;4b8c   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld c,003h		;4b8f
	ld a,(0a7bah)		;4b91   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ld iy,0a88dh		;4b94   ; 0xA88D la ficha del visor
	call choque_x		;4b98   ; choque_x: Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	ret nc			;4b9b
	ld c,00ah		;4b9c
	ld a,(0a7b9h)		;4b9e   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	jp choque_y		;4ba1   ; choque_y: Cy si se cruzan en vertical
vida_extra:		; Al tocarlo: una vida mas (hasta 15) y se convierte en el tipo 0x12
	call toca_jugador_ficha		;4ba4   ; toca_jugador_ficha: Cy si el objeto toca al jugador (con la caja de 0xA88D)
	ret nc			;4ba7
	ld (ix+00ah),012h		;4ba8   ; ficha +0x0A el tipo
	ld a,(0a7ceh)		;4bac   ; 0xA7CE las vidas
	cp 00fh		;4baf
	ret z			;4bb1
	inc a			;4bb2
	ld (0a7ceh),a		;4bb3   ; 0xA7CE las vidas
	jp dibuja_vidas		;4bb6   ; dibuja_vidas: Las vidas (0xA7CE) en el marcador, en dos cifras
toca_jugador:		; Cy si el objeto toca al jugador
	or a			;4bb9
	bit 6,(ix+000h)		;4bba   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4bbe
	push iy		;4bbf
	call tamano_objeto		;4bc1   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld bc,(07c3ch)		;4bc4   ; 0x7C3C ancho del jugador
	ld a,(0a7bah)		;4bc8   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	ld iy,0a87dh		;4bcb   ; 0xA87D la ficha del jugador
	call choque_x		;4bcf   ; choque_x: Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	jr nc,L_4BDE		;4bd2
	ld bc,(07c3bh)		;4bd4   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
	ld a,(0a7b9h)		;4bd8   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	call choque_y		;4bdb   ; choque_y: Cy si se cruzan en vertical
L_4BDE:
	pop iy		;4bde
	ret			;4be0
empuja:		; Al tocar al jugador lo empuja (estado F) y se pone en el estado 2
	call mata_al_tocar		;4be1   ; mata_al_tocar: Si toca al jugador, lo mata
	ret nc			;4be4
	ld a,00fh		;4be5
	ld (0a87fh),a		;4be7   ; 0xA87F el estado del jugador
	ld hl,0a87dh		;4bea   ; 0xA87D la ficha del jugador
	set 5,(hl)		;4bed
	ld (ix+005h),0ffh		;4bef   ; ficha +0x05 cuenta o limite
	ld a,(ix+002h)		;4bf3   ; ficha +0x02 el estado
	cp 002h		;4bf6
	ret z			;4bf8
	ld (ix+002h),002h		;4bf9   ; ficha +0x02 el estado
	ret			;4bfd
le_dan:		; Cy si le da un tiro del jugador (fichas de 0xA9FD), IY = el tiro
	or a			;4bfe
	bit 6,(ix+000h)		;4bff   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4c03
	call tamano_objeto		;4c04   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld iy,0a9fdh		;4c07   ; 0xA9FD las 8 fichas de los tiros del jugador
	ld b,008h		;4c0b
L_4C0D:
	push bc			;4c0d
	bit 7,(iy+000h)		;4c0e
	jr z,L_4C33		;4c12
	ld l,(iy+00ah)		;4c14
	ld h,000h		;4c17
	add hl,hl			;4c19
	ld de,07c3bh		;4c1a   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
	add hl,de			;4c1d
	push hl			;4c1e
	inc hl			;4c1f
	ld c,(hl)			;4c20
	ld a,(0a7bah)		;4c21   ; 0xA7BA ancho del objeto (tabla 0x7C3B)
	call choque_x		;4c24   ; choque_x: Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	pop hl			;4c27
	jr nc,L_4C33		;4c28
	ld c,(hl)			;4c2a
	ld a,(0a7b9h)		;4c2b   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	call choque_y		;4c2e   ; choque_y: Cy si se cruzan en vertical
	jr c,L_4C3D		;4c31
L_4C33:
	ld de,00010h		;4c33
	add iy,de		;4c36   ; la ficha siguiente (16 bytes)
	pop bc			;4c38
	djnz L_4C0D		;4c39
	or a			;4c3b
	ret			;4c3c
L_4C3D:
	pop bc			;4c3d
	ret			;4c3e
mata_y_muere:		; Mata al jugador si lo toca y muere si le dan
	call mata_al_tocar		;4c3f   ; mata_al_tocar: Si toca al jugador, lo mata
	jr muere_borrado		;4c42
mata_al_tocar:		; Si toca al jugador, lo mata
	call toca_jugador		;4c44   ; toca_jugador: Cy si el objeto toca al jugador
	ret nc			;4c47
mata_jugador:		; Mata al jugador (estado 7) salvo que ya este tocado (0xA7A9 = 0xFF; el truco EGOS lo deja asi)
	ld a,(0a7a9h)		;4c48   ; 0xFF: ya tocado (o el truco)
	cp 0ffh		;4c4b
	ret z			;4c4d
	ld a,(0a87fh)		;4c4e   ; 0xA87F el estado del jugador
	cp 005h		;4c51   ; agachado: se levanta antes
	jr nz,L_4C62		;4c53
	ld a,(0a888h)		;4c55   ; 0xA888 la Y del jugador
	sub 012h		;4c58
	ld (0a888h),a		;4c5a   ; 0xA888 la Y del jugador
	ld a,020h		;4c5d
	ld (07c3bh),a		;4c5f   ; 0x7C3B alto y ancho del jugador (0x20 o 0x0E agachado)
L_4C62:
	ld a,00ah		;4c62   ; 10 cuadros y estado 7
	ld (0a881h),a		;4c64   ; 0xA881 la cuenta del jugador
	ld a,007h		;4c67
	ld (0a87fh),a		;4c69   ; 0xA87F el estado del jugador
	ld a,0ffh		;4c6c
	ld (0a7a9h),a		;4c6e   ; 0xA7A9 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	scf			;4c71
nada_3:		; ret
	ret			;4c72

; ----------------------------------------------------------------------
; ===== LO QUE HACEN LOS OBJETOS =====
; ----------------------------------------------------------------------
muere_borrado:		; Si le dan: el objeto y el tiro se borran, y 50 puntos
	call le_dan		;4c73   ; le_dan: Cy si le da un tiro del jugador (fichas de 0xA9FD), IY = el tiro
	ret nc			;4c76
	set 2,(ix+000h)		;4c77   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	set 2,(iy+000h)		;4c7b
	ld e,032h		;4c7f
	jp suma_puntos		;4c81   ; suma_puntos: Suma E a los puntos (0xA7CF) y los pinta
mata_y_cae:		; Mata al tocar y, si le dan, pasa al tipo 0x14 (25 puntos)
	call mata_al_tocar		;4c84   ; mata_al_tocar: Si toca al jugador, lo mata
cae_si_le_dan:		; Si le dan: el tiro se borra, el objeto pasa al tipo 0x14 y 25 puntos
	call le_dan		;4c87   ; le_dan: Cy si le da un tiro del jugador (fichas de 0xA9FD), IY = el tiro
	ret nc			;4c8a
	ld e,019h		;4c8b
	ld a,014h		;4c8d
	jp borra_tiro_y_cambia		;4c8f   ; borra_tiro_y_cambia: El tiro se borra y el objeto pasa al tipo A
enemigo_suelta_1f:		; Como 0x4CEB y, al pasar al tipo 0x16, suelta un objeto del tipo 0x1F
	call enemigo_50		;4c92   ; enemigo_50: Mata al tocar; si le dan, tipo 0x16 y 50 puntos (Z si ha pasado)
	jp z,despierta_1f		;4c95   ; despierta_1f: Despierta al objeto del tipo 0x1F
	ret			;4c98
enemigo_16:		; Mata al tocar; si le dan pasa al tipo 0x16 y 10 puntos
	call mata_al_tocar		;4c99   ; mata_al_tocar: Si toca al jugador, lo mata
	call le_dan		;4c9c   ; le_dan: Cy si le da un tiro del jugador (fichas de 0xA9FD), IY = el tiro
	ret nc			;4c9f
	ld a,016h		;4ca0
	ld e,00ah		;4ca2
	jp borra_tiro_y_cambia		;4ca4   ; borra_tiro_y_cambia: El tiro se borra y el objeto pasa al tipo A
enemigo_16_arriba:		; Por encima de la pantalla se borra; si no, como 0x4C99
	bit 7,(ix+00bh)		;4ca7   ; ficha +0x0B la Y
	jr z,enemigo_16		;4cab
	set 2,(ix+000h)		;4cad   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;4cb1
enemigo_15:		; Mata al tocar; si le dan pasa al tipo 0x15 y 25 puntos
	call mata_al_tocar		;4cb2   ; mata_al_tocar: Si toca al jugador, lo mata
	call le_dan		;4cb5   ; le_dan: Cy si le da un tiro del jugador (fichas de 0xA9FD), IY = el tiro
	ret nc			;4cb8
	ld a,015h		;4cb9
	ld e,019h		;4cbb
	jp borra_tiro_y_cambia		;4cbd   ; borra_tiro_y_cambia: El tiro se borra y el objeto pasa al tipo A
cae_tipo_12:		; Si toca al jugador lo mata y se convierte en el tipo 0x12
	call mata_al_tocar		;4cc0   ; mata_al_tocar: Si toca al jugador, lo mata
	ret nc			;4cc3
	ld a,012h		;4cc4
	jp cambia_tipo		;4cc6   ; cambia_tipo: Pasa al tipo A desde el principio (dibujo y estado 0) y suma E puntos
enemigo_estado_2:		; Si toca al jugador lo mata y pasa al estado 2; si le da un tiro especial (tipo 2), el tiro se borra; si no, 150 puntos
	call mata_al_tocar		;4cc9   ; mata_al_tocar: Si toca al jugador, lo mata
	jr nc,L_4CD2		;4ccc
	ld (ix+002h),002h		;4cce   ; ficha +0x02 el estado
L_4CD2:
	call le_dan		;4cd2   ; le_dan: Cy si le da un tiro del jugador (fichas de 0xA9FD), IY = el tiro
	ret nc			;4cd5
	ld a,(iy+00ah)		;4cd6
	cp 002h		;4cd9
	jr nz,L_4CE2		;4cdb
	set 2,(iy+000h)		;4cdd
	ret			;4ce1
L_4CE2:
	set 2,(ix+000h)		;4ce2   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld e,096h		;4ce6
	jp suma_puntos		;4ce8   ; suma_puntos: Suma E a los puntos (0xA7CF) y los pinta
enemigo_50:		; Mata al tocar; si le dan, tipo 0x16 y 50 puntos (Z si ha pasado)
	call mata_al_tocar		;4ceb   ; mata_al_tocar: Si toca al jugador, lo mata
le_dan_16:		; Si le dan: tipo 0x16 y 50 puntos (Z si ha pasado)
	ld b,032h		;4cee
	ld c,016h		;4cf0
	call cambia_si_le_dan		;4cf2   ; cambia_si_le_dan: Si le da un tiro que no sea el especial, el tiro se borra, pasa al tip
	ld a,(ix+00ah)		;4cf5   ; ficha +0x0A el tipo
	cp 016h		;4cf8
	ret			;4cfa
enemigo_13:		; Al tocar al jugador pasa al tipo 0x13; si no, si le dan, 100 puntos y tipo 0x13 (Z si es del 0x13)
	call mata_al_tocar		;4cfb   ; mata_al_tocar: Si toca al jugador, lo mata
	jr nc,L_4D07		;4cfe
	ld a,013h		;4d00
	ld (ix+00ah),a		;4d02   ; ficha +0x0A el tipo
	or a			;4d05
	ret			;4d06
L_4D07:
	ld b,064h		;4d07
	ld c,013h		;4d09
	call cambia_si_le_dan		;4d0b   ; cambia_si_le_dan: Si le da un tiro que no sea el especial, el tiro se borra, pasa al tip
	ld a,(ix+00ah)		;4d0e   ; ficha +0x0A el tipo
	cp 013h		;4d11
	ret			;4d13
le_dan_suelta_1d:		; Si le dan (0x4CEE): suelta un 0x1D en las 5 fichas de 0xAB0D
	call le_dan_16		;4d14   ; le_dan_16: Si le dan: tipo 0x16 y 50 puntos (Z si ha pasado)
	jp z,borra_1d		;4d17   ; borra_1d: Borra el objeto del tipo 0x1D
	ret			;4d1a
enemigo_suelta_5:		; Como 0x4CEB y, al pasar, despierta un objeto del tipo 5
	call enemigo_50		;4d1b   ; enemigo_50: Mata al tocar; si le dan, tipo 0x16 y 50 puntos (Z si ha pasado)
	jp z,despierta_5		;4d1e   ; despierta_5: Despierta (estado 0) al objeto del tipo 5 de las fichas de 0xA89D
	ret			;4d21
le_dan_suelta_22:		; Si le dan: suelta un 0x22
	call le_dan_16		;4d22   ; le_dan_16: Si le dan: tipo 0x16 y 50 puntos (Z si ha pasado)
	jp z,borra_22		;4d25   ; borra_22: Borra el objeto del tipo 0x22
	ret			;4d28
enemigo_suelta_1c:		; Como 0x4CFB y, al pasar al tipo 0x13, despierta un 0x1C
	call enemigo_13		;4d29   ; enemigo_13: Al tocar al jugador pasa al tipo 0x13; si no, si le dan, 100 puntos y
	ld a,(ix+00ah)		;4d2c   ; ficha +0x0A el tipo
	cp 013h		;4d2f
	jp z,despierta_1c		;4d31   ; despierta_1c: Despierta al objeto del tipo 0x1C
	ret			;4d34
enemigo_100:		; Mata al tocar; si le dan, tipo 0x12 y 100 puntos
	call mata_al_tocar		;4d35   ; mata_al_tocar: Si toca al jugador, lo mata
	ld b,064h		;4d38
	ld c,012h		;4d3a
cambia_si_le_dan:		; Si le da un tiro que no sea el especial, el tiro se borra, pasa al tipo C y suma B puntos
	push bc			;4d3c
	call le_dan		;4d3d   ; le_dan: Cy si le da un tiro del jugador (fichas de 0xA9FD), IY = el tiro
	pop bc			;4d40
	ret nc			;4d41
	ld a,(iy+00ah)		;4d42
	cp 002h		;4d45
	ret z			;4d47
	ld e,b			;4d48
	ld a,c			;4d49
	jr cambia_tipo		;4d4a
borra_tiro_y_cambia:		; El tiro se borra y el objeto pasa al tipo A
	set 2,(iy+000h)		;4d4c
cambia_tipo:		; Pasa al tipo A desde el principio (dibujo y estado 0) y suma E puntos
	ld (ix+00ah),a		;4d50   ; ficha +0x0A el tipo
	xor a			;4d53
	ld (ix+009h),a		;4d54   ; ficha +0x09 el dibujo
	ld (ix+002h),a		;4d57   ; ficha +0x02 el estado
	jr suma_puntos		;4d5a
recarga_reloj:		; Al tocarlo: se borra y la barra se llena entera (cifra 9 y 20 segmentos)
	call toca_jugador		;4d5c   ; toca_jugador: Cy si el objeto toca al jugador
	ret nc			;4d5f
	set 2,(ix+000h)		;4d60   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld a,009h		;4d64
	ld (0a7cah),a		;4d66   ; 0xA7CA la cifra de la barra (9)
	ld a,014h		;4d69
	ld (0a7c9h),a		;4d6b   ; 0xA7C9 segmentos de la barra (20)
	jp dibuja_cifra_barra		;4d6e   ; dibuja_cifra_barra: La cifra de la barra (0xA7CA) en el marcador, columna 0x2E, fila 0x98
suma_puntos:		; Suma E a los puntos (0xA7CF) y los pinta
	ld d,000h		;4d71
	ld hl,(0a7cfh)		;4d73   ; 0xA7CF los puntos
	add hl,de			;4d76
	ld (0a7cfh),hl		;4d77   ; 0xA7CF los puntos
	jp dibuja_puntos		;4d7a   ; dibuja_puntos: Los puntos (0xA7CF) en el marcador, en (0x32, 0x98)
toca_el_final:		; Al tocarlo se acaba la parte 1 (0x9DDE)
	call toca_jugador		;4d7d   ; toca_jugador: Cy si el objeto toca al jugador
	ret nc			;4d80
	jp final_parte1		;4d81   ; final_parte1: El final: la zona de juego en negro con el letrero de 0x7E06 corriendo
suelta_grupo:		; Suelta el grupo A de la tabla 0x81D5 (10 bytes: cuantos, separacion, fichas, objeto)
	call entrada_grupo		;4d84   ; la entrada del grupo
	call grupo_libre		;4d87   ; si alguna de sus fichas esta en uso, nada
	ret c			;4d8a
	ld de,00004h		;4d8b
	add iy,de		;4d8e
	push iy		;4d90
	push hl			;4d92
	pop iy		;4d93   ; la ficha en HL
	pop hl			;4d95
	ld d,a			;4d96
	ld e,000h		;4d97
grupo_uno:		; Cada objeto del grupo, separados por la cuenta (ix+4)
	push bc			;4d99
	push hl			;4d9a
	push de			;4d9b
	call crea_desde		;4d9c   ; creado
	set 5,(iy+000h)		;4d9f   ; no se pinta hasta que salga
	set 2,(iy+001h)		;4da3   ; mira hacia el jugador
	call distancia_x		;4da7   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_4DB0		;4daa
	res 2,(iy+001h)		;4dac
L_4DB0:
	pop de			;4db0   ; su retraso
	ld (iy+004h),e		;4db1
	ld a,d			;4db4
	add a,e			;4db5
	ld e,a			;4db6
	ld bc,00010h		;4db7   ; la ficha siguiente
	add iy,bc		;4dba
	pop hl			;4dbc
	pop bc			;4dbd
	djnz grupo_uno		;4dbe
	or a			;4dc0
	ret			;4dc1
grupo_libre:		; Cy si alguna de las fichas del grupo esta en uso
	ld l,(iy+002h)		;4dc2
	ld h,(iy+003h)		;4dc5
	ld b,(iy+000h)		;4dc8
	ld de,00010h		;4dcb
grupo_mira:		; Mira si alguna de las fichas del grupo esta en uso
	bit 7,(hl)		;4dce
	jr nz,L_4DE3		;4dd0
	add hl,de			;4dd2
	djnz grupo_mira		;4dd3
	ld b,(iy+000h)		;4dd5   ; cuantos, la primera ficha y la separacion
	ld l,(iy+002h)		;4dd8
	ld h,(iy+003h)		;4ddb
	ld a,(iy+001h)		;4dde
	or a			;4de1
	ret			;4de2
L_4DE3:
	scf			;4de3
	ret			;4de4
entrada_grupo:		; IY = la entrada A de la tabla de grupos (0x81D5, 10 bytes)
	ld de,0000ah		;4de5
	call multiplica		;4de8   ; multiplica: HL = A * DE
	ex de,hl			;4deb
	ld iy,081d5h		;4dec
	add iy,de		;4df0
	ret			;4df2
espera_y_vuelve:		; Espera (ix+4) cuadros; luego se pinta otra vez y vuelve al estado 1
	ld a,(ix+004h)		;4df3   ; ficha +0x04 cuenta
	or a			;4df6
	jr z,L_4DFE		;4df7
	dec a			;4df9
	ld (ix+004h),a		;4dfa   ; ficha +0x04 cuenta
	ret			;4dfd
L_4DFE:
	res 5,(ix+000h)		;4dfe   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	set 1,(ix+000h)		;4e02   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld (ix+002h),001h		;4e06   ; ficha +0x02 el estado
	ret			;4e0a
anda_y_sigue:		; Anda con la animacion IY y, al acabar, pasa al estado siguiente con la cuenta C
	push bc			;4e0b
	call mueve_tramos		;4e0c   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	pop bc			;4e0f
	ret nc			;4e10
	inc (ix+002h)		;4e11   ; ficha +0x02 el estado
	ld (ix+004h),c		;4e14   ; ficha +0x04 cuenta
	ret			;4e17
sube_y_baja:		; Sube y baja (0x8FAC); al acabar la cuenta vuelve al estado anterior; si choca, se borra
	call sube_baja		;4e18   ; sube_baja: Va hacia el jugador (0x4851) (ix+4) pasos
	jr c,se_borra		;4e1b
	ld a,(ix+004h)		;4e1d   ; ficha +0x04 cuenta
	or a			;4e20
	ret nz			;4e21
	dec (ix+002h)		;4e22   ; ficha +0x02 el estado
	ret			;4e25
se_borra:		; Bit 2: la ficha se borra al pintar
	set 2,(ix+000h)		;4e26   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;4e2a
anda_y_borra:		; Anda; si choca con algo, se borra
	call mueve_tramos		;4e2b   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
borra_si_choca:		; Si ha chocado con algo (bits 4-7 de +1), se borra
	ld a,(ix+001h)		;4e2e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;4e31
	ret z			;4e33
	set 2,(ix+000h)		;4e34   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;4e38
vuela_y_borra:		; Vuela (0x8F6A) y, si choca, se borra
	call vuela		;4e39   ; vuela: Vuela (ix+4) pasos con dy/dx de la animacion
	jr c,borra_si_choca		;4e3c
	ret			;4e3e
vuela_hacia:		; Vuela mirando al jugador; cerca de el (0x19), al estado siguiente
	call vuela		;4e3f   ; vuela: Vuela (ix+4) pasos con dy/dx de la animacion
	set 2,(ix+001h)		;4e42   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;4e46   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_4E4F		;4e49
	res 2,(ix+001h)		;4e4b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_4E4F:
	ld de,00019h		;4e4f
	or a			;4e52
	sbc hl,de		;4e53
	jr nc,tira_cada_20		;4e55
	inc (ix+002h)		;4e57   ; ficha +0x02 el estado
	ret			;4e5a
vuela_y_tira:		; Vuela y, cada 20 cuadros, tira hacia el jugador (0x8126 en 0xAA7D) con el sonido 0xA477
	call vuela		;4e5b   ; vuela: Vuela (ix+4) pasos con dy/dx de la animacion
	call distancia_y		;4e5e   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ret c			;4e61
tira_cada_20:		; Cada 20 cuadros, si el jugador esta a mas de 8, le tira un objeto
	inc (ix+006h)		;4e62   ; ficha +0x06 dato del objeto
	ld a,(ix+006h)		;4e65   ; ficha +0x06 dato del objeto
	cp 014h		;4e68
	ret c			;4e6a
	call distancia_x		;4e6b   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld de,00008h		;4e6e
	or a			;4e71
	sbc hl,de		;4e72
	ret c			;4e74
	ld hl,08126h		;4e75
	ld iy,0aa7dh		;4e78   ; 0xAA7D las fichas de los tiros de los enemigos
	ld b,002h		;4e7c
	call dispara_objeto		;4e7e   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;4e81
	set 1,(iy+000h)		;4e82
	ld (ix+006h),000h		;4e86   ; ficha +0x06 dato del objeto
	ld hl,0a477h		;4e8a
	jp efecto		;4e8d   ; efecto: Toca el guion HL en el primer canal libre
anda_y_tira:		; Anda y, de vez en cuando (al azar > 0xC8), suelta el objeto 0x8131
	call mueve_tramos		;4e90   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	bit 6,(ix+000h)		;4e93   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4e97
	call azar		;4e98   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 0c8h		;4e9b
	ret c			;4e9d
	ld hl,08131h		;4e9e
	ld iy,0ab0dh		;4ea1   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,001h		;4ea5
	jp dispara_objeto		;4ea7   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
visor_objeto:		; Con el reloj corriendo, se mueve con 0x8FD9
	call queda_tiempo		;4eaa   ; queda_tiempo: NZ si queda tiempo en la barra
	ret z			;4ead
	call persigue_paso		;4eae   ; persigue_paso: Persigue al jugador un paso
	ret			;4eb1
L_4EB2:
	ret			;4eb2
reloj_corre:		; NZ si el reloj de la barra corre (y no esta el objeto de 0xA88D en el bit 6)
	ld a,(0a88dh)		;4eb3   ; 0xA88D la ficha del visor
	bit 6,a		;4eb6
	jr z,queda_tiempo		;4eb8
	xor a			;4eba
	ret			;4ebb
queda_tiempo:		; NZ si queda tiempo en la barra
	ld a,(0a7c9h)		;4ebc   ; 0xA7C9 segmentos de la barra (20)
	ld bc,(0a7cah)		;4ebf   ; 0xA7CA la cifra de la barra (9)
	or c			;4ec3
	ret			;4ec4
anda_y_suelta:		; Anda; si el azar da menos de 0x28, suelta el grupo 1
	call anda_y_gira		;4ec5   ; anda_y_gira: Anda y se da la vuelta al chocar
	bit 6,(ix+000h)		;4ec8   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4ecc
	call azar		;4ecd   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 028h		;4ed0
	ret nc			;4ed2
	ld a,001h		;4ed3
	jp suelta_grupo		;4ed5   ; suelta_grupo: Suelta el grupo A de la tabla 0x81D5 (10 bytes: cuantos, separacion, f
cae_al_suelo:		; Cae (dy 4) hasta pisar suelo; entonces, al estado siguiente
	bit 6,(ix+001h)		;4ed8   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,estado_siguiente		;4edc
	ld (ix+007h),000h		;4ede   ; ficha +0x07 dx
	ld (ix+008h),004h		;4ee2   ; ficha +0x08 dy
	call mueve		;4ee6   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	jp choca_suelo		;4ee9   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
estado_siguiente:		; Estado + 1
	inc (ix+002h)		;4eec   ; ficha +0x02 el estado
	ret			;4eef
anda_y_suelta_3:		; Anda; con el jugador debajo y al azar, suelta el grupo 3
	call anda_y_gira		;4ef0   ; anda_y_gira: Anda y se da la vuelta al chocar
	bit 6,(ix+000h)		;4ef3   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4ef7
	call distancia_y		;4ef8   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ret nc			;4efb
	call azar		;4efc   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 064h		;4eff
	ret nc			;4f01
	ld a,003h		;4f02
	jp suelta_grupo		;4f04   ; suelta_grupo: Suelta el grupo A de la tabla 0x81D5 (10 bytes: cuantos, separacion, f
sube_c:		; Sube 12 puntos cada cuadro (ix+6 veces) y luego suelta el objeto 0x7FA9 en 0xAB0D
	bit 2,(ix+000h)		;4f07   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,a_tipo_13		;4f0b
	call anima_o_sale		;4f0d   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	ld a,(ix+004h)		;4f10   ; ficha +0x04 cuenta
	cp (ix+006h)		;4f13   ; ficha +0x06 dato del objeto
	jr z,suelta_7fa9		;4f16
	inc (ix+006h)		;4f18   ; ficha +0x06 dato del objeto
	ld a,(ix+00bh)		;4f1b   ; ficha +0x0B la Y
	sub 00ch		;4f1e
	ld (ix+00bh),a		;4f20   ; ficha +0x0B la Y
	ret			;4f23
suelta_7fa9:		; Siguiente estado y suelta 0x7FA9
	inc (ix+002h)		;4f24   ; ficha +0x02 el estado
	ld iy,0ab0dh		;4f27   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;4f2b
	ld hl,07fa9h		;4f2d
	jp dispara_objeto		;4f30   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
baja_c:		; Baja 12 puntos cada cuadro hasta deshacer la subida
	bit 2,(ix+000h)		;4f33   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,a_tipo_13		;4f37
	call anima_o_sale		;4f39   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	ld a,(ix+00bh)		;4f3c   ; ficha +0x0B la Y
	add a,00ch		;4f3f
	ld (ix+00bh),a		;4f41   ; ficha +0x0B la Y
	dec (ix+006h)		;4f44   ; ficha +0x06 dato del objeto
	ret nz			;4f47
	set 5,(ix+000h)		;4f48   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp estado_cero		;4f4c   ; estado_cero: Estado y cuentas a cero
anda_hacia:		; Anda hasta chocar o llegar a 4 del jugador: entonces se vuelve tipo 0x14 (si choca 0x13)
	bit 2,(ix+000h)		;4f4f   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,a_tipo_13		;4f53
	set 1,(ix+000h)		;4f55   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call mueve_tramos		;4f59   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ld a,(ix+001h)		;4f5c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;4f5f
	jr nz,a_tipo_13		;4f61
	call distancia_x		;4f63   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	or a			;4f66
	ld de,00004h		;4f67
	sbc hl,de		;4f6a
	ret nc			;4f6c
	ld (ix+00ah),014h		;4f6d   ; ficha +0x0A el tipo
	jr desde_cero		;4f71
a_tipo_13:		; Pasa al tipo 0x13
	ld (ix+00ah),013h		;4f73   ; ficha +0x0A el tipo
desde_cero:		; Dibujo y estado a 0 y sin borrar
	xor a			;4f77
	ld (ix+009h),a		;4f78   ; ficha +0x09 el dibujo
	ld (ix+002h),a		;4f7b   ; ficha +0x02 el estado
	res 2,(ix+000h)		;4f7e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;4f82
anima_y_pasa:		; Anima; al llegar a un dibujo marcado, a estado 2 con el
	call anima_lado		;4f83   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;4f86
	or a			;4f87
	ret z			;4f88
	ld (ix+009h),a		;4f89   ; ficha +0x09 el dibujo
	ld (ix+002h),002h		;4f8c   ; ficha +0x02 el estado
	ld (ix+004h),000h		;4f90   ; ficha +0x04 cuenta
	ret			;4f94
golpea:		; Estado de golpe: en el primer cuadro suelta el objeto HL o DE (segun el lado) con el sonido 0xA441; al 7, siguiente
	inc (ix+004h)		;4f95   ; ficha +0x04 cuenta
	ld a,(ix+004h)		;4f98   ; ficha +0x04 cuenta
	cp 007h		;4f9b
	jp z,estado_siguiente		;4f9d   ; estado_siguiente: Estado + 1
	cp 001h		;4fa0
	ret nz			;4fa2
	ld iy,0ab0dh		;4fa3   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	bit 2,(ix+001h)		;4fa7   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_4FAE		;4fab
	ex de,hl			;4fad
L_4FAE:
	ld b,005h		;4fae
	call dispara_objeto		;4fb0   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;4fb3
	set 1,(iy+000h)		;4fb4
	ld hl,0a441h		;4fb8
	jp efecto		;4fbb   ; efecto: Toca el guion HL en el primer canal libre
anima_y_vuelve:		; Anima; al dibujo marcado vuelve al estado 0 (o se borra si (ix+5) tiene el bit 7)
	call anima_lado		;4fbe   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;4fc1
	or a			;4fc2
	ret z			;4fc3
	bit 7,(ix+005h)		;4fc4   ; ficha +0x05 cuenta o limite
	jr nz,borra_y_despierta		;4fc8
	ld (ix+009h),a		;4fca   ; ficha +0x09 el dibujo
	ld (ix+002h),000h		;4fcd   ; ficha +0x02 el estado
	ret			;4fd1
borra_y_despierta:		; Se borra y despierta al objeto del tipo 5
	set 2,(ix+000h)		;4fd2   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
despierta_5:		; Despierta (estado 0) al objeto del tipo 5 de las fichas de 0xA89D
	ld a,005h		;4fd6
	ld iy,0a89dh		;4fd8   ; 0xA89D las 22 fichas de los objetos
	ld b,016h		;4fdc
	call busca_tipo		;4fde   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	ret c			;4fe1
	res 5,(iy+000h)		;4fe2
	ld (iy+004h),000h		;4fe6
	ld (iy+002h),000h		;4fea
	ld (iy+005h),000h		;4fee
	ret			;4ff2
avanza_3:		; Avanza 3 puntos hacia donde mira; al chocar de lado, siguiente estado
	set 1,(ix+000h)		;4ff3   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call anima_lado		;4ff7   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;4ffa
	ld de,00003h		;4ffb
	bit 2,(ix+001h)		;4ffe   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_5007		;5002
	ld de,0fffdh		;5004
L_5007:
	ld l,(ix+00ch)		;5007   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;500a   ; ficha +0x0D la X (alta)
	add hl,de			;500d
	ld (ix+00ch),l		;500e   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;5011   ; ficha +0x0D la X (alta)
	call choca_lados		;5014   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;5017   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 030h		;501a
	jr nz,L_5028		;501c
	ld a,(ix+006h)		;501e   ; ficha +0x06 dato del objeto
	cp 003h		;5021
	ret z			;5023
	inc (ix+006h)		;5024   ; ficha +0x06 dato del objeto
	ret			;5027
L_5028:
	inc (ix+002h)		;5028   ; ficha +0x02 el estado
	ret			;502b
anima_cuenta:		; Anima; al acabar baja (ix+6) y se borra al no quedar
	call anima_lado		;502c   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;502f
	or a			;5030
	jr nz,L_503C		;5031
	ld a,(ix+006h)		;5033   ; ficha +0x06 dato del objeto
	or a			;5036
	ret z			;5037
	dec (ix+006h)		;5038   ; ficha +0x06 dato del objeto
	ret			;503b
L_503C:
	set 2,(ix+000h)		;503c   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;5040
vuela_hasta_chocar:		; Se mueve y, al chocar de lado, pasa al tipo 0x13
	set 1,(ix+000h)		;5041   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call anima_lado		;5045   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;5048
	call mueve		;5049   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call choca_lados		;504c   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;504f   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 030h		;5052
	jp nz,a_tipo_13		;5054   ; a_tipo_13: Pasa al tipo 0x13
	ret			;5057
salta_hacia:		; Salta (0x8F28 / 0x9019) hacia el jugador
	ld a,(ix+005h)		;5058   ; ficha +0x05 cuenta o limite
	or a			;505b
	jp nz,cae_lado		;505c   ; cae_lado: Cae hacia el lado; al llegar al suelo, deja de caer
	call salto_largo		;505f   ; salto_largo: Salto hacia delante: sube y, sin suelo, cae
	jr c,salta_al_bloque		;5062
	bit 6,(ix+001h)		;5064   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret z			;5068
	call distancia_x		;5069   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld de,0001eh		;506c
	or a			;506f
	sbc hl,de		;5070
	ret nc			;5072
	ld (ix+002h),000h		;5073   ; ficha +0x02 el estado
	ret			;5077
salta_al_bloque:		; Apunta la altura del bloque del choque para el salto
	call tamano_objeto		;5078   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld iy,(0a7bfh)		;507b   ; 0xA7BF el bloque del choque de lado
	ld a,(iy+004h)		;507f
	ld de,(0a7b9h)		;5082   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	sub e			;5086
	dec a			;5087
	ld (ix+005h),a		;5088   ; ficha +0x05 cuenta o limite
	ret			;508b
solo_anima:		; Solo anima
	jp anima_lado		;508c   ; anima_lado: Anima con la animacion del lado al que mira
salto_y_cero:		; Salto (0x8EB0) de (ix+6) pasos y vuelve al estado 0
	ld c,(ix+006h)		;508f   ; ficha +0x06 dato del objeto
	call salto		;5092   ; salto: Salto de C pasos: sube con dy de la animacion y baja despues; Cy al pi
	ret nc			;5095
	jp estado_cero		;5096   ; estado_cero: Estado y cuentas a cero
tira_lado:		; Tira el objeto HL (o DE si mira a la izquierda) en las 22 fichas y vuelve al estado guardado
	bit 2,(ix+001h)		;5099   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_50A0		;509d
	ex de,hl			;509f
L_50A0:
	ld iy,0a89dh		;50a0   ; 0xA89D las 22 fichas de los objetos
	ld b,016h		;50a4
	call dispara_objeto		;50a6   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;50a9
	set 1,(iy+001h)		;50aa
	ld a,(ix+005h)		;50ae   ; ficha +0x05 cuenta o limite
	ld (ix+002h),a		;50b1   ; ficha +0x02 el estado
	ret			;50b4
tira_si_cerca:		; Si el jugador esta a menos de 0x14 en horizontal y 0x20 en vertical, tira 0x8038/0x803E
	call sube_baja		;50b5   ; sube_baja: Va hacia el jugador (0x4851) (ix+4) pasos
	call distancia_x		;50b8   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld de,00014h		;50bb
	or a			;50be
	sbc hl,de		;50bf
	ret nc			;50c1
	call distancia_y		;50c2   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	cp 020h		;50c5
	ret nc			;50c7
	ld iy,0ab0dh		;50c8   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;50cc
	ld hl,08038h		;50ce
	bit 2,(ix+001h)		;50d1   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_50DA		;50d5
	ld hl,0803eh		;50d7
L_50DA:
	call dispara_objeto		;50da   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;50dd
	ld (iy+004h),006h		;50de
	ld (iy+005h),001h		;50e2
	ld (ix+002h),002h		;50e6   ; ficha +0x02 el estado
	ld hl,0a441h		;50ea
	jp efecto		;50ed   ; efecto: Toca el guion HL en el primer canal libre
vuela_cuenta:		; Vuela; al acabar la cuenta, desde cero
	call vuela		;50f0   ; vuela: Vuela (ix+4) pasos con dy/dx de la animacion
	ld a,(ix+004h)		;50f3   ; ficha +0x04 cuenta
	or a			;50f6
	ret nz			;50f7
	jp estado_cero		;50f8   ; estado_cero: Estado y cuentas a cero
anima_y_mueve:		; Anima y se mueve
	call anima_lado		;50fb   ; anima_lado: Anima con la animacion del lado al que mira
	jp mueve		;50fe   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
sube_5:		; Sube 5 veces con la animacion (sonido 0xA460) y pasa al estado 2
	ld a,(iy+003h)		;5101
	bit 7,a		;5104
	jr z,L_510A		;5106
	neg		;5108
L_510A:
	ld (iy+003h),a		;510a
	call anda		;510d   ; anda: Anima con IY y se mueve (dy, dx de la animacion); choques de lado si s
	ret nc			;5110
	call sonido_a460		;5111   ; sonido_a460: El sonido de 0xA460
	ld a,(ix+006h)		;5114   ; ficha +0x06 dato del objeto
	inc a			;5117
	ld (ix+006h),a		;5118   ; ficha +0x06 dato del objeto
	cp 005h		;511b
	ret nz			;511d
	ld (ix+002h),002h		;511e   ; ficha +0x02 el estado
	ret			;5122
baja_5:		; Deshace la subida; al acabar, estado 0 (o 3)
	ld a,(ix+006h)		;5123   ; ficha +0x06 dato del objeto
	or a			;5126
	jr z,fin_sube_baja		;5127
	ld a,(iy+003h)		;5129
	bit 7,a		;512c
	jr nz,L_5132		;512e
	neg		;5130
L_5132:
	ld (iy+003h),a		;5132
	call anda		;5135   ; anda: Anima con IY y se mueve (dy, dx de la animacion); choques de lado si s
	ret nc			;5138
	call sonido_a460		;5139   ; sonido_a460: El sonido de 0xA460
	dec (ix+006h)		;513c   ; ficha +0x06 dato del objeto
	bit 7,(ix+005h)		;513f   ; ficha +0x05 cuenta o limite
	ret z			;5143
	ld (ix+009h),000h		;5144   ; ficha +0x09 el dibujo
	ret			;5148
fin_sube_baja:		; Acaba la subida y bajada
	ld (ix+002h),000h		;5149   ; ficha +0x02 el estado
	bit 7,(ix+005h)		;514d   ; ficha +0x05 cuenta o limite
	ret z			;5151
	ld (ix+002h),003h		;5152   ; ficha +0x02 el estado
	ld (ix+005h),00ah		;5156   ; ficha +0x05 cuenta o limite
	ret			;515a
sonido_a460:		; El sonido de 0xA460
	ld hl,0a460h		;515b
	jp efecto		;515e   ; efecto: Toca el guion HL en el primer canal libre
atrapa:		; Atrapa al jugador (estado 0x10) y lo pone en su sitio; bit 1 de 0xA7F7
	ld a,(0a87fh)		;5161   ; 0xA87F el estado del jugador
	cp 010h		;5164
	ret z			;5166
	ld a,(ix+005h)		;5167   ; ficha +0x05 cuenta o limite
	or a			;516a
	jr z,L_517C		;516b
	dec a			;516d
	cp 005h		;516e
	jr nz,L_5178		;5170
	ld e,(iy+002h)		;5172
	ld (ix+009h),e		;5175   ; ficha +0x09 el dibujo
L_5178:
	ld (ix+005h),a		;5178   ; ficha +0x05 cuenta o limite
	ret			;517b
L_517C:
	ld a,010h		;517c
	ld (0a87fh),a		;517e   ; 0xA87F el estado del jugador
	xor a			;5181
	ld (0a882h),a		;5182
	ld (0a881h),a		;5185   ; 0xA881 la cuenta del jugador
	call tamano_objeto		;5188   ; tamano_objeto: 0xA7B9 = alto y 0xA7BA = ancho del tipo del objeto (tabla 0x7C3B)
	ld a,(0a7b9h)		;518b   ; 0xA7B9 alto del objeto (tabla 0x7C3B)
	add a,(ix+00bh)		;518e   ; ficha +0x0B la Y
	ld (0a888h),a		;5191   ; 0xA888 la Y del jugador
	ld l,(ix+00ch)		;5194   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;5197   ; ficha +0x0D la X (alta)
	ld (0a889h),hl		;519a   ; 0xA889 la X del jugador
	ld hl,0a7f7h		;519d   ; 0xA7F7 topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	set 1,(hl)		;51a0
	ret			;51a2
sube_y_cambia:		; Sube y baja y pasa al tipo 0x15
	call sube_baja		;51a3   ; sube_baja: Va hacia el jugador (0x4851) (ix+4) pasos
	ret nc			;51a6
	ld (ix+00ah),015h		;51a7   ; ficha +0x0A el tipo
	jp estado_cero		;51ab   ; estado_cero: Estado y cuentas a cero
estalla:		; Estalla: 4 trozos (0x813A) con las velocidades de 0x8140, y se borra
	call anima_o_sale		;51ae   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	ld b,004h		;51b1
	ld hl,08140h		;51b3
L_51B6:
	push bc			;51b6
	push hl			;51b7
	ld hl,0813ah		;51b8
	ld b,016h		;51bb
	ld iy,0a89dh		;51bd   ; 0xA89D las 22 fichas de los objetos
	call dispara_objeto		;51c1   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	pop hl			;51c4
	pop bc			;51c5
	jr c,L_51D2		;51c6
	ld a,(hl)			;51c8
	inc hl			;51c9
	ld (iy+008h),a		;51ca
	ld a,(hl)			;51cd
	inc hl			;51ce
	ld (iy+007h),a		;51cf
L_51D2:
	djnz L_51B6		;51d2
	set 2,(ix+000h)		;51d4   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;51d8
anima_suelta_80b8:		; Anima y al dibujo marcado suelta 0x80B8 (sonido 0xA477)
	call anima_lado		;51d9   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;51dc
	or a			;51dd
	ret z			;51de
	ld (ix+009h),a		;51df   ; ficha +0x09 el dibujo
	ld hl,080b8h		;51e2
	ld iy,0ab0dh		;51e5   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;51e9
	call dispara_objeto		;51eb   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;51ee
	inc (ix+002h)		;51ef   ; ficha +0x02 el estado
	ld hl,0a477h		;51f2
	jp efecto		;51f5   ; efecto: Toca el guion HL en el primer canal libre
anima_y_esconde:		; Anima y al dibujo marcado deja de pintarse
	call anima_lado		;51f8   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;51fb
	or a			;51fc
	ret z			;51fd
	set 5,(ix+000h)		;51fe   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp estado_cero		;5202   ; estado_cero: Estado y cuentas a cero
se_gira_al_jugador:		; Mira hacia el jugador y espera un rato al azar
	call anima_lado		;5205   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;5208
	or a			;5209
	ret z			;520a
	set 2,(ix+001h)		;520b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;520f   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_5218		;5212
	res 2,(ix+001h)		;5214   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_5218:
	inc (ix+002h)		;5218   ; ficha +0x02 el estado
	call azar		;521b   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	and 00fh		;521e
	add a,003h		;5220
	ld (ix+006h),a		;5222   ; ficha +0x06 dato del objeto
	res 3,(ix+001h)		;5225   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret			;5229
animacion_7fcc:		; Anima con 0x7FCC
	ld iy,07fcch		;522a
	call anima_o_sale		;522e   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	ret			;5231
persigue_1:		; Persigue al jugador y pasa al estado 1
	call persigue		;5232   ; persigue: Velocidad hacia el jugador: dx +-1 (si esta a mas de 10) y dy +-2
	ld (ix+002h),001h		;5235   ; ficha +0x02 el estado
	ret			;5239
espera_jugador:		; Escondido hasta que el jugador pasa por debajo un rato; luego sale
	set 3,(ix+000h)		;523a   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	set 5,(ix+000h)		;523e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call distancia_y		;5242   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ret nc			;5245
	inc (ix+005h)		;5246   ; ficha +0x05 cuenta o limite
	ld a,(ix+005h)		;5249   ; ficha +0x05 cuenta o limite
	cp 014h		;524c
	ret c			;524e
	call azar		;524f   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	or 001h		;5252
	and 007h		;5254
	ld (ix+004h),a		;5256   ; ficha +0x04 cuenta
	inc (ix+002h)		;5259   ; ficha +0x02 el estado
	res 5,(ix+000h)		;525c   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;5260
a_derecha_hasta:		; Mira a la derecha; se esconde cuando el jugador queda a mas de 0x0C
	set 2,(ix+001h)		;5261   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call escondido		;5265   ; escondido: Sin pintar y no choca
	ld de,0000ch		;5268
	jr c,L_5279		;526b
	ret			;526d
a_izquierda_hasta:		; Mira a la izquierda; se esconde cuando el jugador queda a mas de 6
	res 2,(ix+001h)		;526e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call escondido		;5272   ; escondido: Sin pintar y no choca
	ret c			;5275
	ld de,00006h		;5276
L_5279:
	or a			;5279
	sbc hl,de		;527a
	ret c			;527c
	ld a,(ix+004h)		;527d   ; ficha +0x04 cuenta
	or a			;5280
	jr z,L_5287		;5281
	dec (ix+004h)		;5283   ; ficha +0x04 cuenta
	ret			;5286
L_5287:
	res 5,(ix+000h)		;5287   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld (ix+002h),001h		;528b   ; ficha +0x02 el estado
	ret			;528f
escondido:		; Sin pintar y no choca
	set 3,(ix+000h)		;5290   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	set 5,(ix+000h)		;5294   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp distancia_x		;5298   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
salta_o_tira:		; Segun la distancia y el azar: salta, tira (0x8011/0x8017) o se acerca
	set 3,(ix+000h)		;529b   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,0800ch		;529f
	set 2,(ix+001h)		;52a3   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;52a7   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_52B0		;52aa
	res 2,(ix+001h)		;52ac   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_52B0:
	push hl			;52b0
	call anima_lado		;52b1   ; anima_lado: Anima con la animacion del lado al que mira
	pop hl			;52b4
	ld de,0001eh		;52b5
	or a			;52b8
	sbc hl,de		;52b9
	jr c,L_52C2		;52bb
	ld (ix+002h),001h		;52bd   ; ficha +0x02 el estado
	ret			;52c1
L_52C2:
	ld de,0001ch		;52c2
	add hl,de			;52c5
	jr nc,L_52CF		;52c6
	call azar		;52c8   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 0f0h		;52cb
	jr nc,L_52EB		;52cd
L_52CF:
	call azar		;52cf   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	and 003h		;52d2
	jr z,L_52EB		;52d4
	ex af,af'			;52d6
	ld a,(0a87fh)		;52d7   ; 0xA87F el estado del jugador
	cp 005h		;52da
	jr z,L_5326		;52dc
	cp 009h		;52de
	jr nz,L_5326		;52e0
	ex af,af'			;52e2
	cp 001h		;52e3
	jr z,L_52EB		;52e5
	cp 002h		;52e7
	jr z,L_5319		;52e9
L_52EB:
	call distancia_y		;52eb   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	cp 018h		;52ee
	ret nc			;52f0
	ld iy,0ab0dh		;52f1   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;52f5
	ld hl,08011h		;52f7
	bit 2,(ix+001h)		;52fa   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_5303		;52fe
	ld hl,08017h		;5300
L_5303:
	call dispara_objeto		;5303   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;5306
	ld (iy+004h),005h		;5307
	ld (iy+005h),001h		;530b
	ld (ix+002h),002h		;530f   ; ficha +0x02 el estado
	ld hl,0a441h		;5313
	jp efecto		;5316   ; efecto: Toca el guion HL en el primer canal libre
L_5319:
	ld (ix+006h),006h		;5319   ; ficha +0x06 dato del objeto
	ld (ix+002h),003h		;531d   ; ficha +0x02 el estado
	res 3,(ix+001h)		;5321   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret			;5325
L_5326:
	call azar		;5326   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 008h		;5329
	ret nc			;532b
	call distancia_x		;532c   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld (ix+006h),l		;532f   ; ficha +0x06 dato del objeto
	ld (ix+002h),004h		;5332   ; ficha +0x02 el estado
	res 3,(ix+001h)		;5336   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret			;533a
L_533B:
	call azar		;533b   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 005h		;533e
	jr c,L_52EB		;5340
	ret			;5342
corre_y_gira:		; Corre; si el jugador esta lejos y salta, se da la vuelta; a veces suelta 0x8049
	res 3,(ix+001h)		;5343   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld iy,0801dh		;5347
	call mueve_tramos		;534b   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	call distancia_x		;534e   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	or a			;5351
	ld de,00014h		;5352
	sbc hl,de		;5355
	jr nc,L_5377		;5357
	ld a,(0a87fh)		;5359   ; 0xA87F el estado del jugador
	cp 009h		;535c
	ret nz			;535e
	call azar		;535f   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 032h		;5362
	jr c,L_5397		;5364
	ld a,(ix+001h)		;5366   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	xor 004h		;5369
	ld (ix+001h),a		;536b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+004h),00ah		;536e   ; ficha +0x04 cuenta
	ld (ix+002h),003h		;5372   ; ficha +0x02 el estado
	ret			;5376
L_5377:
	ld iy,0a89dh		;5377   ; 0xA89D las 22 fichas de los objetos
	ld b,016h		;537b
	ld a,020h		;537d
	call busca_tipo		;537f   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	ret nc			;5382
	call azar		;5383   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	and 00fh		;5386
	cp 008h		;5388
	ret nz			;538a
	ld hl,08049h		;538b
	ld iy,0a89dh		;538e   ; 0xA89D las 22 fichas de los objetos
	ld b,016h		;5392
	call dispara_objeto		;5394   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
L_5397:
	call azar		;5397   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 064h		;539a
	ret nc			;539c
	ld (ix+002h),001h		;539d   ; ficha +0x02 el estado
	ret			;53a1
suelta_80d2:		; Cada 30 cuadros suelta 0x80D2 en 0xAB0D
	ld iy,0ab0dh		;53a2   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld hl,080d2h		;53a6
	ld b,005h		;53a9
	jr suelta_cada_30		;53ab
suelta_80be:		; Cada 30 cuadros suelta 0x80BE en 0xA89D
	ld iy,0a89dh		;53ad   ; 0xA89D las 22 fichas de los objetos
	ld hl,080beh		;53b1
	ld b,016h		;53b4
	jr suelta_cada_30		;53b6
suelta_cada_30:		; Suelta el objeto HL cada 30 cuadros
	set 5,(ix+000h)		;53b8   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld a,(ix+004h)		;53bc   ; ficha +0x04 cuenta
	or a			;53bf
	jr nz,L_53CB		;53c0
	call dispara_objeto		;53c2   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;53c5
	ld (ix+004h),01eh		;53c6   ; ficha +0x04 cuenta
	ret			;53ca
L_53CB:
	dec (ix+004h)		;53cb   ; ficha +0x04 cuenta
	ret			;53ce
generador_0:		; Generador: suelta el grupo 0 cuando el jugador se acerca (4 veces)
	xor a			;53cf
	jr generador		;53d0
generador_2:		; Generador: suelta el grupo 2 cuando el jugador se acerca (4 veces)
	ld a,002h		;53d2
generador:		; Suelta el grupo A con el jugador a menos de 0x20; tras 4 se borra
	set 5,(ix+000h)		;53d4   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	push af			;53d8
	call distancia_x		;53d9   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	or a			;53dc
	ld de,00020h		;53dd
	sbc hl,de		;53e0
	jr c,L_53F8		;53e2
	pop af			;53e4
	call suelta_grupo		;53e5   ; suelta_grupo: Suelta el grupo A de la tabla 0x81D5 (10 bytes: cuantos, separacion, f
	ret c			;53e8
	ld a,(ix+004h)		;53e9   ; ficha +0x04 cuenta
	inc a			;53ec
	ld (ix+004h),a		;53ed   ; ficha +0x04 cuenta
	cp 004h		;53f0
	ret nz			;53f2
	set 2,(ix+000h)		;53f3   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;53f7
L_53F8:
	pop af			;53f8
	ret			;53f9
lanzador:		; Con el jugador debajo, a los 10 cuadros suelta 0x7F85
	ld iy,07f82h		;53fa
	call anima_o_sale		;53fe   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	bit 5,(ix+000h)		;5401   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;5405
	call distancia_y		;5406   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ret nc			;5409
	inc (ix+004h)		;540a   ; ficha +0x04 cuenta
	ld a,(ix+004h)		;540d   ; ficha +0x04 cuenta
	cp 00ah		;5410
	ret c			;5412
	ld iy,0ab0dh		;5413   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;5417
	ld hl,07f85h		;5419
	call dispara_objeto		;541c   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;541f
	set 5,(ix+000h)		;5420   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;5424
lanzador_azar:		; Suelta 0x8075 a ratos al azar, 10 veces, y se borra
	set 5,(ix+000h)		;5425   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,0ab0dh		;5429   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;542d
	ld a,024h		;542f
	call busca_tipo		;5431   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	jr c,L_543A		;5434
	dec (ix+004h)		;5436   ; ficha +0x04 cuenta
	ret nz			;5439
L_543A:
	ld iy,0ab0dh		;543a   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;543e
	ld hl,08075h		;5440
	call dispara_objeto		;5443   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;5446
	call azar		;5447   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	and 01fh		;544a
	ld (ix+004h),a		;544c   ; ficha +0x04 cuenta
	ld a,(ix+005h)		;544f   ; ficha +0x05 cuenta o limite
	inc a			;5452
	ld (ix+005h),a		;5453   ; ficha +0x05 cuenta o limite
	cp 00ah		;5456
	ret c			;5458
	set 2,(ix+000h)		;5459   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;545d
generador_6:		; Suelta el grupo 6 con el jugador a mas de 0x14 a la izquierda
	call distancia_x		;545e   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld de,00014h		;5461
	or a			;5464
	sbc hl,de		;5465
	ret c			;5467
	ld a,006h		;5468
	jr genera		;546a
generador_7:		; Suelta el grupo 7 con el jugador a mas de 0x28
	call distancia_x		;546c   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ret c			;546f
	ld de,00028h		;5470
	sbc hl,de		;5473
	ret c			;5475
	ld a,007h		;5476
	jr genera		;5478
generador_4:		; Suelta el grupo 4 con el jugador a mas de 0x14
	call distancia_x		;547a   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ret c			;547d
	ld de,00014h		;547e
	sbc hl,de		;5481
	ret c			;5483
	ld a,004h		;5484
	jr genera		;5486
generador_5:		; Suelta el grupo 5 con el jugador a mas de 0x18 a la derecha
	call distancia_x		;5488   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ret nc			;548b
	or a			;548c
	ld de,00018h		;548d
	sbc hl,de		;5490
	ret c			;5492
	ld a,005h		;5493
genera:		; Suelta el grupo A; tras 3 se borra
	set 5,(ix+000h)		;5495   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call suelta_grupo		;5499   ; suelta_grupo: Suelta el grupo A de la tabla 0x81D5 (10 bytes: cuantos, separacion, f
	ret c			;549c
	ld a,(ix+004h)		;549d   ; ficha +0x04 cuenta
	inc a			;54a0
	ld (ix+004h),a		;54a1   ; ficha +0x04 cuenta
	cp 003h		;54a4
	ret nz			;54a6
	set 2,(ix+000h)		;54a7   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;54ab
generador_8:		; Suelta el grupo 8 con el jugador cerca en vertical
	call distancia_x		;54ac   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ret nc			;54af
	or a			;54b0
	ld de,00028h		;54b1
	sbc hl,de		;54b4
	ret c			;54b6
	call distancia_y		;54b7   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	cp 032h		;54ba
	ret nc			;54bc
	ld a,008h		;54bd
	jr genera		;54bf
anima_7fc9:		; Anima con 0x7FC9 y se borra
	ld iy,07fc9h		;54c1
	jr anima_y_borra		;54c5
anima_7fc6:		; Anima con 0x7FC6 (con su primer dibujo en (ix+6)) y se borra
	ld iy,07fc6h		;54c7
	ld a,(ix+006h)		;54cb   ; ficha +0x06 dato del objeto
	ld (iy+000h),a		;54ce
	jr anima_y_borra		;54d1
anima_7fc3:		; Anima con 0x7FC3 y se borra
	ld iy,07fc3h		;54d3
	jr anima_y_borra		;54d7
anima_7fc0:		; Anima con 0x7FC0 y se borra
	ld iy,07fc0h		;54d9
	jr anima_y_borra		;54dd
anima_7fbd:		; Anima con 0x7FBD y se borra
	ld iy,07fbdh		;54df
anima_y_borra:		; Anima con IY y se borra
	call anima_o_sale		;54e3   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	set 2,(ix+000h)		;54e6   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;54ea
sonido_a777:		; Sonido 0xA777 y siguiente estado
	ld hl,0a777h		;54eb
	jr L_54F3		;54ee
sonido_a767:		; Sonido 0xA767 y siguiente estado
	ld hl,0a767h		;54f0
L_54F3:
	call efecto		;54f3   ; efecto: Toca el guion HL en el primer canal libre
	jp estado_siguiente		;54f6   ; estado_siguiente: Estado + 1
visor_llega:		; El visor llega a su sitio: suelta 0x7FF5 en las fichas de 0xA89D, en la fila del visor
	ld iy,0a89dh		;54f9   ; 0xA89D las 22 fichas de los objetos
	ld hl,07ff5h		;54fd
	ld b,014h		;5500
	call dispara_objeto		;5502   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;5505
	ld hl,(0a7ebh)		;5506   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld de,00012h		;5509
	add hl,de			;550c
	ld (iy+00ch),l		;550d
	ld (iy+00dh),h		;5510
	ld a,(0a7c2h)		;5513   ; 0xA7C2 visor: fila
	ld (iy+00bh),a		;5516
	ret			;5519
sube_tres:		; Tres pasos de animacion soltando 0x7FFB; al tercero, el visor vuelve a su camino
	set 1,(ix+000h)		;551a   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld e,001h		;551e
	ld bc,00100h		;5520
	call anima		;5523   ; anima: Un paso de la animacion: dibujos de C a B-1, uno cada E+1 cuadros (ix+
	ret nc			;5526
	ld a,(ix+004h)		;5527   ; ficha +0x04 cuenta
	cp 003h		;552a
	jr nz,L_5535		;552c
	set 2,(ix+000h)		;552e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp inicia_mira		;5532   ; inicia_mira: La mira: en (0x34, 0), siguiendo el camino de 0x06EA, cada 4 cuadros,
L_5535:
	ld iy,0ab0dh		;5535   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;5539
	ld hl,07ffbh		;553b
	call dispara_objeto		;553e   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	jr c,L_556C		;5541
	ld a,(ix+004h)		;5543   ; ficha +0x04 cuenta
	add a,a			;5546
	ld e,a			;5547
	ld d,000h		;5548
	ld iy,07fefh		;554a
	add iy,de		;554e
	ld a,(iy+000h)		;5550
	add a,(ix+00bh)		;5553   ; ficha +0x0B la Y
	ld (ix+00bh),a		;5556   ; ficha +0x0B la Y
	ld c,(iy+001h)		;5559
	call extiende		;555c   ; extiende: BC = C con signo
	ld l,(ix+00ch)		;555f   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;5562   ; ficha +0x0D la X (alta)
	add hl,bc			;5565
	ld (ix+00ch),l		;5566   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;5569   ; ficha +0x0D la X (alta)
L_556C:
	inc (ix+004h)		;556c   ; ficha +0x04 cuenta
	ret			;556f
rebota_1f:		; Rebota; al acabar pasa al tipo 0x1F
	ld iy,08044h		;5570
	call anima_lado		;5574   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;5577
	call rebota		;5578   ; rebota: Va y vuelve (ix+6 hasta ix+4 y vuelta); Z al acabar
	jr z,despierta_1f		;557b
	ret			;557d
rebota_1c:		; Rebota; al acabar, al tipo 0x1C
	call rebota		;557e   ; rebota: Va y vuelve (ix+6 hasta ix+4 y vuelta); Z al acabar
	jr z,despierta_1c		;5581
	ret			;5583
rebota:		; Va y vuelve (ix+6 hasta ix+4 y vuelta); Z al acabar
	ld a,(ix+006h)		;5584   ; ficha +0x06 dato del objeto
	cp (ix+004h)		;5587   ; ficha +0x04 cuenta
	jr nz,L_5598		;558a
	ld (ix+005h),0ffh		;558c   ; ficha +0x05 cuenta o limite
	ld a,(ix+007h)		;5590   ; ficha +0x07 dx
	neg		;5593
	ld (ix+007h),a		;5595   ; ficha +0x07 dx
L_5598:
	call mueve		;5598   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	ld a,(ix+005h)		;559b   ; ficha +0x05 cuenta o limite
	add a,(ix+006h)		;559e   ; ficha +0x06 dato del objeto
	ld (ix+006h),a		;55a1   ; ficha +0x06 dato del objeto
	ret nz			;55a4
	set 2,(ix+000h)		;55a5   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	xor a			;55a9
	ret			;55aa
despierta_1f:		; Despierta al objeto del tipo 0x1F
	ld a,01fh		;55ab
	jr despierta		;55ad
despierta_1c:		; Despierta al objeto del tipo 0x1C
	ld a,01ch		;55af
despierta:		; Despierta al objeto del tipo A de 0xA89D (estado 0)
	ld iy,0a89dh		;55b1   ; 0xA89D las 22 fichas de los objetos
	ld b,016h		;55b5
	call busca_tipo		;55b7   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	ret c			;55ba
	ld (iy+002h),000h		;55bb
	ld (iy+004h),000h		;55bf
	ld (iy+005h),000h		;55c3
	res 3,(iy+001h)		;55c7
	ret			;55cb
borra_1d:		; Borra el objeto del tipo 0x1D
	ld a,01dh		;55cc
	jr borra_tipo		;55ce
borra_22:		; Borra el objeto del tipo 0x22
	ld a,022h		;55d0
borra_tipo:		; Borra el objeto del tipo A de 0xAB0D
	ld iy,0ab0dh		;55d2   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,005h		;55d6
	call busca_tipo		;55d8   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	ret c			;55db
	set 2,(iy+000h)		;55dc
	ret			;55e0
anda_804f:		; Anda con 0x804F; al acabar, siguiente estado
	set 1,(ix+000h)		;55e1   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,0804fh		;55e5
	call mueve_tramos		;55e9   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;55ec
	inc (ix+002h)		;55ed   ; ficha +0x02 el estado
	ret			;55f0
avanza_2:		; Avanza 2 puntos con 0x806B hasta el dibujo marcado
	set 1,(ix+000h)		;55f1   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,0806bh		;55f5
	call anima_lado		;55f9   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;55fc
	or a			;55fd
	jr nz,L_561A		;55fe
	ld de,00002h		;5600
	bit 2,(ix+001h)		;5603   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_560C		;5607
	ld de,0fffeh		;5609
L_560C:
	ld l,(ix+00ch)		;560c   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;560f   ; ficha +0x0D la X (alta)
	add hl,de			;5612
	ld (ix+00ch),l		;5613   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;5616   ; ficha +0x0D la X (alta)
	ret			;5619
L_561A:
	inc (ix+002h)		;561a   ; ficha +0x02 el estado
	ret			;561d
acecha:		; Acecha: cuando el jugador queda por encima mira hacia el y, tras 20 cuadros, salta (dx 3, dy 2)
	set 1,(ix+001h)		;561e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	set 1,(ix+000h)		;5622   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,0807bh		;5626
	call mueve_tramos		;562a   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	call distancia_y		;562d   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	jr c,L_564C		;5630
	set 2,(ix+001h)		;5632   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;5636   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_563F		;5639
	res 2,(ix+001h)		;563b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_563F:
	ld (ix+004h),0c8h		;563f   ; ficha +0x04 cuenta
	res 1,(ix+001h)		;5643   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+002h),001h		;5647   ; ficha +0x02 el estado
	ret			;564b
L_564C:
	ld a,(ix+006h)		;564c   ; ficha +0x06 dato del objeto
	inc a			;564f
	ld (ix+006h),a		;5650   ; ficha +0x06 dato del objeto
	cp 014h		;5653
	ret c			;5655
	res 1,(ix+001h)		;5656   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+008h),002h		;565a   ; ficha +0x08 dy
	ld (ix+002h),002h		;565e   ; ficha +0x02 el estado
	ld (ix+007h),003h		;5662   ; ficha +0x07 dx
	bit 2,(ix+001h)		;5666   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret z			;566a
	ld (ix+007h),0fdh		;566b   ; ficha +0x07 dx
	ret			;566f
choca_y_gira:		; Choques de lado y se da la vuelta
	call choca_lados		;5670   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
gira_si_choca:		; Si choca por el lado al que mira, se da la vuelta
	ld e,020h		;5673
	ld a,(ix+001h)		;5675   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 2,a		;5678
	jr z,L_567E		;567a
	ld e,010h		;567c
L_567E:
	and e			;567e
	ret z			;567f
	ld a,(ix+001h)		;5680   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	xor 004h		;5683
	ld (ix+001h),a		;5685   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
estado_cero:		; Estado y cuentas a cero
	xor a			;5688
	ld (ix+002h),a		;5689   ; ficha +0x02 el estado
	ld (ix+005h),a		;568c   ; ficha +0x05 cuenta o limite
	ld (ix+004h),a		;568f   ; ficha +0x04 cuenta
	ret			;5692
espera_cerca:		; Espera a que el jugador este a menos de 8 en horizontal
	set 3,(ix+000h)		;5693   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	set 1,(ix+001h)		;5697   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;569b   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld de,00008h		;569e
	or a			;56a1
	sbc hl,de		;56a2
	ret nc			;56a4
	ld (ix+002h),001h		;56a5   ; ficha +0x02 el estado
	ret			;56a9
tira_cada_10:		; Mira al jugador y cada 10 cuadros le tira 0x809D
	set 2,(ix+001h)		;56aa   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;56ae   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_56B7		;56b1
	res 2,(ix+001h)		;56b3   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_56B7:
	ld iy,08098h		;56b7
	call anima_lado		;56bb   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;56be
	inc (ix+004h)		;56bf   ; ficha +0x04 cuenta
	ld a,(ix+004h)		;56c2   ; ficha +0x04 cuenta
	cp 00ah		;56c5
	ret c			;56c7
	ld hl,0809dh		;56c8
	ld b,016h		;56cb
	ld iy,0a89dh		;56cd   ; 0xA89D las 22 fichas de los objetos
	call dispara_objeto		;56d1   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;56d4
	ld (ix+004h),000h		;56d5   ; ficha +0x04 cuenta
	ret			;56d9
anda_80a3:		; Anda con 0x80A3 y pasa al estado siguiente
	set 1,(ix+000h)		;56da   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,080a3h		;56de
	call mueve_tramos		;56e2   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;56e5
	inc (ix+002h)		;56e6   ; ficha +0x02 el estado
	res 3,(ix+001h)		;56e9   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+004h),0ffh		;56ed   ; ficha +0x04 cuenta
	ret			;56f1
espera_debajo:		; Espera escondido a que el jugador pase por debajo 15 cuadros
	set 1,(ix+001h)		;56f2   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	set 5,(ix+000h)		;56f6   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	res 2,(ix+001h)		;56fa   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;56fe   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr nc,L_5707		;5701
	set 2,(ix+001h)		;5703   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_5707:
	call distancia_y		;5707   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ret nc			;570a
	inc (ix+004h)		;570b   ; ficha +0x04 cuenta
	ld a,(ix+004h)		;570e   ; ficha +0x04 cuenta
	cp 00fh		;5711
	ret c			;5713
	inc (ix+002h)		;5714   ; ficha +0x02 el estado
	res 5,(ix+000h)		;5717   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;571b
cae_2:		; Se mueve con (ix+6) = 2
	set 1,(ix+000h)		;571c   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld (ix+006h),002h		;5720   ; ficha +0x06 dato del objeto
	jp mueve		;5724   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
anda_80c4:		; Anda con 0x80C4
	set 1,(ix+001h)		;5727   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	set 1,(ix+000h)		;572b   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,080c4h		;572f
	jp mueve_tramos		;5733   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
anda_80d8:		; Anda con 0x80D8; al acabar, estado 1 o 2 segun pise suelo
	set 1,(ix+000h)		;5736   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	res 2,(ix+001h)		;573a   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld iy,080d8h		;573e
	call mueve_tramos		;5742   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;5745
	ld a,001h		;5746
	bit 6,(ix+001h)		;5748   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_574F		;574c
	inc a			;574e
L_574F:
	ld (ix+002h),a		;574f   ; ficha +0x02 el estado
	ret			;5752
rebota_al_azar:		; Se mueve y, al chocar, sale en otra direccion al azar
	ld iy,0812ch		;5753
	call anima_lado		;5757   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;575a
	call mueve		;575b   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	bit 7,(ix+008h)		;575e   ; ficha +0x08 dy
	jr z,L_576C		;5762
	call choca_techo		;5764   ; choca_techo: Subiendo: busca bloque encima; si lo hay, se para debajo (bit 7 de +1)
	call choca_lados		;5767   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	jr L_5772		;576a
L_576C:
	call choca_suelo		;576c   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	call choca_lados		;576f   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
L_5772:
	ld a,(ix+001h)		;5772   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;5775
	ret z			;5777
	call azar		;5778   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	ld e,0fch		;577b
	bit 7,a		;577d
	jr nz,L_5783		;577f
	ld e,004h		;5781
L_5783:
	ld (ix+008h),e		;5783   ; ficha +0x08 dy
	call azar		;5786   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	ld e,0feh		;5789
	set 2,(ix+001h)		;578b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 7,a		;578f
	jr nz,L_5799		;5791
	ld e,002h		;5793
	res 2,(ix+001h)		;5795   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_5799:
	ld (ix+007h),e		;5799   ; ficha +0x07 dx
	ret			;579c
vuela_hasta_cerca:		; Vuela hasta chocar o acercarse al jugador
	set 1,(ix+000h)		;579d   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call mueve		;57a1   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call choca_lados		;57a4   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;57a7   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 030h		;57aa
	jr nz,L_57B9		;57ac
	call distancia_x		;57ae   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ret nc			;57b1
	or a			;57b2
	ld de,00014h		;57b3
	sbc hl,de		;57b6
	ret c			;57b8
L_57B9:
	inc (ix+002h)		;57b9   ; ficha +0x02 el estado
	ret			;57bc
cae_y_cambia:		; Cae; al chocar pasa al tipo 0x15
	set 1,(ix+000h)		;57bd   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call mueve		;57c1   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call mueve_choca_y		;57c4   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;57c7   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;57ca   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;57cd
	ret z			;57cf
	ld (ix+00ah),015h		;57d0   ; ficha +0x0A el tipo
	jp estado_cero		;57d4   ; estado_cero: Estado y cuentas a cero

; ----------------------------------------------------------------------
; DATOS mapa: El nivel: 8 filas de 0x200 bloques de 16 x 16 puntos (el bloque,
;   de 0x67D7)
;   0x57d7..0x67d7  (4096 bytes)
DATA_mapa:
	defb 000h,001h,002h,003h,004h,005h,005h,006h,000h,001h,007h,008h,009h,00ah,00bh,001h,00ch,007h,008h,009h,001h,002h,00dh,007h,00eh,00fh,010h,011h,00fh,00ah,00eh,002h	; 57d7  ................................
	defb 012h,00eh,00fh,00ah,008h,009h,001h,008h,009h,00ah,00eh,013h,007h,008h,009h,00ah,002h,014h,002h,015h,00ah,00eh,00fh,001h,016h,017h,018h,00ch,007h,000h,001h,008h	; 57f7  ................................
	defb 019h,001h,006h,000h,001h,008h,01ah,002h,01bh,00fh,01ch,002h,015h,00ah,00eh,00fh,00ah,00eh,00fh,001h,000h,001h,00eh,00fh,00ah,00eh,00fh,00ah,002h,015h,01dh,01eh	; 5817  ................................
	defb 000h,001h,006h,00dh,007h,008h,009h,00ah,00eh,00fh,00ah,006h,015h,00ah,00eh,01fh,002h,01bh,013h,007h,008h,009h,00ah,00bh,001h,00ah,00eh,00fh,001h,01eh,020h,002h	; 5837  .............................. .
	defb 021h,022h,023h,023h,023h,023h,024h,025h,024h,025h,026h,027h,024h,025h,028h,010h,011h,028h,029h,024h,025h,026h,027h,024h,025h,028h,024h,025h,028h,028h,024h,025h	; 5857  !"####$%$%&'$%(..()$%&'$%($%(($%
	defb 024h,025h,029h,028h,028h,028h,028h,024h,025h,028h,024h,025h,029h,028h,028h,028h,024h,025h,028h,028h,024h,025h,026h,027h,028h,024h,025h,028h,028h,024h,025h,028h	; 5877  $%)(((($%($%)((($%(($%&'($%(($%(
	defb 024h,025h,026h,027h,024h,025h,028h,029h,026h,027h,028h,024h,025h,028h,02ah,024h,025h,024h,025h,028h,02bh,029h,028h,024h,025h,024h,025h,028h,029h,026h,027h,024h	; 5897  $%&'$%()&'($%(*$%$%(+)($%$%()&'$
	defb 025h,029h,028h,024h,025h,026h,027h,029h,028h,028h,028h,024h,025h,026h,027h,024h,025h,029h,024h,025h,028h,028h,028h,028h,024h,025h,026h,027h,028h,024h,025h,028h	; 58b7  %)($%&')((($%&'$%)$%(((($%&'($%(
	defb 024h,025h,026h,027h,026h,027h,024h,025h,028h,029h,024h,025h,028h,02ch,02dh,02eh,02fh,030h,028h,029h,028h,026h,027h,024h,025h,024h,025h,024h,025h,026h,027h,028h	; 58d7  $%&'&'$%()$%(,-./0()(&'$%$%$%&'(
	defb 026h,027h,024h,025h,029h,028h,024h,025h,026h,027h,028h,024h,025h,031h,032h,033h,031h,024h,025h,034h,033h,031h,035h,028h,032h,031h,031h,024h,025h,028h,036h,037h	; 58f7  &'$%)($%&'($%1231$%4315(211$%(67
	defb 034h,038h,033h,032h,038h,031h,033h,031h,035h,032h,039h,038h,036h,037h,033h,031h,024h,025h,031h,036h,037h,034h,033h,038h,039h,036h,031h,024h,025h,034h,035h,031h	; 5917  4832813152986731$%167438961$%451
	defb 031h,031h,035h,033h,036h,037h,033h,031h,035h,03ah,036h,031h,032h,034h,035h,031h,035h,033h,039h,033h,036h,037h,032h,028h,032h,033h,032h,033h,032h,031h,035h,031h	; 5937  115367315:6124515393672(23232151
	defb 032h,036h,037h,036h,037h,038h,039h,033h,031h,031h,033h,031h,032h,031h,035h,034h,035h,034h,036h,031h,032h,03bh,036h,037h,03ch,033h,032h,031h,035h,031h,031h,036h	; 5957  267678931131215454612;67<3215116
	defb 037h,033h,03ch,034h,033h,033h,03bh,031h,032h,036h,037h,038h,036h,031h,032h,036h,037h,03bh,033h,031h,035h,031h,033h,03bh,033h,032h,036h,037h,031h,032h,039h,036h	; 5977  73<433;1267861267;31513;32671296
	defb 037h,033h,031h,035h,036h,031h,032h,036h,037h,034h,031h,035h,032h,036h,031h,032h,031h,035h,034h,035h,033h,036h,037h,039h,031h,032h,036h,031h,032h,036h,037h,03bh	; 5997  7315612674152612154536791261267;
	defb 033h,03ch,033h,039h,03dh,036h,037h,034h,033h,036h,037h,034h,035h,031h,032h,033h,033h,031h,031h,03ch,036h,037h,031h,031h,036h,037h,036h,037h,034h,001h,01eh,020h	; 59b7  3<39=67436745123311<671167674.. 
	defb 03eh,03fh,008h,004h,005h,040h,005h,041h,00ch,042h,005h,005h,005h,005h,043h,044h,005h,045h,046h,005h,007h,008h,004h,047h,005h,005h,048h,049h,045h,046h,005h,04ah	; 59d7  >?...@.A.B....CD.EF....G..HIEF.J
	defb 004h,047h,005h,005h,005h,005h,007h,005h,005h,047h,005h,005h,005h,040h,005h,005h,04ah,04bh,04ch,004h,005h,005h,043h,00ch,04dh,04eh,04eh,005h,005h,03eh,03fh,047h	; 59f7  .G.......G...@..JKL...C.MNN..>?G
	defb 043h,007h,041h,00ch,044h,005h,005h,04fh,050h,047h,051h,052h,004h,005h,005h,005h,047h,040h,005h,007h,03eh,03fh,005h,005h,053h,005h,005h,005h,04ah,004h,054h,055h	; 5a17  C.A.D..OPGQR....G@..>?..S...J.TU
	defb 03eh,03fh,056h,057h,005h,045h,046h,005h,005h,047h,005h,041h,004h,005h,053h,005h,04fh,050h,047h,040h,005h,005h,005h,043h,007h,005h,005h,005h,007h,04fh,058h,04ch	; 5a37  >?VW.EF..G.A..S.OPG@...C.....OXL
	defb 004h,040h,005h,053h,047h,005h,005h,005h,005h,005h,059h,05ah,005h,05bh,005h,048h,049h,05ch,05dh,05eh,05fh,059h,05ah,040h,060h,005h,005h,061h,062h,005h,005h,063h	; 5a57  .@.SG.....YZ.[.HI\]^_YZ@`..ab..c
	defb 064h,005h,05dh,005h,05ch,005h,065h,064h,005h,005h,05bh,060h,05dh,005h,05eh,05fh,005h,05bh,005h,066h,05bh,005h,059h,05ah,005h,067h,05bh,005h,040h,05bh,068h,069h	; 5a77  d.].\.ed..[`].^_.[.f[.YZ.g[.@[hi
	defb 05dh,05bh,059h,05ah,067h,05bh,005h,06ah,059h,05ah,005h,05bh,05dh,005h,05bh,067h,05ch,05bh,005h,067h,005h,05dh,005h,067h,005h,05bh,005h,040h,05dh,059h,05ah,005h	; 5a97  ][YZg[.jYZ.[].[g\[.g.].g.[.@]YZ.
	defb 005h,05dh,005h,05dh,05bh,059h,05ah,05dh,005h,05eh,05fh,05dh,005h,059h,05ah,005h,005h,05dh,005h,060h,005h,05ch,005h,065h,064h,05dh,059h,05ah,005h,005h,05dh,005h	; 5ab7  .].][YZ].^_].YZ..].`.\.ed]YZ..].
	defb 005h,005h,059h,05ah,059h,05ah,005h,060h,005h,05dh,005h,005h,005h,067h,005h,06bh,06ch,06dh,005h,05dh,005h,059h,05ah,05bh,005h,05bh,05dh,05bh,005h,059h,05ah,005h	; 5ad7  ..YZYZ.`.]...g.klm.].YZ[.[][.YZ.
	defb 059h,05ah,005h,005h,05dh,005h,05bh,005h,059h,05ah,005h,005h,005h,036h,06eh,005h,06fh,005h,005h,070h,005h,071h,072h,005h,073h,036h,074h,005h,005h,005h,005h,005h	; 5af7  YZ..].[.YZ...6n.o..p.qr.s6t.....
	defb 070h,005h,005h,075h,076h,077h,005h,071h,072h,078h,005h,005h,079h,07ah,07bh,077h,005h,005h,06fh,07ch,005h,070h,07ch,005h,005h,078h,071h,06eh,005h,07dh,072h,036h	; 5b17  p..uvw.qrx..yz{w..o|.p|..xqn.}r6
	defb 074h,071h,072h,005h,034h,005h,07eh,071h,072h,005h,078h,071h,06eh,07dh,072h,071h,072h,07ch,005h,005h,005h,077h,073h,005h,075h,076h,073h,005h,078h,071h,072h,036h	; 5b37  tqr.4.~qr.xqn}rqr|...ws.uvs.xqr6
	defb 06eh,07fh,080h,079h,07ah,07bh,005h,07ch,06fh,077h,005h,036h,06eh,071h,072h,07dh,072h,070h,078h,071h,06eh,081h,005h,005h,081h,07eh,073h,071h,072h,036h,074h,005h	; 5b57  n..yz{.|ow.6nqr}rpxqn....~sqr6t.
	defb 034h,005h,081h,070h,053h,005h,081h,036h,06eh,079h,07ah,07bh,078h,071h,06eh,005h,005h,081h,005h,071h,072h,077h,005h,081h,005h,078h,005h,005h,036h,06eh,005h,079h	; 5b77  4..pS..6nyz{xqn....qrw...x..6n.y
	defb 07ah,07bh,071h,072h,078h,071h,06eh,077h,005h,070h,071h,072h,078h,078h,071h,06eh,071h,072h,07dh,072h,07ch,005h,07fh,080h,036h,06eh,078h,071h,06eh,005h,053h,081h	; 5b97  z{qrxqnw.pqrxxqnqr}r|...6nxqn.S.
	defb 005h,081h,053h,082h,083h,084h,005h,070h,005h,005h,005h,07dh,072h,036h,06eh,005h,07ch,06fh,077h,081h,005h,005h,036h,074h,079h,07ah,07bh,032h,070h,007h,04fh,058h	; 5bb7  ..S....p...}r6n.|ow...6tyz{2p.OX
	defb 085h,04dh,005h,005h,047h,005h,005h,005h,005h,048h,086h,053h,005h,047h,005h,005h,005h,005h,053h,005h,047h,040h,005h,005h,005h,005h,047h,087h,047h,005h,005h,005h	; 5bd7  .M..G....H.S.G....S.G@....G.G...
	defb 005h,005h,005h,005h,047h,005h,005h,005h,053h,005h,005h,005h,047h,005h,005h,005h,005h,088h,089h,005h,08ah,08bh,005h,005h,049h,08ch,08dh,053h,005h,085h,08eh,040h	; 5bf7  ....G...S...G...........I..S...@
	defb 005h,005h,047h,005h,005h,005h,005h,08fh,08ch,040h,005h,08dh,047h,005h,005h,053h,005h,005h,005h,047h,085h,08eh,005h,005h,005h,005h,005h,047h,005h,005h,043h,005h	; 5c17  ..G......@..G..S...G.......G..C.
	defb 085h,08eh,005h,053h,005h,047h,005h,005h,005h,005h,005h,005h,047h,005h,005h,005h,08fh,090h,005h,005h,005h,047h,005h,005h,066h,005h,045h,046h,005h,005h,091h,089h	; 5c37  ...S.G......G........G..f.EF....
	defb 005h,005h,005h,005h,005h,005h,005h,047h,040h,005h,005h,005h,053h,092h,093h,005h,087h,005h,005h,094h,095h,005h,05eh,05fh,005h,060h,005h,096h,005h,005h,065h,064h	; 5c57  .......G@...S.........^_.`....ed
	defb 060h,005h,005h,005h,005h,065h,064h,005h,05eh,05fh,092h,093h,060h,005h,094h,095h,097h,098h,099h,09ah,098h,099h,05ch,005h,067h,005h,092h,093h,005h,05bh,005h,068h	; 5c77  `....ed.^_..`.........\.g....[.h
	defb 069h,05bh,005h,067h,005h,05bh,040h,05dh,005h,005h,05ch,05bh,005h,005h,09bh,005h,005h,05bh,067h,05eh,05fh,005h,067h,05eh,05fh,05bh,005h,005h,005h,05eh,05fh,005h	; 5c97  i[.g.[@]..\[.....[g^_.g^_[...^_.
	defb 05ch,005h,005h,005h,092h,093h,005h,005h,09ch,09dh,095h,005h,005h,005h,005h,005h,005h,005h,005h,005h,060h,005h,065h,064h,005h,040h,005h,005h,005h,005h,005h,005h	; 5cb7  \...................`.ed.@......
	defb 005h,05eh,05fh,005h,005h,005h,040h,005h,060h,005h,005h,005h,067h,005h,05ch,005h,005h,005h,005h,05eh,05fh,005h,005h,092h,093h,05bh,005h,092h,093h,040h,005h,005h	; 5cd7  .^_...@.`...g.\....^_....[...@..
	defb 005h,05eh,05fh,005h,005h,005h,092h,093h,005h,05eh,05fh,005h,005h,005h,005h,005h,077h,005h,005h,005h,005h,09eh,09fh,005h,078h,005h,005h,005h,045h,046h,005h,005h	; 5cf7  .^_......^_.....w.......x...EF..
	defb 005h,005h,005h,075h,076h,005h,005h,09eh,09fh,005h,005h,005h,0a0h,0a1h,0a2h,005h,005h,005h,077h,005h,005h,005h,005h,005h,005h,036h,06eh,005h,005h,005h,077h,005h	; 5d17  ...uv.............w......6n...w.
	defb 005h,09eh,09fh,005h,070h,005h,005h,09eh,09fh,005h,036h,06eh,005h,005h,077h,09eh,09fh,005h,005h,07fh,080h,005h,07ch,005h,075h,076h,078h,005h,005h,09eh,09fh,005h	; 5d37  ....p.....6n..w.......|.uvx.....
	defb 03ah,0a3h,0a4h,0a0h,0a1h,0a2h,005h,005h,077h,005h,005h,0a5h,005h,09eh,09fh,005h,077h,005h,036h,06eh,005h,03dh,005h,005h,0a6h,005h,07ch,09eh,09fh,005h,005h,005h	; 5d57  :.......w.......w.6n.=....|.....
	defb 070h,005h,03dh,005h,005h,005h,0a6h,053h,005h,0a0h,0a1h,0a2h,036h,06eh,081h,005h,005h,081h,005h,09eh,09fh,005h,053h,03dh,005h,005h,0a7h,0a8h,005h,053h,005h,0a0h	; 5d77  p.=....S....6n........S=.....S..
	defb 0a1h,0a2h,09eh,09fh,036h,06eh,005h,005h,005h,07ch,09eh,09fh,005h,036h,06eh,005h,09eh,09fh,005h,077h,005h,03ah,0a3h,0a4h,005h,005h,036h,06eh,045h,046h,005h,03dh	; 5d97  ....6n...|...6n....w.:....6nEF.=
	defb 005h,0a6h,005h,005h,005h,005h,005h,005h,005h,0a9h,005h,005h,077h,005h,07fh,080h,005h,077h,005h,03dh,005h,005h,005h,005h,0a0h,0a1h,0a2h,078h,005h,053h,005h,091h	; 5db7  ............w....w.=.......x.S..
	defb 0aah,051h,050h,005h,005h,045h,046h,047h,040h,005h,051h,050h,005h,005h,005h,005h,047h,005h,005h,047h,005h,005h,005h,047h,047h,005h,0abh,004h,005h,005h,005h,08ah	; 5dd7  .QP..EFG@.QP....G..G...GG.......
	defb 08bh,005h,047h,045h,046h,047h,005h,005h,005h,005h,047h,0ach,0adh,0adh,0adh,0adh,0aeh,088h,004h,005h,066h,0afh,045h,046h,048h,086h,051h,050h,005h,0aah,005h,005h	; 5df7  ..GEFG....G.........f.EFH.QP....
	defb 047h,005h,053h,005h,005h,047h,0b0h,0b1h,005h,005h,047h,051h,050h,005h,005h,047h,005h,047h,005h,005h,0aah,0ach,0adh,0adh,0adh,0adh,0aeh,045h,046h,005h,047h,005h	; 5e17  G.S..G....GQP..G.G.........EF.G.
	defb 0aah,047h,040h,005h,005h,005h,005h,005h,047h,045h,046h,005h,005h,005h,005h,005h,005h,0b2h,0b3h,047h,053h,005h,005h,0b4h,09ah,066h,005h,005h,040h,005h,0b5h,004h	; 5e37  .G@.....GEF........GS....f..@...
	defb 045h,046h,005h,005h,0ach,0adh,0adh,0adh,0adh,0adh,0aeh,005h,005h,0b6h,0b7h,0abh,004h,005h,05eh,05fh,005h,005h,0b8h,0b9h,005h,005h,097h,098h,099h,097h,0bah,040h	; 5e57  EF................^_...........@
	defb 005h,0bbh,098h,099h,097h,0bch,0b0h,0b3h,0b8h,0b9h,0b6h,0b7h,005h,060h,005h,066h,005h,005h,005h,09ah,005h,005h,005h,067h,005h,005h,0b6h,0b7h,005h,05bh,005h,05ch	; 5e77  .............`.f.......g.....[.\
	defb 068h,092h,0bdh,005h,005h,05bh,005h,005h,05eh,05fh,005h,097h,098h,099h,05bh,005h,040h,0beh,005h,0bfh,095h,067h,005h,0b8h,0b9h,097h,0bch,005h,09ch,09dh,095h,040h	; 5e97  h....[..^_....[.@....g.........@
	defb 005h,005h,005h,005h,0b6h,0b7h,005h,005h,094h,0c0h,005h,05eh,05fh,0ach,0adh,0adh,0aeh,005h,05ch,005h,005h,097h,0bch,005h,005h,005h,005h,0ach,0adh,0adh,0aeh,005h	; 5eb7  ...........^_.....\.............
	defb 005h,0b8h,0b9h,005h,05ch,005h,005h,005h,005h,097h,098h,099h,005h,005h,005h,005h,005h,005h,005h,0b8h,0b9h,005h,005h,0b6h,0b7h,05bh,005h,0b6h,0b7h,005h,005h,005h	; 5ed7  ....\....................[......
	defb 09ch,09dh,095h,005h,061h,062h,0b6h,0b7h,005h,0b8h,0b9h,005h,005h,005h,005h,005h,005h,005h,045h,046h,005h,0c1h,0c2h,0a5h,005h,005h,005h,005h,005h,005h,005h,005h	; 5ef7  ....ab............EF............
	defb 053h,005h,005h,078h,005h,005h,005h,0c1h,0c2h,005h,005h,005h,0c3h,0c4h,0c5h,053h,005h,005h,005h,005h,005h,005h,0a5h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 5f17  S..x...........S................
	defb 005h,0c1h,0c2h,053h,005h,005h,0a5h,0c1h,0c2h,005h,045h,046h,005h,005h,005h,0c1h,0c2h,005h,005h,0a3h,0a4h,005h,005h,005h,078h,005h,045h,046h,005h,0c1h,0c2h,005h	; 5f37  ...S......EF............x.EF....
	defb 0c6h,0c7h,0c8h,0c3h,0c4h,0c5h,005h,005h,005h,005h,005h,0c9h,0cah,0c1h,0c2h,005h,005h,005h,005h,005h,082h,083h,0cbh,0cbh,0cch,084h,005h,0c1h,0c2h,045h,046h,053h	; 5f57  .............................EFS
	defb 005h,082h,083h,0cbh,0cbh,0cbh,0cch,084h,005h,0c3h,0c4h,0c5h,03bh,005h,03dh,005h,005h,0a6h,005h,0c1h,0c2h,082h,0cbh,083h,0cbh,084h,0a3h,0a4h,053h,0a5h,005h,0c3h	; 5f77  ............;.=.............S...
	defb 0c4h,0c5h,0c1h,0c2h,053h,005h,005h,005h,005h,005h,0ach,0adh,0adh,0aeh,005h,005h,0c1h,0c2h,053h,005h,005h,0c6h,0c7h,0c8h,005h,005h,005h,005h,005h,0a5h,082h,083h	; 5f97  ....S.............S.............
	defb 0cbh,0cch,084h,005h,005h,005h,0ach,0adh,0adh,0adh,0aeh,005h,005h,053h,0a3h,0a4h,005h,082h,0cbh,083h,0cbh,084h,005h,005h,0c3h,0c4h,0c5h,005h,053h,005h,005h,0cdh	; 5fb7  .............S..............S...
	defb 004h,0abh,004h,005h,005h,047h,005h,005h,005h,005h,005h,049h,005h,005h,047h,040h,005h,005h,066h,005h,005h,047h,047h,053h,005h,0abh,004h,040h,005h,047h,0b4h,0ceh	; 5fd7  .....G.....I..G@..f..GGS...@.G..
	defb 0afh,005h,005h,005h,005h,005h,005h,005h,047h,005h,005h,0cfh,0d0h,0d0h,0d0h,0d0h,0d1h,0d2h,005h,0b4h,09ah,0afh,005h,005h,040h,049h,005h,049h,0abh,004h,005h,005h	; 5ff7  ........G...............@I.I....
	defb 005h,005h,005h,047h,040h,005h,0d3h,050h,045h,046h,005h,0d4h,0d5h,047h,005h,005h,005h,053h,005h,0abh,004h,0cfh,0d0h,0d0h,0d0h,0d0h,0d1h,005h,047h,005h,005h,005h	; 6017  ...G@..PEF...G...S..........G...
	defb 004h,005h,005h,005h,047h,005h,047h,0ach,0adh,0adh,0adh,0adh,0adh,0adh,0aeh,040h,005h,048h,0d6h,005h,005h,005h,0d7h,0d8h,09ah,09ah,08ah,08bh,005h,0abh,0d9h,050h	; 6037  ....G.G........@.H.............P
	defb 005h,005h,005h,005h,0cfh,0d0h,0d0h,0d0h,0d0h,0d0h,0d1h,005h,005h,005h,0abh,004h,040h,005h,0bfh,095h,005h,005h,094h,095h,040h,005h,005h,005h,061h,062h,068h,092h	; 6057  ................@.......@...abh.
	defb 0bdh,005h,05ch,005h,005h,005h,048h,0d6h,094h,095h,061h,062h,005h,005h,097h,09ah,099h,097h,098h,09ah,097h,098h,099h,005h,005h,061h,062h,005h,005h,097h,0bch,005h	; 6077  ..\...H...ab.............ab.....
	defb 005h,0dah,0dbh,05ch,005h,097h,0bch,09ch,09dh,095h,005h,061h,062h,005h,097h,098h,099h,05bh,005h,005h,067h,005h,005h,094h,095h,005h,05ch,005h,094h,0c0h,005h,005h	; 6097  ...\.......ab....[..g.....\.....
	defb 0ach,0adh,0adh,0aeh,005h,061h,062h,005h,005h,005h,005h,094h,095h,0cfh,0d0h,053h,0d1h,005h,005h,040h,005h,005h,005h,005h,061h,062h,005h,0cfh,0d0h,0d0h,0d1h,005h	; 60b7  .....ab........S...@....ab......
	defb 005h,094h,095h,005h,005h,005h,005h,005h,066h,005h,005h,005h,005h,040h,005h,005h,05ch,005h,005h,094h,095h,005h,005h,005h,005h,092h,093h,05ch,005h,005h,005h,005h	; 60d7  ........f....@..\..........\....
	defb 094h,0c0h,040h,005h,0dch,062h,005h,005h,005h,094h,095h,005h,005h,040h,005h,005h,005h,005h,005h,005h,005h,005h,0ddh,0c9h,0cah,005h,053h,005h,005h,005h,005h,005h	; 60f7  ..@..b.......@............S.....
	defb 005h,005h,005h,005h,005h,005h,0deh,0dfh,005h,005h,053h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,0c9h,0cah,005h,005h,005h,005h,005h,053h,005h,005h	; 6117  ..........S..................S..
	defb 005h,005h,005h,005h,0e0h,0e1h,0c9h,0cah,005h,005h,005h,005h,0deh,0dfh,005h,005h,005h,005h,005h,0c7h,0c8h,053h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 6137  .....................S..........
	defb 053h,0e2h,005h,005h,005h,005h,005h,0e3h,005h,005h,005h,0e4h,005h,005h,053h,005h,0deh,0dfh,005h,005h,005h,005h,005h,005h,005h,005h,0e3h,005h,0ddh,005h,045h,046h	; 6157  S.............S...............EF
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,081h,005h,081h,082h,083h,0cbh,0cbh,0cch,084h,005h,005h,005h,005h,005h,005h,005h,0c7h,0c8h,005h,0c9h,0cah,045h	; 6177  ...............................E
	defb 046h,005h,005h,0ddh,005h,0e0h,0e1h,005h,005h,005h,0cfh,0d0h,0d0h,0d1h,005h,005h,005h,005h,0ach,0adh,0adh,0aeh,0e2h,005h,005h,005h,053h,0e0h,0e1h,0c9h,0cah,005h	; 6197  F.........................S.....
	defb 005h,053h,005h,005h,005h,005h,0cfh,0d0h,045h,0e5h,0d1h,005h,005h,005h,0c7h,0c8h,005h,005h,045h,046h,005h,005h,0e0h,0e1h,005h,005h,005h,005h,005h,053h,0abh,004h	; 61b7  .S......E.........EF.........S..
	defb 0e6h,04eh,040h,005h,005h,005h,005h,0b0h,086h,005h,005h,0b2h,086h,053h,005h,005h,005h,0b4h,09ah,0e7h,047h,0e8h,0e9h,005h,0e6h,04eh,005h,005h,005h,005h,08ah,0d8h	; 61d7  .N@..........S......G....N......
	defb 0afh,005h,066h,0e7h,040h,005h,047h,0b0h,050h,005h,005h,0cfh,053h,0d0h,0d0h,0d0h,0d1h,005h,040h,005h,09ah,0afh,005h,005h,005h,0b2h,086h,0e6h,04eh,005h,005h,005h	; 61f7  ..f.@.G.P...S.....@.........N...
	defb 0ach,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0adh,0aeh,005h,0e6h,04eh,053h,0cfh,045h,0e5h,0d0h,0d0h,0eah,0adh,0adh,0adh,0aeh,0b0h	; 6217  ...................NS.E.........
	defb 050h,005h,047h,0e8h,0e9h,005h,005h,0cfh,0d0h,053h,0d0h,0d0h,0d0h,0d0h,0d1h,005h,005h,0ebh,0ech,045h,046h,005h,0edh,0eeh,08ah,0d8h,0ceh,0afh,0e6h,04eh,053h,091h	; 6237  P.G......S.........EF........NS.
	defb 005h,005h,005h,005h,0cfh,0d0h,0d0h,045h,0e5h,0d0h,0d1h,005h,045h,0efh,04eh,005h,005h,005h,0f0h,005h,005h,005h,05ch,0f1h,0f2h,005h,0f3h,005h,0dch,0f4h,062h,0b6h	; 6257  .......E....E.N.......\.......b.
	defb 0b7h,005h,005h,0f1h,0f2h,005h,0ebh,0ech,005h,005h,0dch,062h,0f3h,0f0h,0b4h,09ah,0e7h,005h,005h,09ah,005h,0f1h,0f2h,005h,005h,096h,005h,05ch,0f1h,0f2h,0f0h,005h	; 6277  ...........b...............\....
	defb 067h,005h,068h,069h,066h,005h,0f0h,094h,0c0h,0f3h,005h,0dch,062h,005h,0f1h,0f2h,005h,097h,098h,099h,0f3h,0f1h,0f2h,0f3h,005h,0f0h,005h,005h,0f0h,005h,0b0h,086h	; 6297  g.hif.......b...................
	defb 0cfh,045h,0e5h,0d1h,005h,0dch,062h,0f0h,005h,0f1h,0f2h,005h,0f0h,0cfh,053h,0d0h,0d1h,005h,0f3h,005h,005h,005h,0f0h,005h,096h,0f1h,0f2h,0cfh,0d0h,053h,0d1h,005h	; 62b7  .E....b.......S..............S..
	defb 005h,005h,005h,005h,0f0h,005h,005h,0f3h,09ah,005h,0f1h,0f2h,005h,005h,0f0h,005h,005h,005h,005h,005h,005h,0ach,0adh,0adh,0aeh,0b6h,0b7h,0ach,0adh,0adh,0aeh,0b0h	; 62d7  ................................
	defb 086h,005h,005h,0f5h,0f6h,0e8h,0e9h,005h,066h,005h,0b0h,050h,005h,005h,005h,005h,005h,005h,005h,053h,005h,005h,0f7h,0e4h,005h,005h,005h,005h,0e3h,005h,0a7h,0a8h	; 62f7  ........f..P.......S............
	defb 005h,0f8h,005h,005h,005h,005h,005h,0e2h,0f9h,005h,005h,005h,005h,005h,005h,0fah,0e3h,005h,005h,005h,045h,046h,0e4h,005h,005h,0f8h,0fbh,0fch,0fdh,005h,005h,005h	; 6317  ....................EF..........
	defb 005h,0a7h,0a8h,005h,0feh,0ffh,0e4h,005h,0a7h,000h,001h,0f8h,0fah,0e2h,0f9h,0fbh,0fch,0fdh,0f8h,0e2h,005h,005h,005h,005h,0e3h,005h,0f8h,0a7h,000h,001h,0a7h,0a8h	; 6337  ................................
	defb 005h,002h,076h,005h,005h,005h,0deh,003h,005h,0fah,004h,005h,006h,005h,0f8h,0e3h,005h,0e2h,0f9h,053h,005h,005h,005h,005h,005h,0deh,003h,005h,0f7h,0e3h,005h,005h	; 6357  ..v................S............
	defb 005h,005h,005h,0fah,0a7h,0a8h,005h,005h,005h,053h,081h,005h,081h,005h,005h,005h,053h,0e3h,005h,0f8h,005h,053h,005h,005h,0e3h,053h,0e2h,005h,005h,0e4h,005h,005h	; 6377  .........S......S....S...S......
	defb 005h,0fah,0a7h,000h,001h,0feh,0ffh,0f8h,0a7h,0a8h,0cfh,0d0h,053h,0d1h,0f8h,004h,005h,006h,0cfh,053h,0d0h,0d1h,002h,076h,005h,005h,005h,0feh,0ffh,0e4h,005h,0fbh	; 6397  ............S......S...v........
	defb 0fch,0fdh,0a7h,0a8h,005h,0fah,0cfh,0d0h,0d0h,053h,0d1h,0a7h,0a8h,0f8h,0e2h,005h,005h,005h,005h,004h,005h,006h,0feh,0ffh,0f8h,0fah,0fbh,0fch,0fdh,0e6h,04eh,005h	; 63b7  .........S....................N.
	defb 007h,008h,009h,009h,00ah,009h,009h,00bh,00ch,00dh,00eh,00fh,010h,009h,00ah,08ah,0d8h,011h,012h,013h,009h,014h,015h,009h,007h,008h,08ah,0d8h,009h,011h,016h,017h	; 63d7  ................................
	defb 018h,011h,012h,013h,009h,009h,00ah,019h,01ah,00dh,009h,01bh,01ch,0d0h,053h,01dh,01eh,009h,00eh,011h,012h,018h,00ah,08ah,0d8h,00fh,010h,007h,008h,00ah,009h,009h	; 63f7  ..............S.................
	defb 01bh,01ch,053h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,045h,0e5h,0d0h,0d0h,053h,01dh,01eh,009h,007h,008h,00eh,01bh,01ch,0d0h,0d0h,0d0h,0d0h,0d0h,053h,01dh,01eh,019h	; 6417  ..S.......E...S.............S...
	defb 01ah,009h,009h,014h,015h,00ah,009h,01bh,01ch,0d0h,0d0h,045h,0e5h,01dh,01eh,00eh,009h,01fh,020h,009h,009h,00ah,01bh,01ch,0ceh,0eeh,01dh,01eh,007h,008h,021h,022h	; 6437  ...........E...... ...........!"
	defb 023h,00ah,009h,009h,01bh,01ch,0d0h,0d0h,0d0h,01dh,01eh,009h,00eh,007h,008h,00ah,024h,025h,026h,027h,028h,066h,027h,029h,02ah,028h,02bh,025h,027h,028h,027h,066h	; 6457  #...............$%&'(f')*(+%'('f
	defb 027h,02ch,02dh,029h,02ah,02eh,01fh,020h,024h,025h,028h,027h,02bh,026h,025h,09ah,025h,066h,028h,09ah,066h,029h,02ah,02fh,02eh,009h,030h,027h,029h,02ah,026h,031h	; 6477  ',-)*.. $%('+&%.%f(.f)*/..0')*&1
	defb 025h,066h,028h,032h,09ah,027h,026h,028h,028h,02bh,025h,027h,066h,028h,029h,02ah,028h,02ch,02dh,027h,02bh,029h,02ah,02bh,028h,026h,02ch,02dh,026h,02eh,00bh,00ch	; 6497  %f(2.'&((+%'f()*(,-'+)*+(&,-&...
	defb 01bh,01ch,01dh,01eh,00eh,00dh,024h,026h,025h,029h,02ah,027h,026h,01bh,01ch,01dh,01eh,025h,02bh,028h,025h,066h,026h,027h,028h,029h,02ah,01bh,01ch,01dh,01eh,028h	; 64b7  ......$&%)*'&....%+(%f&'()*....(
	defb 02ch,02dh,066h,027h,026h,028h,066h,02bh,09ah,066h,029h,02ah,066h,028h,026h,027h,066h,027h,028h,02ch,02dh,01bh,01ch,01dh,01eh,00dh,009h,01bh,053h,01dh,01eh,00bh	; 64d7  ,-f'&(f+.f)*f(&'f'(,-.......S...
	defb 00ch,08ah,0d8h,033h,034h,014h,015h,011h,012h,013h,019h,01ah,035h,005h,045h,046h,005h,005h,005h,005h,036h,037h,038h,039h,03ah,037h,08ah,0d8h,039h,03ah,03bh,03ch	; 64f7  ...34.......5.EF....6789:7..9:;<
	defb 037h,03dh,005h,005h,005h,005h,036h,039h,03ah,03eh,005h,005h,005h,005h,036h,03fh,039h,040h,005h,005h,005h,036h,039h,03ah,037h,03fh,041h,042h,043h,037h,08ah,0d8h	; 6517  7=....69:>....6?9@...69:7?ABC7..
	defb 037h,03bh,03ch,037h,03bh,03ch,039h,03ah,044h,045h,046h,03fh,03fh,039h,03ah,041h,042h,043h,03fh,039h,03ah,08ah,0d8h,037h,039h,03ah,03fh,044h,045h,046h,03bh,03ch	; 6537  7;<7;<9:DEF??9:ABC?9:..79:?DEF;<
	defb 037h,039h,03ah,037h,08ah,0d8h,037h,039h,03ah,03fh,047h,048h,049h,037h,03fh,039h,03ah,039h,040h,005h,005h,005h,045h,046h,005h,005h,04ah,03ah,038h,04bh,04ch,053h	; 6557  79:7..79:?GHI7?9:9@...EF..J:8KLS
	defb 005h,005h,005h,04dh,03bh,03ch,03eh,005h,005h,005h,03dh,005h,0a6h,005h,005h,005h,036h,039h,03ah,03dh,005h,045h,046h,005h,04ah,03ah,039h,03ah,037h,039h,03ah,08ah	; 6577  ...M;<>...=.....69:=.EF.J:9:79:.
	defb 0d8h,03fh,044h,045h,046h,03bh,03ch,03fh,03bh,03ch,01bh,01ch,01dh,01eh,03fh,047h,048h,049h,01bh,01ch,01dh,01eh,039h,03ah,08ah,0d8h,037h,03bh,03ch,039h,03ah,041h	; 6597  .?DEF;<?;<....?GHI....9:..7;<9:A
	defb 042h,043h,03bh,03ch,037h,03fh,01bh,01ch,053h,01dh,01eh,03bh,03ch,03fh,039h,03ah,08ah,0d8h,037h,047h,048h,049h,03bh,03ch,03fh,03fh,041h,042h,043h,007h,04eh,037h	; 65b7  BC;<7?..S..;<?9:..7GHI;<??ABC.N7
	defb 04fh,04fh,04fh,04fh,04fh,050h,04fh,04fh,04fh,04fh,051h,04fh,04fh,04fh,052h,016h,017h,053h,04fh,04fh,054h,055h,056h,04fh,04fh,052h,016h,017h,053h,04fh,04fh,04fh	; 65d7  OOOOOPOOOOQOOOR..SOOTUVOOR..SOOO
	defb 04fh,04fh,04fh,051h,04fh,04fh,04fh,050h,04fh,04fh,04fh,057h,058h,0d0h,0d0h,059h,05ah,04fh,051h,04fh,04fh,04fh,052h,016h,017h,053h,04fh,04fh,04fh,04fh,050h,04fh	; 65f7  OOOQOOOPOOOWX..YZOQOOOR..SOOOOPO
	defb 057h,058h,0d0h,0d0h,0d0h,0d0h,045h,0e5h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,059h,05ah,04fh,04fh,04fh,051h,057h,058h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,059h,05ah,04fh	; 6617  WX....E........YZOOOQWX......YZO
	defb 04fh,050h,054h,055h,056h,04fh,04fh,057h,058h,0d0h,0d0h,0d0h,0d0h,059h,05ah,051h,04fh,04fh,04fh,04fh,050h,04fh,057h,058h,0d0h,0d0h,059h,05bh,04fh,04fh,050h,04fh	; 6637  OPTUVOOWX....YZQOOOOPOWX..Y[OOPO
	defb 04fh,04fh,050h,04fh,057h,058h,0d0h,0d0h,0d0h,059h,05ah,04fh,051h,04fh,04fh,050h,05ch,05dh,05eh,05fh,05eh,060h,05fh,05eh,05fh,05eh,05fh,05eh,08ah,0d8h,05fh,060h	; 6657  OOPOWX...YZOQOOP\]^_^`_^_^_^.._`
	defb 05fh,05eh,05fh,05eh,061h,062h,04fh,04fh,05ch,05dh,05eh,05fh,05eh,08ah,0d8h,09ah,05eh,060h,05eh,09ah,09ah,05fh,05eh,061h,062h,063h,064h,05fh,05eh,05fh,05eh,08ah	; 6677  _^_^abOO\]^_^...^`^.._^abcd_^_^.
	defb 0d8h,060h,05eh,05fh,09ah,065h,08ah,0d8h,05eh,05fh,05eh,05fh,060h,05fh,05eh,05fh,05eh,05fh,05eh,05fh,05eh,05fh,05eh,05fh,05eh,05fh,05eh,05fh,061h,062h,04fh,04fh	; 6697  .`^_.e..^_^_`_^_^_^_^_^_^_^_abOO
	defb 057h,058h,059h,05ah,051h,04fh,05ch,05dh,05eh,05fh,05eh,05fh,061h,057h,058h,059h,05ah,05dh,05eh,05fh,05eh,060h,05eh,08ah,0d8h,05fh,061h,057h,058h,059h,05ah,05dh	; 66b7  WXYZQO\]^_^_aWXYZ]^_^`^.._aWXYZ]
	defb 05eh,05fh,060h,05fh,08ah,0d8h,060h,05fh,09ah,09ah,05eh,05fh,060h,05fh,05eh,05fh,060h,05fh,05eh,05fh,061h,057h,058h,059h,05ah,04fh,04fh,057h,058h,059h,05ah,04fh	; 66d7  ^_`_..`_..^_`_^_`_^_aWXYZOOWXYZO
	defb 052h,016h,017h,053h,054h,055h,056h,04fh,050h,04fh,04fh,066h,067h,005h,005h,005h,005h,040h,005h,005h,068h,069h,06ah,06ah,06ah,06bh,016h,017h,06ch,06ah,06ah,06ah	; 66f7  R..STUVOPOOfg....@..hijjjk..ljjj
	defb 06dh,067h,005h,005h,005h,005h,068h,069h,06dh,067h,005h,045h,046h,005h,068h,069h,06dh,067h,005h,005h,005h,068h,069h,06ah,06ah,06ah,06eh,06fh,070h,06bh,016h,017h	; 6717  mg....himg.EF.himg...hijjjnopk..
	defb 06ch,06ah,06ah,06ah,06ah,06ah,06ah,06ah,071h,072h,06ah,06ah,06ah,06ah,06ah,06eh,06fh,070h,06ah,06ah,06bh,016h,017h,06ch,06ah,06ah,06ah,071h,072h,06ah,06ah,06ah	; 6737  ljjjjjjjqrjjjjjnopjjk..ljjjqrjjj
	defb 06ah,06ah,06ah,06bh,016h,017h,06ch,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06dh,067h,005h,005h,005h,005h,005h,005h,053h,068h,069h,06dh,067h,005h,005h	; 6757  jjjk..ljjjjjjjjjjmg......Shimg..
	defb 005h,045h,046h,068h,069h,06dh,067h,005h,005h,082h,083h,0cbh,0cch,084h,053h,005h,068h,069h,06dh,067h,005h,005h,005h,005h,068h,069h,06ah,06ah,06ah,06ah,06bh,016h	; 6777  .EFhimg.......S.himg....hijjjjk.
	defb 017h,06ch,071h,072h,06ah,06ah,06ah,06ah,06ah,06ah,073h,058h,059h,074h,06ah,06ah,06ah,06ah,073h,058h,059h,074h,06ah,06bh,016h,017h,06ch,06ah,06ah,06ah,06ah,06eh	; 6797  .lqrjjjjjjsXYtjjjjsXYtjk..ljjjjn
	defb 06fh,070h,06ah,06ah,06ah,06ah,073h,058h,0d0h,059h,074h,06ah,06ah,06ah,06ah,06bh,016h,017h,06ch,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06eh,06fh,070h,06ah,06ah,06ah	; 67b7  opjjjjsX.Ytjjjjk..ljjjjjjjnopjjj

; ----------------------------------------------------------------------
; DATOS bloques: Los 256 bloques: 4 caracteres de 0x856C (arriba izquierda,
;   arriba derecha, abajo izquierda, abajo derecha)
;   0x67d7..0x6bd7  (1024 bytes)
DATA_bloques:
	defb 039h,037h,03ch,03ah	; 67d7
	defb 038h,039h,03bh,03ch	; 67db
	defb 037h,038h,03ah,03bh	; 67df
	defb 03dh,03eh,03ch,000h	; 67e3
	defb 03fh,000h,000h,000h	; 67e7
	defb 000h,000h,000h,000h	; 67eb
	defb 037h,038h,03dh,03bh	; 67ef
	defb 03eh,03fh,000h,000h	; 67f3
	defb 03dh,03eh,000h,000h	; 67f7
	defb 03fh,037h,000h,03dh	; 67fb
	defb 038h,039h,03eh,03fh	; 67ff
	defb 037h,037h,03dh,03ah	; 6803
	defb 03fh,03dh,000h,000h	; 6807
	defb 039h,03dh,03ch,000h	; 680b
	defb 037h,038h,03dh,03eh	; 680f
	defb 039h,037h,03fh,03dh	; 6813
	defb 039h,037h,045h,03ah	; 6817
	defb 038h,039h,03bh,03fh	; 681b
	defb 039h,039h,03ch,03fh	; 681f
	defb 039h,03dh,03fh,000h	; 6823
	defb 039h,039h,03ch,03ch	; 6827
	defb 039h,037h,03ch,03dh	; 682b
	defb 03dh,043h,043h,03fh	; 682f
	defb 03fh,043h,043h,03fh	; 6833
	defb 03fh,043h,070h,03fh	; 6837
	defb 03fh,037h,000h,03ah	; 683b
	defb 03fh,039h,000h,045h	; 683f
	defb 039h,038h,03fh,03eh	; 6843
	defb 038h,039h,03ah,03fh	; 6847
	defb 038h,039h,037h,038h	; 684b
	defb 037h,038h,039h,037h	; 684f
	defb 039h,039h,03fh,045h	; 6853
	defb 039h,039h,038h,039h	; 6857
	defb 039h,038h,03ch,03eh	; 685b
	defb 039h,055h,03fh,000h	; 685f
	defb 056h,055h,000h,000h	; 6863
	defb 049h,04ah,051h,052h	; 6867
	defb 04bh,04ch,053h,054h	; 686b
	defb 049h,04ah,04dh,04eh	; 686f
	defb 04bh,04ch,04fh,050h	; 6873
	defb 055h,056h,000h,000h	; 6877
	defb 055h,056h,000h,077h	; 687b
	defb 055h,056h,000h,091h	; 687f
	defb 055h,056h,086h,000h	; 6883
	defb 055h,049h,000h,051h	; 6887
	defb 04ah,04bh,052h,053h	; 688b
	defb 04ch,049h,054h,04dh	; 688f
	defb 04ah,04bh,04eh,04fh	; 6893
	defb 04ch,056h,050h,000h	; 6897
	defb 0c7h,0c8h,099h,000h	; 689b
	defb 0c9h,0cah,000h,09fh	; 689f
	defb 0c8h,0c9h,0cbh,0cch	; 68a3
	defb 0c7h,0c8h,09fh,099h	; 68a7
	defb 0c9h,0cah,099h,000h	; 68ab
	defb 0d1h,0e4h,0beh,0cfh	; 68af
	defb 0c8h,0c9h,0bfh,0bfh	; 68b3
	defb 0c7h,0c8h,000h,000h	; 68b7
	defb 0c9h,0cah,000h,000h	; 68bb
	defb 0dah,0dbh,0dch,0ddh	; 68bf
	defb 0c7h,0c8h,065h,0e5h	; 68c3
	defb 0c9h,0cah,09fh,099h	; 68c7
	defb 099h,0e6h,0e7h,0e8h	; 68cb
	defb 03ah,03dh,03eh,03bh	; 68cf
	defb 03eh,03fh,03ah,000h	; 68d3
	defb 0fbh,0fah,0fdh,0fch	; 68d7
	defb 000h,03eh,000h,000h	; 68db
	defb 03ah,03fh,045h,044h	; 68df
	defb 000h,03dh,000h,000h	; 68e3
	defb 03ch,03fh,03dh,000h	; 68e7
	defb 031h,036h,033h,035h	; 68eb
	defb 032h,000h,034h,000h	; 68ef
	defb 0feh,000h,000h,000h	; 68f3
	defb 000h,045h,000h,000h	; 68f7
	defb 03ah,000h,045h,044h	; 68fb
	defb 03dh,03ch,000h,03dh	; 68ff
	defb 03fh,03ah,000h,03eh	; 6903
	defb 03dh,03eh,03bh,03ah	; 6907
	defb 03ch,000h,03ah,000h	; 690b
	defb 03ah,000h,03ch,000h	; 690f
	defb 045h,03ah,000h,045h	; 6913
	defb 000h,000h,044h,000h	; 6917
	defb 045h,044h,000h,045h	; 691b
	defb 03dh,03eh,044h,000h	; 691f
	defb 031h,032h,033h,034h	; 6923
	defb 03ah,03bh,03dh,03ch	; 6927
	defb 03ch,03dh,03fh,000h	; 692b
	defb 03dh,03fh,000h,000h	; 692f
	defb 03dh,000h,000h,000h	; 6933
	defb 03bh,03fh,03ah,03eh	; 6937
	defb 051h,052h,000h,000h	; 693b
	defb 053h,054h,000h,000h	; 693f
	defb 000h,091h,000h,091h	; 6943
	defb 070h,08fh,09ch,0afh	; 6947
	defb 000h,077h,000h,078h	; 694b
	defb 070h,08fh,09ch,0ffh	; 694f
	defb 000h,000h,08fh,000h	; 6953
	defb 085h,000h,000h,085h	; 6957
	defb 000h,070h,070h,0ffh	; 695b
	defb 08fh,000h,0afh,000h	; 695f
	defb 085h,000h,000h,086h	; 6963
	defb 086h,000h,000h,000h	; 6967
	defb 000h,000h,000h,086h	; 696b
	defb 00dh,00fh,010h,012h	; 696f
	defb 000h,086h,086h,000h	; 6973
	defb 000h,085h,000h,000h	; 6977
	defb 000h,000h,085h,000h	; 697b
	defb 000h,077h,000h,077h	; 697f
	defb 000h,051h,000h,000h	; 6983
	defb 052h,053h,000h,000h	; 6987
	defb 054h,000h,000h,000h	; 698b
	defb 000h,099h,0cfh,0bfh	; 698f
	defb 0d1h,0e4h,09fh,000h	; 6993
	defb 099h,09fh,0beh,0bfh	; 6997
	defb 0beh,0cfh,000h,065h	; 699b
	defb 09fh,000h,0e5h,000h	; 699f
	defb 000h,099h,000h,09fh	; 69a3
	defb 0e5h,000h,0d2h,0ceh	; 69a7
	defb 000h,0d1h,000h,09fh	; 69ab
	defb 0e4h,000h,000h,000h	; 69af
	defb 0e6h,000h,0cdh,0ceh	; 69b3
	defb 0e0h,0e1h,0e2h,0e3h	; 69b7
	defb 09fh,000h,0e7h,0e4h	; 69bb
	defb 0e7h,065h,099h,099h	; 69bf
	defb 0e5h,000h,079h,000h	; 69c3
	defb 000h,0d3h,0d2h,0d0h	; 69c7
	defb 099h,0beh,0beh,0cfh	; 69cb
	defb 0e6h,0d3h,0cdh,0d0h	; 69cf
	defb 000h,0d5h,0b8h,0a4h	; 69d3
	defb 0d7h,0d8h,0a4h,0d9h	; 69d7
	defb 09fh,099h,099h,09fh	; 69db
	defb 000h,0ebh,000h,0edh	; 69df
	defb 0ech,0eeh,0f2h,0f3h	; 69e3
	defb 0f1h,000h,0efh,000h	; 69e7
	defb 03dh,03ch,03ch,03dh	; 69eb
	defb 044h,000h,03ah,000h	; 69ef
	defb 043h,03ah,045h,03fh	; 69f3
	defb 000h,03dh,000h,03ch	; 69f7
	defb 03ch,03ch,03dh,03fh	; 69fb
	defb 00dh,00eh,010h,011h	; 69ff
	defb 00fh,000h,012h,000h	; 6a03
	defb 03ah,000h,03fh,000h	; 6a07
	defb 03ah,000h,03ah,000h	; 6a0b
	defb 03ch,000h,03fh,000h	; 6a0f
	defb 000h,043h,000h,045h	; 6a13
	defb 03ah,000h,03fh,044h	; 6a17
	defb 045h,044h,043h,03ah	; 6a1b
	defb 07ch,07dh,07fh,080h	; 6a1f
	defb 07eh,000h,081h,000h	; 6a23
	defb 000h,09ch,000h,000h	; 6a27
	defb 0afh,000h,000h,000h	; 6a2b
	defb 09ch,0afh,000h,000h	; 6a2f
	defb 071h,072h,087h,087h	; 6a33
	defb 073h,071h,000h,087h	; 6a37
	defb 072h,073h,087h,000h	; 6a3b
	defb 013h,015h,013h,012h	; 6a3f
	defb 000h,091h,086h,091h	; 6a43
	defb 000h,000h,000h,070h	; 6a47
	defb 070h,0ffh,0ffh,0afh	; 6a4b
	defb 000h,099h,000h,0beh	; 6a4f
	defb 079h,000h,0e7h,0e4h	; 6a53
	defb 099h,0e9h,09fh,07bh	; 6a57
	defb 0e5h,0beh,0e7h,0e4h	; 6a5b
	defb 0e5h,0e4h,0e7h,0e5h	; 6a5f
	defb 0bdh,0a4h,0d4h,0a4h	; 6a63
	defb 0a4h,0c0h,0a4h,0eah	; 6a67
	defb 000h,000h,07bh,000h	; 6a6b
	defb 09fh,099h,0e9h,08eh	; 6a6f
	defb 0b3h,0b4h,0b8h,0b9h	; 6a73
	defb 0b5h,0b7h,0bah,0bch	; 6a77
	defb 0deh,0dfh,0dch,0ddh	; 6a7b
	defb 03dh,03fh,03ch,000h	; 6a7f
	defb 000h,043h,043h,03fh	; 6a83
	defb 000h,01bh,000h,01fh	; 6a87
	defb 01ch,01dh,020h,021h	; 6a8b
	defb 01eh,000h,022h,000h	; 6a8f
	defb 015h,000h,012h,000h	; 6a93
	defb 000h,000h,000h,043h	; 6a97
	defb 043h,03fh,03fh,000h	; 6a9b
	defb 000h,045h,000h,043h	; 6a9f
	defb 044h,000h,03fh,000h	; 6aa3
	defb 042h,041h,000h,000h	; 6aa7
	defb 045h,03fh,03ah,03ch	; 6aab
	defb 082h,083h,000h,000h	; 6aaf
	defb 084h,000h,000h,000h	; 6ab3
	defb 070h,0ffh,09ch,0ffh	; 6ab7
	defb 0afh,000h,08fh,000h	; 6abb
	defb 073h,000h,085h,000h	; 6abf
	defb 071h,072h,086h,087h	; 6ac3
	defb 073h,000h,000h,000h	; 6ac7
	defb 07eh,086h,081h,000h	; 6acb
	defb 000h,086h,086h,091h	; 6acf
	defb 070h,0ffh,09ch,0afh	; 6ad3
	defb 0ffh,08fh,09ch,0afh	; 6ad7
	defb 000h,09fh,000h,0d3h	; 6adb
	defb 0e5h,000h,0e5h,000h	; 6adf
	defb 0beh,0cfh,000h,0beh	; 6ae3
	defb 099h,09fh,0d2h,0ceh	; 6ae7
	defb 0cfh,0bfh,0bfh,000h	; 6aeb
	defb 000h,0beh,000h,000h	; 6aef
	defb 075h,0c4h,0beh,0e5h	; 6af3
	defb 092h,000h,0bfh,000h	; 6af7
	defb 099h,000h,09fh,065h	; 6afb
	defb 000h,000h,0cfh,07bh	; 6aff
	defb 0eeh,0eeh,0f6h,0f6h	; 6b03
	defb 0eeh,0f0h,0f4h,0f5h	; 6b07
	defb 045h,03fh,03ah,000h	; 6b0b
	defb 013h,014h,013h,014h	; 6b0f
	defb 000h,023h,000h,023h	; 6b13
	defb 024h,025h,025h,024h	; 6b17
	defb 030h,000h,030h,000h	; 6b1b
	defb 000h,03fh,000h,000h	; 6b1f
	defb 000h,03ah,000h,045h	; 6b23
	defb 000h,043h,043h,014h	; 6b27
	defb 03ah,000h,01dh,044h	; 6b2b
	defb 044h,000h,014h,044h	; 6b2f
	defb 000h,00dh,000h,010h	; 6b33
	defb 00eh,00fh,011h,012h	; 6b37
	defb 03fh,03ah,000h,045h	; 6b3b
	defb 082h,083h,086h,000h	; 6b3f
	defb 084h,000h,085h,000h	; 6b43
	defb 09ch,0ffh,000h,09ch	; 6b47
	defb 079h,000h,09fh,000h	; 6b4b
	defb 000h,000h,000h,07bh	; 6b4f
	defb 000h,07bh,0cfh,099h	; 6b53
	defb 000h,000h,000h,0d5h	; 6b57
	defb 000h,000h,0d7h,0d8h	; 6b5b
	defb 000h,09fh,000h,079h	; 6b5f
	defb 000h,07bh,000h,099h	; 6b63
	defb 0e9h,099h,07bh,079h	; 6b67
	defb 032h,025h,034h,024h	; 6b6b
	defb 000h,043h,000h,014h	; 6b6f
	defb 000h,000h,041h,000h	; 6b73
	defb 000h,000h,00dh,00eh	; 6b77
	defb 000h,000h,00fh,000h	; 6b7b
	defb 024h,01dh,040h,020h	; 6b7f
	defb 000h,043h,043h,01dh	; 6b83
	defb 01dh,03fh,03ch,044h	; 6b87
	defb 000h,013h,000h,013h	; 6b8b
	defb 014h,015h,014h,012h	; 6b8f
	defb 032h,043h,034h,014h	; 6b93
	defb 000h,06ah,06bh,06dh	; 6b97
	defb 000h,000h,061h,062h	; 6b9b
	defb 000h,000h,063h,064h	; 6b9f
	defb 000h,000h,074h,000h	; 6ba3
	defb 08fh,070h,0afh,09ch	; 6ba7
	defb 000h,000h,000h,0dah	; 6bab
	defb 000h,000h,0dbh,000h	; 6baf
	defb 099h,000h,09fh,000h	; 6bb3
	defb 000h,000h,0deh,0dfh	; 6bb7
	defb 0cfh,07bh,000h,000h	; 6bbb
	defb 000h,000h,0dah,0dbh	; 6bbf
	defb 000h,000h,000h,09ah	; 6bc3
	defb 000h,000h,09bh,09dh	; 6bc7
	defb 000h,000h,09eh,000h	; 6bcb
	defb 0b8h,0a4h,0bdh,0a4h	; 6bcf
	defb 0a4h,0d9h,0a4h,0c0h	; 6bd3

; ----------------------------------------------------------------------
; DATOS bloques_variante: Los 117 bloques que se usan en las columnas con la
;   variante puesta (el bloque + 256)
;   0x6bd7..0x6dab  (468 bytes)
DATA_bloques_variante:
	defb 0b5h,0b6h,0bah,0bbh	; 6bd7
	defb 0b7h,000h,0bch,000h	; 6bdb
	defb 000h,0e7h,000h,09fh	; 6bdf
	defb 000h,079h,0cfh,099h	; 6be3
	defb 000h,09ah,0a0h,0a1h	; 6be7
	defb 09bh,09dh,0a2h,0a3h	; 6beb
	defb 09eh,000h,0a5h,0a6h	; 6bef
	defb 043h,01dh,048h,047h	; 6bf3
	defb 03ah,000h,046h,002h	; 6bf7
	defb 000h,000h,001h,002h	; 6bfb
	defb 000h,000h,00ch,002h	; 6bff
	defb 043h,038h,001h,002h	; 6c03
	defb 03dh,044h,001h,002h	; 6c07
	defb 043h,044h,001h,002h	; 6c0b
	defb 000h,000h,007h,002h	; 6c0f
	defb 043h,014h,001h,002h	; 6c13
	defb 01dh,044h,001h,002h	; 6c17
	defb 000h,000h,001h,016h	; 6c1b
	defb 013h,015h,017h,018h	; 6c1f
	defb 000h,000h,01ah,002h	; 6c23
	defb 010h,011h,013h,014h	; 6c27
	defb 012h,000h,015h,002h	; 6c2b
	defb 013h,014h,017h,018h	; 6c2f
	defb 014h,015h,019h,019h	; 6c33
	defb 015h,000h,01ah,002h	; 6c37
	defb 043h,039h,001h,002h	; 6c3b
	defb 03ah,044h,001h,002h	; 6c3f
	defb 000h,024h,027h,024h	; 6c43
	defb 024h,025h,029h,024h	; 6c47
	defb 024h,025h,025h,02fh	; 6c4b
	defb 024h,000h,025h,02ch	; 6c4f
	defb 045h,014h,001h,002h	; 6c53
	defb 03ah,068h,001h,002h	; 6c57
	defb 000h,043h,001h,002h	; 6c5b
	defb 014h,01dh,001h,002h	; 6c5f
	defb 044h,000h,001h,002h	; 6c63
	defb 000h,000h,001h,01dh	; 6c67
	defb 000h,000h,057h,059h	; 6c6b
	defb 06eh,06fh,058h,059h	; 6c6f
	defb 000h,000h,058h,059h	; 6c73
	defb 090h,090h,057h,058h	; 6c77
	defb 04fh,066h,059h,058h	; 6c7b
	defb 067h,068h,057h,059h	; 6c7f
	defb 04dh,076h,058h,059h	; 6c83
	defb 074h,061h,059h,057h	; 6c87
	defb 062h,064h,059h,058h	; 6c8b
	defb 000h,000h,01dh,002h	; 6c8f
	defb 000h,000h,059h,058h	; 6c93
	defb 000h,000h,01dh,01dh	; 6c97
	defb 000h,086h,058h,059h	; 6c9b
	defb 000h,085h,058h,059h	; 6c9f
	defb 000h,0dch,001h,002h	; 6ca3
	defb 0ddh,000h,001h,002h	; 6ca7
	defb 000h,000h,001h,0f7h	; 6cab
	defb 000h,000h,0f9h,094h	; 6caf
	defb 000h,000h,093h,094h	; 6cb3
	defb 099h,000h,093h,094h	; 6cb7
	defb 06eh,07ah,093h,094h	; 6cbb
	defb 06fh,000h,093h,094h	; 6cbf
	defb 0d4h,0a4h,0c3h,0c4h	; 6cc3
	defb 0a4h,0eah,0c6h,094h	; 6cc7
	defb 0dch,0ddh,093h,0f7h	; 6ccb
	defb 000h,000h,093h,0f7h	; 6ccf
	defb 0dch,0ddh,093h,094h	; 6cd3
	defb 06fh,000h,093h,0f7h	; 6cd7
	defb 0a0h,0a1h,0a7h,0a8h	; 6cdb
	defb 0a2h,0a3h,0a9h,0aah	; 6cdf
	defb 0a5h,0a6h,0a4h,0abh	; 6ce3
	defb 0bdh,0a4h,0c1h,0a4h	; 6ce7
	defb 0a4h,0a4h,0a4h,0a4h	; 6ceb
	defb 0c0h,000h,0c2h,094h	; 6cef
	defb 0a7h,0a8h,0ach,0adh	; 6cf3
	defb 0a9h,0aah,0aeh,0b0h	; 6cf7
	defb 0a4h,0abh,0b1h,0b2h	; 6cfb
	defb 06eh,07ah,0f9h,094h	; 6cff
	defb 06eh,07ah,093h,0f7h	; 6d03
	defb 06fh,000h,000h,000h	; 6d07
	defb 0dch,0ddh,0f9h,094h	; 6d0b
	defb 03ah,000h,046h,094h	; 6d0f
	defb 003h,004h,005h,006h	; 6d13
	defb 007h,004h,008h,009h	; 6d17
	defb 008h,009h,00ah,00bh	; 6d1b
	defb 003h,004h,005h,016h	; 6d1f
	defb 003h,004h,01ah,006h	; 6d23
	defb 003h,016h,005h,006h	; 6d27
	defb 017h,018h,005h,006h	; 6d2b
	defb 019h,01ah,005h,006h	; 6d2f
	defb 02ah,02bh,005h,006h	; 6d33
	defb 028h,025h,02ah,02bh	; 6d37
	defb 024h,02eh,02dh,026h	; 6d3b
	defb 02dh,026h,005h,006h	; 6d3f
	defb 02dh,026h,006h,005h	; 6d43
	defb 003h,01ch,005h,006h	; 6d47
	defb 069h,05bh,01dh,069h	; 6d4b
	defb 05bh,05ch,05eh,05fh	; 6d4f
	defb 05dh,05fh,060h,05bh	; 6d53
	defb 013h,015h,05eh,05fh	; 6d57
	defb 05bh,05ah,05ah,01ch	; 6d5b
	defb 01ch,004h,005h,006h	; 6d5f
	defb 003h,004h,01ch,01dh	; 6d63
	defb 01dh,06ch,06ch,05fh	; 6d67
	defb 05dh,05fh,085h,05bh	; 6d6b
	defb 003h,004h,005h,0f7h	; 6d6f
	defb 0f7h,0f8h,0f8h,0f8h	; 6d73
	defb 0f8h,0f9h,045h,0f8h	; 6d77
	defb 095h,096h,0f9h,098h	; 6d7b
	defb 095h,096h,097h,098h	; 6d7f
	defb 095h,096h,097h,016h	; 6d83
	defb 095h,096h,01ah,098h	; 6d87
	defb 095h,096h,097h,0f7h	; 6d8b
	defb 0ach,0adh,097h,098h	; 6d8f
	defb 0aeh,0b0h,097h,098h	; 6d93
	defb 0b1h,0b2h,097h,098h	; 6d97
	defb 0c3h,0c4h,097h,098h	; 6d9b
	defb 0c5h,0c6h,097h,098h	; 6d9f
	defb 02ah,02bh,097h,098h	; 6da3
	defb 02dh,026h,097h,098h	; 6da7

; ----------------------------------------------------------------------
; DATOS variantes: Las variantes del mapa: un bit por bloque (8 filas de 0x40
;   bytes)
;   0x6dab..0x6fab  (512 bytes)
DATA_variantes:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6dab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6dbb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6dcb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ddb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6deb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6dfb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e0b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e1b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e2b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e3b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e4b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e5b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e6b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e7b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e8b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6e9b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6eab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ebb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ecb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6edb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6eeb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6efb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,000h,00ch	; 6f0b  .............`..
	defb 041h,038h,000h,020h,000h,000h,000h,000h,018h,001h,0c2h,000h,000h,000h,01ch,000h	; 6f1b  A8. ............
	defb 0ffh,0feh,07fh,0cfh,0ffh,0f9h,0feh,07fh,0c0h,001h,0feh,007h,0ffh,087h,0ffh,03fh	; 6f2b  ...............?
	defb 0fch,07fh,0fbh,0feh,0ffh,0feh,0a7h,0ffh,0b7h,0f7h,0ffh,0ffh,0ffh,0ffh,0fbh,0ffh	; 6f3b  ................
	defb 0ddh,037h,07fh,0f7h,09fh,0f8h,00fh,0cfh,0c3h,0c3h,0c7h,0fch,0ffh,0ffh,0f9h,0ffh	; 6f4b  .7..............
	defb 0f3h,0ffh,0e0h,03eh,01eh,000h,0f0h,0feh,07fh,0ffh,0ffh,03fh,0ffh,07fh,03fh,0ffh	; 6f5b  ...>.......?..?.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f9h,0ffh,0ffh,0c0h,001h,0feh,007h,0ffh,087h,0ffh,03fh	; 6f6b  ...............?
	defb 0fch,07fh,0ffh,0f3h,0ffh,0f8h,0e7h,0feh,074h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,07fh	; 6f7b  ........t.......
	defb 0f3h,03fh,0ffh,0ffh,0ffh,0f8h,00fh,0ffh,0c3h,0c3h,0c7h,0ffh,0ffh,0ffh,0ffh,0ffh	; 6f8b  .?..............
	defb 0ffh,0ffh,0e0h,03ch,01eh,000h,0f0h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh	; 6f9b  ...<............

; ----------------------------------------------------------------------
; DATOS decorados: Los 24 decorados fijos (Y, X de 16 bits, alto, ancho) que
;   se repintan encima del fondo; 0xFF acaba
;   0x6fab..0x7024  (121 bytes)
DATA_decorados:
	defb 060h,03ch,000h,018h,008h	; 6fab
	defb 060h,068h,000h,018h,008h	; 6fb0
	defb 060h,0dch,000h,018h,008h	; 6fb5
	defb 058h,0e0h,001h,018h,008h	; 6fba
	defb 070h,070h,002h,010h,00ah	; 6fbf
	defb 030h,0bch,002h,050h,004h	; 6fc4
	defb 070h,0b4h,002h,010h,008h	; 6fc9
	defb 010h,0cch,002h,070h,004h	; 6fce
	defb 060h,0d0h,002h,020h,004h	; 6fd3
	defb 070h,0fch,002h,010h,008h	; 6fd8
	defb 050h,010h,003h,030h,004h	; 6fdd
	defb 070h,018h,003h,010h,008h	; 6fe2
	defb 070h,0dch,003h,010h,008h	; 6fe7
	defb 070h,010h,004h,010h,008h	; 6fec
	defb 040h,020h,004h,040h,004h	; 6ff1
	defb 060h,024h,004h,020h,004h	; 6ff6
	defb 060h,084h,004h,018h,008h	; 6ffb
	defb 060h,0e8h,004h,018h,008h	; 7000
	defb 060h,078h,005h,018h,008h	; 7005
	defb 060h,0d4h,005h,018h,008h	; 700a
	defb 060h,010h,006h,018h,008h	; 700f
	defb 060h,0fch,006h,018h,008h	; 7014
	defb 060h,060h,007h,018h,009h	; 7019
	defb 060h,0c0h,007h,018h,008h	; 701e
	defb 0ffh	; 7023

; ----------------------------------------------------------------------
; DATOS texto_letrero: El letrero de la presentacion: PULSA ENTER PARA
;   COMENZAR JUEGO, PULSA BS PARA COMENZAR DEMO, y las teclas (Q A O P, SPC
;   DISPARO, ENTER y TAB MAZA, BS ABANDONAR, STOP PARADA)
;   0x7024..0x70d0  (172 bytes)
DATA_texto_letrero:
	defb 050h,055h,04ch,053h,041h,020h,045h,04eh,054h,045h,052h,020h,050h,041h,052h,041h	; 7024  PULSA ENTER PARA
	defb 020h,043h,04fh,04dh,045h,04eh,05ah,041h,052h,020h,04ah,055h,045h,047h,04fh,020h	; 7034   COMENZAR JUEGO 
	defb 020h,050h,055h,04ch,053h,041h,020h,042h,053h,020h,050h,041h,052h,041h,020h,043h	; 7044   PULSA BS PARA C
	defb 04fh,04dh,045h,04eh,05ah,041h,052h,020h,044h,045h,04dh,04fh,020h,020h,020h,051h	; 7054  OMENZAR DEMO   Q
	defb 020h,041h,052h,052h,049h,042h,041h,020h,020h,041h,020h,041h,042h,041h,04ah,04fh	; 7064   ARRIBA  A ABAJO
	defb 020h,020h,04fh,020h,049h,05ah,051h,055h,049h,045h,052h,044h,041h,020h,020h,050h	; 7074    O IZQUIERDA  P
	defb 020h,044h,045h,052h,045h,043h,048h,041h,020h,020h,053h,050h,043h,020h,044h,049h	; 7084   DERECHA  SPC DI
	defb 053h,050h,041h,052h,04fh,020h,020h,045h,04eh,054h,045h,052h,020h,04dh,041h,05ah	; 7094  SPARO  ENTER MAZ
	defb 041h,020h,020h,054h,041h,042h,020h,04dh,041h,05ah,041h,020h,020h,042h,053h,020h	; 70a4  A  TAB MAZA  BS 
	defb 041h,042h,041h,04eh,044h,04fh,04eh,041h,052h,020h,020h,053h,054h,04fh,050h,020h	; 70b4  ABANDONAR  STOP 
	defb 050h,041h,052h,041h,044h,041h,020h,020h,020h,020h,020h,000h	; 70c4  PARADA     .

; ----------------------------------------------------------------------
; DATOS vars_demo: Variables de la demo: 1 = demo, teclas, cuadros, posicion
;   en la grabacion (2), primera vez
;   0x70d0..0x70d6  (6 bytes)
DATA_vars_demo:
	defb 000h,000h,000h,000h,000h,000h	; 70d0

; ======================================================================
; CODIGO 0x70d6..0x714f  (121 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA DEMO =====
; ----------------------------------------------------------------------
inicia_demo:		; La demo desde el principio: la grabacion de 0x714F y el azar a cero
	ld hl,00000h		;70d6
	ld (070d3h),hl		;70d9   ; 0x70D3 demo: posicion en la grabacion
	ld (0a7b1h),hl		;70dc   ; 0xA7B1 la semilla del azar
	ld a,001h		;70df
	ld (070d5h),a		;70e1   ; 0x70D5 demo: primera vez
	ret			;70e4
teclas_demo:		; Las teclas del cuadro: en la demo, las grabadas (cuantos cuadros y teclas); BS la acaba
	ld a,(070d0h)		;70e5   ; 0x70D0: 1 en la demo
	or a			;70e8
	jp z,lee_mandos		;70e9   ; lee_mandos: 0xA7A7 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	call lee_mandos		;70ec   ; en la demo, BS sale
	bit 7,a		;70ef
	ret nz			;70f1
	ld a,(070d5h)		;70f2   ; la primera vez
	cp 001h		;70f5
	jr nz,sigue_grabacion		;70f7
	xor a			;70f9
	ld (070d5h),a		;70fa   ; 0x70D5 demo: primera vez
	ld hl,(070d3h)		;70fd   ; 0x70D3 demo: posicion en la grabacion
	inc hl			;7100
	inc hl			;7101
	ld (070d3h),hl		;7102   ; 0x70D3 demo: posicion en la grabacion
	ld a,(0714fh)		;7105
	ld (070d2h),a		;7108   ; 0x70D2 demo: cuadros que quedan
	ld a,(07150h)		;710b
	ld (070d1h),a		;710e   ; 0x70D1 demo: las teclas
	ld (0a7a7h),a		;7111   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret			;7114
sigue_grabacion:		; Sigue con las teclas grabadas hasta que se acaba su cuenta
	ld a,(070d2h)		;7115   ; 0x70D2 demo: cuadros que quedan
	dec a			;7118
	ld (070d2h),a		;7119   ; 0x70D2 demo: cuadros que quedan
	or a			;711c
	jr z,siguiente_grabada		;711d
	ld a,(070d1h)		;711f   ; 0x70D1 demo: las teclas
	ld (0a7a7h),a		;7122   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret			;7125
siguiente_grabada:		; La siguiente pareja de la grabacion: cuadros y teclas
	push ix		;7126
	ld ix,0714fh		;7128
	ld de,(070d3h)		;712c   ; 0x70D3 demo: posicion en la grabacion
	add ix,de		;7130
	ld a,(ix+000h)		;7132
	ld (070d2h),a		;7135   ; 0x70D2 demo: cuadros que quedan
	ld a,(ix+001h)		;7138
	ld (070d1h),a		;713b   ; 0x70D1 demo: las teclas
	ld (0a7a7h),a		;713e   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	pop ix		;7141
	ld hl,(070d3h)		;7143   ; 0x70D3 demo: posicion en la grabacion
	inc hl			;7146
	inc hl			;7147
	ld (070d3h),hl		;7148   ; 0x70D3 demo: posicion en la grabacion
	ld a,(0a7a7h)		;714b   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret			;714e

; ----------------------------------------------------------------------
; DATOS demo: La partida grabada de la demo: parejas (cuadros, teclas de
;   0xA7A7)
;   0x714f..0x779b  (1612 bytes)
DATA_demo:
	defb 004h,000h,011h,008h,001h,012h,001h,010h,001h,012h,001h,010h,001h,012h,002h,010h	; 714f  ................
	defb 001h,012h,012h,008h,001h,010h,001h,012h,001h,010h,001h,012h,002h,010h,012h,008h	; 715f  ................
	defb 003h,009h,010h,008h,005h,009h,019h,008h,00bh,00ah,00dh,008h,004h,006h,00bh,002h	; 716f  ................
	defb 001h,010h,001h,011h,002h,010h,001h,011h,002h,010h,001h,011h,002h,010h,001h,011h	; 717f  ................
	defb 004h,010h,001h,011h,001h,010h,003h,011h,001h,010h,001h,012h,002h,002h,007h,006h	; 718f  ................
	defb 001h,00eh,004h,002h,001h,000h,004h,008h,002h,009h,009h,008h,001h,000h,005h,001h	; 719f  ................
	defb 003h,000h,005h,008h,002h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,012h	; 71af  ................
	defb 002h,010h,012h,008h,008h,000h,002h,020h,009h,000h,001h,012h,001h,010h,001h,012h	; 71bf  ....... ........
	defb 002h,010h,00ch,000h,002h,020h,005h,000h,00ch,008h,013h,00ah,004h,002h,002h,001h	; 71cf  ..... ..........
	defb 006h,000h,003h,002h,03eh,00ah,006h,002h,008h,000h,002h,020h,012h,002h,002h,020h	; 71df  ....>...... ... 
	defb 007h,000h,00dh,008h,006h,009h,00ch,008h,002h,00ah,006h,008h,015h,00ah,009h,002h	; 71ef  ................
	defb 005h,006h,001h,002h,001h,00ah,00bh,002h,001h,00ah,008h,002h,001h,00ah,008h,002h	; 71ff  ................
	defb 002h,020h,001h,000h,008h,002h,02dh,008h,006h,009h,00dh,008h,001h,004h,001h,000h	; 720f  . ....-.........
	defb 001h,010h,001h,012h,002h,010h,001h,012h,001h,010h,001h,012h,002h,010h,001h,012h	; 721f  ................
	defb 002h,010h,001h,012h,001h,010h,002h,012h,001h,010h,00ah,008h,001h,009h,012h,008h	; 722f  ................
	defb 004h,000h,005h,008h,002h,009h,00ch,008h,001h,010h,001h,012h,001h,010h,001h,012h	; 723f  ................
	defb 001h,010h,009h,008h,001h,012h,001h,010h,001h,012h,001h,010h,001h,012h,002h,010h	; 724f  ................
	defb 001h,012h,001h,010h,001h,012h,002h,010h,001h,012h,004h,010h,001h,012h,002h,010h	; 725f  ................
	defb 001h,012h,004h,010h,001h,012h,001h,010h,001h,012h,002h,010h,001h,012h,001h,010h	; 726f  ................
	defb 001h,011h,002h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,012h,001h,010h	; 727f  ................
	defb 001h,012h,001h,010h,001h,012h,001h,010h,00bh,008h,001h,000h,001h,020h,005h,000h	; 728f  ............. ..
	defb 002h,008h,002h,000h,005h,004h,001h,000h,001h,008h,003h,000h,004h,004h,001h,000h	; 729f  ................
	defb 002h,008h,009h,000h,002h,008h,031h,000h,002h,008h,007h,000h,007h,004h,003h,008h	; 72af  ......1.........
	defb 011h,000h,006h,008h,008h,000h,010h,008h,009h,00ah,007h,004h,009h,008h,002h,009h	; 72bf  ................
	defb 00bh,008h,003h,000h,005h,001h,004h,000h,008h,008h,005h,000h,006h,004h,008h,005h	; 72cf  ................
	defb 00ch,004h,001h,000h,001h,008h,009h,000h,004h,004h,008h,008h,006h,009h,00ch,008h	; 72df  ................
	defb 005h,000h,002h,008h,002h,000h,002h,020h,008h,000h,004h,004h,003h,000h,003h,008h	; 72ef  ....... ........
	defb 002h,009h,003h,008h,00bh,000h,004h,004h,001h,000h,007h,008h,008h,009h,00ah,008h	; 72ff  ................
	defb 005h,000h,004h,001h,005h,000h,02ch,008h,001h,010h,001h,012h,002h,010h,001h,012h	; 730f  ......,.........
	defb 001h,010h,001h,011h,001h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,011h	; 731f  ................
	defb 001h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,011h,001h,010h,001h,012h	; 732f  ................
	defb 001h,010h,001h,011h,001h,010h,001h,012h,001h,010h,001h,012h,004h,010h,001h,011h	; 733f  ................
	defb 002h,010h,001h,012h,001h,010h,001h,012h,004h,010h,001h,012h,001h,010h,001h,012h	; 734f  ................
	defb 002h,010h,001h,012h,004h,010h,003h,000h,00ch,008h,002h,009h,005h,008h,007h,000h	; 735f  ................
	defb 002h,010h,001h,012h,002h,010h,001h,012h,001h,010h,001h,012h,002h,010h,001h,012h	; 736f  ................
	defb 001h,010h,001h,016h,003h,014h,001h,010h,001h,012h,001h,010h,001h,011h,001h,010h	; 737f  ................
	defb 001h,011h,002h,010h,001h,012h,001h,010h,001h,012h,002h,018h,001h,012h,001h,010h	; 738f  ................
	defb 001h,012h,001h,010h,001h,012h,002h,010h,001h,012h,002h,010h,001h,012h,002h,011h	; 739f  ................
	defb 001h,012h,001h,010h,001h,012h,002h,014h,001h,015h,001h,010h,001h,011h,001h,010h	; 73af  ................
	defb 001h,011h,002h,010h,001h,012h,001h,018h,001h,01ah,001h,018h,001h,010h,001h,012h	; 73bf  ................
	defb 001h,010h,001h,012h,001h,010h,003h,014h,002h,010h,001h,000h,002h,004h,001h,000h	; 73cf  ................
	defb 001h,010h,001h,011h,002h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,011h	; 73df  ................
	defb 004h,010h,001h,012h,001h,010h,001h,011h,007h,010h,02dh,000h,003h,008h,003h,000h	; 73ef  ..........-.....
	defb 003h,004h,00eh,000h,001h,004h,003h,000h,001h,008h,016h,000h,004h,008h,004h,009h	; 73ff  ................
	defb 004h,008h,003h,000h,006h,001h,003h,000h,00fh,008h,00dh,000h,001h,010h,001h,012h	; 740f  ................
	defb 001h,010h,001h,012h,008h,010h,001h,012h,008h,010h,001h,012h,001h,010h,001h,012h	; 741f  ................
	defb 001h,010h,001h,012h,009h,010h,001h,012h,001h,010h,001h,012h,001h,010h,002h,012h	; 742f  ................
	defb 001h,010h,001h,012h,002h,010h,006h,008h,002h,009h,002h,008h,004h,000h,007h,004h	; 743f  ................
	defb 013h,000h,001h,008h,004h,000h,001h,010h,001h,012h,001h,010h,001h,012h,001h,010h	; 744f  ................
	defb 001h,012h,001h,010h,001h,012h,002h,010h,001h,012h,001h,010h,001h,012h,001h,010h	; 745f  ................
	defb 002h,012h,002h,010h,001h,000h,017h,008h,026h,000h,002h,020h,012h,000h,002h,020h	; 746f  ........&.. ... 
	defb 013h,000h,002h,020h,00ch,000h,003h,008h,004h,000h,001h,010h,001h,011h,001h,010h	; 747f  ... ............
	defb 001h,011h,003h,010h,001h,011h,001h,010h,001h,011h,002h,010h,002h,011h,001h,010h	; 748f  ................
	defb 001h,011h,002h,010h,001h,011h,002h,010h,006h,000h,003h,004h,00bh,008h,004h,009h	; 749f  ................
	defb 00ah,008h,003h,000h,004h,001h,006h,000h,011h,008h,004h,000h,005h,008h,005h,010h	; 74af  ................
	defb 001h,012h,001h,010h,001h,012h,003h,010h,009h,000h,004h,008h,004h,000h,001h,010h	; 74bf  ................
	defb 001h,012h,001h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,000h,015h,008h	; 74cf  ................
	defb 004h,000h,003h,008h,00ah,000h,002h,008h,001h,010h,001h,011h,001h,010h,001h,011h	; 74df  ................
	defb 001h,010h,001h,000h,005h,008h,002h,009h,004h,008h,014h,000h,002h,001h,005h,000h	; 74ef  ................
	defb 009h,008h,005h,009h,008h,008h,005h,000h,003h,020h,00dh,000h,002h,020h,00eh,000h	; 74ff  ......... ... ..
	defb 001h,020h,009h,000h,003h,004h,011h,000h,001h,012h,001h,010h,001h,012h,003h,010h	; 750f  . ..............
	defb 002h,000h,001h,004h,003h,000h,001h,008h,003h,000h,001h,010h,001h,012h,001h,010h	; 751f  ................
	defb 001h,012h,001h,010h,001h,012h,003h,010h,001h,012h,001h,010h,002h,012h,003h,010h	; 752f  ................
	defb 001h,000h,005h,008h,005h,009h,008h,008h,004h,000h,003h,004h,00ch,000h,001h,012h	; 753f  ................
	defb 001h,010h,001h,012h,001h,010h,001h,012h,002h,000h,003h,004h,002h,000h,004h,008h	; 754f  ................
	defb 002h,009h,001h,008h,00eh,000h,00ah,004h,008h,000h,001h,004h,006h,000h,001h,008h	; 755f  ................
	defb 013h,000h,00ah,008h,006h,009h,006h,008h,002h,000h,002h,008h,004h,000h,002h,008h	; 756f  ................
	defb 002h,000h,001h,012h,002h,004h,00ch,000h,001h,008h,008h,000h,001h,010h,001h,012h	; 757f  ................
	defb 001h,010h,001h,012h,001h,010h,014h,000h,001h,010h,001h,012h,001h,010h,001h,012h	; 758f  ................
	defb 001h,010h,001h,012h,001h,000h,003h,008h,005h,009h,00ch,008h,003h,000h,003h,020h	; 759f  ............... 
	defb 00eh,000h,002h,010h,005h,000h,003h,002h,014h,000h,001h,008h,029h,000h,002h,020h	; 75af  ............).. 
	defb 00ah,000h,003h,004h,004h,000h,00ch,008h,007h,009h,00fh,008h,002h,000h,004h,001h	; 75bf  ................
	defb 005h,000h,002h,010h,001h,012h,001h,010h,001h,012h,003h,010h,007h,008h,006h,000h	; 75cf  ................
	defb 001h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,012h,002h,010h,007h,008h	; 75df  ................
	defb 005h,009h,009h,008h,005h,000h,001h,012h,006h,010h,008h,000h,001h,010h,001h,012h	; 75ef  ................
	defb 008h,010h,001h,012h,001h,010h,001h,012h,001h,010h,001h,012h,001h,000h,005h,008h	; 75ff  ................
	defb 005h,009h,00ch,008h,019h,000h,003h,004h,003h,000h,001h,008h,004h,000h,002h,004h	; 760f  ................
	defb 006h,000h,001h,008h,005h,000h,003h,008h,003h,009h,00dh,008h,001h,000h,00bh,002h	; 761f  ................
	defb 008h,006h,009h,000h,001h,004h,003h,000h,011h,002h,00bh,000h,001h,008h,005h,000h	; 762f  ................
	defb 012h,002h,004h,000h,003h,008h,004h,009h,001h,008h,004h,000h,005h,001h,004h,000h	; 763f  ................
	defb 011h,008h,008h,000h,002h,008h,007h,000h,006h,002h,003h,006h,005h,002h,001h,00ah	; 764f  ................
	defb 006h,002h,002h,000h,007h,002h,001h,006h,003h,002h,001h,006h,004h,002h,001h,006h	; 765f  ................
	defb 003h,002h,006h,000h,003h,008h,002h,009h,001h,008h,00ch,000h,001h,004h,003h,000h	; 766f  ................
	defb 001h,004h,005h,000h,004h,008h,008h,009h,005h,008h,003h,000h,002h,004h,003h,000h	; 767f  ................
	defb 002h,008h,005h,000h,00bh,008h,008h,009h,009h,008h,004h,000h,015h,004h,006h,008h	; 768f  ................
	defb 005h,009h,007h,008h,003h,000h,011h,008h,002h,004h,003h,010h,001h,011h,001h,010h	; 769f  ................
	defb 001h,011h,002h,010h,001h,011h,001h,010h,001h,011h,002h,010h,001h,011h,002h,010h	; 76af  ................
	defb 001h,011h,001h,010h,003h,000h,005h,008h,001h,000h,001h,010h,001h,011h,001h,010h	; 76bf  ................
	defb 001h,011h,005h,010h,001h,011h,002h,010h,001h,011h,005h,010h,00ch,000h,005h,010h	; 76cf  ................
	defb 002h,000h,002h,010h,012h,000h,002h,010h,001h,000h,003h,010h,001h,011h,004h,010h	; 76df  ................
	defb 001h,011h,001h,010h,001h,011h,004h,010h,001h,011h,001h,010h,001h,011h,003h,010h	; 76ef  ................
	defb 001h,011h,001h,010h,001h,011h,001h,010h,001h,011h,001h,010h,001h,011h,001h,010h	; 76ff  ................
	defb 001h,011h,001h,010h,001h,011h,003h,010h,001h,011h,001h,010h,001h,011h,001h,010h	; 770f  ................
	defb 001h,000h,005h,004h,007h,008h,001h,000h,003h,004h,002h,008h,002h,004h,002h,000h	; 771f  ................
	defb 003h,004h,004h,008h,001h,000h,001h,012h,004h,010h,001h,011h,001h,010h,001h,011h	; 772f  ................
	defb 001h,010h,001h,011h,001h,010h,001h,011h,004h,010h,001h,011h,001h,010h,001h,011h	; 773f  ................
	defb 001h,010h,001h,011h,00ah,010h,005h,000h,005h,008h,004h,004h,001h,00ch,006h,008h	; 774f  ................
	defb 00ah,009h,006h,008h,001h,000h,001h,012h,001h,010h,001h,012h,001h,010h,001h,012h	; 775f  ................
	defb 007h,008h,003h,004h,003h,000h,001h,010h,001h,012h,001h,010h,001h,012h,001h,010h	; 776f  ................
	defb 001h,012h,001h,010h,008h,008h,005h,004h,001h,002h,001h,010h,001h,012h,001h,010h	; 777f  ................
	defb 001h,012h,002h,010h,001h,012h,001h,010h,014h,008h,001h,080h	; 778f  ............

; ======================================================================
; CODIGO 0x779b..0x79bd  (546 bytes)
; ======================================================================


e_jugador_salta_7ea6:		; Estado (tipo 0 estado 1): animacion 0x7EA6 y salta a jugador_salta
	ld iy,07ea6h		;779b
	jp jugador_salta		;779f   ; jugador_salta: Estado del salto: dispara si se pulsa y sube con el impulso (0xA7DD) p
e_jugador_salta_2_7ebc:		; Estado (tipo 0 estado 2): animacion 0x7EBC y salta a jugador_salta_2
	ld iy,07ebch		;77a2
	jp jugador_salta_2		;77a6   ; jugador_salta_2: Salto de 6 pasos (animacion IY)
e_jugador_cae_salto_7ec7:		; Estado (tipo 0 estado 3): animacion 0x7EC7 y salta a jugador_cae_salto
	ld iy,07ec7h		;77a9
	jp jugador_cae_salto		;77ad   ; jugador_cae_salto: Salto de la animacion IY: un paso y, al tocar suelo, quieto (estado 0)
e_jugador_cae_7ecc:		; Estado (tipo 0 estado 4): animacion 0x7ECC y salta a jugador_cae
	ld iy,07ecch		;77b0
	jp jugador_cae		;77b4   ; jugador_cae: Un paso de la animacion IY; al tocar suelo, quieto y mira el bloque qu
e_jugador_agachado_7ed1:		; Estado (tipo 0 estado 5): animacion 0x7ED1 y salta a jugador_agachado (bit 2,(ix+001h); jp z,jugador_agachado)
	ld iy,07ed1h		;77b7
	bit 2,(ix+001h)		;77bb   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jp z,jugador_agachado		;77bf   ; jugador_agachado: Estado 5: agachado; al soltar abajo se levanta, con izquierda o derech
	ld iy,07ed4h		;77c2
	jp jugador_agachado		;77c6   ; jugador_agachado: Estado 5: agachado; al soltar abajo se levanta, con izquierda o derech
e_jugador_sube_borde_7ed7:		; Estado (tipo 0 estado 6): animacion 0x7ED7 y salta a jugador_sube_borde (bit 2,(ix+001h); jp z,jugador_sube_borde)
	ld iy,07ed7h		;77c9
	bit 2,(ix+001h)		;77cd   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jp z,jugador_sube_borde		;77d1   ; jugador_sube_borde: Estado 6: sube al borde en tres pasos (16 arriba y luego encima)
	ld iy,07edch		;77d4
	jp jugador_sube_borde		;77d8   ; jugador_sube_borde: Estado 6: sube al borde en tres pasos (16 arriba y luego encima)
e_jugador_tocado_7ee1:		; Estado (tipo 0 estado 7): animacion 0x7EE1 y salta a jugador_tocado
	ld iy,07ee1h		;77db
	jp jugador_tocado		;77df   ; jugador_tocado: Estado de los golpes: sin suelo, retrocede con la animacion IY; con su
e_jugador_colgado_7ee4:		; Estado (tipo 0 estado 8): animacion 0x7EE4 y salta a jugador_colgado
	ld iy,07ee4h		;77e2
	jp jugador_colgado		;77e6   ; jugador_colgado: Estado 8: colgado del borde; arriba sube (estado 6), abajo se suelta (
e_jugador_lanza_7ee9:		; Estado (tipo 0 estado 9): animacion 0x7EE9 y salta a jugador_lanza
	ld iy,07ee9h		;77e9
	jp jugador_lanza		;77ed   ; jugador_lanza: Estado 9: al soltar ENTER lanza el arma (efecto 0xA477) en su momento
e_jugador_espera_7eee:		; Estado (tipo 0 estado 10): animacion 0x7EEE y salta a jugador_espera
	ld iy,07eeeh		;77f0
	jp jugador_espera		;77f4   ; jugador_espera: Espera (ix+4) cuadros y pasa al estado guardado en (ix+6)
e_jugador_golpe_7ef1:		; Estado (tipo 0 estado 11): animacion 0x7EF1 y salta a jugador_golpe
	ld iy,07ef1h		;77f7
	jp jugador_golpe		;77fb   ; jugador_golpe: Golpeado: cae con la animacion IY; al tocar suelo espera 1 cuadro y pa
e_jugador_muere_al_caer_7f0b:		; Estado (tipo 0 estado 12): animacion 0x7F0B y salta a jugador_muere_al_caer
	ld iy,07f0bh		;77fe
	jp jugador_muere_al_caer		;7802   ; jugador_muere_al_caer: Cae con la animacion IY y, al acabar, pierde una vida
e_jugador_cae_vacio_7805:		; Estado (tipo 0 estado 13): salta a jugador_cae_vacio
	jp jugador_cae_vacio		;7805   ; jugador_cae_vacio: Cae hasta salir por abajo (Y = 0x8C): estado E
e_jugador_muere_vacio_7f16:		; Estado (tipo 0 estado 14): animacion 0x7F16 y salta a jugador_muere_vacio
	ld iy,07f16h		;7808
	jp jugador_muere_vacio		;780c   ; jugador_muere_vacio: Ultima caida: al acabar la animacion, pierde una vida
e_jugador_muere_vacio_7f30:		; Estado (tipo 0 estado 16): animacion 0x7F30 y salta a jugador_muere_vacio
	ld iy,07f30h		;780f
	jp jugador_muere_vacio		;7813   ; jugador_muere_vacio: Ultima caida: al acabar la animacion, pierde una vida
e_visor_objeto_7f51:		; Estado (tipo 1 estado 1): animacion 0x7F51 y salta a visor_objeto (ld a,(0a7c5h); or a; jp z,visor_objeto)
	ld iy,07f51h		;7816
	ld a,(0a7c5h)		;781a   ; 0xA7C5 visor: la fila del jugador a la que va (0xFF quieto)
	or a			;781d
	jp z,visor_objeto		;781e   ; visor_objeto: Con el reloj corriendo, se mueve con 0x8FD9
	ld iy,07f56h		;7821
	jp visor_objeto		;7825   ; visor_objeto: Con el reloj corriendo, se mueve con 0x8FD9
e_nada_7828:		; Estado (tipo 0 estado 15): nada
	ret			;7828
e_anda_y_suelta_8156:		; Estado (tipo 2 estado 1): animacion 0x8156 y salta a anda_y_suelta
	ld iy,08156h		;7829
	jp anda_y_suelta		;782d   ; anda_y_suelta: Anda; si el azar da menos de 0x28, suelta el grupo 1
e_cae_al_suelo_7830:		; Estado (tipo 7 estado 1): salta a cae_al_suelo
	jp cae_al_suelo		;7830   ; cae_al_suelo: Cae (dy 4) hasta pisar suelo; entonces, al estado siguiente
e_anda_y_suelta_3_8169:		; Estado (tipo 7 estado 2): animacion 0x8169 y salta a anda_y_suelta_3
	ld iy,08169h		;7833
	jp anda_y_suelta_3		;7837   ; anda_y_suelta_3: Anda; con el jugador debajo y al azar, suelta el grupo 3
e_anima_y_pasa_7f8b:		; Estado (tipo 8 estado 1): animacion 0x7F8B y salta a anima_y_pasa (set 1,(ix+000h))
	set 1,(ix+000h)		;783a   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,07f8bh		;783e
	jp anima_y_pasa		;7842   ; anima_y_pasa: Anima; al llegar a un dibujo marcado, a estado 2 con el
e_golpea_7845:		; Estado (tipo 8 estado 2): salta a golpea (ld hl,07f95h; ld de,07f9bh)
	ld hl,07f95h		;7845
	ld de,07f9bh		;7848
	jp golpea		;784b   ; golpea: Estado de golpe: en el primer cuadro suelta el objeto HL o DE (segun e
e_anima_y_vuelve_7f90:		; Estado (tipo 8 estado 3): animacion 0x7F90 y salta a anima_y_vuelve (ld (ix+005h),0ffh)
	ld (ix+005h),0ffh		;784e   ; ficha +0x05 cuenta o limite
	ld iy,07f90h		;7852
	jp anima_y_vuelve		;7856   ; anima_y_vuelve: Anima; al dibujo marcado vuelve al estado 0 (o se borra si (ix+5) tien
e_sube_y_baja_8164:		; Estado (tipo 9 estado 1): animacion 0x8164 y salta a sube_y_baja (ld (ix+004h),0ffh)
	ld iy,08164h		;7859
	ld (ix+004h),0ffh		;785d   ; ficha +0x04 cuenta
	jp sube_y_baja		;7861   ; sube_y_baja: Sube y baja (0x8FAC); al acabar la cuenta vuelve al estado anterior; s
e_anda_y_borra_8177:		; Estado (tipo 10 estado 1): animacion 0x8177 y salta a anda_y_borra
	ld iy,08177h		;7864
	jp anda_y_borra		;7868   ; anda_y_borra: Anda; si choca con algo, se borra
e_vuela_hasta_chocar_7fa1:		; Estado (tipo 11 estado 1): animacion 0x7FA1 y salta a vuela_hasta_chocar
	ld iy,07fa1h		;786b
	jp vuela_hasta_chocar		;786f   ; vuela_hasta_chocar: Se mueve y, al chocar de lado, pasa al tipo 0x13
e_anda_y_sigue_8182:		; Estado (tipo 12 estado 1): animacion 0x8182 y salta a anda_y_sigue (ld c,00ah)
	ld iy,08182h		;7872
	ld c,00ah		;7876
	jp anda_y_sigue		;7878   ; anda_y_sigue: Anda con la animacion IY y, al acabar, pasa al estado siguiente con la
e_sube_y_baja_8182:		; Estado (tipo 12 estado 2): animacion 0x8182 y salta a sube_y_baja
	ld iy,08182h		;787b
	jp sube_y_baja		;787f   ; sube_y_baja: Sube y baja (0x8FAC); al acabar la cuenta vuelve al estado anterior; s
e_anda_y_sigue_8196:		; Estado (tipo 15 estado 1): animacion 0x8196 y salta a anda_y_sigue
	ld iy,08196h		;7882
	jp anda_y_sigue		;7886   ; anda_y_sigue: Anda con la animacion IY y, al acabar, pasa al estado siguiente con la
e_vuela_y_borra_8196:		; Estado (tipo 15 estado 2): animacion 0x8196 y salta a vuela_y_borra
	ld iy,08196h		;7889
	jp vuela_y_borra		;788d   ; vuela_y_borra: Vuela (0x8F6A) y, si choca, se borra
e_sube_c_7fa6:		; Estado (tipo 16 estado 1): animacion 0x7FA6 y salta a sube_c
	ld iy,07fa6h		;7890
	jp sube_c		;7894   ; sube_c: Sube 12 puntos cada cuadro (ix+6 veces) y luego suelta el objeto 0x7FA
e_baja_c_7fa6:		; Estado (tipo 16 estado 2): animacion 0x7FA6 y salta a baja_c
	ld iy,07fa6h		;7897
	jp baja_c		;789b   ; baja_c: Baja 12 puntos cada cuadro hasta deshacer la subida
e_anda_hacia_7faf:		; Estado (tipo 17 estado 1): animacion 0x7FAF y salta a anda_hacia
	ld iy,07fafh		;789e
	jp anda_hacia		;78a2   ; anda_hacia: Anda hasta chocar o llegar a 4 del jugador: entonces se vuelve tipo 0x
e_anima_y_pasa_7fcf:		; Estado (tipo 24 estado 1): animacion 0x7FCF y salta a anima_y_pasa
	ld iy,07fcfh		;78a5
	jp anima_y_pasa		;78a9   ; anima_y_pasa: Anima; al llegar a un dibujo marcado, a estado 2 con el
e_golpea_78ac:		; Estado (tipo 24 estado 2): salta a golpea (ld hl,07fdfh; ld de,07fd9h)
	ld hl,07fdfh		;78ac
	ld de,07fd9h		;78af
	jp golpea		;78b2   ; golpea: Estado de golpe: en el primer cuadro suelta el objeto HL o DE (segun e
e_anima_y_vuelve_7fd4:		; Estado (tipo 24 estado 3): animacion 0x7FD4 y salta a anima_y_vuelve (ld (ix+005h),000h)
	ld (ix+005h),000h		;78b5   ; ficha +0x05 cuenta o limite
	ld iy,07fd4h		;78b9
	jp anima_y_vuelve		;78bd   ; anima_y_vuelve: Anima; al dibujo marcado vuelve al estado 0 (o se borra si (ix+5) tien
e_avanza_3_7fe5:		; Estado (tipo 26 estado 1): animacion 0x7FE5 y salta a avanza_3
	ld iy,07fe5h		;78c0
	jp avanza_3		;78c4   ; avanza_3: Avanza 3 puntos hacia donde mira; al chocar de lado, siguiente estado
e_anima_cuenta_7fea:		; Estado (tipo 26 estado 2): animacion 0x7FEA y salta a anima_cuenta
	ld iy,07feah		;78c7
	jp anima_cuenta		;78cb   ; anima_cuenta: Anima; al acabar baja (ix+6) y se borra al no quedar
e_salta_hacia_8001:		; Estado (tipo 28 estado 1): animacion 0x8001 y salta a salta_hacia (ld (iy+009h),004h; ld (iy+00ah),001h)
	ld iy,08001h		;78ce
	ld (iy+009h),004h		;78d2
	ld (iy+00ah),001h		;78d6
	jp salta_hacia		;78da   ; salta_hacia: Salta (0x8F28 / 0x9019) hacia el jugador
e_solo_anima_800c:		; Estado (tipo 28 estado 2): animacion 0x800C y salta a solo_anima
	ld iy,0800ch		;78dd
	jp solo_anima		;78e1   ; solo_anima: Solo anima
e_salto_y_cero_8001:		; Estado (tipo 28 estado 3): animacion 0x8001 y salta a salto_y_cero (ld (iy+009h),008h; ld (iy+00ah),000h)
	ld iy,08001h		;78e4
	ld (iy+009h),008h		;78e8
	ld (iy+00ah),000h		;78ec
	jp salto_y_cero		;78f0   ; salto_y_cero: Salto (0x8EB0) de (ix+6) pasos y vuelve al estado 0
e_salto_y_cero_8001_78f3:		; Estado (tipo 28 estado 4): animacion 0x8001 y salta a salto_y_cero (ld (iy+009h),006h; ld (iy+00ah),002h)
	ld iy,08001h		;78f3
	ld (iy+009h),006h		;78f7
	ld (iy+00ah),002h		;78fb
	jp salto_y_cero		;78ff   ; salto_y_cero: Salto (0x8EB0) de (ix+6) pasos y vuelve al estado 0
e_tira_si_cerca_801d:		; Estado (tipo 31 estado 1): animacion 0x801D y salta a tira_si_cerca
	ld iy,0801dh		;7902
	jp tira_si_cerca		;7906   ; tira_si_cerca: Si el jugador esta a menos de 0x14 en horizontal y 0x20 en vertical, t
e_anima_y_pasa_801d:		; Estado (tipo 31 estado 2): animacion 0x801D y salta a anima_y_pasa
	ld iy,0801dh		;7909
	jp anima_y_pasa		;790d   ; anima_y_pasa: Anima; al llegar a un dibujo marcado, a estado 2 con el
e_vuela_cuenta_8031:		; Estado (tipo 31 estado 3): animacion 0x8031 y salta a vuela_cuenta
	ld iy,08031h		;7910
	jp vuela_cuenta		;7914   ; vuela_cuenta: Vuela; al acabar la cuenta, desde cero
e_anima_y_pasa_805a:		; Estado (tipo 32 estado 1): animacion 0x805A y salta a anima_y_pasa
	ld iy,0805ah		;7917
	jp anima_y_pasa		;791b   ; anima_y_pasa: Anima; al llegar a un dibujo marcado, a estado 2 con el
e_tira_lado_791e:		; Estado (tipo 32 estado 2): salta a tira_lado (ld hl,0805fh; ld de,08065h; ld (ix+005h),003h)
	ld hl,0805fh		;791e
	ld de,08065h		;7921
	ld (ix+005h),003h		;7924   ; ficha +0x05 cuenta o limite
	jp tira_lado		;7928   ; tira_lado: Tira el objeto HL (o DE si mira a la izquierda) en las 22 fichas y vue
e_cae_al_suelo_792b:		; Estado (tipo 32 estado 3): salta a cae_al_suelo
	jp cae_al_suelo		;792b   ; cae_al_suelo: Cae (dy 4) hasta pisar suelo; entonces, al estado siguiente
e_nada_792e:		; Estado (tipo 32 estado 4): nada (set 2,(ix+000h))
	set 2,(ix+000h)		;792e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;7932
e_sube_baja_8070:		; Estado (tipo 33 estado 1): animacion 0x8070 y salta a sube_baja
	ld iy,08070h		;7933
	jp sube_baja		;7937   ; sube_baja: Va hacia el jugador (0x4851) (ix+4) pasos
e_gira_si_choca_808c:		; Estado (tipo 36 estado 1): animacion 0x808C y salta a gira_si_choca (call vuela_cuenta)
	ld iy,0808ch		;793a
	call vuela_cuenta		;793e   ; vuela_cuenta: Vuela; al acabar la cuenta, desde cero
	jp gira_si_choca		;7941   ; gira_si_choca: Si choca por el lado al que mira, se da la vuelta
e_choca_y_gira_808c:		; Estado (tipo 36 estado 2): animacion 0x808C y salta a choca_y_gira (call anima_y_mueve)
	ld iy,0808ch		;7944
	call anima_y_mueve		;7948   ; anima_y_mueve: Anima y se mueve
	jp choca_y_gira		;794b   ; choca_y_gira: Choques de lado y se da la vuelta
e_sube_5_8093:		; Estado (tipo 37 estado 1): animacion 0x8093 y salta a sube_5
	ld iy,08093h		;794e
	jp sube_5		;7952   ; sube_5: Sube 5 veces con la animacion (sonido 0xA460) y pasa al estado 2
e_baja_5_8093:		; Estado (tipo 37 estado 2): animacion 0x8093 y salta a baja_5
	ld iy,08093h		;7955
	jp baja_5		;7959   ; baja_5: Deshace la subida; al acabar, estado 0 (o 3)
e_atrapa_8093:		; Estado (tipo 37 estado 3): animacion 0x8093 y salta a atrapa
	ld iy,08093h		;795c
	jp atrapa		;7960   ; atrapa: Atrapa al jugador (estado 0x10) y lo pone en su sitio; bit 1 de 0xA7F7
e_sube_y_cambia_80a3:		; Estado (tipo 41 estado 1): animacion 0x80A3 y salta a sube_y_cambia
	ld iy,080a3h		;7963
	jp sube_y_cambia		;7967   ; sube_y_cambia: Sube y baja y pasa al tipo 0x15
e_anima_suelta_80b8_80ae:		; Estado (tipo 42 estado 1): animacion 0x80AE y salta a anima_suelta_80b8
	ld iy,080aeh		;796a
	jp anima_suelta_80b8		;796e   ; anima_suelta_80b8: Anima y al dibujo marcado suelta 0x80B8 (sonido 0xA477)
e_anima_y_esconde_80b3:		; Estado (tipo 42 estado 2): animacion 0x80B3 y salta a anima_y_esconde
	ld iy,080b3h		;7971
	jp anima_y_esconde		;7975   ; anima_y_esconde: Anima y al dibujo marcado deja de pintarse
e_cae_al_suelo_7978:		; Estado (tipo 47 estado 1): salta a cae_al_suelo
	jp cae_al_suelo		;7978   ; cae_al_suelo: Cae (dy 4) hasta pisar suelo; entonces, al estado siguiente
e_se_gira_al_jugador_80f1:		; Estado (tipo 47 estado 2): animacion 0x80F1 y salta a se_gira_al_jugador
	ld iy,080f1h		;797b
	jp se_gira_al_jugador		;797f   ; se_gira_al_jugador: Mira hacia el jugador y espera un rato al azar
e_salto_y_cero_80e6:		; Estado (tipo 47 estado 3): animacion 0x80E6 y salta a salto_y_cero
	ld iy,080e6h		;7982
	jp salto_y_cero		;7986   ; salto_y_cero: Salto (0x8EB0) de (ix+6) pasos y vuelve al estado 0
e_anda_y_sigue_81a4:		; Estado (tipo 58 estado 1): animacion 0x81A4 y salta a anda_y_sigue
	ld iy,081a4h		;7989
	jp anda_y_sigue		;798d   ; anda_y_sigue: Anda con la animacion IY y, al acabar, pasa al estado siguiente con la
e_vuela_hacia_81a4:		; Estado (tipo 58 estado 2): animacion 0x81A4 y salta a vuela_hacia
	ld iy,081a4h		;7990
	jp vuela_hacia		;7994   ; vuela_hacia: Vuela mirando al jugador; cerca de el (0x19), al estado siguiente
e_vuela_y_tira_81af:		; Estado (tipo 58 estado 3): animacion 0x81AF y salta a vuela_y_tira
	ld iy,081afh		;7997
	jp vuela_y_tira		;799b   ; vuela_y_tira: Vuela y, cada 20 cuadros, tira hacia el jugador (0x8126 en 0xAA7D) con
e_anda_y_tira_81b6:		; Estado (tipo 54 estado 1): animacion 0x81B6 y salta a anda_y_tira
	ld iy,081b6h		;799e
	jp anda_y_tira		;79a2   ; anda_y_tira: Anda y, de vez en cuando (al azar > 0xC8), suelta el objeto 0x8131
e_estalla_8137:		; Estado (tipo 55 estado 1): animacion 0x8137 y salta a estalla
	ld iy,08137h		;79a5
	jp estalla		;79a9   ; estalla: Estalla: 4 trozos (0x813A) con las velocidades de 0x8140, y se borra
e_anda_y_borra_81c4:		; Estado (tipo 61 estado 1): animacion 0x81C4 y salta a anda_y_borra (set 1,(ix+001h))
	ld iy,081c4h		;79ac
L_79B0:
	set 1,(ix+001h)		;79b0   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jp anda_y_borra		;79b4   ; anda_y_borra: Anda; si choca con algo, se borra
L_79B7:
	ld iy,08148h		;79b7
	jr L_79B0		;79bb

; ----------------------------------------------------------------------
; DATOS descriptores: Los 63 tipos de objeto, 7 bytes: marca (0xFF siempre
;   activo, 0 solo en pantalla, n margen), manejador de cada cuadro, de
;   arranque y tabla de estados
;   0x79bd..0x7b76  (441 bytes)
DATA_descriptores:
	defb 0ffh	; 79bd
	defw 03aeah,036a4h,07b76h	; 79be  -> jugador_cada_cuadro jugador_teclas DATA_estados
	defw 072ffh,0324ch,09652h	; 79c4
	defw 0007bh,04c72h,03b15h	; 79ca  -> 0x007b nada_3 arranque_tipo_2
	defw 07b98h,07214h,0cf4ch	; 79d0
	defw 09853h,0147bh,04c72h	; 79d6  -> 0x9853 0x147b nada_3
	defw 053d2h,07b98h,04400h	; 79dc  -> generador_2 0x7b98 0x4400
	defw 0fa4ch,09853h,0147bh	; 79e2
	defw 04c99h,04df3h,07b98h	; 79e8  -> enemigo_16 espera_y_vuelve 0x7b98
	defw 09914h,0f34ch,09a4dh	; 79ee
	defw 0007bh,04d1bh,04eech	; 79f4  -> 0x007b enemigo_suelta_5 estado_siguiente
	defw 07b9eh,0b200h,0f34ch	; 79fa
	defw 0a44dh,0007bh,04cb2h	; 7a00  -> 0xa44d 0x007b enemigo_15
	defw 04df3h,07ba6h,08400h	; 7a06  -> espera_y_vuelve 0x7ba6 0x8400
	defw 0ec4ch,0a84eh,0207bh	; 7a0c
	defw 04c72h,0547ah,07baah	; 7a12  -> nada_3 generador_4 0x7baa
	defw 07214h,0884ch,0aa54h	; 7a18
	defw 0207bh,04cb2h,04df3h	; 7a1e  -> 0x207b enemigo_15 espera_y_vuelve
	defw 07baah,0b214h,0f34ch	; 7a24
	defw 0ae4dh,0307bh,04d35h	; 7a2a  -> 0xae4d 0x307b enemigo_100
	defw 0523ah,07bb2h,03f20h	; 7a30  -> espera_jugador 0x7bb2 0x3f20
	defw 0ec4ch,0b64eh,0ff7bh	; 7a36
	defw 04c44h,054f0h,07bb8h	; 7a3c  -> mata_al_tocar sonido_a767 0x7bb8
	defw 044ffh,0f04ch,0ba54h	; 7a42
	defw 0ff7bh,04c72h,054f0h	; 7a48  -> 0xff7b nada_3 sonido_a767
	defw 07bbch,072ffh,0f04ch	; 7a4e
	defw 0be54h,0ff7bh,04c72h	; 7a54  -> 0xbe54 0xff7b nada_3
	defw 054ebh,07bc0h,0c000h	; 7a5a  -> sonido_a777 0x7bc0 0xc000
	defw 02a4ch,07652h,0207bh	; 7a60
	defw 04c44h,0526eh,07bc2h	; 7a66  -> mata_al_tocar a_izquierda_hasta 0x7bc2
	defw 04440h,0614ch,0c252h	; 7a6c
	defw 0107bh,04cc9h,04eech	; 7a72  -> 0x107b enemigo_estado_2 estado_siguiente
	defw 07bc8h,04400h,01a4ch	; 7a78
	defw 07655h,0107bh,04d14h	; 7a7e  -> 0x7655 0x107b le_dan_suelta_1d
	defw 0529bh,07bcch,029ffh	; 7a84  -> salta_o_tira 0x7bcc 0x29ff
	defw 07e4dh,07655h,0007bh	; 7a8a
	defw 04d5ch,07828h,07b76h	; 7a90  -> recarga_reloj e_nada_7828 DATA_estados
	defw 02210h,0434dh,0d453h	; 7a96
	defw 0007bh,04c72h,055e1h	; 7a9c  -> 0x007b nada_3 anda_804f
	defw 07bdah,09910h,0f14ch	; 7aa2
	defw 0e255h,0ff7bh,04c92h	; 7aa8  -> 0xe255 0xff7b enemigo_suelta_1f
	defw 05570h,07b76h,07204h	; 7aae  -> rebota_1f DATA_estados 0x7204
	defw 0254ch,07654h,0047bh	; 7ab4
	defw 04c99h,0561eh,07be4h	; 7aba  -> enemigo_16 acecha 0x7be4
	defw 0e100h,0934bh,0e856h	; 7ac0
	defw 0ff7bh,04c72h,0931eh	; 7ac6  -> 0xff7b nada_3 logotipo
	defw 07b76h,0a4ffh,0cc4bh	; 7acc  -> DATA_estados 0xa4ff 0xcc4b
	defw 0fc93h,0007bh,04c99h	; 7ad2  -> 0xfc93 0x007b enemigo_16
	defw 056aah,07b76h,04400h	; 7ad8  -> tira_cada_10 DATA_estados 0x4400
	defw 0da4ch,0ee56h,0007bh	; 7ade
	defw 04c72h,056f2h,07bf0h	; 7ae4  -> nada_3 espera_debajo 0x7bf0
	defw 0fb00h,01c4ch,07657h	; 7aea
	defw 0007bh,04c72h,053adh	; 7af0  -> 0x007b nada_3 suelta_80be
	defw 07b76h,09900h,0274ch	; 7af6  -> DATA_estados 0x9900 0x274c
	defw 07657h,0007bh,04c72h	; 7afc  -> 0x7657 0x007b nada_3
	defw 053a2h,07b76h,0a708h	; 7b02  -> suelta_80d2 DATA_estados 0xa708
	defw 0364ch,0f457h,0ff7bh	; 7b08
	defw 04c72h,09422h,07b76h	; 7b0e  -> nada_3 cursor DATA_estados
	defw 0a4ffh,0d24bh,0fc93h	; 7b14
	defw 0ff7bh,04c72h,094c1h	; 7b1a  -> 0xff7b nada_3 cuenta_y_sigue
	defw 07bfah,072ffh,07c4ch	; 7b20
	defw 07693h,0ff7bh,04c72h	; 7b26  -> 0x7693 0xff7b nada_3
	defw 09390h,07b76h,07240h	; 7b2c  -> crea_31 DATA_estados 0x7240
	defw 06c4ch,07654h,0407bh	; 7b32
	defw 04c99h,04df3h,07bfeh	; 7b38  -> enemigo_16 espera_y_vuelve 0x7bfe
	defw 08700h,09d4ch,00057h	; 7b3e
	defw 0007ch,04c84h,057bdh	; 7b44  -> 0x007c mata_y_cae cae_y_cambia
	defw 07b76h,0720ah,05e4ch	; 7b4a  -> DATA_estados 0x720a 0x5e4c
	defw 07654h,00a7bh,04cebh	; 7b50  -> 0x7654 0x0a7b enemigo_50
	defw 04df3h,07c02h,09900h	; 7b56  -> espera_y_vuelve 0x7c02 0x9900
	defw 0534ch,07657h,0107bh	; 7b5c
	defw 04c72h,054ach,07b76h	; 7b62  -> nada_3 generador_8 DATA_estados
	defw 0eb10h,0f34ch,0084dh	; 7b68
	defw 0007ch,04d7dh,079b7h	; 7b6e  -> 0x007c toca_el_final L_79B7
	defw 07b76h	; 7b74  -> DATA_estados

; ----------------------------------------------------------------------
; DATOS estados: Las tablas de estados: una palabra por estado (el 1 primero)
;   0x7b76..0x7c0a  (148 bytes)
DATA_estados:
	defw 0779bh,077a2h,077a9h,077b0h,077b7h,077c9h,077dbh,077e2h	; 7b76
	defw 077e9h,077f0h,077f7h,077feh,07805h,07808h,07828h,0780fh	; 7b86
	defw 07816h,07829h,07830h,07833h,0783ah,07845h,0784eh,07859h	; 7b96
	defw 07864h,0786bh,07872h,0787bh,07882h,07889h,07890h,07897h	; 7ba6
	defw 0789eh,054dfh,054d9h,054d3h,054c7h,054c1h,078a5h,078ach	; 7bb6
	defw 078b5h,078c0h,078c7h,078ceh,078ddh,078e4h,078f3h,07902h	; 7bc6
	defw 07909h,07910h,07917h,0791eh,0792bh,0792eh,07933h,0793ah	; 7bd6
	defw 07944h,0794eh,07955h,0795ch,07963h,0796ah,07971h,07978h	; 7be6
	defw 0797bh,07982h,094c9h,093fdh,0799eh,079a5h,07989h,07990h	; 7bf6
	defw 07997h,079ach	; 7c06  -> e_vuela_y_tira_81af e_anda_y_borra_81c4

; ----------------------------------------------------------------------
; DATOS teclas_juego: Las 8 teclas del juego (mascara y fila): BS, STOP,
;   ENTER, espacio, P, O, A, Q
;   0x7c0a..0x7c1b  (17 bytes)
DATA_teclas_juego:
	defb 008h,020h,007h,010h,007h,080h,007h,001h,008h,020h,004h,010h,004h,040h,002h,040h	; 7c0a  . ....... ...@.@
	defb 004h	; 7c1a

; ----------------------------------------------------------------------
; DATOS puntos_control: Los puntos de control: X del fondo, Y, bandas y numero
;   (5 bytes); 0xFFFF acaba
;   0x7c1b..0x7c3b  (32 bytes)
DATA_puntos_control:
	defb 000h,000h,070h,004h,000h	; 7c1b
	defb 0d2h,000h,070h,000h,005h	; 7c20
	defb 01eh,002h,070h,000h,00ah	; 7c25
	defb 0d0h,002h,070h,000h,00fh	; 7c2a
	defb 06ah,004h,070h,000h,014h	; 7c2f
	defb 02eh,006h,070h,000h,019h	; 7c34
	defb 0ffh,0ffh	; 7c39

; ----------------------------------------------------------------------
; DATOS tamanos: Alto y ancho de cada tipo de objeto, para los choques (el del
;   jugador cambia al agacharse)
;   0x7c3b..0x7cb9  (126 bytes)
DATA_tamanos:
	defb 020h,006h	; 7c3b
	defb 013h,004h	; 7c3d
	defb 006h,002h	; 7c3f
	defb 001h,001h	; 7c41
	defb 001h,001h	; 7c43
	defb 011h,008h	; 7c45
	defb 014h,008h	; 7c47
	defb 013h,005h	; 7c49
	defb 008h,006h	; 7c4b
	defb 00dh,003h	; 7c4d
	defb 00ch,004h	; 7c4f
	defb 006h,004h	; 7c51
	defb 001h,001h	; 7c53
	defb 001h,001h	; 7c55
	defb 008h,004h	; 7c57
	defb 009h,004h	; 7c59
	defb 00eh,004h	; 7c5b
	defb 00eh,004h	; 7c5d
	defb 018h,006h	; 7c5f
	defb 010h,004h	; 7c61
	defb 008h,003h	; 7c63
	defb 006h,002h	; 7c65
	defb 014h,005h	; 7c67
	defb 00eh,004h	; 7c69
	defb 017h,007h	; 7c6b
	defb 017h,007h	; 7c6d
	defb 00dh,003h	; 7c6f
	defb 011h,005h	; 7c71
	defb 023h,007h	; 7c73
	defb 005h,002h	; 7c75
	defb 00eh,002h	; 7c77
	defb 023h,005h	; 7c79
	defb 00ah,004h	; 7c7b
	defb 00ah,004h	; 7c7d
	defb 00ah,004h	; 7c7f
	defb 001h,001h	; 7c81
	defb 00ah,006h	; 7c83
	defb 017h,005h	; 7c85
	defb 003h,001h	; 7c87
	defb 010h,004h	; 7c89
	defb 014h,005h	; 7c8b
	defb 004h,001h	; 7c8d
	defb 001h,001h	; 7c8f
	defb 00ah,002h	; 7c91
	defb 001h,001h	; 7c93
	defb 00fh,004h	; 7c95
	defb 001h,001h	; 7c97
	defb 01bh,003h	; 7c99
	defb 00bh,003h	; 7c9b
	defb 010h,004h	; 7c9d
	defb 001h,001h	; 7c9f
	defb 001h,001h	; 7ca1
	defb 001h,001h	; 7ca3
	defb 001h,001h	; 7ca5
	defb 01ah,005h	; 7ca7
	defb 004h,001h	; 7ca9
	defb 006h,002h	; 7cab
	defb 001h,001h	; 7cad
	defb 010h,008h	; 7caf
	defb 008h,002h	; 7cb1
	defb 001h,001h	; 7cb3
	defb 012h,007h	; 7cb5
	defb 008h,002h	; 7cb7

; ----------------------------------------------------------------------
; DATOS objetos_nivel: Los 83 objetos del nivel: tipo, Y y X de 16 bits; 0xFF
;   acaba
;   0x7cb9..0x7e06  (333 bytes)
DATA_objetos_nivel:
	defb 000h,0f4h,014h,000h	; 7cb9
	defb 001h,008h,014h,000h	; 7cbd
	defb 005h,06ch,006h,000h	; 7cc1
	defb 004h,050h,04eh,000h	; 7cc5
	defb 00ch,022h,054h,000h	; 7cc9
	defb 017h,060h,061h,000h	; 7ccd
	defb 017h,05dh,0a8h,000h	; 7cd1
	defb 019h,03ch,0a7h,000h	; 7cd5
	defb 018h,040h,0c1h,000h	; 7cd9
	defb 01eh,034h,0cch,000h	; 7cdd
	defb 010h,062h,0cch,000h	; 7ce1
	defb 010h,062h,0f0h,000h	; 7ce5
	defb 017h,062h,0feh,000h	; 7ce9
	defb 01ch,032h,03ah,001h	; 7ced
	defb 00ch,01fh,02fh,001h	; 7cf1
	defb 017h,062h,088h,001h	; 7cf5
	defb 01eh,04eh,08eh,001h	; 7cf9
	defb 017h,05dh,09ah,001h	; 7cfd
	defb 00dh,032h,0a5h,001h	; 7d01
	defb 010h,06ch,0c7h,001h	; 7d05
	defb 003h,025h,0e2h,001h	; 7d09
	defb 01eh,044h,0fdh,001h	; 7d0d
	defb 01fh,01ch,001h,002h	; 7d11
	defb 005h,06ch,008h,002h	; 7d15
	defb 035h,015h,01ah,002h	; 7d19
	defb 02ah,070h,060h,002h	; 7d1d
	defb 02ch,064h,088h,002h	; 7d21
	defb 023h,060h,055h,002h	; 7d25
	defb 023h,060h,07dh,002h	; 7d29
	defb 02ah,070h,0a8h,002h	; 7d2d
	defb 023h,034h,0bch,002h	; 7d31
	defb 03ch,018h,0c9h,002h	; 7d35
	defb 03ch,050h,0ceh,002h	; 7d39
	defb 02ch,064h,0d6h,002h	; 7d3d
	defb 02ah,070h,0f4h,002h	; 7d41
	defb 01eh,043h,00fh,003h	; 7d45
	defb 02ch,065h,024h,003h	; 7d49
	defb 017h,035h,037h,003h	; 7d4d
	defb 03ch,02eh,040h,003h	; 7d51
	defb 02ah,070h,05ch,003h	; 7d55
	defb 010h,06ch,090h,003h	; 7d59
	defb 035h,020h,091h,003h	; 7d5d
	defb 02ah,070h,0a6h,003h	; 7d61
	defb 02ch,065h,0cbh,003h	; 7d65
	defb 02ch,065h,0e5h,003h	; 7d69
	defb 018h,035h,0fah,003h	; 7d6d
	defb 01eh,016h,05ch,004h	; 7d71
	defb 005h,070h,064h,004h	; 7d75
	defb 017h,047h,072h,004h	; 7d79
	defb 00ch,024h,085h,004h	; 7d7d
	defb 02eh,07ch,0c9h,004h	; 7d81
	defb 025h,005h,0dfh,004h	; 7d85
	defb 025h,008h,006h,005h	; 7d89
	defb 039h,07eh,02ch,005h	; 7d8d
	defb 025h,005h,02ch,005h	; 7d91
	defb 039h,07eh,04ah,005h	; 7d95
	defb 025h,005h,05eh,005h	; 7d99
	defb 03ch,054h,06eh,005h	; 7d9d
	defb 01eh,03bh,094h,005h	; 7da1
	defb 005h,070h,098h,005h	; 7da5
	defb 039h,046h,0a2h,005h	; 7da9
	defb 017h,054h,0aeh,005h	; 7dad
	defb 025h,004h,0c8h,005h	; 7db1
	defb 00dh,042h,0d4h,005h	; 7db5
	defb 039h,046h,0edh,005h	; 7db9
	defb 010h,070h,002h,006h	; 7dbd
	defb 025h,004h,018h,006h	; 7dc1
	defb 023h,050h,028h,006h	; 7dc5
	defb 03ch,05ah,048h,006h	; 7dc9
	defb 028h,01ch,059h,006h	; 7dcd
	defb 028h,01ch,08dh,006h	; 7dd1
	defb 028h,02ch,0beh,006h	; 7dd5
	defb 01eh,032h,0c8h,006h	; 7dd9
	defb 03ch,04ah,0cdh,006h	; 7ddd
	defb 02eh,078h,0d8h,006h	; 7de1
	defb 028h,01dh,0e0h,006h	; 7de5
	defb 003h,01eh,0e8h,006h	; 7de9
	defb 039h,046h,009h,007h	; 7ded
	defb 019h,031h,023h,007h	; 7df1
	defb 028h,01ch,080h,007h	; 7df5
	defb 018h,038h,0aah,007h	; 7df9
	defb 028h,01dh,0d0h,007h	; 7dfd
	defb 03eh,04ah,0f4h,007h	; 7e01
	defb 0ffh	; 7e05

; ----------------------------------------------------------------------
; DATOS texto_final: El letrero del final de la parte 1: AEROMOTO M 6147 IX
;   LOCALIZADA. PROXIMO OBJETIVO: DESTRUIR JEFE MUTANTE Y LOCALIZAR
;   CIENTIFICOS
;   0x7e06..0x7e67  (97 bytes)
DATA_texto_final:
	defb 020h,020h,041h,045h,052h,04fh,04dh,04fh,054h,04fh,020h,04dh,020h,036h,031h,034h	; 7e06    AEROMOTO M 614
	defb 037h,020h,049h,058h,020h,04ch,04fh,043h,041h,04ch,049h,05ah,041h,044h,041h,020h	; 7e16  7 IX LOCALIZADA 
	defb 050h,052h,04fh,058h,049h,04dh,04fh,020h,04fh,042h,04ah,045h,054h,049h,056h,04fh	; 7e26  PROXIMO OBJETIVO
	defb 020h,044h,045h,053h,054h,052h,055h,049h,052h,020h,04ah,045h,046h,045h,020h,04dh	; 7e36   DESTRUIR JEFE M
	defb 055h,054h,041h,04eh,054h,045h,020h,059h,020h,04ch,04fh,043h,041h,04ch,049h,05ah	; 7e46  UTANTE Y LOCALIZ
	defb 041h,052h,020h,043h,049h,045h,04eh,054h,049h,046h,049h,043h,04fh,053h,020h,020h	; 7e56  AR CIENTIFICOS  
	defb 000h	; 7e66

; ----------------------------------------------------------------------
; DATOS movimientos: Los movimientos del jugador sin disparo: direccion
;   pulsada y rutina; 0xFF acaba
;   0x7e67..0x7e80  (25 bytes)
DATA_movimientos:
	defb 008h	; 7e67
	defw 036e4h	; 7e68  -> jugador_derecha
	defw 00404h	; 7e6a
	defw 00137h	; 7e6c
	defw 03741h	; 7e6e  -> jugador_arriba
	defw 04109h	; 7e70
	defw 00537h	; 7e72
	defw 03741h	; 7e74  -> jugador_arriba
	defw 00602h	; 7e76
	defw 00a38h	; 7e78
	defw 03806h	; 7e7a  -> jugador_agacha
	defw 00606h	; 7e7c
	defw 0ff38h	; 7e7e

; ----------------------------------------------------------------------
; DATOS disparos: Los disparos del jugador segun la direccion: direccion y
;   rutina; 0xFF acaba
;   0x7e80..0x7e9c  (28 bytes)
DATA_disparos:
	defb 008h	; 7e80
	defw 0394eh	; 7e81  -> dispara_derecha
	defw 05804h	; 7e83
	defw 00939h	; 7e85
	defw 03968h	; 7e87  -> dispara_arriba_der
	defw 07205h	; 7e89
	defw 00a39h	; 7e8b
	defw 03982h	; 7e8d  -> dispara_abajo_der
	defw 08c06h	; 7e8f
	defw 00039h	; 7e91
	defw 03948h	; 7e93  -> dispara_quieto
	defw 06201h	; 7e95
	defw 00239h	; 7e97
	defw 0397ch	; 7e99  -> dispara_abajo
	defb 0ffh	; 7e9b

; ----------------------------------------------------------------------
; DATOS anim_7e9c: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa jugador_derecha
;   0x7e9c..0x7ea1  (5 bytes)
DATA_anim_7e9c:
	defb 000h,000h,005h,000h,001h	; 7e9c

; ----------------------------------------------------------------------
; DATOS anim_7ea1: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa jugador_izquierda
;   0x7ea1..0x7ea6  (5 bytes)
DATA_anim_7ea1:
	defb 000h,006h,00bh,000h,0ffh	; 7ea1

; ----------------------------------------------------------------------
; DATOS anim_7ea6: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_salta_7ea6
;   0x7ea6..0x7eb1  (11 bytes)
DATA_anim_7ea6:
	defb 000h,018h,018h,019h,019h,016h,016h,017h,017h,004h,002h	; 7ea6  ...........

; ----------------------------------------------------------------------
; DATOS anim_7eb1: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa jugador_salta
;   0x7eb1..0x7ebc  (11 bytes)
DATA_anim_7eb1:
	defb 000h,01ah,01ah,01bh,01bh,01ah,01ah,01bh,01bh,004h,002h	; 7eb1  ...........

; ----------------------------------------------------------------------
; DATOS anim_7ebc: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_salta_2_7ebc
;   0x7ebc..0x7ec7  (11 bytes)
DATA_anim_7ebc:
	defb 000h,01ah,01ah,01bh,01bh,01ah,01ah,01bh,01bh,006h,000h	; 7ebc  ...........

; ----------------------------------------------------------------------
; DATOS anim_7ec7: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_cae_salto_7ec7
;   0x7ec7..0x7ecc  (5 bytes)
DATA_anim_7ec7:
	defb 000h,016h,016h,006h,000h	; 7ec7

; ----------------------------------------------------------------------
; DATOS anim_7ecc: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_cae_7ecc
;   0x7ecc..0x7ed1  (5 bytes)
DATA_anim_7ecc:
	defb 000h,017h,017h,006h,000h	; 7ecc

; ----------------------------------------------------------------------
; DATOS anim_7ed1: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_agachado_7ed1
;   0x7ed1..0x7ed4  (3 bytes)
DATA_anim_7ed1:
	defb 000h,012h,013h	; 7ed1

; ----------------------------------------------------------------------
; DATOS anim_7ed4: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_agachado_7ed1
;   0x7ed4..0x7ed7  (3 bytes)
DATA_anim_7ed4:
	defb 000h,014h,015h	; 7ed4

; ----------------------------------------------------------------------
; DATOS anim_7ed7: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_sube_borde_7ed7
;   0x7ed7..0x7edc  (5 bytes)
DATA_anim_7ed7:
	defb 001h,01ch,01fh,000h,000h	; 7ed7

; ----------------------------------------------------------------------
; DATOS anim_7edc: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_sube_borde_7ed7
;   0x7edc..0x7ee1  (5 bytes)
DATA_anim_7edc:
	defb 001h,020h,023h,000h,000h	; 7edc

; ----------------------------------------------------------------------
; DATOS anim_7ee1: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_tocado_7ee1
;   0x7ee1..0x7ee4  (3 bytes)
DATA_anim_7ee1:
	defb 001h,024h,02ah	; 7ee1

; ----------------------------------------------------------------------
; DATOS anim_7ee4: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_colgado_7ee4
;   0x7ee4..0x7ee9  (5 bytes)
DATA_anim_7ee4:
	defb 000h,016h,016h,017h,017h	; 7ee4

; ----------------------------------------------------------------------
; DATOS anim_7ee9: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_lanza_7ee9, jugador_especial
;   0x7ee9..0x7eee  (5 bytes)
DATA_anim_7ee9:
	defb 000h,02bh,02fh,030h,034h	; 7ee9

; ----------------------------------------------------------------------
; DATOS anim_7eee: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_espera_7eee
;   0x7eee..0x7ef1  (3 bytes)
DATA_anim_7eee:
	defb 000h,039h,03bh	; 7eee

; ----------------------------------------------------------------------
; DATOS anim_7ef1: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_golpe_7ef1
;   0x7ef1..0x7f0b  (26 bytes)
DATA_anim_7ef1:
	defb 000h,03ch,03fh,03ch,03fh,002h,000h,004h,0feh,000h,005h,0fdh,000h,006h,0fch,000h	; 7ef1  .<?<?...........
	defb 004h,002h,000h,005h,003h,000h,006h,004h,000h,0ffh	; 7f01  ..........

; ----------------------------------------------------------------------
; DATOS anim_7f0b: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_muere_al_caer_7f0b
;   0x7f0b..0x7f16  (11 bytes)
DATA_anim_7f0b:
	defb 000h,044h,046h,044h,046h,002h,000h,014h,0fdh,000h,0ffh	; 7f0b  .DFDF......

; ----------------------------------------------------------------------
; DATOS anim_7f16: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_muere_vacio_7f16
;   0x7f16..0x7f30  (26 bytes)
DATA_anim_7f16:
	defb 000h,040h,043h,040h,043h,002h,000h,00ah,0fch,000h,006h,0fdh,000h,004h,0ffh,000h	; 7f16  .@C@C...........
	defb 004h,001h,000h,006h,003h,000h,00ah,004h,000h,0ffh	; 7f26  ..........

; ----------------------------------------------------------------------
; DATOS anim_7f30: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_jugador_muere_vacio_7f30
;   0x7f30..0x7f3b  (11 bytes)
DATA_anim_7f30:
	defb 000h,040h,043h,040h,043h,002h,000h,014h,002h,000h,0ffh	; 7f30  .@C@C......

; ----------------------------------------------------------------------
; DATOS anim_7f3b: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa agachado_derecha
;   0x7f3b..0x7f40  (5 bytes)
DATA_anim_7f3b:
	defb 001h,035h,036h,000h,001h	; 7f3b

; ----------------------------------------------------------------------
; DATOS anim_7f40: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa agachado_izquierda
;   0x7f40..0x7f45  (5 bytes)
DATA_anim_7f40:
	defb 001h,037h,038h,000h,0ffh	; 7f40

; ----------------------------------------------------------------------
; DATOS obj_7f45: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   jugador_lanza
;   0x7f45..0x7f4b  (6 bytes)
DATA_obj_7f45:
	defb 006h,00fh,000h,000h,013h,000h	; 7f45

; ----------------------------------------------------------------------
; DATOS obj_7f4b: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   jugador_lanza
;   0x7f4b..0x7f51  (6 bytes)
DATA_obj_7f4b:
	defb 006h,0f2h,000h,000h,013h,000h	; 7f4b

; ----------------------------------------------------------------------
; DATOS anim_7f51: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_visor_objeto_7f51
;   0x7f51..0x7f56  (5 bytes)
DATA_anim_7f51:
	defb 000h,000h,005h,000h,005h	; 7f51

; ----------------------------------------------------------------------
; DATOS anim_7f56: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_visor_objeto_7f51
;   0x7f56..0x7f5b  (5 bytes)
DATA_anim_7f56:
	defb 000h,006h,009h,006h,009h	; 7f56

; ----------------------------------------------------------------------
; DATOS tiros: Los 6 tiros del jugador (6 bytes: dy, dx, vy, vx, tipo,
;   dibujo): derecha, izquierda, arriba-derecha, arriba-izquierda,
;   abajo-derecha y abajo-izquierda
;   0x7f5b..0x7f7f  (36 bytes)
DATA_tiros:
	defb 009h,006h,000h,003h,002h,000h,009h,0ffh,000h,0fdh,002h,001h,0feh,006h,0fch,002h	; 7f5b  ................
	defb 002h,002h,0feh,0ffh,0fch,0feh,002h,003h,00fh,006h,003h,003h,002h,004h,00fh,0ffh	; 7f6b  ................
	defb 003h,0fdh,002h,005h	; 7f7b

; ----------------------------------------------------------------------
; DATOS anim_7f7f: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa arranque_tipo_2
;   0x7f7f..0x7f82  (3 bytes)
DATA_anim_7f7f:
	defb 002h,006h,008h	; 7f7f

; ----------------------------------------------------------------------
; DATOS anim_7f82: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa lanzador
;   0x7f82..0x7f85  (3 bytes)
DATA_anim_7f82:
	defb 001h,000h,001h	; 7f82

; ----------------------------------------------------------------------
; DATOS obj_7f85: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   lanzador
;   0x7f85..0x7f8b  (6 bytes)
DATA_obj_7f85:
	defb 0f0h,000h,000h,000h,008h,000h	; 7f85

; ----------------------------------------------------------------------
; DATOS anim_7f8b: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_y_pasa_7f8b
;   0x7f8b..0x7f90  (5 bytes)
DATA_anim_7f8b:
	defb 001h,000h,002h,005h,007h	; 7f8b

; ----------------------------------------------------------------------
; DATOS anim_7f90: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_y_vuelve_7f90
;   0x7f90..0x7f95  (5 bytes)
DATA_anim_7f90:
	defb 001h,003h,004h,008h,009h	; 7f90

; ----------------------------------------------------------------------
; DATOS obj_7f95: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   e_golpea_7845
;   0x7f95..0x7f9b  (6 bytes)
DATA_obj_7f95:
	defb 008h,004h,000h,003h,00bh,000h	; 7f95

; ----------------------------------------------------------------------
; DATOS obj_7f9b: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   e_golpea_7845
;   0x7f9b..0x7fa1  (6 bytes)
DATA_obj_7f9b:
	defb 008h,0feh,000h,0fdh,00bh,000h	; 7f9b

; ----------------------------------------------------------------------
; DATOS anim_7fa1: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_vuela_hasta_chocar_7fa1
;   0x7fa1..0x7fa6  (5 bytes)
DATA_anim_7fa1:
	defb 000h,000h,000h,001h,001h	; 7fa1

; ----------------------------------------------------------------------
; DATOS anim_7fa6: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_baja_c_7fa6, e_sube_c_7fa6
;   0x7fa6..0x7fa9  (3 bytes)
DATA_anim_7fa6:
	defb 000h,000h,001h	; 7fa6

; ----------------------------------------------------------------------
; DATOS obj_7fa9: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   suelta_7fa9
;   0x7fa9..0x7faf  (6 bytes)
DATA_obj_7fa9:
	defb 000h,000h,000h,000h,011h,000h	; 7fa9

; ----------------------------------------------------------------------
; DATOS anim_7faf: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_hacia_7faf
;   0x7faf..0x7fbd  (14 bytes)
DATA_anim_7faf:
	defb 000h,000h,001h,000h,001h,002h,002h,006h,0feh,003h,006h,002h,003h,0ffh	; 7faf  ..............

; ----------------------------------------------------------------------
; DATOS anim_7fbd: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anima_7fbd
;   0x7fbd..0x7fc0  (3 bytes)
DATA_anim_7fbd:
	defb 000h,000h,006h	; 7fbd

; ----------------------------------------------------------------------
; DATOS anim_7fc0: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anima_7fc0
;   0x7fc0..0x7fc3  (3 bytes)
DATA_anim_7fc0:
	defb 000h,000h,004h	; 7fc0

; ----------------------------------------------------------------------
; DATOS anim_7fc3: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anima_7fc3
;   0x7fc3..0x7fc6  (3 bytes)
DATA_anim_7fc3:
	defb 000h,000h,002h	; 7fc3

; ----------------------------------------------------------------------
; DATOS anim_7fc6: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anima_7fc6
;   0x7fc6..0x7fc9  (3 bytes)
DATA_anim_7fc6:
	defb 000h,000h,002h	; 7fc6

; ----------------------------------------------------------------------
; DATOS anim_7fc9: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anima_7fc9
;   0x7fc9..0x7fcc  (3 bytes)
DATA_anim_7fc9:
	defb 000h,000h,002h	; 7fc9

; ----------------------------------------------------------------------
; DATOS anim_7fcc: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa animacion_7fcc
;   0x7fcc..0x7fcf  (3 bytes)
DATA_anim_7fcc:
	defb 002h,000h,001h	; 7fcc

; ----------------------------------------------------------------------
; DATOS anim_7fcf: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_y_pasa_7fcf
;   0x7fcf..0x7fd4  (5 bytes)
DATA_anim_7fcf:
	defb 001h,000h,004h,000h,004h	; 7fcf

; ----------------------------------------------------------------------
; DATOS anim_7fd4: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_y_vuelve_7fd4
;   0x7fd4..0x7fd9  (5 bytes)
DATA_anim_7fd4:
	defb 001h,005h,008h,005h,008h	; 7fd4

; ----------------------------------------------------------------------
; DATOS obj_7fd9: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   e_golpea_78ac
;   0x7fd9..0x7fdf  (6 bytes)
DATA_obj_7fd9:
	defb 00fh,0f8h,000h,000h,01ah,000h	; 7fd9

; ----------------------------------------------------------------------
; DATOS obj_7fdf: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   e_golpea_78ac
;   0x7fdf..0x7fe5  (6 bytes)
DATA_obj_7fdf:
	defb 00fh,00dh,000h,000h,01ah,000h	; 7fdf

; ----------------------------------------------------------------------
; DATOS anim_7fe5: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_avanza_3_7fe5
;   0x7fe5..0x7fea  (5 bytes)
DATA_anim_7fe5:
	defb 000h,000h,001h,009h,00ah	; 7fe5

; ----------------------------------------------------------------------
; DATOS anim_7fea: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_cuenta_7fea
;   0x7fea..0x7fef  (5 bytes)
DATA_anim_7fea:
	defb 000h,002h,008h,00bh,011h	; 7fea

; ----------------------------------------------------------------------
; DATOS pasos_sube: Los pasos (dy, dx) del objeto que sube en tres saltos
;   (0x5535)
;   0x7fef..0x7ff5  (6 bytes)
DATA_pasos_sube:
	defb 000h,000h,0f4h,005h,00ch,005h	; 7fef

; ----------------------------------------------------------------------
; DATOS obj_7ff5: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   cursor, visor_llega
;   0x7ff5..0x7ffb  (6 bytes)
DATA_obj_7ff5:
	defb 000h,000h,000h,000h,01bh,000h	; 7ff5

; ----------------------------------------------------------------------
; DATOS obj_7ffb: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   sube_tres
;   0x7ffb..0x8001  (6 bytes)
DATA_obj_7ffb:
	defb 003h,002h,000h,000h,014h,000h	; 7ffb

; ----------------------------------------------------------------------
; DATOS anim_8001: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_salta_hacia_8001, e_salto_y_cero_8001,
;   e_salto_y_cero_8001_78f3
;   0x8001..0x800c  (11 bytes)
DATA_anim_8001:
	defb 000h,000h,003h,004h,007h,008h,008h,009h,009h,004h,001h	; 8001  ...........

; ----------------------------------------------------------------------
; DATOS anim_800c: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_solo_anima_800c, salta_o_tira
;   0x800c..0x8011  (5 bytes)
DATA_anim_800c:
	defb 000h,000h,000h,004h,004h	; 800c

; ----------------------------------------------------------------------
; DATOS obj_8011: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   salta_o_tira
;   0x8011..0x8017  (6 bytes)
DATA_obj_8011:
	defb 00fh,007h,000h,004h,01dh,000h	; 8011

; ----------------------------------------------------------------------
; DATOS obj_8017: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   salta_o_tira
;   0x8017..0x801d  (6 bytes)
DATA_obj_8017:
	defb 00fh,0feh,000h,0fch,01dh,001h	; 8017

; ----------------------------------------------------------------------
; DATOS anim_801d: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa corre_y_gira, e_anima_y_pasa_801d,
;   e_tira_si_cerca_801d
;   0x801d..0x8031  (20 bytes)
DATA_anim_801d:
	defb 000h,000h,001h,002h,003h,002h,002h,00ah,003h,001h,004h,002h,0ffh,008h,0fdh,0ffh	; 801d  ................
	defb 007h,0feh,001h,0ffh	; 802d

; ----------------------------------------------------------------------
; DATOS anim_8031: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_vuela_cuenta_8031
;   0x8031..0x8038  (7 bytes)
DATA_anim_8031:
	defb 000h,000h,001h,002h,003h,0feh,003h	; 8031

; ----------------------------------------------------------------------
; DATOS obj_8038: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   tira_si_cerca
;   0x8038..0x803e  (6 bytes)
DATA_obj_8038:
	defb 014h,005h,000h,004h,022h,000h	; 8038

; ----------------------------------------------------------------------
; DATOS obj_803e: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   tira_si_cerca
;   0x803e..0x8044  (6 bytes)
DATA_obj_803e:
	defb 014h,0feh,000h,0fch,022h,000h	; 803e

; ----------------------------------------------------------------------
; DATOS anim_8044: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa rebota_1f
;   0x8044..0x8049  (5 bytes)
DATA_anim_8044:
	defb 000h,000h,001h,002h,003h	; 8044

; ----------------------------------------------------------------------
; DATOS obj_8049: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   corre_y_gira
;   0x8049..0x804f  (6 bytes)
DATA_obj_8049:
	defb 008h,001h,000h,000h,020h,000h	; 8049

; ----------------------------------------------------------------------
; DATOS anim_804f: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anda_804f
;   0x804f..0x805a  (11 bytes)
DATA_anim_804f:
	defb 001h,000h,001h,000h,001h,000h,002h,004h,000h,002h,0ffh	; 804f  ...........

; ----------------------------------------------------------------------
; DATOS anim_805a: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_y_pasa_805a
;   0x805a..0x805f  (5 bytes)
DATA_anim_805a:
	defb 002h,002h,002h,003h,003h	; 805a

; ----------------------------------------------------------------------
; DATOS obj_805f: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   e_tira_lado_791e
;   0x805f..0x8065  (6 bytes)
DATA_obj_805f:
	defb 000h,003h,002h,002h,021h,000h	; 805f

; ----------------------------------------------------------------------
; DATOS obj_8065: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   e_tira_lado_791e
;   0x8065..0x806b  (6 bytes)
DATA_obj_8065:
	defb 000h,0fdh,002h,0feh,021h,000h	; 8065

; ----------------------------------------------------------------------
; DATOS anim_806b: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa avanza_2
;   0x806b..0x8070  (5 bytes)
DATA_anim_806b:
	defb 000h,000h,002h,004h,006h	; 806b

; ----------------------------------------------------------------------
; DATOS anim_8070: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_sube_baja_8070
;   0x8070..0x8075  (5 bytes)
DATA_anim_8070:
	defb 000h,002h,003h,006h,007h	; 8070

; ----------------------------------------------------------------------
; DATOS obj_8075: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   lanzador_azar
;   0x8075..0x807b  (6 bytes)
DATA_obj_8075:
	defb 0f8h,000h,0feh,000h,024h,000h	; 8075

; ----------------------------------------------------------------------
; DATOS anim_807b: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa acecha
;   0x807b..0x808c  (17 bytes)
DATA_anim_807b:
	defb 000h,000h,001h,000h,001h,000h,000h,008h,0feh,000h,004h,0feh,0feh,004h,0feh,002h	; 807b  ................
	defb 0ffh	; 808b

; ----------------------------------------------------------------------
; DATOS anim_808c: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_choca_y_gira_808c, e_gira_si_choca_808c
;   0x808c..0x8093  (7 bytes)
DATA_anim_808c:
	defb 000h,002h,002h,003h,003h,000h,003h	; 808c

; ----------------------------------------------------------------------
; DATOS anim_8093: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_atrapa_8093, e_baja_5_8093, e_sube_5_8093
;   0x8093..0x8098  (5 bytes)
DATA_anim_8093:
	defb 001h,000h,001h,010h,000h	; 8093

; ----------------------------------------------------------------------
; DATOS anim_8098: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa tira_cada_10
;   0x8098..0x809d  (5 bytes)
DATA_anim_8098:
	defb 001h,000h,001h,002h,003h	; 8098

; ----------------------------------------------------------------------
; DATOS obj_809d: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   tira_cada_10
;   0x809d..0x80a3  (6 bytes)
DATA_obj_809d:
	defb 000h,002h,000h,000h,029h,000h	; 809d

; ----------------------------------------------------------------------
; DATOS anim_80a3: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anda_80a3, e_sube_y_cambia_80a3
;   0x80a3..0x80ae  (11 bytes)
DATA_anim_80a3:
	defb 000h,000h,000h,000h,000h,000h,000h,004h,0fch,002h,0ffh	; 80a3  ...........

; ----------------------------------------------------------------------
; DATOS anim_80ae: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_suelta_80b8_80ae
;   0x80ae..0x80b3  (5 bytes)
DATA_anim_80ae:
	defb 001h,000h,003h,007h,00ah	; 80ae

; ----------------------------------------------------------------------
; DATOS anim_80b3: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anima_y_esconde_80b3
;   0x80b3..0x80b8  (5 bytes)
DATA_anim_80b3:
	defb 001h,004h,006h,00bh,00dh	; 80b3

; ----------------------------------------------------------------------
; DATOS obj_80b8: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   anima_suelta_80b8
;   0x80b8..0x80be  (6 bytes)
DATA_obj_80b8:
	defb 0f0h,002h,0fah,000h,02bh,000h	; 80b8

; ----------------------------------------------------------------------
; DATOS obj_80be: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   suelta_80be
;   0x80be..0x80c4  (6 bytes)
DATA_obj_80be:
	defb 000h,000h,000h,000h,02dh,000h	; 80be

; ----------------------------------------------------------------------
; DATOS anim_80c4: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anda_80c4
;   0x80c4..0x80d2  (14 bytes)
DATA_anim_80c4:
	defb 000h,000h,001h,000h,001h,000h,000h,001h,0fch,001h,001h,0fch,0ffh,0ffh	; 80c4  ..............

; ----------------------------------------------------------------------
; DATOS obj_80d2: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   suelta_80d2
;   0x80d2..0x80d8  (6 bytes)
DATA_obj_80d2:
	defb 000h,000h,000h,000h,02fh,000h	; 80d2

; ----------------------------------------------------------------------
; DATOS anim_80d8: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa anda_80d8
;   0x80d8..0x80e6  (14 bytes)
DATA_anim_80d8:
	defb 000h,002h,002h,006h,006h,000h,000h,00ch,0fch,001h,003h,004h,001h,0ffh	; 80d8  ..............

; ----------------------------------------------------------------------
; DATOS anim_80e6: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_salto_y_cero_80e6
;   0x80e6..0x80f1  (11 bytes)
DATA_anim_80e6:
	defb 000h,002h,002h,006h,006h,003h,003h,007h,007h,004h,002h	; 80e6  ...........

; ----------------------------------------------------------------------
; DATOS anim_80f1: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_se_gira_al_jugador_80f1
;   0x80f1..0x80f6  (5 bytes)
DATA_anim_80f1:
	defb 005h,000h,001h,004h,005h	; 80f1

; ----------------------------------------------------------------------
; DATOS objetos_pres: Los 8 objetos de la presentacion (6 bytes, como los que
;   se sueltan)
;   0x80f6..0x8126  (48 bytes)
DATA_objetos_pres:
	defb 038h,018h,006h,003h,032h,000h,038h,018h,006h,0fdh,032h,000h,038h,018h,0fah,003h	; 80f6  8...2.8...2.8...
	defb 032h,000h,038h,018h,0fah,0fdh,032h,000h,038h,018h,0fah,000h,032h,000h,038h,018h	; 8106  2.8...2.8...2.8.
	defb 006h,000h,032h,000h,038h,018h,000h,0fdh,032h,000h,038h,018h,000h,003h,032h,000h	; 8116  ..2.8...2.8...2.

; ----------------------------------------------------------------------
; DATOS obj_8126: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   tira_cada_20
;   0x8126..0x812c  (6 bytes)
DATA_obj_8126:
	defb 008h,002h,004h,000h,03bh,000h	; 8126

; ----------------------------------------------------------------------
; DATOS anim_812c: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa rebota_al_azar
;   0x812c..0x8131  (5 bytes)
DATA_anim_812c:
	defb 000h,000h,001h,000h,001h	; 812c

; ----------------------------------------------------------------------
; DATOS obj_8131: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   anda_y_tira
;   0x8131..0x8137  (6 bytes)
DATA_obj_8131:
	defb 000h,005h,000h,002h,037h,000h	; 8131

; ----------------------------------------------------------------------
; DATOS anim_8137: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_estalla_8137
;   0x8137..0x813a  (3 bytes)
DATA_anim_8137:
	defb 000h,001h,003h	; 8137

; ----------------------------------------------------------------------
; DATOS obj_813a: Objeto que se suelta (dy, dx, vy, vx, tipo y dibujo): la usa
;   estalla
;   0x813a..0x8140  (6 bytes)
DATA_obj_813a:
	defb 000h,000h,000h,000h,038h,000h	; 813a

; ----------------------------------------------------------------------
; DATOS trozos_vel: Las velocidades (dy, dx) de los 4 trozos de lo que estalla
;   (0x51AE)
;   0x8140..0x8148  (8 bytes)
DATA_trozos_vel:
	defb 004h,002h,004h,0feh,0fch,002h,0fch,0feh	; 8140  ........

; ----------------------------------------------------------------------
; DATOS anim_8148: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_borra_81c4
;   0x8148..0x8156  (14 bytes)
DATA_anim_8148:
	defb 000h,000h,001h,000h,001h,000h,000h,004h,0feh,000h,004h,002h,000h,0ffh	; 8148  ..............

; ----------------------------------------------------------------------
; DATOS anim_8156: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_suelta_8156
;   0x8156..0x8164  (14 bytes)
DATA_anim_8156:
	defb 000h,000h,001h,002h,003h,002h,002h,008h,0feh,003h,008h,002h,003h,0ffh	; 8156  ..............

; ----------------------------------------------------------------------
; DATOS anim_8164: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_sube_y_baja_8164
;   0x8164..0x8169  (5 bytes)
DATA_anim_8164:
	defb 000h,000h,001h,002h,003h	; 8164

; ----------------------------------------------------------------------
; DATOS anim_8169: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_suelta_3_8169
;   0x8169..0x8177  (14 bytes)
DATA_anim_8169:
	defb 001h,000h,003h,004h,007h,000h,002h,008h,0fdh,003h,008h,003h,003h,0ffh	; 8169  ..............

; ----------------------------------------------------------------------
; DATOS anim_8177: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_borra_8177
;   0x8177..0x8182  (11 bytes)
DATA_anim_8177:
	defb 000h,000h,001h,002h,003h,000h,002h,064h,000h,003h,0ffh	; 8177  .......d...

; ----------------------------------------------------------------------
; DATOS anim_8182: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_sigue_8182, e_sube_y_baja_8182
;   0x8182..0x8196  (20 bytes)
DATA_anim_8182:
	defb 000h,000h,001h,002h,003h,002h,003h,00ah,0feh,003h,005h,0feh,0fdh,005h,003h,0fdh	; 8182  ................
	defb 005h,003h,003h,0ffh	; 8192

; ----------------------------------------------------------------------
; DATOS anim_8196: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_sigue_8196, e_vuela_y_borra_8196
;   0x8196..0x81a4  (14 bytes)
DATA_anim_8196:
	defb 000h,000h,001h,002h,003h,002h,002h,00ah,0fdh,002h,008h,000h,000h,0ffh	; 8196  ..............

; ----------------------------------------------------------------------
; DATOS anim_81a4: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_sigue_81a4, e_vuela_hacia_81a4
;   0x81a4..0x81af  (11 bytes)
DATA_anim_81a4:
	defb 000h,000h,001h,002h,003h,002h,002h,014h,0fch,000h,0ffh	; 81a4  ...........

; ----------------------------------------------------------------------
; DATOS anim_81af: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_vuela_y_tira_81af
;   0x81af..0x81b6  (7 bytes)
DATA_anim_81af:
	defb 000h,000h,001h,002h,003h,0feh,002h	; 81af

; ----------------------------------------------------------------------
; DATOS anim_81b6: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_tira_81b6
;   0x81b6..0x81c4  (14 bytes)
DATA_anim_81b6:
	defb 000h,000h,001h,002h,003h,000h,000h,00ah,0fch,002h,00ah,004h,002h,0ffh	; 81b6  ..............

; ----------------------------------------------------------------------
; DATOS anim_81c4: Animacion (velocidad, dibujos por lado y tramos de
;   movimiento): la usa e_anda_y_borra_81c4
;   0x81c4..0x81d5  (17 bytes)
DATA_anim_81c4:
	defb 000h,000h,001h,002h,003h,000h,000h,008h,000h,003h,008h,002h,003h,008h,0feh,003h	; 81c4  ................
	defb 0ffh	; 81d4

; ----------------------------------------------------------------------
; DATOS grupos: Los 9 grupos de objetos que sueltan los generadores (10 bytes:
;   cuantos, separacion, fichas, objeto)
;   0x81d5..0x822f  (90 bytes)
DATA_grupos:
	defb 001h,000h,07dh,0aah,000h,000h,000h,000h,006h,000h	; 81d5  ..}.......
	defb 001h,000h,08dh,0aah,004h,004h,000h,000h,009h,000h	; 81df  ..........
	defb 001h,000h,09dh,0aah,000h,000h,000h,000h,007h,000h	; 81e9  ..........
	defb 001h,000h,0adh,0aah,002h,0feh,000h,000h,00ah,000h	; 81f3  ..........
	defb 005h,002h,0bdh,0aah,0feh,001h,000h,000h,00eh,000h	; 81fd  ..........
	defb 003h,003h,0ddh,0aah,0feh,001h,000h,000h,00fh,000h	; 8207  ..........
	defb 002h,00ah,0bdh,0aah,000h,000h,000h,000h,03ah,000h	; 8211  ........:.
	defb 003h,005h,0ddh,0aah,000h,000h,000h,000h,036h,000h	; 821b  ........6.
	defb 001h,001h,07dh,0aah,000h,000h,000h,000h,03dh,000h	; 8225  ..}.....=.

; ----------------------------------------------------------------------
; DATOS teclas_charly: El truco: C, H, A, R, L, Y (mascara y fila)
;   0x822f..0x823c  (13 bytes)
DATA_teclas_charly:
	defb 006h,001h,003h,020h,003h,040h,002h,080h,004h,002h,004h,040h,005h	; 822f  ... .@.....@.

; ----------------------------------------------------------------------
; DATOS teclas_egos: El truco: E, G, O, S (mascara y fila)
;   0x823c..0x8245  (9 bytes)
DATA_teclas_egos:
	defb 004h,004h,003h,010h,003h,010h,004h,001h,005h	; 823c  .........

; ----------------------------------------------------------------------
; DATOS columnas_choque: Los bloques de choque de cada tramo de 128 puntos del
;   nivel: 16 palabras
;   0x8245..0x8265  (32 bytes)
DATA_columnas_choque:
	defw 08265h,0826eh,08275h,08280h,0828dh,0829ch,082b3h,082cah	; 8245
	defw 082e1h,082f6h,082ffh,0830ch,08317h,08320h,08331h,08340h	; 8255

; ----------------------------------------------------------------------
; DATOS choque_8265: Los 4 bloques de choque del tramo (palabras)
;   0x8265..0x826e  (9 bytes)
DATA_choque_8265:
	defb 004h,051h,083h,058h,083h,0b3h,083h,01fh,085h	; 8265  .Q.X.....

; ----------------------------------------------------------------------
; DATOS choque_826e: Los 3 bloques de choque del tramo (palabras)
;   0x826e..0x8275  (7 bytes)
DATA_choque_826e:
	defb 003h,051h,083h,058h,083h,026h,085h	; 826e

; ----------------------------------------------------------------------
; DATOS choque_8275: Los 5 bloques de choque del tramo (palabras)
;   0x8275..0x8280  (11 bytes)
DATA_choque_8275:
	defb 005h,051h,083h,058h,083h,0bah,083h,0ddh,083h,0e4h,083h	; 8275  .Q.X.......

; ----------------------------------------------------------------------
; DATOS choque_8280: Los 6 bloques de choque del tramo (palabras)
;   0x8280..0x828d  (13 bytes)
DATA_choque_8280:
	defb 006h,051h,083h,058h,083h,0c1h,083h,0c8h,083h,0cfh,083h,0d6h,083h	; 8280  .Q.X.........

; ----------------------------------------------------------------------
; DATOS choque_828d: Los 7 bloques de choque del tramo (palabras)
;   0x828d..0x829c  (15 bytes)
DATA_choque_828d:
	defb 007h,051h,083h,058h,083h,0ebh,083h,0f2h,083h,000h,084h,007h,084h,02dh,085h	; 828d  .Q.X.........-.

; ----------------------------------------------------------------------
; DATOS choque_829c: Los 11 bloques de choque del tramo (palabras)
;   0x829c..0x82b3  (23 bytes)
DATA_choque_829c:
	defb 00bh,051h,083h,05fh,083h,066h,083h,0f9h,083h,007h,084h,00eh,084h,015h,084h,01ch	; 829c  .Q._.f..........
	defb 084h,02dh,085h,034h,085h,03bh,085h	; 82ac

; ----------------------------------------------------------------------
; DATOS choque_82b3: Los 11 bloques de choque del tramo (palabras)
;   0x82b3..0x82ca  (23 bytes)
DATA_choque_82b3:
	defb 00bh,051h,083h,06dh,083h,023h,084h,02ah,084h,031h,084h,038h,084h,03fh,084h,046h	; 82b3  .Q.m.#.*.1.8.?.F
	defb 084h,04dh,084h,054h,084h,03bh,085h	; 82c3

; ----------------------------------------------------------------------
; DATOS choque_82ca: Los 11 bloques de choque del tramo (palabras)
;   0x82ca..0x82e1  (23 bytes)
DATA_choque_82ca:
	defb 00bh,051h,083h,06dh,083h,054h,084h,05bh,084h,062h,084h,069h,084h,070h,084h,042h	; 82ca  .Q.m.T.[.b.i.p.B
	defb 085h,049h,085h,050h,085h,057h,085h	; 82da

; ----------------------------------------------------------------------
; DATOS choque_82e1: Los 10 bloques de choque del tramo (palabras)
;   0x82e1..0x82f6  (21 bytes)
DATA_choque_82e1:
	defb 00ah,051h,083h,074h,083h,077h,084h,07eh,084h,085h,084h,08ch,084h,093h,084h,09ah	; 82e1  .Q.t.w.~........
	defb 084h,0a1h,084h,042h,085h	; 82f1

; ----------------------------------------------------------------------
; DATOS choque_82f6: Los 4 bloques de choque del tramo (palabras)
;   0x82f6..0x82ff  (9 bytes)
DATA_choque_82f6:
	defb 004h,051h,083h,074h,083h,07bh,083h,05eh,085h	; 82f6  .Q.t.{.^.

; ----------------------------------------------------------------------
; DATOS choque_82ff: Los 6 bloques de choque del tramo (palabras)
;   0x82ff..0x830c  (13 bytes)
DATA_choque_82ff:
	defb 006h,051h,083h,07bh,083h,082h,083h,089h,083h,090h,083h,0a8h,084h	; 82ff  .Q.{.........

; ----------------------------------------------------------------------
; DATOS choque_830c: Los 5 bloques de choque del tramo (palabras)
;   0x830c..0x8317  (11 bytes)
DATA_choque_830c:
	defb 005h,051h,083h,090h,083h,0afh,084h,0b6h,084h,0bdh,084h	; 830c  .Q.........

; ----------------------------------------------------------------------
; DATOS choque_8317: Los 4 bloques de choque del tramo (palabras)
;   0x8317..0x8320  (9 bytes)
DATA_choque_8317:
	defb 004h,051h,083h,090h,083h,097h,083h,0c4h,084h	; 8317  .Q.......

; ----------------------------------------------------------------------
; DATOS choque_8320: Los 8 bloques de choque del tramo (palabras)
;   0x8320..0x8331  (17 bytes)
DATA_choque_8320:
	defb 008h,051h,083h,09eh,083h,0a5h,083h,0ach,083h,0cbh,084h,0d2h,084h,0d9h,084h,0e0h	; 8320  .Q..............
	defb 084h	; 8330

; ----------------------------------------------------------------------
; DATOS choque_8331: Los 7 bloques de choque del tramo (palabras)
;   0x8331..0x8340  (15 bytes)
DATA_choque_8331:
	defb 007h,051h,083h,0ach,083h,0e7h,084h,0eeh,084h,0f5h,084h,0fch,084h,003h,085h	; 8331  .Q.............

; ----------------------------------------------------------------------
; DATOS choque_8340: Los 8 bloques de choque del tramo (palabras)
;   0x8340..0x8351  (17 bytes)
DATA_choque_8340:
	defb 008h,051h,083h,0ach,083h,0fch,084h,003h,085h,00ah,085h,011h,085h,018h,085h,065h	; 8340  .Q.............e
	defb 085h	; 8350

; ----------------------------------------------------------------------
; DATOS bloques_choque: Los 77 bloques de choque: X izquierda y derecha (16
;   bits), Y de arriba y de abajo, y su clase (0x40 suelo, 0x80 techo,
;   0x10/0x20 lados; bits 0-3: 1 mortal)
;   0x8351..0x856c  (539 bytes)
DATA_bloques_choque:
	defw 00000h,00800h	; 8351
	defb 000h,004h,070h	; 8355
	defb 000h,000h,044h	; 8358
	defb 002h,070h,080h	; 835b
	defb 090h,093h,002h	; 835e
	defb 0a5h,002h,070h	; 8361
	defb 080h,080h,0deh	; 8364
	defb 002h,0eah,002h	; 8367
	defb 070h,080h,080h	; 836a
	defb 072h,003h,09dh	; 836d
	defb 003h,070h,080h	; 8370
	defb 080h,054h,004h	; 8373
	defb 0b2h,004h,070h	; 8376
	defb 080h,080h,0d2h	; 8379
	defb 004h,005h,005h	; 837c
	defb 070h,080h,080h	; 837f
	defb 01ah,005h,026h	; 8382
	defb 005h,070h,080h	; 8385
	defb 080h,03ah,005h	; 8388
	defb 046h,005h,070h	; 838b
	defb 080h,080h,055h	; 838e
	defb 005h,04ah,006h	; 8391
	defb 070h,080h,080h	; 8394
	defb 06ah,006h,076h	; 8397
	defb 006h,070h,080h	; 839a
	defb 080h,08eh,006h	; 839d
	defb 099h,006h,070h	; 83a0
	defb 080h,080h,0c2h	; 83a3
	defb 006h,0ceh,006h	; 83a6
	defb 070h,080h,080h	; 83a9
	defb 0e1h,006h,000h	; 83ac
	defb 008h,070h,080h	; 83af
	defb 080h,054h,000h	; 83b2
	defb 05ah,000h,05dh	; 83b5
	defb 076h,080h,002h	; 83b8
	defb 001h,042h,001h	; 83bb
	defb 055h,077h,080h	; 83be
	defb 08ch,001h,092h	; 83c1
	defb 001h,05ch,077h	; 83c4
	defb 080h,09eh,001h	; 83c7
	defb 0bah,001h,045h	; 83ca
	defb 07ah,080h,0e7h	; 83cd
	defb 001h,0eeh,001h	; 83d0
	defb 044h,077h,080h	; 83d3
	defb 0dah,001h,0e0h	; 83d6
	defb 001h,045h,076h	; 83d9
	defb 080h,056h,001h	; 83dc
	defb 06ah,001h,035h	; 83df
	defb 079h,080h,069h	; 83e2
	defb 001h,07ah,001h	; 83e5
	defb 055h,079h,080h	; 83e8
	defb 012h,002h,02ah	; 83eb
	defb 002h,036h,079h	; 83ee
	defb 080h,054h,002h	; 83f1
	defb 058h,002h,065h	; 83f4
	defb 079h,080h,084h	; 83f7
	defb 002h,094h,002h	; 83fa
	defb 034h,03ch,000h	; 83fd
	defb 068h,002h,078h	; 8400
	defb 002h,034h,03ch	; 8403
	defb 000h,07ch,002h	; 8406
	defb 080h,002h,065h	; 8409
	defb 079h,080h,0c4h	; 840c
	defb 002h,0c8h,002h	; 840f
	defb 065h,079h,080h	; 8412
	defb 0b8h,002h,0dch	; 8415
	defb 002h,043h,04bh	; 8418
	defb 000h,0f4h,002h	; 841b
	defb 0f9h,002h,044h	; 841e
	defb 04ch,000h,014h	; 8421
	defb 003h,019h,003h	; 8424
	defb 044h,04bh,000h	; 8427
	defb 004h,003h,008h	; 842a
	defb 003h,065h,078h	; 842d
	defb 080h,030h,003h	; 8430
	defb 034h,003h,065h	; 8433
	defb 079h,080h,02ch	; 8436
	defb 003h,037h,003h	; 8439
	defb 033h,03bh,000h	; 843c
	defb 038h,003h,042h	; 843f
	defb 003h,044h,04ch	; 8442
	defb 000h,044h,003h	; 8445
	defb 04fh,003h,054h	; 8448
	defb 05ch,000h,064h	; 844b
	defb 003h,069h,003h	; 844e
	defb 034h,03ch,000h	; 8451
	defb 082h,003h,08eh	; 8454
	defb 003h,046h,07bh	; 8457
	defb 080h,0b6h,003h	; 845a
	defb 0c2h,003h,035h	; 845d
	defb 07ch,080h,0d4h	; 8460
	defb 003h,0d8h,003h	; 8463
	defb 064h,079h,080h	; 8466
	defb 0eeh,003h,0fah	; 8469
	defb 003h,036h,080h	; 846c
	defb 080h,0d4h,003h	; 846f
	defb 0d9h,003h,033h	; 8472
	defb 03bh,000h,008h	; 8475
	defb 004h,00ch,004h	; 8478
	defb 064h,079h,080h	; 847b
	defb 018h,004h,01ch	; 847e
	defb 004h,065h,077h	; 8481
	defb 080h,030h,004h	; 8484
	defb 034h,004h,065h	; 8487
	defb 078h,080h,024h	; 848a
	defb 004h,02fh,004h	; 848d
	defb 034h,03bh,000h	; 8490
	defb 040h,004h,044h	; 8493
	defb 004h,064h,079h	; 8496
	defb 080h,056h,004h	; 8499
	defb 062h,004h,056h	; 849c
	defb 07ah,080h,06eh	; 849f
	defb 004h,07ah,004h	; 84a2
	defb 055h,078h,080h	; 84a5
	defb 06bh,005h,072h	; 84a8
	defb 005h,059h,07ch	; 84ab
	defb 080h,0a0h,005h	; 84ae
	defb 0aah,005h,057h	; 84b1
	defb 079h,080h,0bfh	; 84b4
	defb 005h,0c6h,005h	; 84b7
	defb 058h,079h,080h	; 84ba
	defb 0ech,005h,0f6h	; 84bd
	defb 005h,056h,078h	; 84c0
	defb 080h,052h,006h	; 84c3
	defb 066h,006h,030h	; 84c6
	defb 03eh,000h,086h	; 84c9
	defb 006h,09eh,006h	; 84cc
	defb 030h,03eh,000h	; 84cf
	defb 0a6h,006h,0b6h	; 84d2
	defb 006h,070h,07eh	; 84d5
	defb 000h,0b6h,006h	; 84d8
	defb 0c9h,006h,040h	; 84db
	defb 04eh,000h,0d6h	; 84de
	defb 006h,0e5h,006h	; 84e1
	defb 031h,03eh,000h	; 84e4
	defb 008h,007h,012h	; 84e7
	defb 007h,056h,077h	; 84ea
	defb 080h,02ah,007h	; 84ed
	defb 036h,007h,036h	; 84f0
	defb 078h,080h,04ah	; 84f3
	defb 007h,056h,007h	; 84f6
	defb 046h,077h,080h	; 84f9
	defb 07ah,007h,08ah	; 84fc
	defb 007h,030h,03dh	; 84ff
	defb 000h,07fh,007h	; 8502
	defb 086h,007h,058h	; 8505
	defb 078h,080h,09ah	; 8508
	defb 007h,0aah,007h	; 850b
	defb 035h,079h,080h	; 850e
	defb 0c6h,007h,0d6h	; 8511
	defb 007h,031h,03dh	; 8514
	defb 000h,0ebh,007h	; 8517
	defb 0f2h,007h,05ah	; 851a
	defb 079h,080h,000h	; 851d
	defb 000h,004h,000h	; 8520
	defb 000h,081h,0c0h	; 8523
	defb 0aeh,000h,0c1h	; 8526
	defb 000h,033h,07ch	; 8529
	defb 080h,044h,002h	; 852c
	defb 093h,002h,073h	; 852f
	defb 080h,081h,0a5h	; 8532
	defb 002h,0deh,002h	; 8535
	defb 073h,080h,081h	; 8538
	defb 0eah,002h,072h	; 853b
	defb 003h,074h,080h	; 853e
	defb 081h,09dh,003h	; 8541
	defb 054h,004h,074h	; 8544
	defb 080h,081h,0adh	; 8547
	defb 003h,0aeh,003h	; 854a
	defb 071h,072h,000h	; 854d
	defb 0b3h,003h,0c6h	; 8550
	defb 003h,070h,080h	; 8553
	defb 080h,0ebh,003h	; 8556
	defb 0fdh,003h,070h	; 8559
	defb 080h,080h,094h	; 855c
	defb 004h,09ah,004h	; 855f
	defb 05ch,077h,080h	; 8562
	defb 0f8h,007h,000h	; 8565
	defb 008h,000h,080h	; 8568
	defb 0c0h	; 856b

; ----------------------------------------------------------------------
; DATOS caracteres: Los 256 caracteres del fondo (8 bytes cada uno); el 0 es
;   el blanco
;   0x856c..0x8d6d  (2049 bytes)
DATA_caracteres:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 856c  ........
	defb 0c6h,0bah,015h,0c2h,03ah,075h,02bh,0c3h	; 8574  ....:u+.
	defb 01ch,0e9h,046h,0bbh,035h,0c8h,0e6h,0afh	; 857c  ..F.5...
	defb 05dh,0a2h,01fh,0bfh,03eh,0d4h,0e1h,093h	; 8584  ]...>...
	defb 00fh,0eeh,075h,052h,019h,0ebh,0f1h,0d6h	; 858c  ..uR....
	defb 07ah,0fdh,0f4h,0abh,057h,08fh,0ceh,0a5h	; 8594  z...W...
	defb 0afh,05dh,02ah,0d4h,0e3h,0cfh,0aeh,045h	; 859c  .]*....E
	defb 077h,0a4h,0dbh,04fh,027h,0e3h,0c1h,030h	; 85a4  w..O'..0
	defb 0d0h,0e1h,0c3h,000h,0c0h,0f0h,044h,0b8h	; 85ac  ......D.
	defb 0deh,021h,0deh,0bdh,03ah,000h,007h,00fh	; 85b4  .!..:...
	defb 07ch,068h,030h,000h,03ch,07eh,07ah,054h	; 85bc  |h0.<~zT
	defb 00fh,00eh,005h,000h,001h,003h,001h,000h	; 85c4  ........
	defb 005h,002h,082h,001h,0e3h,0b9h,034h,0cch	; 85cc  ......4.
	defb 000h,017h,07bh,0d0h,080h,0c0h,0a0h,05ch	; 85d4  ..{....\
	defb 0fbh,0eeh,040h,000h,000h,000h,000h,006h	; 85dc  ..@.....
	defb 000h,0b0h,06ah,01eh,005h,002h,00dh,036h	; 85e4  ..j....6
	defb 02bh,004h,000h,020h,001h,000h,005h,022h	; 85ec  +.. ..."
	defb 06fh,0b7h,0f5h,020h,000h,056h,0fbh,0feh	; 85f4  o.. .V..
	defb 078h,0ech,058h,0b4h,07eh,0fch,078h,0f4h	; 85fc  x.X.~.x.
	defb 005h,023h,045h,012h,045h,023h,005h,02bh	; 8604  .#E.E#.+
	defb 0efh,05fh,0beh,05dh,0beh,0ddh,0ebh,07dh	; 860c  ._.]...}
	defb 0fah,06eh,0f4h,0e8h,0dch,0eah,0dch,0bah	; 8614  .n......
	defb 0e0h,045h,00bh,01fh,06ch,030h,002h,0c6h	; 861c  .E..l0..
	defb 026h,079h,0e5h,09fh,03fh,05ch,038h,001h	; 8624  &y..?\8.
	defb 0cfh,0f7h,0ffh,0c0h,081h,01dh,03ah,034h	; 862c  ......:4
	defb 036h,0e3h,0fdh,0feh,016h,007h,082h,040h	; 8634  6......@
	defb 003h,0e0h,078h,0ech,016h,00ch,080h,021h	; 863c  ..x....!
	defb 000h,001h,007h,01bh,07ch,0d2h,0aeh,05fh	; 8644  ....|.._
	defb 01ch,0beh,07fh,075h,0a8h,053h,087h,077h	; 864c  ...u.S.w
	defb 00fh,0eah,075h,072h,029h,0d3h,0ech,0b6h	; 8654  ..ur)...
	defb 000h,0c0h,090h,0dch,03eh,04bh,075h,0fah	; 865c  ....>Ku.
	defb 014h,08ah,080h,0c0h,067h,05ah,02bh,019h	; 8664  ....gZ+.
	defb 0f7h,0eah,050h,000h,0c9h,0fbh,077h,0b3h	; 866c  ..P...w.
	defb 055h,0a3h,000h,048h,0d7h,0b7h,0bbh,091h	; 8674  U..H....
	defb 028h,051h,005h,02bh,0eeh,05eh,0dch,098h	; 867c  (Q.+.^..
	defb 01dh,016h,00bh,00eh,015h,02dh,03ah,015h	; 8684  .....-:.
	defb 058h,0bch,075h,0eah,0b3h,044h,0b5h,0bbh	; 868c  X.u..D..
	defb 03bh,081h,0cch,05eh,09ah,034h,099h,083h	; 8694  ;..^.4..
	defb 076h,096h,06ch,0f1h,0c3h,002h,009h,0bch	; 869c  v.l.....
	defb 0d2h,065h,083h,08eh,015h,02bh,05eh,02dh	; 86a4  .e...+^-
	defb 0f7h,063h,0a7h,0cbh,08fh,016h,02dh,05dh	; 86ac  .c....-]
	defb 0f3h,0e3h,091h,073h,0b2h,0cbh,0b3h,073h	; 86b4  ...s...s
	defb 015h,02dh,01ah,08fh,0c3h,040h,09bh,03dh	; 86bc  .-...@.=
	defb 0efh,0efh,01ch,0ebh,0f7h,027h,003h,0c0h	; 86c4  .....'..
	defb 08bh,0c6h,0e1h,0d0h,038h,0d4h,0aeh,076h	; 86cc  ....8..v
	defb 0deh,0ddh,0e3h,01dh,0eeh,0efh,0f0h,000h	; 86d4  ........
	defb 06fh,086h,0e5h,0d3h,0b1h,078h,0b4h,0aeh	; 86dc  o....x..
	defb 0cfh,0c7h,089h,0ceh,04dh,0d3h,0cdh,0ceh	; 86e4  ....M...
	defb 070h,0b0h,0c8h,0b8h,0b8h,070h,080h,0f0h	; 86ec  p....p..
	defb 003h,015h,028h,041h,090h,044h,0c8h,080h	; 86f4  ..(A.D..
	defb 0b0h,0d8h,0b4h,052h,062h,043h,001h,001h	; 86fc  ...RbC..
	defb 0a8h,040h,062h,038h,006h,029h,05eh,007h	; 8704  .@b8.)^.
	defb 003h,006h,00ch,034h,0e8h,05ch,062h,080h	; 870c  ...4.\b.
	defb 000h,000h,000h,000h,000h,0edh,0eeh,05dh	; 8714  .......]
	defb 0ddh,026h,018h,008h,000h,000h,000h,000h	; 871c  .&......
	defb 0e9h,071h,068h,0f1h,0d2h,0a7h,0cfh,01fh	; 8724  .qh.....
	defb 0e9h,071h,0e9h,053h,0f7h,0a7h,0cfh,0cfh	; 872c  .q.S....
	defb 0d5h,0f3h,0a5h,0c3h,053h,099h,03ch,05eh	; 8734  ....S.<^
	defb 02eh,035h,01eh,0cfh,0ach,0d3h,0beh,0ddh	; 873c  .5......
	defb 097h,09eh,01ch,01eh,01ch,01eh,01dh,09eh	; 8744  ........
	defb 03ch,03ah,03ch,058h,06ch,058h,034h,03ah	; 874c  <:<XlX4:
	defb 0aeh,05fh,0beh,06dh,05eh,02ch,016h,00ch	; 8754  ._.m^,..
	defb 0aeh,09dh,0bah,054h,039h,002h,005h,003h	; 875c  ...T9...
	defb 03ch,05ah,03ch,0f8h,074h,0e8h,0d0h,040h	; 8764  <Z<.t..@
	defb 087h,01bh,0fdh,000h,021h,0eeh,0cdh,093h	; 876c  ....!...
	defb 000h,080h,0e0h,07eh,02fh,015h,003h,000h	; 8774  ...~/...
	defb 000h,06eh,0bfh,095h,048h,030h,000h,000h	; 877c  .n..H0..
	defb 000h,001h,006h,01bh,00dh,02fh,053h,02bh	; 8784  ...../S+
	defb 000h,000h,030h,068h,078h,0bch,04ah,0adh	; 878c  ..0hx.J.
	defb 05ah,056h,02bh,017h,016h,009h,006h,001h	; 8794  ZV+.....
	defb 0afh,0deh,0bch,000h,0c3h,0f7h,0d3h,0a8h	; 879c  ........
	defb 0afh,0dfh,0efh,0d7h,000h,019h,0bdh,0bah	; 87a4  ........
	defb 0abh,057h,00bh,000h,0c0h,0eeh,08fh,076h	; 87ac  .W.....v
	defb 077h,00eh,084h,0c1h,0dbh,05fh,0cfh,067h	; 87b4  w...._.g
	defb 06eh,00ch,0c1h,0ebh,0cch,0cdh,04dh,09eh	; 87bc  n.....M.
	defb 0d7h,03ah,090h,004h,04eh,01ch,03ch,078h	; 87c4  .:..N.<x
	defb 07dh,038h,092h,046h,0ceh,0ceh,09eh,08ch	; 87cc  }8.F....
	defb 0e7h,073h,033h,093h,059h,04ch,021h,073h	; 87d4  .s3.YL!s
	defb 026h,026h,027h,033h,027h,033h,019h,084h	; 87dc  &&'3'3..
	defb 0e4h,0e6h,04fh,04fh,026h,040h,0b1h,0bdh	; 87e4  ..OO&@..
	defb 068h,064h,06eh,064h,070h,020h,084h,0fch	; 87ec  hdndp ..
	defb 079h,033h,013h,019h,00ch,006h,000h,000h	; 87f4  y3......
	defb 08ch,0a3h,027h,067h,076h,032h,038h,018h	; 87fc  ..'gv28.
	defb 039h,05dh,059h,029h,010h,000h,000h,000h	; 8804  9]Y)....
	defb 0f0h,0e4h,0c8h,098h,0b8h,090h,040h,000h	; 880c  ......@.
	defb 067h,032h,088h,099h,0b9h,099h,04ch,020h	; 8814  g2....L 
	defb 00dh,064h,046h,016h,0f6h,06ch,09ch,038h	; 881c  .dF..l.8
	defb 0d8h,0ffh,0bfh,08fh,0c6h,000h,000h,000h	; 8824  ........
	defb 0ffh,07bh,0e3h,0c7h,087h,000h,000h,000h	; 882c  .{......
	defb 0e3h,0dfh,0ffh,07fh,03fh,078h,000h,000h	; 8834  ....?x..
	defb 019h,0a3h,043h,065h,08eh,007h,077h,0bbh	; 883c  ..Ce..w.
	defb 080h,034h,048h,04bh,020h,01dh,022h,051h	; 8844  .4HK ."Q
	defb 012h,0a8h,091h,00eh,0d1h,028h,021h,056h	; 884c  .....(!V
	defb 010h,0c6h,009h,030h,048h,00ah,0c1h,031h	; 8854  ...0H..1
	defb 041h,040h,027h,018h,020h,048h,054h,088h	; 885c  A@'. HT.
	defb 008h,012h,015h,0c7h,028h,014h,010h,008h	; 8864  ....(...
	defb 00ah,004h,004h,002h,082h,044h,044h,088h	; 886c  .....DD.
	defb 000h,000h,003h,00fh,017h,02ch,039h,07bh	; 8874  .....,9{
	defb 001h,0e7h,073h,089h,072h,09ah,009h,0cbh	; 887c  ..s.r...
	defb 0e0h,0f1h,092h,04bh,0e3h,0e6h,0cch,0cdh	; 8884  ...K....
	defb 070h,0f8h,0c4h,09eh,06ch,0beh,07dh,0beh	; 888c  p...l.}.
	defb 00ch,01eh,016h,00ch,000h,011h,017h,00ch	; 8894  ........
	defb 0e9h,0eah,0c4h,0e9h,0c3h,015h,03bh,000h	; 889c  ......;.
	defb 065h,02ch,01dh,098h,0d4h,0dbh,087h,000h	; 88a4  e,......
	defb 07fh,0ffh,07eh,0fdh,0beh,058h,0a5h,000h	; 88ac  ..~..X..
	defb 00ch,082h,083h,0e0h,0c1h,090h,078h,0f6h	; 88b4  ......x.
	defb 000h,000h,040h,0a0h,060h,0e0h,060h,0a0h	; 88bc  ..@.`.`.
	defb 080h,060h,050h,028h,010h,005h,005h,003h	; 88c4  .`P(....
	defb 0deh,0bch,0e8h,0e0h,041h,0c0h,082h,004h	; 88cc  ....A...
	defb 041h,046h,08ah,094h,088h,020h,020h,040h	; 88d4  AF...  @
	defb 003h,033h,079h,089h,005h,033h,049h,006h	; 88dc  .3y..3I.
	defb 04ch,09eh,0b1h,060h,04ch,092h,0a0h,040h	; 88e4  L..`L..@
	defb 001h,000h,002h,000h,004h,000h,010h,040h	; 88ec  .......@
	defb 003h,01dh,07fh,039h,00ch,082h,068h,01dh	; 88f4  ...9..h.
	defb 0bbh,0f7h,0e3h,080h,010h,039h,099h,0cbh	; 88fc  .....9..
	defb 0eeh,098h,072h,0e4h,00ah,026h,0ach,0d8h	; 8904  ..r..&..
	defb 018h,034h,036h,06eh,06ah,06dh,06bh,0efh	; 890c  .46njmk.
	defb 001h,007h,00eh,018h,018h,031h,031h,030h	; 8914  .....110
	defb 00ch,01eh,027h,07bh,0bdh,0ddh,0dah,000h	; 891c  ..'{....
	defb 010h,008h,008h,008h,050h,0e0h,014h,02eh	; 8924  ....P...
	defb 023h,010h,000h,028h,05ch,03ch,05ch,028h	; 892c  #..(\<\(
	defb 02ch,06ch,030h,01eh,007h,013h,01ah,018h	; 8934  ,l0.....
	defb 00ch,08ch,08dh,059h,05bh,0a7h,05ah,0a5h	; 893c  ...Y[.Z.
	defb 01ch,02eh,05fh,03fh,05fh,02eh,014h,001h	; 8944  .._?_...
	defb 000h,000h,000h,003h,004h,00ah,010h,016h	; 894c  ........
	defb 000h,000h,0ffh,000h,0e7h,04ah,0a5h,07eh	; 8954  .....J.~
	defb 000h,000h,000h,0c0h,020h,0d0h,068h,0e8h	; 895c  .... .h.
	defb 003h,025h,003h,026h,00eh,023h,005h,021h	; 8964  .%.&.#.!
	defb 0e7h,09bh,02dh,05eh,05eh,02dh,09bh,0e7h	; 896c  ..-^^-..
	defb 0d4h,0a4h,0d4h,0f4h,0f4h,0d4h,0a4h,0d4h	; 8974  ........
	defb 002h,010h,000h,004h,001h,000h,000h,000h	; 897c  ........
	defb 07eh,0ceh,096h,00bh,000h,02fh,000h,000h	; 8984  ~..../..
	defb 0e8h,068h,0d0h,020h,0c0h,000h,000h,000h	; 898c  .h. ....
	defb 080h,030h,058h,00ch,024h,018h,002h,003h	; 8994  .0X.$...
	defb 001h,00ch,012h,026h,02ch,018h,060h,0c0h	; 899c  ...&,.`.
	defb 055h,00ah,048h,000h,008h,000h,000h,000h	; 89a4  U.H.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89ac  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89b4  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89bc  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89c4  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89cc  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 89d4  ........
	defb 018h,00ch,00ch,01ch,0c8h,060h,030h,058h	; 89dc  .....`0X
	defb 080h,080h,040h,0e0h,040h,010h,02ch,001h	; 89e4  ..@.@.,.
	defb 000h,000h,000h,000h,000h,000h,031h,06bh	; 89ec  ......1k
	defb 000h,018h,000h,008h,024h,004h,024h,018h	; 89f4  ....$.$.
	defb 0ach,075h,03ah,0dch,0ech,08ch,00ch,018h	; 89fc  .u:.....
	defb 01ch,0ebh,041h,03ch,07dh,01bh,0c3h,0e0h	; 8a04  ..A<}...
	defb 062h,09ch,0cbh,016h,0b8h,0d3h,0e7h,0efh	; 8a0c  b.......
	defb 08eh,03fh,05eh,060h,00fh,03fh,06fh,01bh	; 8a14  .?^`.?o.
	defb 003h,03ch,07eh,01eh,0c7h,0f3h,0f8h,0f0h	; 8a1c  .<~.....
	defb 0c5h,0e0h,087h,03fh,07fh,0dfh,0aeh,078h	; 8a24  ...?...x
	defb 0c7h,00fh,08bh,0c5h,0c0h,09ch,02eh,07eh	; 8a2c  .......~
	defb 018h,030h,06ch,06ah,067h,031h,030h,098h	; 8a34  .0ljg10.
	defb 000h,000h,007h,01bh,021h,040h,088h,092h	; 8a3c  ....!@..
	defb 000h,03fh,0ffh,0ffh,09fh,07fh,03fh,01fh	; 8a44  .?....?.
	defb 010h,004h,002h,000h,000h,002h,000h,001h	; 8a4c  ........
	defb 000h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8a54  ........
	defb 000h,000h,000h,0e0h,0f8h,0feh,0feh,0fch	; 8a5c  ........
	defb 019h,00ch,00ch,066h,0a6h,0c6h,08ch,00ch	; 8a64  ...f....
	defb 001h,000h,000h,001h,002h,004h,008h,010h	; 8a6c  ........
	defb 080h,040h,088h,002h,024h,040h,090h,040h	; 8a74  .@..$@.@
	defb 00fh,003h,00ch,016h,00dh,003h,001h,000h	; 8a7c  ........
	defb 0f3h,08fh,073h,0fdh,0ffh,0ffh,0ffh,0ffh	; 8a84  ..s.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8a8c  ........
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8a94  ........
	defb 000h,030h,070h,0f8h,078h,0b4h,0cch,0bch	; 8a9c  .0p.x...
	defb 022h,061h,018h,006h,003h,0c2h,0e4h,0c9h	; 8aa4  "a......
	defb 094h,028h,085h,042h,0a5h,052h,0a4h,040h	; 8aac  .(.B.R.@
	defb 000h,000h,000h,003h,001h,000h,001h,006h	; 8ab4  ........
	defb 03fh,01eh,065h,0bbh,0fdh,0fdh,07fh,0bfh	; 8abc  ?.e.....
	defb 0feh,0feh,0ech,0f0h,0f4h,0eeh,09eh,0fch	; 8ac4  ........
	defb 098h,004h,062h,0f2h,041h,03ch,07eh,03fh	; 8acc  ..b.A<~?
	defb 0d0h,0e9h,062h,059h,0ach,05fh,006h,080h	; 8ad4  ..bY._..
	defb 01bh,0f7h,05bh,037h,02eh,0d1h,00eh,000h	; 8adc  ..[7....
	defb 006h,01ch,008h,040h,020h,040h,040h,080h	; 8ae4  ...@ @@.
	defb 077h,032h,00ch,03fh,09fh,04fh,08fh,00fh	; 8aec  w2.?.O..
	defb 0e7h,017h,037h,0efh,0afh,0dfh,0d8h,0d0h	; 8af4  ..7.....
	defb 0fdh,0f8h,0f8h,0f0h,0e1h,043h,007h,013h	; 8afc  .....C..
	defb 000h,000h,000h,000h,001h,002h,002h,005h	; 8b04  ........
	defb 000h,000h,000h,000h,000h,0c1h,032h,00ch	; 8b0c  ......2.
	defb 000h,010h,028h,048h,084h,004h,022h,041h	; 8b14  ..(H.."A
	defb 000h,000h,000h,010h,028h,024h,041h,042h	; 8b1c  ....($AB
	defb 000h,000h,000h,000h,044h,0cah,0d2h,084h	; 8b24  ....D...
	defb 005h,00ah,00ah,015h,00ah,015h,02bh,017h	; 8b2c  ......+.
	defb 010h,082h,084h,040h,0a1h,052h,0afh,0d7h	; 8b34  ...@.R..
	defb 000h,004h,014h,054h,0fah,0eah,0f5h,0feh	; 8b3c  ...T....
	defb 087h,00bh,017h,03fh,05eh,0beh,0fch,0fch	; 8b44  ...?^...
	defb 084h,00ah,00ah,016h,02eh,05eh,0beh,07ch	; 8b4c  .....^.|
	defb 02bh,037h,01fh,04fh,02fh,052h,02dh,05dh	; 8b54  +7.O/R-]
	defb 098h,030h,037h,06eh,070h,03ch,00fh,043h	; 8b5c  .07np<.C
	defb 018h,018h,018h,00ch,00ch,03ah,0f7h,0c1h	; 8b64  .....:..
	defb 0fch,0fch,0fch,0fch,0fch,0f8h,0f8h,0f8h	; 8b6c  ........
	defb 02eh,05fh,02fh,017h,02fh,017h,08fh,0cbh	; 8b74  ._/./...
	defb 0f9h,0fah,0f0h,0f3h,0e7h,0e5h,0c2h,018h	; 8b7c  ........
	defb 0e5h,0c2h,011h,038h,07ch,078h,032h,007h	; 8b84  ...8|x2.
	defb 0deh,0afh,07fh,0dfh,037h,00fh,080h,0c0h	; 8b8c  ....7...
	defb 06fh,0afh,0dfh,0bfh,0bfh,07fh,0f8h,000h	; 8b94  o.......
	defb 0fch,0fdh,0feh,0fch,0f0h,081h,006h,020h	; 8b9c  ....... 
	defb 0d0h,006h,033h,039h,00ch,0cdh,07ch,03ah	; 8ba4  ..39..|:
	defb 018h,03ch,0cbh,0e7h,03ch,09ah,0e3h,031h	; 8bac  .<..<..1
	defb 06eh,0dbh,0b5h,06ch,0d8h,0fbh,062h,00ch	; 8bb4  n..l..b.
	defb 017h,032h,0a0h,0c6h,0c6h,07dh,0b8h,000h	; 8bbc  .2...}..
	defb 036h,033h,099h,018h,031h,067h,07eh,038h	; 8bc4  63..1g~8
	defb 02ch,06ch,04ch,05ah,062h,03eh,01ch,002h	; 8bcc  ,lLZb>..
	defb 0c0h,0d1h,0c3h,067h,07fh,03fh,09bh,005h	; 8bd4  ...g.?..
	defb 078h,0feh,0fdh,0feh,0fdh,0eah,0f4h,050h	; 8bdc  x......P
	defb 000h,000h,010h,00ch,03eh,0f3h,0c1h,004h	; 8be4  ....>...
	defb 003h,083h,0c3h,0e6h,0feh,0fch,0d8h,0a0h	; 8bec  ........
	defb 018h,018h,00ch,024h,073h,046h,00ch,018h	; 8bf4  ...$sF..
	defb 01eh,07fh,0bfh,07fh,0bfh,057h,02fh,00ah	; 8bfc  .....W/.
	defb 018h,018h,018h,00ch,006h,006h,003h,003h	; 8c04  ........
	defb 02eh,01fh,02fh,017h,00eh,015h,00dh,008h	; 8c0c  ../.....
	defb 000h,003h,005h,02fh,05eh,02dh,032h,00fh	; 8c14  .../^-2.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8c1c  ........
	defb 0e0h,0f8h,0f6h,0efh,0efh,0d3h,0ddh,0bfh	; 8c24  ........
	defb 000h,000h,000h,000h,080h,0c0h,0c0h,0e0h	; 8c2c  ........
	defb 0e0h,0d0h,0d0h,030h,0d8h,0e8h,0f0h,0fch	; 8c34  ...0....
	defb 000h,00fh,01fh,02fh,032h,05dh,03fh,05fh	; 8c3c  .../2]?_
	defb 000h,000h,0e0h,078h,0fch,07ch,0beh,0feh	; 8c44  ...x.|..
	defb 03bh,067h,05bh,03fh,02fh,01bh,005h,000h	; 8c4c  ;g[?/...
	defb 0feh,0feh,0feh,07ch,0bch,058h,0e0h,000h	; 8c54  ...|.X..
	defb 004h,00ah,011h,030h,038h,057h,02fh,05fh	; 8c5c  ...08W/_
	defb 000h,066h,0a9h,013h,083h,0c7h,0ebh,0efh	; 8c64  .f......
	defb 000h,000h,000h,000h,000h,001h,02ah,05fh	; 8c6c  ......*_
	defb 00ch,00ch,01ah,00bh,031h,0d8h,078h,0b0h	; 8c74  ....1.x.
	defb 08fh,072h,0fdh,06dh,09eh,09eh,06eh,03dh	; 8c7c  .r.m..n=
	defb 0d0h,0d0h,0e0h,060h,0e0h,0c0h,0c0h,080h	; 8c84  ...`....
	defb 080h,030h,079h,0cch,086h,006h,07ch,038h	; 8c8c  .0y...|8
	defb 098h,036h,013h,007h,07eh,0f0h,080h,018h	; 8c94  .6..~...
	defb 030h,030h,06ch,06ah,066h,062h,0c0h,0c0h	; 8c9c  00ljfb..
	defb 018h,018h,00ch,00ch,009h,007h,00ch,01ah	; 8ca4  ........
	defb 060h,060h,0c0h,0c0h,080h,000h,000h,000h	; 8cac  ``......
	defb 018h,00ch,00ch,007h,003h,000h,000h,000h	; 8cb4  ........
	defb 0fch,0f8h,0f8h,0f0h,0f0h,0e0h,0c0h,000h	; 8cbc  ........
	defb 037h,05bh,00bh,085h,005h,084h,002h,082h	; 8cc4  7[......
	defb 081h,0e7h,0b7h,00bh,063h,032h,095h,0dbh	; 8ccc  ....c2..
	defb 002h,042h,004h,02dh,019h,002h,000h,000h	; 8cd4  .B.-....
	defb 08ah,065h,0b7h,0ebh,0fbh,0fbh,0fdh,0fdh	; 8cdc  .e......
	defb 0feh,0deh,05ch,0b4h,028h,000h,000h,000h	; 8ce4  ..\.(...
	defb 001h,0cfh,0a3h,0d0h,066h,00ch,099h,0d9h	; 8cec  ....f...
	defb 028h,014h,02ah,09ch,05bh,0deh,0ffh,0ffh	; 8cf4  (.*.[...
	defb 0b3h,061h,06ch,066h,032h,005h,00bh,006h	; 8cfc  .alf2...
	defb 01bh,091h,0c0h,075h,018h,000h,000h,000h	; 8d04  ...u....
	defb 0dch,0a9h,043h,00eh,07ch,031h,000h,000h	; 8d0c  ..C.|1..
	defb 0cch,086h,036h,0e6h,046h,0ach,0c0h,060h	; 8d14  ..6.F..`
	defb 0dbh,0abh,0d6h,065h,08ah,000h,000h,000h	; 8d1c  ...e....
	defb 0f6h,08ch,060h,0f0h,062h,085h,0c5h,08dh	; 8d24  ..`.b...
	defb 064h,0eah,0d7h,0ceh,0d5h,0aeh,09eh,0ach	; 8d2c  d.......
	defb 037h,07bh,031h,006h,087h,0c3h,0d0h,0ech	; 8d34  7{1.....
	defb 040h,0f0h,0fch,07eh,0bah,064h,008h,010h	; 8d3c  @..~.d..
	defb 000h,002h,055h,0a2h,049h,024h,001h,002h	; 8d44  ..U.I$..
	defb 050h,020h,0a0h,040h,000h,080h,000h,000h	; 8d4c  P .@....
	defb 004h,002h,000h,001h,002h,000h,001h,000h	; 8d54  ........
	defb 00ch,012h,049h,090h,001h,051h,006h,018h	; 8d5c  ..I..Q..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8d64  ........
	defb 000h	; 8d6c

; ======================================================================
; CODIGO 0x8d6d..0x9168  (1019 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MOTOR DE OBJETOS =====
; ----------------------------------------------------------------------
objetos:		; El manejador de cada objeto en uso, de 0xA87D a la marca 0xFF
	ld ix,0a87dh		;8d6d   ; 0xA87D la ficha del jugador
L_8D71:
	ld a,(ix+000h)		;8d71   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	cp 0ffh		;8d74
	ret z			;8d76
	bit 7,a		;8d77
	jr z,L_8D8C		;8d79
	push ix		;8d7b
	call objeto		;8d7d   ; objeto: Un objeto: los que dependen de estar en pantalla, el manejador de cada
	pop ix		;8d80
	ld hl,0a7aah		;8d82   ; 0xA7AA = 0xFF (al reaparecer): se corta el cuadro
	bit 7,(hl)		;8d85
	jr z,L_8D8C		;8d87
	ld (hl),000h		;8d89
	ret			;8d8b
L_8D8C:
	ld de,00010h		;8d8c
	add ix,de		;8d8f   ; la ficha siguiente (16 bytes)
	jr L_8D71		;8d91
objeto:		; Un objeto: los que dependen de estar en pantalla, el manejador de cada cuadro y el de su estado
	call descriptor		;8d93   ; descriptor: IY = el descriptor del tipo del objeto IX
	cp 0ffh		;8d96   ; 0xFF en el descriptor: siempre activo
	jr z,L_8DA5		;8d98
	or a			;8d9a   ; marca distinta de 0: solo cerca de la pantalla
	jp nz,cerca_de_pantalla		;8d9b   ; cerca_de_pantalla: Si esta cerca de la pantalla, sigue; si no, se aparca
	bit 6,(ix+000h)		;8d9e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp nz,aparca_objeto		;8da2   ; aparca_objeto: Se aparca: si es de los que se aparcan, su entrada de 0xAB5E vuelve a
L_8DA5:
	inc iy		;8da5   ; el descriptor, detras de la marca
	ld a,(ix+00ah)		;8da7   ; ficha +0x0A el tipo
	push af			;8daa
	call cada_cuadro		;8dab   ; el manejador de cada cuadro
	pop af			;8dae
	cp (ix+00ah)		;8daf   ; si ha cambiado de tipo, nada mas
	ret nz			;8db2
	ld a,(ix+002h)		;8db3   ; ficha +0x02 el estado
	or a			;8db6
	jr nz,L_8DCB		;8db7
	push iy		;8db9   ; sin estado: el arranque
	ld l,(iy+002h)		;8dbb
	ld h,(iy+003h)		;8dbe
	call salta_hl		;8dc1   ; salta_hl: jp (hl)
	pop iy		;8dc4
	ld a,(ix+002h)		;8dc6   ; ficha +0x02 el estado
	or a			;8dc9
	ret z			;8dca
L_8DCB:
	dec a			;8dcb   ; el estado, desde 1
	ld e,(iy+004h)		;8dcc   ; la tabla de estados del tipo
	ld d,(iy+005h)		;8dcf
	ld l,a			;8dd2
	ld h,000h		;8dd3
	add hl,hl			;8dd5   ; 2 bytes por estado
	add hl,de			;8dd6
	ld a,(hl)			;8dd7   ; la direccion del manejador
	inc hl			;8dd8
	ld h,(hl)			;8dd9
	ld l,a			;8dda
	jp (hl)			;8ddb
cada_cuadro:		; El manejador de cada cuadro del tipo (salvo con el bit 5)
	bit 5,(ix+000h)		;8ddc   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;8de0
	push iy		;8de1
	ld l,(iy+000h)		;8de3
	ld h,(iy+001h)		;8de6
	call salta_hl		;8de9   ; salta_hl: jp (hl)
	pop iy		;8dec
	ret			;8dee
salta_hl:		; jp (hl)
	jp (hl)			;8def
cerca_de_pantalla:		; Si esta cerca de la pantalla, sigue; si no, se aparca
	ld l,(ix+00ch)		;8df0   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;8df3   ; ficha +0x0D la X (alta)
	call a_la_vista		;8df6   ; a_la_vista: Cy si la X HL esta fuera de la pantalla mas A a cada lado (0xA7EB, 0x4
	jr nc,L_8DA5		;8df9
	jp aparca_objeto		;8dfb   ; aparca_objeto: Se aparca: si es de los que se aparcan, su entrada de 0xAB5E vuelve a
aparca_objeto:		; Se aparca: si es de los que se aparcan, su entrada de 0xAB5E vuelve a tener sus datos y la ficha se borra
	bit 1,(ix+000h)		;8dfe   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr z,L_8E0F		;8e02
	set 2,(ix+000h)		;8e04   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call su_aparcado		;8e08   ; su_aparcado: HL = la entrada de aparcados del objeto (Z si no tiene)
	ret z			;8e0b
	ld (hl),000h		;8e0c
	ret			;8e0e
L_8E0F:
	bit 0,(ix+000h)		;8e0f   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret z			;8e13
	call su_aparcado		;8e14   ; su_aparcado: HL = la entrada de aparcados del objeto (Z si no tiene)
	ret z			;8e17
	push hl			;8e18
	pop iy		;8e19   ; la ficha en HL
	ld (iy+000h),080h		;8e1b
	set 2,(ix+000h)		;8e1f   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	bit 3,(ix+000h)		;8e23   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;8e27
	ld a,(ix+00ah)		;8e28   ; ficha +0x0A el tipo
	ld (iy+002h),a		;8e2b
	ld a,(ix+00bh)		;8e2e   ; ficha +0x0B la Y
	ld (iy+003h),a		;8e31
	ld l,(ix+00ch)		;8e34   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;8e37   ; ficha +0x0D la X (alta)
	ld (iy+004h),l		;8e3a
	ld (iy+005h),h		;8e3d
	ret			;8e40
su_aparcado:		; HL = la entrada de aparcados del objeto (Z si no tiene)
	ld l,(ix+00eh)		;8e41   ; ficha +0x0E su entrada de aparcados (baja)
	ld h,(ix+00fh)		;8e44   ; ficha +0x0F su entrada de aparcados (alta)
	ld a,l			;8e47
	or h			;8e48
	ret			;8e49
a_la_vista:		; Cy si la X HL esta fuera de la pantalla mas A a cada lado (0xA7EB, 0x40 de ancho)
	push hl			;8e4a   ; A puntos a cada lado
	ld e,a			;8e4b
	ld d,000h		;8e4c
	ld hl,(0a7ebh)		;8e4e   ; el borde izquierdo de la pantalla
	or a			;8e51
	sbc hl,de		;8e52
	jr nc,a_la_vista_der		;8e54
	ld hl,00000h		;8e56
a_la_vista_der:		; El margen izquierdo en BC y el derecho (64 de pantalla + A) en DE
	ld c,l			;8e59
	ld b,h			;8e5a
	ld hl,(0a7ebh)		;8e5b   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	add hl,de			;8e5e
	ld de,00040h		;8e5f
	add hl,de			;8e62   ; 64 medias columnas de pantalla
	ex de,hl			;8e63
	pop hl			;8e64
	push hl			;8e65
	sbc hl,bc		;8e66   ; por la izquierda: Cy
	pop hl			;8e68
	ret c			;8e69
	sbc hl,de		;8e6a   ; por la derecha
	ccf			;8e6c
	ret			;8e6d
descriptor:		; IY = el descriptor del tipo del objeto IX
	ld l,(ix+00ah)		;8e6e   ; ficha +0x0A el tipo
descriptor_l:		; IY = el descriptor del tipo L (0x79BD + 7*L), A = su marca
	ld c,l			;8e71   ; L * 7
	ld h,000h		;8e72
	ld b,h			;8e74
	add hl,hl			;8e75
	ld e,l			;8e76
	ld d,h			;8e77
	add hl,hl			;8e78
	add hl,de			;8e79
	add hl,bc			;8e7a
	ld iy,079bdh		;8e7b   ; + los descriptores
	ex de,hl			;8e7f
	add iy,de		;8e80
	ld a,(iy+000h)		;8e82   ; la marca del tipo
	ret			;8e85
anima_o_sale:		; Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo marcado, sale de quien llama
	ld c,000h		;8e86
	call anima_c		;8e88   ; anima_c: La animacion C del descriptor IY (velocidad, primer y ultimo dibujo)
	jr nc,sale_dos		;8e8b
	or a			;8e8d
	ret nz			;8e8e
sale_dos:		; Sale tambien de quien llama
	pop hl			;8e8f
	ret			;8e90
anda:		; Anima con IY y se mueve (dy, dx de la animacion); choques de lado si se mueve
	ld c,000h		;8e91
	call anima_c		;8e93   ; anima_c: La animacion C del descriptor IY (velocidad, primer y ultimo dibujo)
	ret nc			;8e96
	push af			;8e97
	ld a,(iy+003h)		;8e98
	ld (ix+008h),a		;8e9b   ; ficha +0x08 dy
	ld a,(iy+004h)		;8e9e
	ld (ix+007h),a		;8ea1   ; ficha +0x07 dx
	call mueve		;8ea4   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	ld a,(ix+007h)		;8ea7   ; ficha +0x07 dx
	or a			;8eaa
	call nz,choca_lados		;8eab   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	pop af			;8eae
	ret			;8eaf
salto:		; Salto de C pasos: sube con dy de la animacion y baja despues; Cy al pisar suelo
	bit 3,(ix+001h)		;8eb0   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_8EC1		;8eb4
	set 3,(ix+001h)		;8eb6   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+005h),c		;8eba   ; ficha +0x05 cuenta o limite
	ld (ix+004h),000h		;8ebd   ; ficha +0x04 cuenta
L_8EC1:
	ld a,(ix+005h)		;8ec1   ; ficha +0x05 cuenta o limite
	or a			;8ec4
	jr z,L_8ED0		;8ec5
	cp (ix+004h)		;8ec7   ; ficha +0x04 cuenta
	jr nz,L_8EF0		;8eca
	ld (ix+005h),000h		;8ecc   ; ficha +0x05 cuenta o limite
L_8ED0:
	ld c,004h		;8ed0
	call anima_mira		;8ed2   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8ed5
	ld a,(iy+009h)		;8ed6
	ld (ix+008h),a		;8ed9   ; ficha +0x08 dy
	ld a,(iy+00ah)		;8edc
	call dx_lado		;8edf   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call choca_suelo		;8ee2   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	call choca_lados		;8ee5   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	bit 6,(ix+001h)		;8ee8   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_8F22		;8eec
	or a			;8eee
	ret			;8eef
L_8EF0:
	ld c,000h		;8ef0
	call anima_mira		;8ef2   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8ef5
	ld a,(iy+009h)		;8ef6
	neg		;8ef9
	ld (ix+008h),a		;8efb   ; ficha +0x08 dy
	ld a,(iy+00ah)		;8efe
	call dx_lado		;8f01   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call choca_techo		;8f04   ; choca_techo: Subiendo: busca bloque encima; si lo hay, se para debajo (bit 7 de +1)
	call choca_lados		;8f07   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,0a0h		;8f0a
	bit 2,(ix+001h)		;8f0c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_8F14		;8f10
	ld a,090h		;8f12
L_8F14:
	and (ix+001h)		;8f14   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_8F1D		;8f17
	ld (ix+005h),000h		;8f19   ; ficha +0x05 cuenta o limite
L_8F1D:
	inc (ix+004h)		;8f1d   ; ficha +0x04 cuenta
	or a			;8f20
	ret			;8f21
L_8F22:
	res 3,(ix+001h)		;8f22   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	scf			;8f26
	ret			;8f27
salto_largo:		; Salto hacia delante: sube y, sin suelo, cae
	bit 6,(ix+001h)		;8f28   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_8F46		;8f2c
	ld c,004h		;8f2e
	call anima_mira		;8f30   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8f33
	ld a,(iy+009h)		;8f34
	ld (ix+008h),a		;8f37   ; ficha +0x08 dy
	ld (ix+007h),000h		;8f3a   ; ficha +0x07 dx
	call mueve		;8f3e   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call choca_suelo		;8f41   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	or a			;8f44
	ret			;8f45
L_8F46:
	dec (ix+004h)		;8f46   ; ficha +0x04 cuenta
	ld c,000h		;8f49
	call anima_mira		;8f4b   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8f4e
	ld (ix+008h),000h		;8f4f   ; ficha +0x08 dy
	ld a,(iy+00ah)		;8f53
	call dx_lado		;8f56   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call mueve		;8f59   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call choca_lados		;8f5c   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	call choca_suelo		;8f5f   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	ld a,(ix+001h)		;8f62   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 030h		;8f65
	ret z			;8f67
	scf			;8f68
	ret			;8f69
vuela:		; Vuela (ix+4) pasos con dy/dx de la animacion
	ld c,000h		;8f6a
	call anima_mira		;8f6c   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8f6f
	dec (ix+004h)		;8f70   ; ficha +0x04 cuenta
	jr z,L_8F8D		;8f73
	ld a,(iy+005h)		;8f75
	ld (ix+008h),a		;8f78   ; ficha +0x08 dy
	ld a,(iy+006h)		;8f7b
	call dx_lado		;8f7e   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call mueve_choca_y		;8f81   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;8f84   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;8f87   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;8f8a
	ret z			;8f8c
L_8F8D:
	scf			;8f8d
	ret			;8f8e
anda_y_gira:		; Anda y se da la vuelta al chocar
	call mueve_tramos		;8f8f   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;8f92
	ld e,020h		;8f93
	bit 2,(ix+001h)		;8f95   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_8F9D		;8f99
	ld e,010h		;8f9b
L_8F9D:
	ld a,(ix+001h)		;8f9d   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and e			;8fa0
	ret z			;8fa1
	ld a,(ix+001h)		;8fa2   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	xor 004h		;8fa5
	ld (ix+001h),a		;8fa7   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	scf			;8faa
	ret			;8fab
sube_baja:		; Va hacia el jugador (0x4851) (ix+4) pasos
	bit 3,(ix+001h)		;8fac   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_8FB9		;8fb0
	set 3,(ix+001h)		;8fb2   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call hacia_jugador		;8fb6   ; hacia_jugador: Velocidad hacia el jugador: dx = +-2 y dy segun la distancia en vertic
L_8FB9:
	ld c,000h		;8fb9
	call anima_mira		;8fbb   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8fbe
	call mueve		;8fbf   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call mueve_choca_y		;8fc2   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;8fc5   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	dec (ix+004h)		;8fc8   ; ficha +0x04 cuenta
	jr nz,L_8FD1		;8fcb
	res 3,(ix+001h)		;8fcd   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_8FD1:
	ld a,(ix+001h)		;8fd1   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;8fd4
	ret z			;8fd6
	scf			;8fd7
	ret			;8fd8
persigue_paso:		; Persigue al jugador un paso
	ld c,000h		;8fd9
	call anima_mira		;8fdb   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8fde
	call persigue		;8fdf   ; persigue: Velocidad hacia el jugador: dx +-1 (si esta a mas de 10) y dy +-2
	call mueve		;8fe2   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call mueve_choca_y		;8fe5   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;8fe8   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;8feb   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;8fee
	ret z			;8ff0
	scf			;8ff1
	ret			;8ff2
anima_lado:		; Anima con la animacion del lado al que mira
	ld c,000h		;8ff3
	jp anima_mira		;8ff5   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
mueve_tramos:		; Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ld c,000h		;8ff8
	call anima_vy		;8ffa   ; anima_vy: Anima segun vaya hacia arriba o abajo
	ret nc			;8ffd
	ld a,(ix+005h)		;8ffe   ; ficha +0x05 cuenta o limite
	or a			;9001
	jr nz,L_900B		;9002
	ld a,(ix+004h)		;9004   ; ficha +0x04 cuenta
	call tramo		;9007   ; tramo: El tramo A de la animacion: pasos, dy y dx (0xFF: vuelta a empezar)
	ret c			;900a
L_900B:
	dec (ix+005h)		;900b   ; ficha +0x05 cuenta o limite
	call mueve		;900e   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call mueve_choca_y		;9011   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;9014   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	or a			;9017
	ret			;9018
cae_lado:		; Cae hacia el lado; al llegar al suelo, deja de caer
	ld c,004h		;9019
	call anima_mira		;901b   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;901e
	ld (ix+007h),000h		;901f   ; ficha +0x07 dx
	ld a,(iy+009h)		;9023
	neg		;9026
	ld (ix+008h),a		;9028   ; ficha +0x08 dy
	call mueve		;902b   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	call choca_techo		;902e   ; choca_techo: Subiendo: busca bloque encima; si lo hay, se para debajo (bit 7 de +1)
	bit 7,(ix+001h)		;9031   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_9060		;9035
	ld a,(ix+00bh)		;9037   ; ficha +0x0B la Y
	cp (ix+005h)		;903a   ; ficha +0x05 cuenta o limite
	ret nc			;903d
	ld a,(ix+005h)		;903e   ; ficha +0x05 cuenta o limite
	ld (ix+00bh),a		;9041   ; ficha +0x0B la Y
	ld l,(ix+00ch)		;9044   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;9047   ; ficha +0x0D la X (alta)
	ld de,0fffdh		;904a
	bit 2,(ix+001h)		;904d   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_9056		;9051
	ld de,00003h		;9053
L_9056:
	add hl,de			;9056
	ld (ix+00ch),l		;9057   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;905a   ; ficha +0x0D la X (alta)
	call choca_suelo		;905d   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
L_9060:
	ld (ix+005h),000h		;9060   ; ficha +0x05 cuenta o limite
	scf			;9064
	ret			;9065
dx_lado:		; dx = A (negativo si mira a la izquierda) y mueve
	bit 2,(ix+001h)		;9066   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_906E		;906a
	neg		;906c
L_906E:
	ld (ix+007h),a		;906e   ; ficha +0x07 dx
	jp mueve		;9071   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
tramo:		; El tramo A de la animacion: pasos, dy y dx (0xFF: vuelta a empezar)
	push iy		;9074
	ld c,a			;9076
	add a,a			;9077
	add a,c			;9078
	add a,007h		;9079
	ld c,a			;907b
	ld b,000h		;907c
	add iy,bc		;907e
	ld a,(iy+000h)		;9080
	cp 0ffh		;9083
	jr z,L_90A5		;9085
	ld (ix+005h),a		;9087   ; ficha +0x05 cuenta o limite
	ld a,(iy+001h)		;908a
	ld (ix+008h),a		;908d   ; ficha +0x08 dy
	ld a,(iy+002h)		;9090
	bit 2,(ix+001h)		;9093   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_909B		;9097
	neg		;9099
L_909B:
	ld (ix+007h),a		;909b   ; ficha +0x07 dx
	inc (ix+004h)		;909e   ; ficha +0x04 cuenta
	pop iy		;90a1
	or a			;90a3
	ret			;90a4
L_90A5:
	pop iy		;90a5
	ld (ix+004h),000h		;90a7   ; ficha +0x04 cuenta
	scf			;90ab
	ret			;90ac
anima_vy:		; Anima segun vaya hacia arriba o abajo
	bit 7,(ix+007h)		;90ad   ; ficha +0x07 dx
	jr z,anima_c		;90b1
	jr L_90BB		;90b3
anima_mira:		; La animacion del lado (C + 2 si mira a la izquierda)
	bit 2,(ix+001h)		;90b5   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,anima_c		;90b9
L_90BB:
	inc c			;90bb
	inc c			;90bc
anima_c:		; La animacion C del descriptor IY (velocidad, primer y ultimo dibujo)
	push iy		;90bd
	ld e,(iy+000h)		;90bf
	inc iy		;90c2
	ld b,000h		;90c4
	add iy,bc		;90c6
	ld c,(iy+000h)		;90c8
	ld b,(iy+001h)		;90cb
	call anima		;90ce   ; anima: Un paso de la animacion: dibujos de C a B-1, uno cada E+1 cuadros (ix+
	pop iy		;90d1
	ret			;90d3
mueve:		; Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	ld l,(ix+00ch)		;90d4   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;90d7   ; ficha +0x0D la X (alta)
	ld (0a7b6h),hl		;90da   ; 0xA7B6 la X del objeto antes de moverse
	ld a,(ix+00bh)		;90dd   ; ficha +0x0B la Y
	ld (0a7b8h),a		;90e0   ; 0xA7B8 la Y del objeto antes de moverse
	add a,(ix+008h)		;90e3   ; ficha +0x08 dy
	ld (ix+00bh),a		;90e6   ; ficha +0x0B la Y
	ld c,(ix+007h)		;90e9   ; ficha +0x07 dx
	call extiende		;90ec   ; extiende: BC = C con signo
	add hl,bc			;90ef
	ld (ix+00ch),l		;90f0   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;90f3   ; ficha +0x0D la X (alta)
	ret			;90f6
extiende:		; BC = C con signo
	ld b,000h		;90f7
	bit 7,c		;90f9
	ret z			;90fb
	dec b			;90fc
	ret			;90fd
a_cifras:		; HL en 5 cifras en 0xA7D1 (decenas de mil a unidades) y 0xFF detras
	or a			;90fe
	ld d,0ffh		;90ff
	ld bc,02710h		;9101
cifra_10000:		; Cuenta las decenas de mil
	inc d			;9104   ; una decena de mil mas
	sbc hl,bc		;9105
	jr nc,cifra_10000		;9107
	add hl,bc			;9109   ; se ha pasado: deshace la resta
	or a			;910a
	ld bc,003e8h		;910b   ; ahora los millares (1000)
	ld e,0ffh		;910e
cifra_1000:		; Cuenta los millares
	inc e			;9110   ; un millar mas
	sbc hl,bc		;9111
	jr nc,cifra_1000		;9113
	add hl,bc			;9115   ; deshace la ultima resta
	push de			;9116
	or a			;9117
	ld de,00064h		;9118   ; ahora las centenas (100)
	ld b,0ffh		;911b
cifra_100:		; Cuenta las centenas
	inc b			;911d   ; una centena mas
	sbc hl,de		;911e
	jr nc,cifra_100		;9120
	add hl,de			;9122   ; deshace la ultima resta
	or a			;9123
	ld de,0000ah		;9124   ; ahora las decenas (10)
	ld c,0ffh		;9127
cifra_10:		; Cuenta las decenas; lo que queda son las unidades
	inc c			;9129   ; una decena mas
	sbc hl,de		;912a
	jr nc,cifra_10		;912c
	add hl,de			;912e   ; deshace la ultima resta: las unidades en L
	pop de			;912f
	ld ix,0a7d1h		;9130   ; las cinco cifras en 0xA7D1
	ld (ix+000h),d		;9134   ; decenas de mil
	ld (ix+001h),e		;9137   ; millares
	ld (ix+002h),b		;913a   ; centenas
	ld (ix+003h),c		;913d   ; decenas
	ld (ix+004h),l		;9140   ; unidades
	ld (ix+005h),0ffh		;9143   ; 0xFF: fin
	ret			;9147
escribe_numero:		; Escribe el numero HL en (C, B)
	push ix		;9148
	push bc			;914a
	call a_cifras		;914b   ; a_cifras: HL en 5 cifras en 0xA7D1 (decenas de mil a unidades) y 0xFF detras
	pop bc			;914e
	call escribe_cifras		;914f   ; escribe_cifras: Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
	pop ix		;9152
	ret			;9154
escribe_cifras:		; Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
	ld a,(ix+000h)		;9155   ; 0xFF: fin
	bit 7,a		;9158
	ret nz			;915a   ; a su letra
	add a,030h		;915b
	push bc			;915d   ; en la posicion (B, C)
	call escribe_letra		;915e   ; escribe_letra: Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufe
	pop bc			;9161
	inc c			;9162   ; dos medias columnas mas alla
	inc c			;9163
	inc ix		;9164
	jr escribe_cifras		;9166

; ----------------------------------------------------------------------
; DATOS destellos: Colores del destello del minijuego (0xFF acaba)
;   0x9168..0x916d  (5 bytes)
DATA_destellos:
	defb 0bbh,0b6h,0bah,0b0h,0ffh	; 9168

; ======================================================================
; CODIGO 0x916d..0x92fb  (398 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PRESENTACION =====
; ----------------------------------------------------------------------
presentacion:		; La presentacion: el minijuego de los logotipos con el letrero; vuelve con ENTER, BS (demo) o al acabar el tiempo
	xor a			;916d
	ld (070d0h),a		;916e   ; 0x70D0 1 = demo
	call borra_barra		;9171   ; la barra del marcador vacia
	ld b,010h		;9174
	ld c,010h		;9176   ; la zona: 16 x 28 caracteres
	ld (0a7e5h),bc		;9178   ; 0xA7E5 origen de las bandas (fila, columna)
	ld hl,0001ch		;917c
	ld (0a7e7h),hl		;917f   ; 0xA7E7 ancho de lo que se ve
	ld hl,00030h		;9182
	ld (0a7e9h),hl		;9185   ; el minijuego
	call minijuego		;9188   ; minijuego: El minijuego: el letrero, 120 de tiempo, los 12 logotipos, el texto "T
	ld bc,00000h		;918b
	ld (0a7ebh),bc		;918e   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld (0a7edh),bc		;9192   ; 0xA7ED el desplazamiento vertical
	ld (0a7a9h),bc		;9196   ; 0xA7A9 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	call bandas_fondo		;919a   ; bandas_fondo: Las tres bandas del fondo empiezan en 0x0000, 0x0040 y 0x0080
	call vacia_objetos		;919d   ; vacia_objetos: Las fichas de objetos (0xA86D-0xAB5D) a cero y las dos marcas de fin 0
	call borra_bufer		;91a0   ; borra_bufer: La zona de juego entera (0xB000, 128 filas de 32 bytes) a cero
	call color_zona		;91a3   ; objetos a cero y la zona del color elegido
	call objetos_presentacion		;91a6   ; objetos_presentacion: Los 8 objetos de la presentacion (0x80F6, 6 bytes)
	ld hl,0a6cch		;91a9   ; los 8 objetos del principio
	call musica_hl		;91ac   ; la musica
presentacion_acaba:		; Deja correr los objetos hasta que no queda ninguno del tipo 0x32
	ld bc,00000h		;91af
	ld (0a86fh),bc		;91b2   ; 0xA86F rectangulo a borrar: fila y columna
	ld b,040h		;91b6
	ld c,080h		;91b8
	ld (0a871h),bc		;91ba   ; 0xA871 rectangulo a borrar: alto y ancho
	call cuadro_presentacion		;91be   ; cuadro_presentacion: Un cuadro de la presentacion: objetos, borra el rectangulo de 0xA86F y
	call vuelca_zona		;91c1   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	ld iy,0a89dh		;91c4   ; 0xA89D las 22 fichas de los objetos
	ld b,016h		;91c8
	ld a,032h		;91ca
	call busca_tipo		;91cc   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	jr nc,presentacion_acaba		;91cf
	ret			;91d1
minijuego:		; El minijuego: el letrero, 120 de tiempo, los 12 logotipos, el texto "TIEMPO" y el titulo
	call letrero_titulo		;91d2   ; letrero_titulo: El letrero de la presentacion: el texto de 0x7024, en la fila de 0xBDF
	ld a,078h		;91d5   ; 0x78 = 120 segundos
	ld (0a7c6h),a		;91d7   ; 0xA7C6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	call vacia_objetos		;91da   ; vacia_objetos: Las fichas de objetos (0xA86D-0xAB5D) a cero y las dos marcas de fin 0
	ld iy,0997dh		;91dd   ; el cursor y su ficha
	ld ix,0a88dh		;91e1   ; 0xA88D la ficha del visor
	call crea_objetos_desde		;91e5   ; crea_objetos_desde: Crea los objetos de la lista IY a partir de la ficha IX
	call logotipos		;91e8   ; 12 logotipos
	ld iy,0996fh		;91eb
	call escribe_cadena		;91ef   ; "TIEMPO" en la zona
	call tapa_zona		;91f2   ; tapa_zona: Rellena de 0xFF el bufer desde 0xB180: 0x60 filas de 30 bytes
	call titulo_grande		;91f5   ; el titulo grande
	call vuelca_zona		;91f8   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	call fondo_quieto		;91fb   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA7F8 = 0)
minijuego_cuadro:		; Un cuadro: teclas, el truco CHARLY, objetos, letrero, cada 4 interrupciones; ENTER partida, BS demo
	ld a,(0a7a7h)		;91fe   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ld (0a7a8h),a		;9201   ; 0xA7A8 teclas del cuadro anterior
	call lee_mandos		;9204   ; lee_mandos: 0xA7A7 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	call truco_charly		;9207   ; truco_charly: Con C+H+A+R+L+Y pulsadas a la vez (tabla 0x822F), morir no quita vidas
	ld b,010h		;920a
	ld c,010h		;920c
	ld (0a86fh),bc		;920e   ; 0xA86F rectangulo a borrar: fila y columna
	ld b,01ch		;9212
	ld c,030h		;9214
	ld (0a871h),bc		;9216   ; 0xA871 rectangulo a borrar: alto y ancho
	call cuadro_presentacion		;921a   ; cuadro_presentacion: Un cuadro de la presentacion: objetos, borra el rectangulo de 0xA86F y
	call mueve_letrero		;921d   ; mueve_letrero: Corre el letrero 4 pixeles a la izquierda y mete por la derecha media
	call vuelca_zona		;9220   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	ld e,004h		;9223
	call espera_cuadros		;9225   ; espera_cuadros: Espera a que el contador de interrupciones 0xA7E2 llegue a E, y lo pon
	call tiempo_minijuego		;9228   ; tiempo_minijuego: Cada 50 cuadros un segundo menos en el minijuego, en dos cifras
	ld a,(0a7c6h)		;922b   ; 0xA7C6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	or a			;922e
	ret z			;922f
	ld a,(0a7a7h)		;9230   ; ENTER
	bit 5,a		;9233
	jr nz,a_jugar		;9235
	bit 7,a		;9237   ; BS: la demo
	jr z,minijuego_cuadro		;9239
	ld a,001h		;923b
	ld (070d0h),a		;923d   ; 0x70D0 1 = demo
	call inicia_demo		;9240   ; inicia_demo: La demo desde el principio: la grabacion de 0x714F y el azar a cero
	ret			;9243
a_jugar:		; Sin demo
	xor a			;9244
	ld (070d0h),a		;9245   ; 0x70D0 1 = demo
	ret			;9248
tiempo_minijuego:		; Cada 50 cuadros un segundo menos en el minijuego, en dos cifras
	ld a,(0a7cbh)		;9249   ; 0xA7CB cuadros hasta el siguiente segmento (50)
	or a			;924c
	ret nz			;924d
	ld a,032h		;924e
	ld (0a7cbh),a		;9250   ; 0xA7CB cuadros hasta el siguiente segmento (50)
	ld a,(0a7c6h)		;9253   ; 0xA7C6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	dec a			;9256
	ld (0a7c6h),a		;9257   ; 0xA7C6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	ld l,a			;925a
	ld h,000h		;925b
	call a_cifras		;925d   ; a_cifras: HL en 5 cifras en 0xA7D1 (decenas de mil a unidades) y 0xFF detras
	ld ix,0a7d3h		;9260   ; 0xA7D3 las dos ultimas cifras
	ld b,000h		;9264
	ld c,020h		;9266
	jp escribe_cifras		;9268   ; escribe_cifras: Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
titulo_grande:		; El titulo grande: el texto de 0x98D5 (11 filas de 14) en letras de 0x94D5 y su espejo, con sus colores (0x9645)
	ld b,010h		;926b
	ld c,002h		;926d
	call direccion_bufer		;926f   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	ld ix,098d5h		;9272
	ld c,00bh		;9276
L_9278:
	ld b,00eh		;9278
	push de			;927a
L_927B:
	push bc			;927b
	call letra_titulo		;927c   ; letra_titulo: HL = el dibujo de la letra del titulo (0x94D5), o el blanco
	push de			;927f
	sla b		;9280   ; el espejo C columnas mas alla
	ld c,b			;9282
	dec c			;9283
	ld b,000h		;9284
	call letra_y_espejo		;9286   ; letra_y_espejo: Pinta la letra HL y, BC mas alla, la misma reflejada (en 0xC500)
	pop de			;9289
	inc de			;928a   ; la letra siguiente
	pop bc			;928b
	djnz L_927B		;928c
	pop de			;928e
	inc d			;928f   ; la fila siguiente
	dec c			;9290
	jr nz,L_9278		;9291
	ld b,020h		;9293   ; en el marcador: la fila 0x20 de la VRAM
	ld c,004h		;9295
	call direccion_vram		;9297   ; direccion_vram: La direccion de VRAM de la fila B (tabla 0x450C) y la columna C (media
	ld hl,02000h		;929a   ; sus colores
	add hl,de			;929d
	ex de,hl			;929e
	ld ix,098d5h		;929f   ; el texto del titulo otra vez
	ld c,00bh		;92a3
L_92A5:
	ld b,00eh		;92a5
	push de			;92a7
L_92A8:
	push bc			;92a8
	push de			;92a9
	call color_titulo		;92aa   ; color_titulo: HL = los colores de la letra (0x9645), o los del blanco (0x92FB)
	sla b		;92ad
	ld c,b			;92af
	dec c			;92b0
	ld b,000h		;92b1
	call vram_8_dos		;92b3   ; vram_8_dos: Escribe dos dibujos de 8 bytes en la VRAM: HL en DE y el siguiente C c
	pop hl			;92b6
	ld de,00008h		;92b7
	add hl,de			;92ba
	ex de,hl			;92bb
	pop bc			;92bc
	djnz L_92A8		;92bd
	pop de			;92bf
	inc d			;92c0
	dec c			;92c1
	jr nz,L_92A5		;92c2
	ret			;92c4
letra_titulo:		; HL = el dibujo de la letra del titulo (0x94D5), o el blanco
	push bc			;92c5   ; la letra menos '0'
	ld a,(ix+000h)		;92c6
	sub 030h		;92c9
	jr nc,letra_titulo_dib		;92cb
	ld hl,0856ch		;92cd   ; el espacio: el blanco de 0x856C
	jr letra_titulo_sig		;92d0
letra_titulo_dib:		; 8 bytes por letra, desde 0x94D5
	ld l,a			;92d2   ; la letra
	ld h,000h		;92d3
	add hl,hl			;92d5   ; * 8
	add hl,hl			;92d6
	add hl,hl			;92d7
	ld bc,094d5h		;92d8   ; + los dibujos de las letras del titulo
	add hl,bc			;92db
letra_titulo_sig:		; La siguiente letra del texto
	inc ix		;92dc   ; el texto avanza
	pop bc			;92de
	ret			;92df
color_titulo:		; HL = los colores de la letra (0x9645), o los del blanco (0x92FB)
	push bc			;92e0   ; la letra menos '0'
	ld a,(ix+000h)		;92e1
	sub 030h		;92e4
	jr nc,color_titulo_dib		;92e6
	ld hl,092fbh		;92e8   ; el espacio: los colores de 0x92FB
	jr color_titulo_sig		;92eb
color_titulo_dib:		; 8 bytes por letra, desde 0x9645
	ld l,a			;92ed   ; la letra
	ld h,000h		;92ee
	add hl,hl			;92f0   ; * 8
	add hl,hl			;92f1
	add hl,hl			;92f2
	ld bc,09645h		;92f3   ; + los colores de las letras del titulo
	add hl,bc			;92f6
color_titulo_sig:		; La siguiente letra
	inc ix		;92f7   ; el texto avanza
	pop bc			;92f9
	ret			;92fa

; ----------------------------------------------------------------------
; DATOS colores_blanco: Los colores del espacio del titulo
;   0x92fb..0x9303  (8 bytes)
DATA_colores_blanco:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 92fb  ........

; ======================================================================
; CODIGO 0x9303..0x94d5  (466 bytes)
; ======================================================================


logotipos:		; Crea 12 logotipos (tipo 0x26) en sitios al azar
	ld b,00ch		;9303
L_9305:
	push bc			;9305
	call libre_en_22		;9306   ; libre_en_22: IY = la primera libre de las 22 fichas de 0xA89D
	call ficha_a_cero		;9309   ; ficha_a_cero: La ficha IY a cero y en uso
	push iy		;930c
	pop ix		;930e
	ld (ix+00ah),026h		;9310   ; ficha +0x0A el tipo
	call sitio_al_azar		;9314   ; sitio_al_azar: Una posicion al azar en la zona y una cuenta
	call hacia_el_centro		;9317   ; hacia_el_centro: dx y dy para que vaya hacia dentro de la zona
	pop bc			;931a
	djnz L_9305		;931b
	ret			;931d
logotipo:		; Cada logotipo: cambia de direccion al azar cada pocos cuadros
	ld a,(ix+004h)		;931e   ; ficha +0x04 cuenta
	or a			;9321
	jr nz,L_932A		;9322
	call sitio_al_azar		;9324   ; sitio_al_azar: Una posicion al azar en la zona y una cuenta
	call hacia_el_centro		;9327   ; hacia_el_centro: dx y dy para que vaya hacia dentro de la zona
L_932A:
	dec (ix+004h)		;932a   ; ficha +0x04 cuenta
	jp mueve		;932d   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
hacia_el_centro:		; dx y dy para que vaya hacia dentro de la zona
	ld (ix+007h),0ffh		;9330   ; ficha +0x07 dx
	ld bc,(0a7ebh)		;9334   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	ld a,(ix+00ch)		;9338   ; ficha +0x0C la X (baja)
	sub c			;933b
	cp 00eh		;933c
	jr c,L_9344		;933e
	ld (ix+007h),001h		;9340   ; ficha +0x07 dx
L_9344:
	ld (ix+008h),0feh		;9344   ; ficha +0x08 dy
	ld bc,(0a7edh)		;9348   ; 0xA7ED el desplazamiento vertical
	ld a,(ix+00bh)		;934c   ; ficha +0x0B la Y
	sub c			;934f
	cp 018h		;9350
	ret c			;9352
	ld (ix+008h),002h		;9353   ; ficha +0x08 dy
	ret			;9357
sitio_al_azar:		; Una posicion al azar en la zona y una cuenta
	call azar		;9358   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	and 01ch		;935b
	or 001h		;935d
	ld bc,(0a7ebh)		;935f   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	add a,c			;9363
	ld (ix+00ch),a		;9364   ; ficha +0x0C la X (baja)
	and 00fh		;9367
	ld (ix+004h),a		;9369   ; ficha +0x04 cuenta
	call azar		;936c   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	and 030h		;936f
	or 001h		;9371
	ld bc,(0a7edh)		;9373   ; 0xA7ED el desplazamiento vertical
	add a,c			;9377
	ld (ix+00bh),a		;9378   ; ficha +0x0B la Y
	ret			;937b
crea_27:		; A veces (al azar < 10) crea un objeto 0x27
	set 5,(ix+000h)		;937c   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call azar		;9380   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 00ah		;9383
	ret nc			;9385
	ld iy,0aabdh		;9386   ; 0xAABD fichas de los objetos sueltos
	ld b,002h		;938a
	ld a,027h		;938c
	jr crea_al_azar		;938e
crea_31:		; A veces (al azar >= 0xF5) crea un objeto 0x31
	set 5,(ix+000h)		;9390   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call azar		;9394   ; azar: A = numero al azar (0xA7B1, multiplicador lineal)
	cp 0f5h		;9397
	ret c			;9399
	ld iy,0ab0dh		;939a   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld b,003h		;939e
	ld a,031h		;93a0
crea_al_azar:		; Crea el objeto A en una ficha libre, en un sitio al azar y alejandose
	push af			;93a2
	call libre_en_b		;93a3   ; libre_en_b: Desde IY, B fichas
	jr c,L_93CA		;93a6
	call ficha_a_cero		;93a8   ; ficha_a_cero: La ficha IY a cero y en uso
	pop af			;93ab
	push iy		;93ac
	pop ix		;93ae
	ld (ix+00ah),a		;93b0   ; ficha +0x0A el tipo
	call sitio_al_azar		;93b3   ; sitio_al_azar: Una posicion al azar en la zona y una cuenta
	call hacia_el_centro		;93b6   ; hacia_el_centro: dx y dy para que vaya hacia dentro de la zona
	ld a,(ix+008h)		;93b9   ; ficha +0x08 dy
	neg		;93bc
	ld (ix+008h),a		;93be   ; ficha +0x08 dy
	ld a,(ix+007h)		;93c1   ; ficha +0x07 dx
	neg		;93c4
	ld (ix+007h),a		;93c6   ; ficha +0x07 dx
	ret			;93c9
L_93CA:
	pop af			;93ca
	ret			;93cb
anima_998a:		; Anima con 0x998A
	ld iy,0998ah		;93cc
	jr anima_y_golpe		;93d0
anima_998d:		; Anima con 0x998D
	ld iy,0998dh		;93d2
anima_y_golpe:		; Anima; al dibujo marcado, si esta fuera se borra; si no, siguiente estado y sonido 0xA460
	call anima_lado		;93d6   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;93d9
	push af			;93da
	call mueve		;93db   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	pop af			;93de
	or a			;93df
	ret z			;93e0
	bit 6,(ix+000h)		;93e1   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr z,L_93EC		;93e5
	set 2,(ix+000h)		;93e7   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;93eb
L_93EC:
	ld (ix+004h),000h		;93ec   ; ficha +0x04 cuenta
	inc (ix+002h)		;93f0   ; ficha +0x02 el estado
	set 5,(ix+000h)		;93f3   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld hl,0a460h		;93f7
	jp efecto		;93fa   ; efecto: Toca el guion HL en el primer canal libre
destello:		; Los colores de la lista de 0x9168 en la zona, uno por cuadro; al acabar una vida menos
	ld c,(ix+004h)		;93fd   ; ficha +0x04 cuenta
	ld b,000h		;9400
	ld hl,09168h		;9402
	add hl,bc			;9405
	ld a,(hl)			;9406
	cp 0ffh		;9407
	jr z,L_9412		;9409
	call colores_6_filas		;940b   ; colores_6_filas: Rellena con A seis tiras de 0x70 bytes de la tabla de colores desde 0x
	inc (ix+004h)		;940e   ; ficha +0x04 cuenta
	ret			;9411
L_9412:
	set 2,(ix+000h)		;9412   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld a,(0a7ceh)		;9416   ; 0xA7CE las vidas
	dec a			;9419
	or a			;941a
	ret z			;941b
	ld (0a7ceh),a		;941c   ; 0xA7CE las vidas
	jp dibuja_vidas		;941f   ; dibuja_vidas: Las vidas (0xA7CE) en el marcador, en dos cifras
cursor:		; El cursor del minijuego: se mueve con las flechas y, al pulsar disparo, tira (0x7FF5)
	ld (ix+004h),000h		;9422   ; ficha +0x04 cuenta
	ld hl,0a7a7h		;9426   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 1,(hl)		;9429
	call nz,cursor_arriba		;942b   ; cursor_arriba: Ventana 3 arriba
	bit 0,(hl)		;942e
	call nz,cursor_abajo		;9430   ; cursor_abajo: Ventana 3 abajo (hasta 0x50)
	bit 3,(hl)		;9433
	call nz,cursor_derecha		;9435   ; cursor_derecha: Ventana 2 a la derecha (hasta 0x80)
	bit 2,(hl)		;9438
	call nz,cursor_izquierda		;943a   ; cursor_izquierda: Ventana 2 a la izquierda
	bit 4,(hl)		;943d
	ret z			;943f
	ld a,(0a7a8h)		;9440   ; 0xA7A8 teclas del cuadro anterior
	bit 4,a		;9443
	ret nz			;9445
	ld iy,0aaddh		;9446   ; 0xAADD fichas de los objetos sueltos
	ld b,002h		;944a
	ld hl,07ff5h		;944c
	call dispara_objeto		;944f   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;9452
	ld (iy+00ah),015h		;9453
	ld (iy+006h),002h		;9457
	inc (ix+004h)		;945b   ; ficha +0x04 cuenta
	ret			;945e
cursor_sitio:		; El cursor en la ventana que se mueve
	ld a,(0a7edh)		;945f   ; 0xA7ED el desplazamiento vertical
	add a,014h		;9462
	ld (ix+00bh),a		;9464   ; ficha +0x0B la Y
	ld a,(0a7ebh)		;9467   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	add a,00ch		;946a
	ld (ix+00ch),a		;946c   ; ficha +0x0C la X (baja)
	ret			;946f
cursor_arriba:		; Ventana 3 arriba
	ld a,(0a7edh)		;9470   ; 0xA7ED el desplazamiento vertical
	sub 003h		;9473
	ret c			;9475
	ld (0a7edh),a		;9476   ; 0xA7ED el desplazamiento vertical
	jr cursor_sitio		;9479
cursor_abajo:		; Ventana 3 abajo (hasta 0x50)
	ld a,(0a7edh)		;947b   ; 0xA7ED el desplazamiento vertical
	add a,003h		;947e
	cp 050h		;9480
	ret nc			;9482
	ld (0a7edh),a		;9483   ; 0xA7ED el desplazamiento vertical
	jr cursor_sitio		;9486
cursor_izquierda:		; Ventana 2 a la izquierda
	ld a,(0a7ebh)		;9488   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	sub 002h		;948b
	ret c			;948d
	ld (0a7ebh),a		;948e   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	jr cursor_sitio		;9491
cursor_derecha:		; Ventana 2 a la derecha (hasta 0x80)
	ld a,(0a7ebh)		;9493   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	add a,002h		;9496
	cp 080h		;9498
	ret nc			;949a
	ld (0a7ebh),a		;949b   ; 0xA7EB el desplazamiento del fondo (la X de la pantalla)
	jr cursor_sitio		;949e
objetos_presentacion:		; Los 8 objetos de la presentacion (0x80F6, 6 bytes)
	ld b,008h		;94a0
	ld hl,080f6h		;94a2
L_94A5:
	push bc			;94a5
	push hl			;94a6
	ld ix,0a87dh		;94a7   ; 0xA87D la ficha del jugador
	ld iy,0a89dh		;94ab   ; 0xA89D las 22 fichas de los objetos
	ld b,01eh		;94af
	call dispara_objeto		;94b1   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ld (iy+004h),012h		;94b4
	pop hl			;94b8
	ld de,00006h		;94b9
	add hl,de			;94bc
	pop bc			;94bd
	djnz L_94A5		;94be
	ret			;94c0
cuenta_y_sigue:		; Baja la cuenta y, a 0, siguiente estado
	dec (ix+004h)		;94c1   ; ficha +0x04 cuenta
	ret nz			;94c4
	inc (ix+002h)		;94c5   ; ficha +0x02 el estado
	ret			;94c8
fuera_y_borra:		; Fuera de pantalla se borra; si no, se mueve
	bit 6,(ix+000h)		;94c9   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp z,mueve		;94cd   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0xA7B6 y 0xA7B8)
	set 2,(ix+000h)		;94d0   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;94d4

; ----------------------------------------------------------------------
; DATOS letras_titulo: Las letras del titulo grande (8 bytes, desde '0')
;   0x94d5..0x9645  (368 bytes)
DATA_letras_titulo:
	defb 0fbh,0f9h,0feh,0dch,0c8h,0f8h,0f9h,071h	; 94d5  .......q
	defb 087h,01dh,03eh,069h,0f7h,0afh,0c7h,053h	; 94dd  ..>i...S
	defb 0cfh,0e7h,036h,054h,0a1h,0a3h,0a3h,068h	; 94e5  ..6T...h
	defb 09ch,038h,030h,080h,0c0h,080h,000h,000h	; 94ed  .80.....
	defb 000h,000h,000h,000h,000h,001h,08ch,030h	; 94f5  .......0
	defb 018h,018h,018h,05ah,05ah,018h,018h,018h	; 94fd  ...ZZ...
	defb 031h,0f3h,0f2h,0b1h,099h,0fch,036h,003h	; 9505  1.....6.
	defb 0b8h,0beh,0bdh,0a3h,05ch,0e0h,009h,0b0h	; 950d  ....\...
	defb 04ch,018h,090h,020h,000h,0c0h,0c0h,080h	; 9515  L.. ....
	defb 004h,002h,024h,058h,090h,068h,008h,006h	; 951d  ..$X.h..
	defb 0c0h,0e0h,0f4h,07bh,0bbh,053h,0a7h,00ah	; 9525  ...{.S..
	defb 092h,0e7h,026h,00ch,080h,0d0h,0d8h,098h	; 952d  ..&.....
	defb 000h,0ffh,0ffh,055h,000h,000h,06ah,0dfh	; 9535  ...U..j.
	defb 012h,000h,0fah,074h,032h,0fch,086h,0b4h	; 953d  ...t2...
	defb 001h,0a0h,0d4h,07bh,036h,0f2h,0fch,0fch	; 9545  ...{6...
	defb 028h,050h,000h,000h,010h,060h,0c0h,0e0h	; 954d  (P...`..
	defb 060h,033h,073h,031h,000h,000h,009h,01ch	; 9555  `3s1....
	defb 08ah,0fch,076h,030h,0eah,001h,008h,008h	; 955d  ..v0....
	defb 0fch,0fch,0f9h,0f9h,0d9h,0c9h,0f0h,0f2h	; 9565  ........
	defb 040h,080h,0c0h,080h,0c0h,080h,080h,000h	; 956d  @.......
	defb 09dh,081h,042h,0bdh,0c3h,0ffh,0ffh,0ffh	; 9575  ..B.....
	defb 000h,000h,060h,08fh,0ffh,0ffh,0c3h,091h	; 957d  ..`.....
	defb 006h,08ch,08eh,00ch,000h,000h,010h,038h	; 9585  .......8
	defb 000h,018h,000h,0ffh,0ffh,000h,018h,000h	; 958d  ........
	defb 040h,020h,020h,090h,010h,088h,044h,0a2h	; 9595  @  ...D.
	defb 000h,002h,00eh,01eh,03eh,03eh,01dh,06dh	; 959d  ....>>.m
	defb 0f3h,0f3h,0f3h,0e6h,0e7h,0e2h,064h,026h	; 95a5  ......d&
	defb 008h,008h,004h,000h,008h,010h,010h,020h	; 95ad  ....... 
	defb 002h,004h,004h,009h,008h,011h,022h,045h	; 95b5  ......"E
	defb 008h,008h,010h,020h,020h,010h,003h,00fh	; 95bd  ...  ...
	defb 07ah,066h,01fh,02eh,015h,00ah,0c1h,0e0h	; 95c5  zf......
	defb 0e7h,0c6h,0cch,0ceh,0c4h,0c0h,0ceh,0cch	; 95cd  ........
	defb 000h,000h,000h,000h,002h,007h,007h,00eh	; 95d5  ........
	defb 000h,01fh,07fh,075h,020h,000h,000h,003h	; 95dd  ...u ...
	defb 000h,0f8h,0feh,05eh,008h,001h,000h,0c0h	; 95e5  ...^....
	defb 010h,000h,00ch,011h,0cfh,0e4h,0e0h,073h	; 95ed  .......s
	defb 000h,018h,034h,0bdh,0dbh,0dbh,0dbh,0dbh	; 95f5  ..4.....
	defb 020h,000h,030h,0cfh,0ffh,066h,064h,0f9h	; 95fd   .0..fd.
	defb 01fh,01eh,038h,030h,002h,007h,0c7h,08eh	; 9605  ..80....
	defb 0c0h,00eh,03fh,09eh,0edh,0e6h,0f4h,0a0h	; 960d  ..?.....
	defb 00dh,00eh,004h,000h,008h,045h,0e6h,0e5h	; 9615  .....E..
	defb 00ch,011h,022h,039h,025h,024h,002h,002h	; 961d  .."9%$..
	defb 030h,088h,044h,09ch,024h,024h,040h,040h	; 9625  0.D.$$@@
	defb 0b1h,071h,021h,003h,013h,0a3h,067h,0a7h	; 962d  .q!...g.
	defb 099h,042h,07ch,07ah,0b5h,0c3h,0ffh,0ffh	; 9635  .B|z....
	defb 092h,093h,0f3h,089h,08ch,0feh,0ffh,0ffh	; 963d  ........

; ----------------------------------------------------------------------
; DATOS colores_titulo: Los colores de las letras del titulo (8 bytes)
;   0x9645..0x97b5  (368 bytes)
DATA_colores_titulo:
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9645  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 964d  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9655  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 965d  PPPPPPPP
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9665  ........
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; 966d  ........
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9675  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 967d  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9685  PPPPPPPP
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 968d  ........
	defb 0e0h,0e0h,070h,070h,070h,070h,070h,070h	; 9695  ..pppppp
	defb 050h,050h,050h,050h,0e0h,0e0h,070h,070h	; 969d  PPPP..pp
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 96a5  ````````
	defb 0e0h,0c0h,0a0h,030h,030h,020h,020h,020h	; 96ad  ...00   
	defb 070h,050h,050h,050h,050h,050h,050h,050h	; 96b5  pPPPPPPP
	defb 070h,070h,050h,050h,050h,050h,050h,050h	; 96bd  ppPPPPPP
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 96c5  ````````
	defb 020h,0c0h,0c0h,0c0h,0c0h,0e0h,0e0h,0e0h	; 96cd   .......
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 96d5  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 96dd  PPPPPPPP
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 96e5  ````````
	defb 060h,060h,050h,060h,060h,060h,060h,060h	; 96ed  ``P`````
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 96f5  ````````
	defb 0f0h,0a0h,0f0h,090h,080h,0f0h,060h,0f0h	; 96fd  ......`.
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 9705  ........
	defb 050h,0e0h,070h,050h,050h,050h,050h,050h	; 970d  P.pPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9715  PPPPPPPP
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 971d  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 9725  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,050h,050h	; 972d  ......PP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9735  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 973d  PPPPPPPP
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 9745  ````````
	defb 060h,090h,080h,060h,060h,060h,060h,0e0h	; 974d  `..````.
	defb 060h,090h,080h,060h,060h,060h,060h,0e0h	; 9755  `..````.
	defb 0e0h,060h,050h,060h,060h,060h,060h,060h	; 975d  .`P`````
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 9765  ````````
	defb 0e0h,060h,050h,060h,060h,060h,060h,060h	; 976d  .`P`````
	defb 050h,050h,050h,050h,060h,060h,060h,060h	; 9775  PPPP````
	defb 050h,070h,070h,070h,070h,070h,070h,070h	; 977d  Pppppppp
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 9785  ````````
	defb 0b0h,0b0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 978d  ........
	defb 0b0h,0b0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 9795  ........
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 979d  ````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 97a5  ````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 97ad  ````````

; ----------------------------------------------------------------------
; DATOS cifras: Las cifras 0-9 de los textos (8 bytes)
;   0x97b5..0x9805  (80 bytes)
DATA_cifras:
	defb 000h,01eh,021h,021h,000h,042h,042h,03ch	; 97b5  ..!!.BB<
	defb 000h,008h,008h,008h,000h,010h,010h,010h	; 97bd  ........
	defb 000h,01eh,001h,001h,03eh,040h,040h,03ch	; 97c5  ....>@@<
	defb 000h,01eh,001h,001h,03ch,002h,002h,07ch	; 97cd  ....<..|
	defb 000h,021h,021h,021h,01ch,002h,002h,002h	; 97d5  .!!!....
	defb 000h,01eh,020h,020h,01ch,002h,002h,03ch	; 97dd  ..  ...<
	defb 000h,01eh,020h,020h,01ch,042h,042h,03ch	; 97e5  ..  .BB<
	defb 000h,01ch,022h,022h,000h,004h,004h,004h	; 97ed  ..""....
	defb 000h,01eh,021h,021h,01ch,042h,042h,03ch	; 97f5  ..!!.BB<
	defb 000h,01eh,021h,021h,01ch,002h,002h,03ch	; 97fd  ..!!...<

; ----------------------------------------------------------------------
; DATOS letras: Las letras A-Z de los textos (8 bytes)
;   0x9805..0x98d5  (208 bytes)
DATA_letras:
	defb 03ch,07eh,0c6h,044h,0bah,0c6h,0c6h,042h	; 9805  <~.D...B
	defb 03ch,07eh,0c6h,044h,0beh,0c6h,0c4h,078h	; 980d  <~.D...x
	defb 038h,07ch,0c6h,040h,080h,0c2h,0c4h,078h	; 9815  8|.@...x
	defb 038h,07ch,0c6h,046h,086h,0cch,0d8h,070h	; 981d  8|.F...p
	defb 03ch,07eh,0c0h,040h,0b0h,0c2h,0c4h,078h	; 9825  <~.@...x
	defb 03ch,07eh,0c0h,040h,0b0h,0c0h,0c0h,040h	; 982d  <~.@...@
	defb 038h,07ch,0c6h,040h,08ch,0c6h,0c4h,078h	; 9835  8|.@...x
	defb 044h,0c6h,0c6h,044h,0bah,0c6h,0c6h,044h	; 983d  D..D...D
	defb 020h,030h,030h,010h,020h,030h,030h,010h	; 9845   00. 00.
	defb 008h,00ch,00ch,004h,088h,0cch,0cch,078h	; 984d  .......x
	defb 046h,0cch,0d8h,078h,08ch,0c6h,0c6h,044h	; 9855  F..x...D
	defb 040h,0c0h,0c0h,040h,080h,0c2h,0c4h,078h	; 985d  @..@...x
	defb 044h,0eeh,0feh,054h,082h,0c6h,0c6h,044h	; 9865  D..T...D
	defb 03ch,07eh,0c6h,044h,082h,0c6h,0c6h,044h	; 986d  <~.D...D
	defb 03ch,07eh,0c6h,044h,082h,0c6h,0cch,078h	; 9875  <~.D...x
	defb 03ch,07eh,0c6h,046h,0bch,0c0h,0c0h,040h	; 987d  <~.F...@
	defb 03ch,07eh,0c6h,046h,082h,0c8h,06eh,004h	; 9885  <~.F..n.
	defb 03ch,07eh,0c6h,046h,0bch,0d8h,0ceh,044h	; 988d  <~.F...D
	defb 038h,07ch,0c6h,0c0h,07ch,006h,0cch,078h	; 9895  8|..|..x
	defb 07eh,0fch,030h,010h,020h,030h,030h,010h	; 989d  ~.0. 00.
	defb 044h,0c6h,0c6h,046h,086h,0c6h,0cch,078h	; 98a5  D..F...x
	defb 044h,0c6h,0c6h,046h,08ch,0d8h,0f0h,060h	; 98ad  D..F...`
	defb 044h,0c6h,0c6h,044h,092h,0feh,0eeh,044h	; 98b5  D..D...D
	defb 040h,0c6h,06ch,038h,038h,06ch,0c6h,044h	; 98bd  @.l88l.D
	defb 044h,0c6h,0c6h,064h,03ah,006h,04ch,038h	; 98c5  D..d:.L8
	defb 07ch,0feh,00ch,008h,020h,062h,0c4h,078h	; 98cd  |... b.x

; ----------------------------------------------------------------------
; DATOS texto_titulo: El titulo grande: 11 filas de 14 letras de 0x94D5 (MUTAN
;   ZONE y el rotulo)
;   0x98d5..0x996f  (154 bytes)
DATA_texto_titulo:
	defb 030h,031h,032h,033h,034h,034h,035h,000h,000h,000h,000h,000h,000h,000h	; 98d5  0123445.......
	defb 036h,037h,038h,039h,034h,034h,035h,000h,000h,000h,000h,000h,000h,000h	; 98e3  6789445.......
	defb 03ah,03bh,000h,03dh,034h,034h,035h,000h,000h,000h,000h,000h,000h,000h	; 98f1  :;.=445.......
	defb 03eh,03fh,000h,041h,034h,034h,035h,000h,000h,000h,000h,000h,000h,000h	; 98ff  >?.A445.......
	defb 042h,043h,000h,039h,039h,034h,035h,000h,000h,000h,000h,000h,000h,000h	; 990d  BC.9945.......
	defb 04ah,000h,000h,039h,039h,034h,035h,000h,000h,000h,000h,000h,000h,000h	; 991b  J..9945.......
	defb 04fh,000h,000h,039h,034h,034h,047h,047h,047h,047h,047h,047h,047h,049h	; 9929  O..944GGGGGGGI
	defb 04fh,000h,000h,000h,000h,000h,04bh,04bh,04bh,04bh,04bh,04bh,04dh,04eh	; 9937  O.....KKKKKKMN
	defb 04fh,000h,000h,000h,050h,051h,052h,053h,045h,054h,045h,055h,056h,051h	; 9945  O...PQRSETEUVQ
	defb 04fh,000h,000h,000h,058h,059h,05ah,05bh,044h,05ch,044h,05dh,05eh,059h	; 9953  O...XYZ[D\D]^Y
	defb 057h,000h,000h,000h,046h,04ch,048h,040h,03ch,03ch,03ch,03ch,046h,04ch	; 9961  W...FLH@<<<<FL

; ----------------------------------------------------------------------
; DATOS texto_tiempo: 0xFF, fila 0, columna 0x12, 'TIEMPO 120' y 0: el texto
;   del minijuego
;   0x996f..0x997d  (14 bytes)
DATA_texto_tiempo:
	defb 0ffh,000h,012h,054h,049h,045h,04dh,050h,04fh,020h,031h,032h,030h,000h	; 996f  ...TIEMPO 120.

; ----------------------------------------------------------------------
; DATOS objetos_presentacion_l: Los objetos de la presentacion (tipo, Y, X):
;   el cursor y dos mas
;   0x997d..0x998a  (13 bytes)
DATA_objetos_presentacion_l:
	defb 030h,014h,00ch,000h,033h,000h,000h,000h,034h,000h,000h,000h,0ffh	; 997d  0...3...4....

; ----------------------------------------------------------------------
; DATOS anims_presentacion: Dos animaciones de la presentacion (0x998A y
;   0x998D)
;   0x998a..0x9990  (6 bytes)
DATA_anims_presentacion:
	defb 002h,000h,003h,002h,000h,003h	; 998a

; ======================================================================
; CODIGO 0x9990..0x99dc  (76 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== TEXTOS EN LA ZONA DE JUEGO =====
; ----------------------------------------------------------------------
escribe_cadena:		; Escribe la cadena IY en el bufer: 0xFF fila columna cambia de sitio, 0x20 deja hueco, 0 acaba
	ld a,(iy+000h)		;9990
	or a			;9993   ; 0: fin
	ret z			;9994
	cp 0ffh		;9995   ; 0xFF: posicion nueva
	jr nz,L_99AB		;9997
	ld b,(iy+001h)		;9999
	ld c,(iy+002h)		;999c
	ld de,00003h		;999f
	add iy,de		;99a2
	call direccion_bufer		;99a4   ; la direccion en el bufer
	ld (0a7b3h),de		;99a7   ; 0xA7B3 donde se escribe la cadena (columna, fila)
L_99AB:
	ld de,(0a7b3h)		;99ab   ; 0xA7B3 donde se escribe la cadena (columna, fila)
	ld a,(iy+000h)		;99af
	cp 020h		;99b2   ; el espacio no se pinta
	call nz,pinta_letra_bufer		;99b4   ; pinta_letra_bufer: La letra A en el bufer, en DE
	ld de,(0a7b3h)		;99b7   ; 0xA7B3 donde se escribe la cadena (columna, fila)
	inc de			;99bb   ; una columna mas
	ld (0a7b3h),de		;99bc   ; 0xA7B3 donde se escribe la cadena (columna, fila)
	inc iy		;99c0
	jr escribe_cadena		;99c2
letra:		; HL = el dibujo de 8 bytes de la letra A: cifras desde 0x97B5 (de '0'), letras desde 0x9805 (de 'A')
	ld h,000h		;99c4   ; para las cifras
	cp 041h		;99c6   ; de 'A' en adelante, la tabla de letras
	jr nc,L_99D5		;99c8
	ld bc,097b5h		;99ca   ; la tabla de cifras: desde '0'
	sub 030h		;99cd
ocho_por:		; HL = BC + 8*L
	ld l,a			;99cf   ; * 8
	add hl,hl			;99d0
	add hl,hl			;99d1
	add hl,hl			;99d2
	add hl,bc			;99d3
	ret			;99d4
L_99D5:
	sub 041h		;99d5   ; las letras, desde 'A'
	ld bc,09805h		;99d7
	jr ocho_por		;99da

; ----------------------------------------------------------------------
; DATOS byte_99dc: un byte suelto entre dos rutinas (0xF5): no lo lee nadie
;   0x99dc..0x99dd  (1 bytes)
DATA_byte_99dc:
	defb 0f5h	; 99dc

; ======================================================================
; CODIGO 0x99dd..0x9c2b  (590 bytes)
; ======================================================================


letra_en_bufer:		; Pinta la letra de la pila en la zona de juego, en la fila B y columna C
	call direccion_bufer		;99dd   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	pop af			;99e0
pinta_letra_bufer:		; La letra A en el bufer, en DE
	call letra		;99e1   ; letra: HL = el dibujo de 8 bytes de la letra A: cifras desde 0x97B5 (de '0'),
	jp copia_8_filas		;99e4   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
escribe_letra:		; Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufer, si no en la VRAM
	push af			;99e7
	ld a,b			;99e8
	cp 080h		;99e9   ; fila 0x80 en adelante: el marcador, directo a la VRAM
	jr c,letra_en_bufer		;99eb
	call direccion_vram		;99ed   ; la direccion de VRAM
	pop af			;99f0
	call letra		;99f1   ; letra: HL = el dibujo de 8 bytes de la letra A: cifras desde 0x97B5 (de '0'),
	call vram_8		;99f4   ; vram_8: Escribe 8 bytes de HL en la VRAM, en DE
	ret			;99f7
vram_8:		; Escribe 8 bytes de HL en la VRAM, en DE
	di			;99f8
	ld a,e			;99f9
	out (099h),a		;99fa
	ld a,d			;99fc
	and 03fh		;99fd
	or 040h		;99ff
	out (099h),a		;9a01
	ex (sp),hl			;9a03   ; tiempo para el VDP
	ex (sp),hl			;9a04
	ld b,008h		;9a05
vram_8_bucle:		; Los 8 bytes
	ld a,(hl)			;9a07
	out (098h),a		;9a08   ; al VDP
	inc hl			;9a0a
	djnz vram_8_bucle		;9a0b   ; ocho veces
	ei			;9a0d
	ret			;9a0e
copia_8_filas:		; Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
	ex de,hl			;9a0f
	ld bc,00020h		;9a10
	ld a,(de)			;9a13   ; un byte del dibujo
	ld (hl),a			;9a14   ; fila 1
	inc de			;9a15
	add hl,bc			;9a16   ; la fila de abajo
	ld a,(de)			;9a17   ; un byte del dibujo
	ld (hl),a			;9a18   ; fila 2
	inc de			;9a19
	add hl,bc			;9a1a   ; la fila de abajo
	ld a,(de)			;9a1b   ; un byte del dibujo
	ld (hl),a			;9a1c   ; fila 3
	inc de			;9a1d
	add hl,bc			;9a1e   ; la fila de abajo
	ld a,(de)			;9a1f   ; un byte del dibujo
	ld (hl),a			;9a20   ; fila 4
	inc de			;9a21
	add hl,bc			;9a22   ; la fila de abajo
	ld a,(de)			;9a23   ; un byte del dibujo
	ld (hl),a			;9a24   ; fila 5
	inc de			;9a25
	add hl,bc			;9a26   ; la fila de abajo
	ld a,(de)			;9a27   ; un byte del dibujo
	ld (hl),a			;9a28   ; fila 6
	inc de			;9a29
	add hl,bc			;9a2a   ; la fila de abajo
	ld a,(de)			;9a2b   ; un byte del dibujo
	ld (hl),a			;9a2c   ; fila 7
	inc de			;9a2d
	add hl,bc			;9a2e   ; la fila de abajo
	ld a,(de)			;9a2f   ; un byte del dibujo
	ld (hl),a			;9a30   ; fila 8
	ret			;9a31
letra_media:		; La letra HL pintada medio caracter a la derecha: 4 pixeles en el byte DE y 4 en el siguiente
	push iy		;9a32   ; IY = el bufer
	push de			;9a34
	pop iy		;9a35
	ld b,008h		;9a37
letra_media_fila:		; Una fila de la letra corrida 4 pixeles
	ld a,(iy+000h)		;9a39   ; se queda la mitad izquierda del primer byte
	and 0f0h		;9a3c
	ld d,a			;9a3e
	ld a,(hl)			;9a3f   ; la fila de la letra con las mitades cambiadas
	rrca			;9a40
	rrca			;9a41
	rrca			;9a42
	rrca			;9a43
	ld e,a			;9a44
	and 00fh		;9a45
	or d			;9a47
	ld (iy+000h),a		;9a48   ; su mitad izquierda va a la derecha del primer byte
	ld a,(iy+001h)		;9a4b   ; y la derecha del segundo
	and 00fh		;9a4e
	ld d,a			;9a50
	ld a,e			;9a51
	and 0f0h		;9a52
	or d			;9a54
	ld (iy+001h),a		;9a55   ; su mitad derecha a la izquierda del segundo
	ld de,00020h		;9a58   ; la fila siguiente del bufer
	add iy,de		;9a5b
	inc hl			;9a5d
	djnz letra_media_fila		;9a5e
	pop iy		;9a60
	ret			;9a62
pinta_8_girado:		; Pinta 8 filas de DE en el bufer HL con las mitades de cada byte cambiadas: mascara C, color B
	ex de,hl			;9a63
	ld a,(hl)			;9a64   ; borra lo que tapa
	and c			;9a65   ; fila 1: lo de debajo con la mascara
	ld (hl),a			;9a66
	ld a,(de)			;9a67   ; el byte del dibujo
	rlca			;9a68   ; las dos mitades cambiadas (4 rlca)
	rlca			;9a69
	rlca			;9a6a
	rlca			;9a6b
	and b			;9a6c   ; lo que pinta
	or (hl)			;9a6d   ; y el dibujo encima
	ld (hl),a			;9a6e
	inc de			;9a6f   ; el siguiente byte del dibujo
	ld a,l			;9a70   ; fila siguiente
	add a,020h		;9a71
	ld l,a			;9a73   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9a74
	and c			;9a75   ; fila 2: lo de debajo con la mascara
	ld (hl),a			;9a76
	ld a,(de)			;9a77   ; el byte del dibujo
	rlca			;9a78   ; las dos mitades cambiadas (4 rlca)
	rlca			;9a79
	rlca			;9a7a
	rlca			;9a7b
	and b			;9a7c   ; lo que pinta
	or (hl)			;9a7d   ; y el dibujo encima
	ld (hl),a			;9a7e
	inc de			;9a7f   ; el siguiente byte del dibujo
	ld a,020h		;9a80
	add a,l			;9a82
	ld l,a			;9a83   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9a84
	and c			;9a85   ; fila 3: lo de debajo con la mascara
	ld (hl),a			;9a86
	ld a,(de)			;9a87   ; el byte del dibujo
	rlca			;9a88   ; las dos mitades cambiadas (4 rlca)
	rlca			;9a89
	rlca			;9a8a
	rlca			;9a8b
	and b			;9a8c   ; lo que pinta
	or (hl)			;9a8d   ; y el dibujo encima
	ld (hl),a			;9a8e
	inc de			;9a8f   ; el siguiente byte del dibujo
	ld a,l			;9a90
	add a,020h		;9a91
	ld l,a			;9a93   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9a94
	and c			;9a95   ; fila 4: lo de debajo con la mascara
	ld (hl),a			;9a96
	ld a,(de)			;9a97   ; el byte del dibujo
	rlca			;9a98   ; las dos mitades cambiadas (4 rlca)
	rlca			;9a99
	rlca			;9a9a
	rlca			;9a9b
	and b			;9a9c   ; lo que pinta
	or (hl)			;9a9d   ; y el dibujo encima
	ld (hl),a			;9a9e
	inc de			;9a9f   ; el siguiente byte del dibujo
	ld a,l			;9aa0
	add a,020h		;9aa1
	ld l,a			;9aa3   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9aa4
	and c			;9aa5   ; fila 5: lo de debajo con la mascara
	ld (hl),a			;9aa6
	ld a,(de)			;9aa7   ; el byte del dibujo
	rlca			;9aa8   ; las dos mitades cambiadas (4 rlca)
	rlca			;9aa9
	rlca			;9aaa
	rlca			;9aab
	and b			;9aac   ; lo que pinta
	or (hl)			;9aad   ; y el dibujo encima
	ld (hl),a			;9aae
	inc de			;9aaf   ; el siguiente byte del dibujo
	ld a,l			;9ab0
	add a,020h		;9ab1
	ld l,a			;9ab3   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9ab4
	and c			;9ab5   ; fila 6: lo de debajo con la mascara
	ld (hl),a			;9ab6
	ld a,(de)			;9ab7   ; el byte del dibujo
	rlca			;9ab8   ; las dos mitades cambiadas (4 rlca)
	rlca			;9ab9
	rlca			;9aba
	rlca			;9abb
	and b			;9abc   ; lo que pinta
	or (hl)			;9abd   ; y el dibujo encima
	ld (hl),a			;9abe
	inc de			;9abf   ; el siguiente byte del dibujo
	ld a,l			;9ac0
	add a,020h		;9ac1
	ld l,a			;9ac3   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9ac4
	and c			;9ac5   ; fila 7: lo de debajo con la mascara
	ld (hl),a			;9ac6
	ld a,(de)			;9ac7   ; el byte del dibujo
	rlca			;9ac8   ; las dos mitades cambiadas (4 rlca)
	rlca			;9ac9
	rlca			;9aca
	rlca			;9acb
	and b			;9acc   ; lo que pinta
	or (hl)			;9acd   ; y el dibujo encima
	ld (hl),a			;9ace
	inc de			;9acf   ; el siguiente byte del dibujo
	ld a,l			;9ad0
	add a,020h		;9ad1
	ld l,a			;9ad3   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9ad4
	and c			;9ad5   ; fila 8: lo de debajo con la mascara
	ld (hl),a			;9ad6
	ld a,(de)			;9ad7   ; el byte del dibujo
	rlca			;9ad8   ; las dos mitades cambiadas (4 rlca)
	rlca			;9ad9
	rlca			;9ada
	rlca			;9adb
	and b			;9adc   ; lo que pinta
	or (hl)			;9add   ; y el dibujo encima
	ld (hl),a			;9ade
	ret			;9adf
pinta_8:		; Pinta 8 filas de DE en el bufer HL: lo de HL se queda con la mascara C y se le suma el dibujo con B
	ex de,hl			;9ae0
	ld a,(hl)			;9ae1   ; borra lo que tapa
	and c			;9ae2   ; fila 1: lo de debajo con la mascara
	ld (hl),a			;9ae3
	ld a,(de)			;9ae4   ; el byte del dibujo
	and b			;9ae5   ; lo que pinta
	or (hl)			;9ae6   ; y el dibujo encima
	ld (hl),a			;9ae7
	inc de			;9ae8   ; el siguiente byte del dibujo
	ld a,l			;9ae9   ; fila siguiente
	add a,020h		;9aea
	ld l,a			;9aec   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9aed
	and c			;9aee   ; fila 2: lo de debajo con la mascara
	ld (hl),a			;9aef
	ld a,(de)			;9af0   ; el byte del dibujo
	and b			;9af1   ; lo que pinta
	or (hl)			;9af2   ; y el dibujo encima
	ld (hl),a			;9af3
	inc de			;9af4   ; el siguiente byte del dibujo
	ld a,l			;9af5
	add a,020h		;9af6
	ld l,a			;9af8   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9af9
	and c			;9afa   ; fila 3: lo de debajo con la mascara
	ld (hl),a			;9afb
	ld a,(de)			;9afc   ; el byte del dibujo
	and b			;9afd   ; lo que pinta
	or (hl)			;9afe   ; y el dibujo encima
	ld (hl),a			;9aff
	inc de			;9b00   ; el siguiente byte del dibujo
	ld a,l			;9b01
	add a,020h		;9b02
	ld l,a			;9b04   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9b05
	and c			;9b06   ; fila 4: lo de debajo con la mascara
	ld (hl),a			;9b07
	ld a,(de)			;9b08   ; el byte del dibujo
	and b			;9b09   ; lo que pinta
	or (hl)			;9b0a   ; y el dibujo encima
	ld (hl),a			;9b0b
	inc de			;9b0c   ; el siguiente byte del dibujo
	ld a,l			;9b0d
	add a,020h		;9b0e
	ld l,a			;9b10   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9b11
	and c			;9b12   ; fila 5: lo de debajo con la mascara
	ld (hl),a			;9b13
	ld a,(de)			;9b14   ; el byte del dibujo
	and b			;9b15   ; lo que pinta
	or (hl)			;9b16   ; y el dibujo encima
	ld (hl),a			;9b17
	inc de			;9b18   ; el siguiente byte del dibujo
	ld a,l			;9b19
	add a,020h		;9b1a
	ld l,a			;9b1c   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9b1d
	and c			;9b1e   ; fila 6: lo de debajo con la mascara
	ld (hl),a			;9b1f
	ld a,(de)			;9b20   ; el byte del dibujo
	and b			;9b21   ; lo que pinta
	or (hl)			;9b22   ; y el dibujo encima
	ld (hl),a			;9b23
	inc de			;9b24   ; el siguiente byte del dibujo
	ld a,l			;9b25
	add a,020h		;9b26
	ld l,a			;9b28   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9b29
	and c			;9b2a   ; fila 7: lo de debajo con la mascara
	ld (hl),a			;9b2b
	ld a,(de)			;9b2c   ; el byte del dibujo
	and b			;9b2d   ; lo que pinta
	or (hl)			;9b2e   ; y el dibujo encima
	ld (hl),a			;9b2f
	inc de			;9b30   ; el siguiente byte del dibujo
	ld a,l			;9b31
	add a,020h		;9b32
	ld l,a			;9b34   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9b35
	and c			;9b36   ; fila 8: lo de debajo con la mascara
	ld (hl),a			;9b37
	ld a,(de)			;9b38   ; el byte del dibujo
	and b			;9b39   ; lo que pinta
	or (hl)			;9b3a   ; y el dibujo encima
	ld (hl),a			;9b3b
	ret			;9b3c

; ----------------------------------------------------------------------
; ===== LA BIOS, LA VRAM Y LAS TECLAS =====
; ----------------------------------------------------------------------
llama_bios:		; Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la pagina 0 tiene el juego
	ex af,af'			;9b3d
	push af			;9b3e
	ex af,af'			;9b3f
	push iy		;9b40
	ld iy,(0fcc0h)		;9b42   ; IY alto = la ranura de la BIOS
	call 0001ch		;9b46   ; CALSLT: el cargador lo deja en 0xC05B
	pop iy		;9b49
	ex af,af'			;9b4b
	pop af			;9b4c
	ex af,af'			;9b4d
	ret			;9b4e
vuelca_zona:		; La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM: 16 filas de 30 caracteres
	ld hl,0b000h		;9b4f
	ld de,00408h		;9b52   ; desde el caracter 0x81 de cada tercio de la pantalla
	ld b,010h		;9b55   ; 16 filas de caracteres de 8 pixeles
	ld c,020h		;9b57   ; el bufer tiene 32 bytes por fila de pixeles
vuelca_fila:		; Una fila de 30 caracteres de la zona
	push bc			;9b59
	push hl			;9b5a
	di			;9b5b
	ld a,e			;9b5c   ; la direccion de VRAM de la fila
	out (099h),a		;9b5d
	ld a,d			;9b5f
	and 03fh		;9b60
	or 040h		;9b62
	out (099h),a		;9b64
	ex (sp),hl			;9b66   ; tiempo para el VDP
	ex (sp),hl			;9b67
	ld b,01eh		;9b68   ; 30 columnas
vuelca_caracter:		; Los 8 bytes de un caracter de la zona de juego
	push bc			;9b6a
	push hl			;9b6b
	ld b,008h		;9b6c   ; sus 8 bytes, cada uno de una fila del bufer
L_9B6E:
	ld a,(hl)			;9b6e   ; un byte de cada fila del bufer: el caracter, de arriba abajo
	out (098h),a		;9b6f
	ld a,l			;9b71
	add a,c			;9b72   ; 32 bytes mas alla
	ld l,a			;9b73
	djnz L_9B6E		;9b74
	pop hl			;9b76   ; la siguiente columna del bufer
	pop bc			;9b77
	inc hl			;9b78
	djnz vuelca_caracter		;9b79
	ei			;9b7b   ; la fila siguiente: 8 filas mas en el bufer y 256 bytes en la VRAM
	pop hl			;9b7c
	inc h			;9b7d   ; bufer: 8 filas abajo; VRAM: 256 bytes adelante
	inc d			;9b7e
	pop bc			;9b7f
	djnz vuelca_fila		;9b80
	ret			;9b82
color_zona_inicial:		; La zona de juego en blanco sobre negro (0xE0)
	ld a,0e0h		;9b83
	jr L_9B8A		;9b85
color_zona:		; La zona de juego con el color de 0x9F3F (dibujo y fondo)
	ld a,(09f3fh)		;9b87   ; 0x9F3F el color de la zona de juego
L_9B8A:
	ld hl,02408h		;9b8a   ; la tabla de colores de la zona: 0x2408, 16 filas de 0xF0 bytes
	ld b,010h		;9b8d
L_9B8F:
	push bc			;9b8f
	push hl			;9b90
	push af			;9b91
	ld bc,000f0h		;9b92
	ld ix,00056h		;9b95   ; FILVRM
	call llama_bios		;9b99   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	pop af			;9b9c
	pop hl			;9b9d
	inc h			;9b9e
	pop bc			;9b9f
	djnz L_9B8F		;9ba0
	ret			;9ba2
escribe_psg:		; Escribe C en el registro A del PSG
	out (0a0h),a		;9ba3   ; el registro
	push af			;9ba5
	ld a,c			;9ba6   ; el valor
	out (0a1h),a		;9ba7
	pop af			;9ba9
	ret			;9baa
tecla:		; NZ si esta pulsada la tecla E (mascara) de la fila A del teclado
	ld ix,00141h		;9bab   ; SNSMAT
	call llama_bios		;9baf   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	xor 0ffh		;9bb2   ; pulsada = bit a 1
	and e			;9bb4
	ret			;9bb5
lee_mandos:		; 0xA7A7 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 disparo, 5 ENTER, 6 STOP, 7 BS
	xor a			;9bb6
	ld (0a7a7h),a		;9bb7   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ld b,003h		;9bba   ; los dos mandos y los cursores (GTSTCK 2, 1 y 0)
L_9BBC:
	push bc			;9bbc
	ld a,b			;9bbd
	dec a			;9bbe
	ld ix,000d5h		;9bbf   ; IX = GTSTCK de la BIOS
	call llama_bios		;9bc3   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	or a			;9bc6
	call nz,direccion_a_bits		;9bc7   ; la direccion, a bits
	pop bc			;9bca
	ld a,b			;9bcb
	dec a			;9bcc
	push bc			;9bcd
	ld ix,000d8h		;9bce   ; y el boton (GTTRIG)
	call llama_bios		;9bd2   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	or a			;9bd5
	call nz,boton_pulsado		;9bd6   ; boton_pulsado: El boton del mando: bit 4 (disparo)
	pop bc			;9bd9
	djnz L_9BBC		;9bda
	ld hl,07c0ah		;9bdc   ; las teclas de 0x7C0A: BS STOP ENTER espacio P O A Q
	call lee_teclas		;9bdf   ; lee_teclas: A = las teclas de la tabla HL (cuantas, y por cada una mascara y fila)
	ld bc,(0a7a7h)		;9be2   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	or c			;9be6
	ld (0a7a7h),a		;9be7   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ld a,007h		;9bea   ; TAB (fila 7, bit 3) hace lo mismo que ENTER
	ld e,008h		;9bec
	call tecla		;9bee   ; tecla: NZ si esta pulsada la tecla E (mascara) de la fila A del teclado
	ld a,(0a7a7h)		;9bf1   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret z			;9bf4
	set 5,a		;9bf5
	ld (0a7a7h),a		;9bf7   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret			;9bfa
lee_teclas:		; A = las teclas de la tabla HL (cuantas, y por cada una mascara y fila): la primera en el bit alto
	ld c,000h		;9bfb
	ld b,(hl)			;9bfd
L_9BFE:
	inc hl			;9bfe
	ld e,(hl)			;9bff
	inc hl			;9c00
	ld a,(hl)			;9c01
	rlc c		;9c02   ; un bit mas
	push bc			;9c04
	push hl			;9c05
	call tecla		;9c06   ; tecla: NZ si esta pulsada la tecla E (mascara) de la fila A del teclado
	pop hl			;9c09
	pop bc			;9c0a
	jr z,L_9C0F		;9c0b
	set 0,c		;9c0d   ; pulsada
L_9C0F:
	djnz L_9BFE		;9c0f
	ld a,c			;9c11
	ret			;9c12
direccion_a_bits:		; La direccion A de GTSTCK (1-8) a bits, con la tabla de 0x9C2B
	ld hl,nada		;9c13
	ld b,a			;9c16
L_9C17:
	inc hl			;9c17
	djnz L_9C17		;9c18
	ld a,(0a7a7h)		;9c1a   ; se suma a lo pulsado
	or (hl)			;9c1d
	ld (0a7a7h),a		;9c1e   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret			;9c21
boton_pulsado:		; El boton del mando: bit 4 (disparo)
	ld a,(0a7a7h)		;9c22   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	set 4,a		;9c25
	ld (0a7a7h),a		;9c27   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
nada:		; ret
	ret			;9c2a

; ----------------------------------------------------------------------
; DATOS bits_direccion: GTSTCK 1-8 a bits: arriba 1, arriba-der 9, der 8,
;   abajo-der 0x0A, abajo 2, abajo-izq 6, izq 4, arriba-izq 5
;   0x9c2b..0x9c33  (8 bytes)
DATA_bits_direccion:
	defb 001h,009h,008h,00ah,002h,006h,004h,005h	; 9c2b  ........

; ======================================================================
; CODIGO 0x9c33..0x9f23  (752 bytes)
; ======================================================================


colores_6_filas:		; Rellena con A seis tiras de 0x70 bytes de la tabla de colores desde 0x2648
	ld hl,02648h		;9c33   ; la tabla de colores de la zona: 6 filas de caracteres desde 0x2648
	ld b,006h		;9c36
colores_fila:		; 0x70 bytes de color de una fila
	push bc			;9c38
	push hl			;9c39
	ld b,070h		;9c3a   ; 0x70 bytes por fila
	di			;9c3c
	push af			;9c3d
	ld a,l			;9c3e   ; la direccion de escritura, en dos mitades
	out (099h),a		;9c3f
	ld a,h			;9c41
	and 03fh		;9c42
	or 040h		;9c44
	out (099h),a		;9c46
	ex (sp),hl			;9c48   ; tiempo para el VDP
	ex (sp),hl			;9c49
	pop af			;9c4a
colores_byte:		; Un byte de color
	out (098h),a		;9c4b
	inc hl			;9c4d   ; el siguiente byte
	djnz colores_byte		;9c4e
	ei			;9c50   ; la fila siguiente (256 bytes)
	pop hl			;9c51
	pop bc			;9c52
	inc h			;9c53
	djnz colores_fila		;9c54
	ret			;9c56
L_9C57:
	jp rellena_vram		;9c57   ; rellena_vram: Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes)
truco_charly:		; Con C+H+A+R+L+Y pulsadas a la vez (tabla 0x822F), morir no quita vidas: 0xA7AC = 0
	ld hl,0822fh		;9c5a
	call lee_teclas		;9c5d   ; las seis teclas
	cp 03fh		;9c60   ; las seis a la vez
	ret nz			;9c62
	xor a			;9c63
	ld (0a7ach),a		;9c64   ; 0xA7AC vidas que quita una muerte (1; 0 con el truco CHARLY)
	ret			;9c67
truco_egos:		; Con E+G+O+S pulsadas a la vez (tabla 0x823C), 0xA7A9 = 0xFF: el choque con un enemigo no mata
	ld hl,0823ch		;9c68
	call lee_teclas		;9c6b   ; lee_teclas: A = las teclas de la tabla HL (cuantas, y por cada una mascara y fila)
	cp 00fh		;9c6e   ; las cuatro a la vez
	ret nz			;9c70
	ld a,0ffh		;9c71   ; la misma marca que pone el choque (0x4C6C): ya tocado
	ld (0a7a9h),a		;9c73   ; 0xA7A9 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	ret			;9c76
rellena_vram:		; Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes) y C filas
	push bc			;9c77
	srl b		;9c78
L_9C7A:
	push bc			;9c7a
	push af			;9c7b
	push hl			;9c7c
	ld de,00008h		;9c7d
L_9C80:
	call vram_1		;9c80   ; un byte de cada caracter
	add hl,de			;9c83
	djnz L_9C80		;9c84
	pop hl			;9c86
	call siguiente_columna		;9c87   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	pop af			;9c8a
	pop bc			;9c8b
	dec c			;9c8c
	jr nz,L_9C7A		;9c8d
	pop bc			;9c8f
	ret			;9c90
rellena_bufer:		; Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
	srl b		;9c91
L_9C93:
	push bc			;9c93
	push af			;9c94
	push hl			;9c95
L_9C96:
	ld (hl),a			;9c96   ; la fila
	inc hl			;9c97
	djnz L_9C96		;9c98
	pop hl			;9c9a   ; fila siguiente
	call bajar_fila		;9c9b   ; bajar_fila: HL + 32
	pop af			;9c9e
	pop bc			;9c9f
	dec c			;9ca0
	jr nz,L_9C93		;9ca1
	ret			;9ca3
vram_1:		; Escribe A en la VRAM, en HL
	di			;9ca4   ; la direccion de escritura
	push af			;9ca5
	ld a,l			;9ca6
	out (099h),a		;9ca7
	ld a,h			;9ca9
	and 03fh		;9caa
	or 040h		;9cac
	out (099h),a		;9cae
	ex (sp),hl			;9cb0   ; tiempo para el VDP
	ex (sp),hl			;9cb1
	pop af			;9cb2
	out (098h),a		;9cb3   ; el dato
	ei			;9cb5
	ret			;9cb6
borra_bufer:		; La zona de juego entera (0xB000, 128 filas de 32 bytes) a cero
	ld hl,0b000h		;9cb7
	xor a			;9cba
	ld c,080h		;9cbb
	ld b,040h		;9cbd
	jr rellena_bufer		;9cbf
borra_barra:		; La barra del marcador (VRAM 0x1476, 20 caracteres) a cero
	ld hl,01476h		;9cc1
	ld c,014h		;9cc4
	ld b,008h		;9cc6
	xor a			;9cc8
	jp rellena_vram		;9cc9   ; rellena_vram: Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes)
dibuja_barra:		; La barra: si el reloj corre (0x4EB3), sus 20 caracteres desde DE; si no, la vacia
	call reloj_corre		;9ccc   ; reloj_corre: NZ si el reloj de la barra corre (y no esta el objeto de 0xA88D en el
	jr z,barra_vacia		;9ccf
	ld hl,01476h		;9cd1
	ex de,hl			;9cd4
	ld a,014h		;9cd5
L_9CD7:
	ex af,af'			;9cd7   ; cada caracter de la barra
	push hl			;9cd8
	push de			;9cd9
	ld b,004h		;9cda
	ex de,hl			;9cdc
L_9CDD:
	ld a,(de)			;9cdd   ; 4 bytes
	call vram_1		;9cde   ; vram_1: Escribe A en la VRAM, en HL
	ld a,008h		;9ce1
	add a,l			;9ce3
	ld l,a			;9ce4
	inc de			;9ce5
	djnz L_9CDD		;9ce6
	ex de,hl			;9ce8
	pop hl			;9ce9
	call siguiente_columna		;9cea   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	ex de,hl			;9ced
	pop hl			;9cee
	call bajar_fila		;9cef   ; bajar_fila: HL + 32
	ex af,af'			;9cf2
	dec a			;9cf3
	jr nz,L_9CD7		;9cf4
	ei			;9cf6
	ret			;9cf7
barra_vacia:		; Vacia la barra y sube 0xA7CC
	ld hl,01476h		;9cf8
	ld a,(0a7cch)		;9cfb   ; 0xA7CC barras vacias
	inc a			;9cfe
	ld (0a7cch),a		;9cff   ; 0xA7CC barras vacias
	ld c,014h		;9d02
	ld b,008h		;9d04
	jp rellena_vram		;9d06   ; rellena_vram: Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes)
bajar_fila:		; HL + 32
	ld a,020h		;9d09   ; una fila del bufer: 32 bytes
	add a,l			;9d0b
	ld l,a			;9d0c
	ret nc			;9d0d
	inc h			;9d0e
	ret			;9d0f
siguiente_columna:		; La direccion de VRAM del caracter de la derecha (8 bytes mas, con la fila dentro)
	inc l			;9d10   ; el siguiente byte del caracter
	ld a,l			;9d11
	and 007h		;9d12
	ret nz			;9d14   ; al pasar de 8: el caracter de la derecha
	dec l			;9d15
	ld a,l			;9d16
	and 0f8h		;9d17
	ld l,a			;9d19
	inc h			;9d1a
	ret			;9d1b
pinta_barra:		; Pinta la barra: los segmentos gastados (20 - 0xA7C9) con 0x9F y los que quedan con 0x60
	ld hl,014b6h		;9d1c
	ld a,014h		;9d1f
	ld de,(0a7c9h)		;9d21   ; segmentos que quedan
	sub e			;9d25
	ld c,a			;9d26
	ld b,002h		;9d27
	jr z,L_9D30		;9d29
	ld a,09fh		;9d2b   ; los gastados
	call quita_bits_vram		;9d2d   ; quita_bits_vram: AND A en un rectangulo de la VRAM: RDVRM, AND, escribe
L_9D30:
	ld a,014h		;9d30
	sub c			;9d32
	ret z			;9d33
	ld c,a			;9d34
	ld a,060h		;9d35
	jp pon_bits_vram		;9d37   ; pon_bits_vram: OR A en un rectangulo de la VRAM (B columnas, C filas): RDVRM, OR, esc
pon_bits_vram:		; OR A en un rectangulo de la VRAM (B columnas, C filas): RDVRM, OR, escribe
	push ix		;9d3a
	push bc			;9d3c
	srl b		;9d3d
L_9D3F:
	push bc			;9d3f
	push af			;9d40
	push hl			;9d41
	ld de,00008h		;9d42
L_9D45:
	ld ix,0004ah		;9d45   ; IX = RDVRM de la BIOS
	call llama_bios		;9d49   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	or 060h		;9d4c
	call vram_1		;9d4e   ; vram_1: Escribe A en la VRAM, en HL
	add hl,de			;9d51
	djnz L_9D45		;9d52
	pop hl			;9d54
	call siguiente_columna		;9d55   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	pop af			;9d58
	pop bc			;9d59
	dec c			;9d5a
	jr nz,L_9D3F		;9d5b
	pop bc			;9d5d
	pop ix		;9d5e
	ret			;9d60
quita_bits_vram:		; AND A en un rectangulo de la VRAM: RDVRM, AND, escribe
	push ix		;9d61
	push bc			;9d63
	srl b		;9d64
L_9D66:
	push bc			;9d66
	push af			;9d67
	push hl			;9d68
	ld de,00008h		;9d69
L_9D6C:
	ld ix,0004ah		;9d6c   ; RDVRM
	call llama_bios		;9d70   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	and 09fh		;9d73
	call vram_1		;9d75   ; vram_1: Escribe A en la VRAM, en HL
	add hl,de			;9d78
	djnz L_9D6C		;9d79
	pop hl			;9d7b
	call siguiente_columna		;9d7c   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	pop af			;9d7f
	pop bc			;9d80
	dec c			;9d81
	jr nz,L_9D66		;9d82
	pop bc			;9d84
	pop ix		;9d85
	ret			;9d87
tapa_zona:		; Rellena de 0xFF el bufer desde 0xB180: 0x60 filas de 30 bytes
	ld hl,0b180h		;9d88
	ld c,060h		;9d8b
	ld b,03ch		;9d8d
	ld a,0ffh		;9d8f
	jp rellena_bufer		;9d91   ; rellena_bufer: Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
letra_y_espejo:		; Pinta la letra HL y, BC mas alla, la misma reflejada (en 0xC500)
	push bc			;9d94
	push de			;9d95
	push hl			;9d96
	call copia_8_filas		;9d97   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
	pop hl			;9d9a
	ld de,0c500h		;9d9b   ; 0xC500 la tira de caracteres del fondo
	ld b,008h		;9d9e
L_9DA0:
	ld a,(hl)			;9da0   ; da la vuelta a los 8 bits de cada fila
	rla			;9da1   ; un bit sale por la izquierda...
	rr c		;9da2   ; ...y entra por la izquierda de C: queda al reves
	rla			;9da4   ; un bit sale por la izquierda...
	rr c		;9da5   ; ...y entra por la izquierda de C: queda al reves
	rla			;9da7   ; un bit sale por la izquierda...
	rr c		;9da8   ; ...y entra por la izquierda de C: queda al reves
	rla			;9daa   ; un bit sale por la izquierda...
	rr c		;9dab   ; ...y entra por la izquierda de C: queda al reves
	rla			;9dad   ; un bit sale por la izquierda...
	rr c		;9dae   ; ...y entra por la izquierda de C: queda al reves
	rla			;9db0   ; un bit sale por la izquierda...
	rr c		;9db1   ; ...y entra por la izquierda de C: queda al reves
	rla			;9db3   ; un bit sale por la izquierda...
	rr c		;9db4   ; ...y entra por la izquierda de C: queda al reves
	rla			;9db6   ; un bit sale por la izquierda...
	rr c		;9db7   ; ...y entra por la izquierda de C: queda al reves
	ld a,c			;9db9
	ld (de),a			;9dba
	inc hl			;9dbb
	inc de			;9dbc
	djnz L_9DA0		;9dbd
	pop hl			;9dbf
	pop bc			;9dc0
	add hl,bc			;9dc1
	ld de,0c500h		;9dc2   ; 0xC500 la tira de caracteres del fondo
	ex de,hl			;9dc5
	jp copia_8_filas		;9dc6   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
vram_8_dos:		; Escribe dos dibujos de 8 bytes en la VRAM: HL en DE y el siguiente C caracteres mas alla
	push bc			;9dc9
	push de			;9dca
	push hl			;9dcb
	call vram_8		;9dcc   ; vram_8: Escribe 8 bytes de HL en la VRAM, en DE
	pop de			;9dcf
	pop hl			;9dd0
	pop bc			;9dd1
	ld a,c			;9dd2
	add a,a			;9dd3
	add a,a			;9dd4
	add a,a			;9dd5
	ld c,a			;9dd6
	ld b,000h		;9dd7
	add hl,bc			;9dd9
	ex de,hl			;9dda
	jp vram_8		;9ddb   ; vram_8: Escribe 8 bytes de HL en la VRAM, en DE

; ----------------------------------------------------------------------
; ===== EL FINAL DE LA PARTE 1 Y EL LETRERO =====
; ----------------------------------------------------------------------
final_parte1:		; El final: la zona de juego en negro con el letrero de 0x7E06 corriendo, hasta pulsar BS
	call letrero_final		;9dde   ; letrero_final: El letrero del final: borra la banda y pone el texto de 0x7E06 en la f
	call musica_presentacion		;9de1   ; musica de la presentacion
L_9DE4:
	call lee_mandos		;9de4   ; bucle: teclas, cada 8 cuadros
	ld e,008h		;9de7
	call espera_cuadros		;9de9   ; espera_cuadros: Espera a que el contador de interrupciones 0xA7E2 llegue a E, y lo pon
	call vuelca_zona		;9dec   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	call mueve_letrero		;9def   ; mueve_letrero: Corre el letrero 4 pixeles a la izquierda y mete por la derecha media
	ld a,(0a7a7h)		;9df2   ; BS: partida nueva
	bit 7,a		;9df5
	jr z,L_9DE4		;9df7
	jp partida_nueva		;9df9   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
letrero_titulo:		; El letrero de la presentacion: el texto de 0x7024, en la fila de 0xBDFF
	ld hl,0bdffh		;9dfc
	ld de,07024h		;9dff
	jr pon_letrero		;9e02
letrero_final:		; El letrero del final: borra la banda y pone el texto de 0x7E06 en la fila de 0xB1FF
	ld hl,0b0ffh		;9e04
	ld c,018h		;9e07
	ld b,040h		;9e09
	xor a			;9e0b
	call rellena_bufer		;9e0c   ; rellena_bufer: Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
	ld hl,0b1ffh		;9e0f
	ld de,07e06h		;9e12
pon_letrero:		; Fija la fila (0xA7D7), el texto (0xA7DB) y la posicion (0xA7D9 = 0)
	ld (0a7d7h),hl		;9e15   ; 0xA7D7 letrero: la fila en el bufer
	ld (0a7dbh),de		;9e18   ; 0xA7DB letrero: el texto
	ld hl,00000h		;9e1c
	ld (0a7d9h),hl		;9e1f   ; 0xA7D9 letrero: la posicion en el texto (medias letras)
	ret			;9e22
mueve_letrero:		; Corre el letrero 4 pixeles a la izquierda y mete por la derecha media letra
	ld b,008h		;9e23   ; 8 filas (se puede saltar desde 0x3CB8, que pone 0x00 en 0x9E23)
	ld hl,(0a7d7h)		;9e25   ; 0xA7D7 letrero: la fila en el bufer
L_9E28:
	push bc			;9e28
	push hl			;9e29
	call medio_byte_izq		;9e2a   ; cada fila, 4 pixeles a la izquierda (0x4448)
	pop hl			;9e2d
	ld bc,00020h		;9e2e
	add hl,bc			;9e31
	pop bc			;9e32
	djnz L_9E28		;9e33
	ld de,(0a7d9h)		;9e35   ; la posicion en el texto, en medias letras
	srl d		;9e39
	rr e		;9e3b
	push af			;9e3d
	ld ix,(0a7dbh)		;9e3e   ; 0xA7DB letrero: el texto
	add ix,de		;9e42
	ld a,(ix+000h)		;9e44
	or a			;9e47
	jr nz,L_9E58		;9e48
	ld de,00000h		;9e4a
	ld (0a7d9h),de		;9e4d   ; el 0 del final: vuelta al principio
	ld ix,(0a7dbh)		;9e51   ; 0xA7DB letrero: el texto
	ld a,(ix+000h)		;9e55
L_9E58:
	ld hl,0856ch		;9e58   ; el espacio es la letra en blanco de 0x856C
	cp 020h		;9e5b
	jr z,L_9E62		;9e5d
	call letra		;9e5f   ; letra: HL = el dibujo de 8 bytes de la letra A: cifras desde 0x97B5 (de '0'),
L_9E62:
	pop af			;9e62   ; el acarreo dice que mitad de la letra
	ld de,(0a7d7h)		;9e63   ; 0xA7D7 letrero: la fila en el bufer
	call mete_media_letra		;9e67   ; mete_media_letra: Mete en la columna derecha (DE) la mitad derecha de la letra HL (con N
	ld hl,(0a7d9h)		;9e6a   ; 0xA7D9 letrero: la posicion en el texto (medias letras)
	inc hl			;9e6d
	ld (0a7d9h),hl		;9e6e   ; 0xA7D9 letrero: la posicion en el texto (medias letras)
	ret			;9e71
mete_media_letra:		; Mete en la columna derecha (DE) la mitad derecha de la letra HL (con NC) o la izquierda (con C)
	jr nc,mete_mitad_izq		;9e72   ; Cy: la otra mitad
	ld b,008h		;9e74
	ex de,hl			;9e76
L_9E77:
	push bc			;9e77   ; la columna derecha conserva su mitad izquierda
	ld a,(hl)			;9e78
	and 0f0h		;9e79
	ld (hl),a			;9e7b
	ld a,(de)			;9e7c   ; y recibe la mitad derecha de la letra
	and 00fh		;9e7d
	or (hl)			;9e7f
	ld (hl),a			;9e80
	inc de			;9e81   ; fila siguiente
	ld bc,00020h		;9e82
	add hl,bc			;9e85
	pop bc			;9e86
	djnz L_9E77		;9e87
	ret			;9e89
mete_mitad_izq:		; La mitad izquierda de la letra en la columna de la derecha
	ld b,008h		;9e8a
	ex de,hl			;9e8c
L_9E8D:
	push bc			;9e8d   ; conserva su mitad izquierda
	ld a,(hl)			;9e8e
	and 0f0h		;9e8f
	ld (hl),a			;9e91
	ld a,(de)			;9e92   ; la mitad izquierda de la letra, a la derecha
	rra			;9e93
	rra			;9e94
	rra			;9e95
	rra			;9e96
	and 00fh		;9e97
	or (hl)			;9e99
	ld (hl),a			;9e9a
	inc de			;9e9b   ; fila siguiente
	ld bc,00020h		;9e9c
	add hl,bc			;9e9f
	pop bc			;9ea0
	djnz L_9E8D		;9ea1
	ret			;9ea3
L_9EA4:
	di			;9ea4
	ld hl,0a058h		;9ea5
	ld de,0fd9fh		;9ea8   ; 0xFD9F H.TIMI
	ld bc,00005h		;9eab
	ldir		;9eae
	ret			;9eb0

; ----------------------------------------------------------------------
; ===== INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; El jp de 0x0038 viene aqui: guarda todo y llama a la KEYINT de la BIOS (que llama a H.TIMI)
	push ix		;9eb1   ; los registros normales
	push iy		;9eb3   ; se guardan todos los registros
	push hl			;9eb5
	push bc			;9eb6
	push de			;9eb7
	push af			;9eb8
	exx			;9eb9   ; y los alternativos
	push hl			;9eba   ; los alternativos tambien
	push bc			;9ebb
	push de			;9ebc
	ex af,af'			;9ebd
	push af			;9ebe
	ld ix,00038h		;9ebf   ; KEYINT de la BIOS
	call llama_bios		;9ec3   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	pop af			;9ec6   ; todo de vuelta
	ex af,af'			;9ec7
	pop de			;9ec8   ; y vuelven en orden inverso
	pop bc			;9ec9
	pop hl			;9eca
	exx			;9ecb
	pop af			;9ecc
	pop de			;9ecd
	pop bc			;9ece
	pop hl			;9ecf
	pop iy		;9ed0
	pop ix		;9ed2
	ret			;9ed4   ; y vuelve al juego (la KEYINT de la BIOS ya ha dejado ei)
teclas_de_color:		; Las teclas 1-9 dan el color de la zona de juego (0x9F23); con el 0 pulsado, el del fondo
	ld ix,09f2ch		;9ed5   ; 9 teclas
	ld b,(ix+000h)		;9ed9
	inc ix		;9edc
tecla_de_color:		; Mira una tecla de la tabla
	push bc			;9ede
	push ix		;9edf
	ld e,(ix+000h)		;9ee1   ; la mascara
	ld a,(ix+001h)		;9ee4   ; la fila
	call tecla		;9ee7   ; pulsada?
	pop ix		;9eea
	inc ix		;9eec   ; la tecla siguiente (2 bytes)
	inc ix		;9eee
	pop bc			;9ef0
	jr nz,elige_color		;9ef1
	djnz tecla_de_color		;9ef3   ; hasta las 9
	ret			;9ef5
elige_color:		; El color de la tecla pulsada
	dec b			;9ef6   ; la tecla pulsada, a su color
	ld c,b			;9ef7
	ld b,000h		;9ef8
	ld hl,09f23h		;9efa
	add hl,bc			;9efd
	ld a,(hl)			;9efe
	push af			;9eff
	ld e,001h		;9f00   ; con el 0 pulsado cambia el fondo
	ld a,000h		;9f02
	call tecla		;9f04   ; el 0
	ld a,(09f3fh)		;9f07   ; el color actual
	jr nz,color_de_fondo		;9f0a
	and 00fh		;9f0c   ; se queda el fondo
	ld c,a			;9f0e
	pop af			;9f0f
pon_color:		; Guarda el color (0x9F3F) y lo pinta
	or c			;9f10   ; se une
	ld (09f3fh),a		;9f11   ; 0x9F3F el color de la zona de juego
	jp color_zona		;9f14   ; color_zona: La zona de juego con el color de 0x9F3F (dibujo y fondo)
color_de_fondo:		; El color va a la mitad baja (fondo)
	and 0f0h		;9f17   ; se queda el dibujo
	ld c,a			;9f19
	pop af			;9f1a
	rra			;9f1b   ; el color va al fondo
	rra			;9f1c
	rra			;9f1d
	rra			;9f1e
	and 00fh		;9f1f
	jr pon_color		;9f21

; ----------------------------------------------------------------------
; DATOS colores_teclas: Los colores de las teclas 1-9 (en la mitad alta): 1
;   0x10 negro ... 9 0xF0 blanco
;   0x9f23..0x9f2c  (9 bytes)
DATA_colores_teclas:
	defb 010h,030h,050h,070h,080h,090h,0b0h,0e0h,0f0h	; 9f23  .0Pp.....

; ----------------------------------------------------------------------
; DATOS teclas_color: 9 teclas: del 9 al 1 (mascara y fila del teclado)
;   0x9f2c..0x9f3f  (19 bytes)
DATA_teclas_color:
	defb 009h,002h,001h,001h,001h,080h,000h,040h,000h,020h,000h,010h,000h,008h,000h,004h	; 9f2c  .......@. ......
	defb 000h,002h,000h	; 9f3c

; ----------------------------------------------------------------------
; DATOS color_zona: El color de la zona de juego (alto el dibujo, bajo el
;   fondo): 0xB0 al cargar
;   0x9f3f..0x9f40  (1 bytes)
DATA_color_zona:
	defb 0b0h	; 9f3f

; ======================================================================
; CODIGO 0x9f40..0xa05e  (286 bytes)
; ======================================================================


copia_a_vram:		; Copia BC bytes de HL a la VRAM, en DE
	di			;9f40   ; la direccion de escritura
	ld a,e			;9f41
	out (099h),a		;9f42
	ld a,d			;9f44
	and 03fh		;9f45
	or 040h		;9f47
	out (099h),a		;9f49
	ex (sp),hl			;9f4b   ; tiempo para el VDP
	ex (sp),hl			;9f4c
copia_vram_byte:		; Copia un byte
	ld a,(hl)			;9f4d
	out (098h),a		;9f4e   ; al VDP
	inc hl			;9f50
	dec bc			;9f51   ; uno menos
	ld a,b			;9f52
	or c			;9f53
	jr nz,copia_vram_byte		;9f54
	ei			;9f56   ; las interrupciones otra vez
	ret			;9f57
inicia_video:		; Engancha la interrupcion y pone SCREEN 2
	call engancha		;9f58   ; engancha: H.TIMI -> 0xA044 (guarda el que habia en 0xA058) y la interrupcion de
	jp pantalla		;9f5b   ; pantalla: Borde negro, sprites de 16x16, SCREEN 2, dibujos a cero y colores en b
engancha:		; H.TIMI -> 0xA044 (guarda el que habia en 0xA058) y la interrupcion de 0x0038 -> 0x9EB1
	di			;9f5e
	ld hl,0fd9fh		;9f5f   ; lo que tenga H.TIMI se copia detras del gancho nuevo, para seguir llamandolo
	ld de,la058h		;9f62
	ld bc,00005h		;9f65
	ldir		;9f68
	ld a,0c3h		;9f6a
	ld hl,cuadro		;9f6c
	ld (0fd9fh),a		;9f6f   ; 0xFD9F H.TIMI
	ld (0fda0h),hl		;9f72   ; 0xFDA0 H.TIMI
	ld hl,09eb1h		;9f75
	ld (00038h),a		;9f78
	ld (00039h),hl		;9f7b
	ei			;9f7e
	ret			;9f7f
pantalla:		; Borde negro, sprites de 16x16, SCREEN 2, dibujos a cero y colores en blanco sobre negro
	ld a,001h		;9f80   ; BDRCLR = 1
	ld (0f3ebh),a		;9f82   ; 0xF3EB BDRCLR
	ld ix,00062h		;9f85   ; IX = CHGCLR de la BIOS
	call llama_bios		;9f89   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	ld a,(0f3e0h)		;9f8c   ; sprites de 16x16 (RG1SAV bit 1)
	or 002h		;9f8f
	ld (0f3e0h),a		;9f91   ; 0xF3E0 RG1SAV
	ld a,002h		;9f94   ; CHGMOD 2
	ld ix,0005fh		;9f96   ; IX = CHGMOD de la BIOS
	call llama_bios		;9f9a   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	ld hl,00000h		;9f9d
	ld bc,01800h		;9fa0
	ld a,000h		;9fa3
	ld ix,00056h		;9fa5   ; IX = FILVRM de la BIOS
	call llama_bios		;9fa9   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	ld hl,02000h		;9fac
	ld bc,01800h		;9faf
	ld a,0e0h		;9fb2
	ld ix,00056h		;9fb4   ; IX = FILVRM de la BIOS
	jp llama_bios		;9fb8   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
dibuja_marco:		; El marco de la pantalla: el tercio de abajo (dibujos y colores de 0xAB0D/0xAF0D) y el mapa de 0xBBCF
	di			;9fbb
	ld de,01400h		;9fbc   ; 0x400 bytes de dibujos del marcador
	ld hl,0ab0dh		;9fbf   ; 0xAB0D las 5 fichas de lo que sueltan los enemigos
	ld bc,00400h		;9fc2
	call copia_a_vram		;9fc5   ; copia_a_vram: Copia BC bytes de HL a la VRAM, en DE
	ld de,03400h		;9fc8   ; y sus colores
	ld hl,0af0dh		;9fcb
	ld bc,00400h		;9fce
	call copia_a_vram		;9fd1   ; copia_a_vram: Copia BC bytes de HL a la VRAM, en DE
	ld hl,00000h		;9fd4
	ld ix,0bbcfh		;9fd7   ; el mapa del marco: 20 filas de 32 caracteres
	ld b,014h		;9fdb
marco_fila:		; Una fila de 32 caracteres del marco
	push bc			;9fdd
	ld b,020h		;9fde
marco_caracter:		; Un caracter del marco
	push bc			;9fe0
	push hl			;9fe1
	ld a,(ix+000h)		;9fe2
	sub 030h		;9fe5   ; el caracter menos '0'
	jr c,marco_siguiente		;9fe7   ; por debajo de '0': nada
	call pon_caracter		;9fe9   ; pon_caracter: El caracter A del marco en la VRAM HL: sus 8 bytes de dibujo (0xB30D)
marco_siguiente:		; El siguiente caracter: 8 bytes mas en la VRAM
	pop hl			;9fec
	ld bc,00008h		;9fed   ; la VRAM del caracter de la derecha
	add hl,bc			;9ff0
	inc ix		;9ff1   ; el siguiente del mapa
	pop bc			;9ff3
	djnz marco_caracter		;9ff4
	pop bc			;9ff6
	djnz marco_fila		;9ff7
	ei			;9ff9   ; con las interrupciones otra vez
	ret			;9ffa
pon_caracter:		; El caracter A del marco en la VRAM HL: sus 8 bytes de dibujo (0xB30D) y de color (0xB76D)
	ex de,hl			;9ffb   ; el caracter por 8
	ld l,a			;9ffc
	ld h,000h		;9ffd   ; + los dibujos del marco
	add hl,hl			;9fff
	add hl,hl			;a000
	add hl,hl			;a001
	push hl			;a002
	ld bc,0b30dh		;a003
	add hl,bc			;a006
	push de			;a007   ; 8 bytes de dibujo
	ld bc,00008h		;a008
	call copia_a_vram		;a00b   ; y la tabla de colores (0x2000 mas alla)
	pop de			;a00e
	ld hl,02000h		;a00f
	add hl,de			;a012   ; + los colores del marco
	ex de,hl			;a013
	pop hl			;a014
	ld bc,0b76dh		;a015   ; 8 bytes de color
	add hl,bc			;a018
	ld bc,00008h		;a019
	call copia_a_vram		;a01c   ; copia_a_vram: Copia BC bytes de HL a la VRAM, en DE
	ret			;a01f
inicia:		; Variables a cero, interrupcion, pantalla, marco y zona de juego en blanco
	ld hl,0a86dh		;a020   ; 0xA7A7-0xA86C
	ld de,0a7a7h		;a023   ; 0xA7A7 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	call a_cero		;a026   ; a_cero: Pone a cero de DE a HL
	call inicia_video		;a029   ; inicia_video: Engancha la interrupcion y pone SCREEN 2
	call dibuja_marco		;a02c   ; dibuja_marco: El marco de la pantalla: el tercio de abajo (dibujos y colores de 0xAB
	call borra_bufer		;a02f   ; borra_bufer: La zona de juego entera (0xB000, 128 filas de 32 bytes) a cero
	jp nada_2		;a032   ; nada_2: ret
a_cero:		; Pone a cero de DE a HL
	or a			;a035   ; cuantos
	sbc hl,de		;a036
	ld c,l			;a038
	ld b,h			;a039
	dec bc			;a03a   ; desde DE
	push de			;a03b
	pop hl			;a03c   ; el primero a cero
	ld (hl),000h		;a03d
	inc de			;a03f
	ldir		;a040   ; y se arrastra
	ret			;a042
nada_2:		; ret
	ret			;a043

; ----------------------------------------------------------------------
; ===== CADA CUADRO (H.TIMI) Y LA MUSICA =====
; ----------------------------------------------------------------------
cuadro:		; H.TIMI: sube el contador de cuadros, baja el de 50 cuadros y toca la musica
	ld a,(0a7e2h)		;a044   ; 0xA7E2: lo mira el bucle principal
	inc a			;a047
	ld (0a7e2h),a		;a048   ; 0xA7E2 contador de interrupciones
	ld a,(0a7cbh)		;a04b   ; 0xA7CB: el reloj de la barra
	or a			;a04e
	jr z,L_A055		;a04f
	dec a			;a051
	ld (0a7cbh),a		;a052   ; 0xA7CB cuadros hasta el siguiente segmento (50)
L_A055:
	call toca		;a055   ; la musica de este cuadro
L_A058:
	rst 38h			;a058   ; en la cinta: 0xFF; al arrancar, lo que tenia H.TIMI (en un MSX sin nada: ret)
	rst 38h			;a059
	rst 38h			;a05a
	rst 38h			;a05b
	rst 38h			;a05c
	ret			;a05d   ; y vuelve a la KEYINT

; ----------------------------------------------------------------------
; DATOS ordenes_musica: Las 15 ordenes del interprete de musica (0x00, 0x02
;   ... 0x1C)
;   0xa05e..0xa07c  (30 bytes)
DATA_A05E:
	defw 0a2cah,0a2d4h,0a2e5h,0a32ch,0a352h,0a335h,0a36fh,0a37ah	; a05e
	defw 0a38dh,0a3a0h,0a3c2h,0a3e7h,0a401h,0a40eh,0a3ach	; a06e

; ----------------------------------------------------------------------
; DATOS env_vacia: La envolvente vacia (0x80): la que tiene un canal recien
;   preparado
;   0xa07c..0xa07d  (1 bytes)
DATA_env_vacia:
	defb 080h	; a07c

; ======================================================================
; CODIGO 0xa07d..0xa441  (964 bytes)
; ======================================================================


a_la_pila:		; Mete DE en la pila del canal IX
	ld l,(ix+013h)		;a07d   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;a080   ; canal +0x14 la pila (alta)
	ld (hl),e			;a083
	inc hl			;a084
	ld (hl),d			;a085
	inc hl			;a086
	ld (ix+013h),l		;a087   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;a08a   ; canal +0x14 la pila (alta)
	ret			;a08d
toca_musica:		; Toca una musica: los guiones HL, DE y BC en los canales 0, 1 y 2 (borra los tres y el ruido)
	di			;a08e   ; sin interrupciones mientras se preparan
	push hl			;a08f
	push de			;a090
	push bc			;a091
	ld hl,0a801h		;a092   ; los tres canales a cero
	ld (hl),000h		;a095   ; los tres canales y el ruido, 0x4C bytes desde 0xA801, a cero
	ld de,0a802h		;a097
	ld bc,0004bh		;a09a
	ldir		;a09d
	ld a,038h		;a09f   ; 0x38: los tres tonos encendidos y los ruidos apagados
	ld (0a84dh),a		;a0a1   ; 0xA84D el mezclador del PSG
	pop bc			;a0a4
	pop de			;a0a5
	pop hl			;a0a6
	ld a,000h		;a0a7   ; canal 0: el guion HL
	call prepara_canal		;a0a9   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	push de			;a0ac   ; canal 1: el guion DE
	pop hl			;a0ad
	ld a,001h		;a0ae
	call prepara_canal		;a0b0   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	push bc			;a0b3   ; canal 2: el guion BC
	pop hl			;a0b4
	ld a,002h		;a0b5
	call prepara_canal		;a0b7   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	ei			;a0ba
	ret			;a0bb
efecto:		; Toca el guion HL en el primer canal libre
	xor a			;a0bc
	call canal_libre		;a0bd   ; canal_libre: Z si el canal A (0-2) esta libre (bit 7 a cero)
	jp z,prepara_canal		;a0c0   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	inc a			;a0c3
	call canal_libre		;a0c4   ; canal_libre: Z si el canal A (0-2) esta libre (bit 7 a cero)
	jp z,prepara_canal		;a0c7   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	inc a			;a0ca
	call canal_libre		;a0cb   ; canal_libre: Z si el canal A (0-2) esta libre (bit 7 a cero)
	jp z,prepara_canal		;a0ce   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	ret			;a0d1
canal_libre:		; Z si el canal A (0-2) esta libre (bit 7 a cero)
	ld c,a			;a0d2
	or a			;a0d3
	jr z,L_A0E7		;a0d4
	dec a			;a0d6
	jr z,L_A0E0		;a0d7
	ld a,(0a833h)		;a0d9   ; 0xA833 canal de musica 2 (PSG A)
	bit 7,a		;a0dc
	ld a,c			;a0de
	ret			;a0df
L_A0E0:
	ld a,(0a81ah)		;a0e0   ; 0xA81A canal de musica 1 (PSG B)
	bit 7,a		;a0e3
	ld a,c			;a0e5
	ret			;a0e6
L_A0E7:
	ld a,(0a801h)		;a0e7   ; 0xA801 canal de musica 0 (PSG C)
	bit 7,a		;a0ea
	ld a,c			;a0ec
	ret			;a0ed
prepara_canal:		; Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	push ix		;a0ee
	push de			;a0f0
	or a			;a0f1
	jr nz,L_A0FD		;a0f2
	ld ix,0a801h		;a0f4   ; el canal 0 (0xA801) y su pila
	ld de,0a84fh		;a0f8
	jr L_A110		;a0fb
L_A0FD:
	dec a			;a0fd
	jr nz,L_A109		;a0fe
	ld ix,0a81ah		;a100   ; 0xA81A canal de musica 1 (PSG B)
	ld de,0a859h		;a104
	jr L_A110		;a107
L_A109:
	ld ix,0a833h		;a109   ; 0xA833 canal de musica 2 (PSG A)
	ld de,0a863h		;a10d
L_A110:
	ld (ix+011h),l		;a110   ; el guion
	ld (ix+012h),h		;a113   ; canal +0x12 el guion (alto)
	ld hl,0a07ch		;a116   ; las envolventes, la vacia de 0xA07C
	ld (ix+005h),l		;a119   ; canal +0x05 envolvente de volumen: tabla
	ld (ix+006h),h		;a11c   ; canal +0x06 envolvente de volumen: tabla
	ld (ix+00bh),l		;a11f   ; canal +0x0B envolvente de tono: tabla
	ld (ix+00ch),h		;a122   ; canal +0x0C envolvente de tono: tabla
	ld (ix+013h),e		;a125   ; canal +0x13 la pila (baja)
	ld (ix+017h),e		;a128   ; canal +0x17 el fondo de la pila (bajo)
	ld (ix+014h),d		;a12b   ; la pila
	ld (ix+018h),d		;a12e   ; canal +0x18 el fondo de la pila (alto)
	xor a			;a131
	set 7,a		;a132   ; en marcha
	ld (ix+000h),a		;a134   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	xor a			;a137
	ld (ix+003h),a		;a138   ; canal +0x03 duracion que queda (baja)
	ld (ix+004h),a		;a13b   ; canal +0x04 duracion que queda (alta)
	pop de			;a13e
	pop ix		;a13f
	ret			;a141
toca:		; Un cuadro de los tres canales y lo que dan, al PSG
	push ix		;a142
	push iy		;a144
	ld ix,0a801h		;a146   ; 0xA801 canal de musica 0 (PSG C)
	ld a,001h		;a14a
	call canal		;a14c   ; canal: Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo l
	ld ix,0a81ah		;a14f   ; 0xA81A canal de musica 1 (PSG B)
	ld a,002h		;a153
	call canal		;a155   ; canal: Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo l
	ld ix,0a833h		;a158   ; 0xA833 canal de musica 2 (PSG A)
	ld a,003h		;a15c
	call canal		;a15e   ; canal: Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo l
	call al_psg		;a161   ; al_psg: Volumen y tono de cada canal al PSG (canal 0 -> C, 1 -> B, 2 -> A), el
	pop iy		;a164
	pop ix		;a166
	ret			;a168
al_psg:		; Volumen y tono de cada canal al PSG (canal 0 -> C, 1 -> B, 2 -> A), el mezclador y el ruido
	ld ix,0a801h		;a169   ; 0xA801 canal de musica 0 (PSG C)
	bit 6,(ix+000h)		;a16d   ; callado: no se toca
	jr nz,L_A18B		;a171   ; volumen (registro 10)
	ld a,00ah		;a173
	ld c,(ix+015h)		;a175   ; canal +0x15 el volumen
	call escribe_psg		;a178   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,004h		;a17b   ; tono (registros 4 y 5)
	ld c,(ix+001h)		;a17d   ; canal +0x01 periodo del tono (bajo)
	call escribe_psg		;a180   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,005h		;a183
	ld c,(ix+002h)		;a185   ; canal +0x02 periodo del tono (alto)
	call escribe_psg		;a188   ; escribe_psg: Escribe C en el registro A del PSG
L_A18B:
	ld ix,0a81ah		;a18b   ; 0xA81A canal de musica 1 (PSG B)
	bit 6,(ix+000h)		;a18f   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	jr nz,L_A1AD		;a193
	ld a,009h		;a195
	ld c,(ix+015h)		;a197   ; canal +0x15 el volumen
	call escribe_psg		;a19a   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,002h		;a19d
	ld c,(ix+001h)		;a19f   ; canal +0x01 periodo del tono (bajo)
	call escribe_psg		;a1a2   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,003h		;a1a5
	ld c,(ix+002h)		;a1a7   ; canal +0x02 periodo del tono (alto)
	call escribe_psg		;a1aa   ; escribe_psg: Escribe C en el registro A del PSG
L_A1AD:
	ld ix,0a833h		;a1ad   ; 0xA833 canal de musica 2 (PSG A)
	bit 6,(ix+000h)		;a1b1   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	jr nz,L_A1CF		;a1b5
	ld a,008h		;a1b7
	ld c,(ix+015h)		;a1b9   ; canal +0x15 el volumen
	call escribe_psg		;a1bc   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,000h		;a1bf
	ld c,(ix+001h)		;a1c1   ; canal +0x01 periodo del tono (bajo)
	call escribe_psg		;a1c4   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,001h		;a1c7
	ld c,(ix+002h)		;a1c9   ; canal +0x02 periodo del tono (alto)
	call escribe_psg		;a1cc   ; escribe_psg: Escribe C en el registro A del PSG
L_A1CF:
	ld a,(0a84dh)		;a1cf   ; el mezclador (registro 7)
	ld c,a			;a1d2
	ld a,007h		;a1d3
	call escribe_psg		;a1d5   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,(0a84ch)		;a1d8   ; el ruido (registro 6), solo si ha cambiado (bit 7)
	bit 7,a		;a1db
	ret z			;a1dd
	res 7,a		;a1de
	ld (0a84ch),a		;a1e0   ; 0xA84C frecuencia del ruido (bit 7: ha cambiado)
	ld c,a			;a1e3
	ld a,006h		;a1e4
	call escribe_psg		;a1e6   ; escribe_psg: Escribe C en el registro A del PSG
	ret			;a1e9
canal:		; Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo la nota, lee el guion
	bit 7,(ix+000h)		;a1ea   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	jr nz,L_A1F5		;a1ee   ; parado: se calla
	set 6,(ix+000h)		;a1f0   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;a1f4
L_A1F5:
	ld (0a84eh),a		;a1f5   ; el canal que se esta tocando (para las ordenes de ruido)
	ld c,(ix+003h)		;a1f8   ; lo que queda de nota
	ld b,(ix+004h)		;a1fb   ; canal +0x04 duracion que queda (alta)
	ld a,c			;a1fe
	or b			;a1ff
	jr z,L_A210		;a200
	dec bc			;a202
	ld (ix+003h),c		;a203   ; canal +0x03 duracion que queda (baja)
	ld (ix+004h),b		;a206   ; canal +0x04 duracion que queda (alta)
	call envolvente_volumen		;a209   ; envolvente_volumen: El volumen: cada (ix+0A)+1 cuadros suma al volumen el siguiente paso d
	call envolvente_tono		;a20c   ; envolvente_tono: El tono: cada (ix+10)+1 cuadros suma al periodo el siguiente paso de s
	ret			;a20f
L_A210:
	bit 0,(ix+000h)		;a210   ; nota acabada: ordenes hasta la siguiente nota (bit 0)
	jr nz,L_A21B		;a214
	call orden		;a216   ; orden: Lee la orden del guion y salta a ella (tabla de 0xA05E)
	jr L_A210		;a219
L_A21B:
	res 0,(ix+000h)		;a21b   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;a21f
envolvente_volumen:		; El volumen: cada (ix+0A)+1 cuadros suma al volumen el siguiente paso de su tabla
	bit 1,(ix+000h)		;a220   ; acabada
	ret nz			;a224
	ld a,(ix+009h)		;a225   ; canal +0x09 envolvente de volumen: cuenta
	or a			;a228
	jr z,L_A22F		;a229
	dec (ix+009h)		;a22b   ; canal +0x09 envolvente de volumen: cuenta
	ret			;a22e
L_A22F:
	ld a,(ix+00ah)		;a22f   ; canal +0x0A envolvente de volumen: velocidad
	ld (ix+009h),a		;a232   ; canal +0x09 envolvente de volumen: cuenta
	ld l,(ix+007h)		;a235   ; canal +0x07 envolvente de volumen: puntero
	ld h,(ix+008h)		;a238   ; canal +0x08 envolvente de volumen: puntero
	ld a,080h		;a23b   ; 0x80 vuelve a empezar la tabla
	cp (hl)			;a23d
	jr nz,L_A24A		;a23e
	ld l,(ix+005h)		;a240   ; canal +0x05 envolvente de volumen: tabla
	ld h,(ix+006h)		;a243   ; canal +0x06 envolvente de volumen: tabla
	cp (hl)			;a246
	ret z			;a247
	jr L_A254		;a248
L_A24A:
	ld a,081h		;a24a   ; 0x81 la acaba
	cp (hl)			;a24c
	jr nz,L_A254		;a24d
	set 1,(ix+000h)		;a24f   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;a253
L_A254:
	ld c,(hl)			;a254   ; volumen + paso, de 0 a 15
	inc hl			;a255
	ld (ix+007h),l		;a256   ; canal +0x07 envolvente de volumen: puntero
	ld (ix+008h),h		;a259   ; canal +0x08 envolvente de volumen: puntero
	ld a,(ix+015h)		;a25c   ; canal +0x15 el volumen
	add a,c			;a25f
	and 00fh		;a260
	ld (ix+015h),a		;a262   ; canal +0x15 el volumen
	ret			;a265
envolvente_tono:		; El tono: cada (ix+10)+1 cuadros suma al periodo el siguiente paso de su tabla (con signo)
	bit 2,(ix+000h)		;a266   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret nz			;a26a
	ld a,(ix+00fh)		;a26b   ; canal +0x0F envolvente de tono: cuenta
	or a			;a26e
	jr z,L_A275		;a26f
	dec (ix+00fh)		;a271   ; canal +0x0F envolvente de tono: cuenta
	ret			;a274
L_A275:
	ld a,(ix+010h)		;a275   ; canal +0x10 envolvente de tono: velocidad
	ld (ix+00fh),a		;a278   ; canal +0x0F envolvente de tono: cuenta
	ld l,(ix+00dh)		;a27b   ; canal +0x0D envolvente de tono: puntero
	ld h,(ix+00eh)		;a27e   ; canal +0x0E envolvente de tono: puntero
	ld a,080h		;a281
	cp (hl)			;a283
	jr nz,L_A290		;a284
	ld l,(ix+00bh)		;a286   ; canal +0x0B envolvente de tono: tabla
	ld h,(ix+00ch)		;a289   ; canal +0x0C envolvente de tono: tabla
	cp (hl)			;a28c
	ret z			;a28d
	jr L_A29A		;a28e
L_A290:
	ld a,081h		;a290   ; 0x81 la acaba
	cp (hl)			;a292
	jr nz,L_A29A		;a293
	set 2,(ix+000h)		;a295   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;a299
L_A29A:
	ld c,(hl)			;a29a   ; periodo + paso
	inc hl			;a29b
	ld (ix+00dh),l		;a29c   ; canal +0x0D envolvente de tono: puntero
	ld (ix+00eh),h		;a29f   ; canal +0x0E envolvente de tono: puntero
	ld l,(ix+001h)		;a2a2   ; canal +0x01 periodo del tono (bajo)
	ld h,(ix+002h)		;a2a5   ; canal +0x02 periodo del tono (alto)
	ld b,000h		;a2a8
	bit 7,c		;a2aa
	jr z,L_A2AF		;a2ac
	dec b			;a2ae
L_A2AF:
	add hl,bc			;a2af
	ld (ix+001h),l		;a2b0   ; canal +0x01 periodo del tono (bajo)
	ld (ix+002h),h		;a2b3   ; canal +0x02 periodo del tono (alto)
	ret			;a2b6
orden:		; Lee la orden del guion y salta a ella (tabla de 0xA05E)
	ld l,(ix+011h)		;a2b7   ; canal +0x11 el guion (bajo)
	ld h,(ix+012h)		;a2ba   ; canal +0x12 el guion (alto)
	ld e,(hl)			;a2bd
	ld d,000h		;a2be
	push hl			;a2c0
	ld hl,0a05eh		;a2c1
	add hl,de			;a2c4
	ld e,(hl)			;a2c5
	inc hl			;a2c6
	ld d,(hl)			;a2c7
	ex de,hl			;a2c8
	jp (hl)			;a2c9
o_fin:		; Orden 0x00: el canal se para
	pop hl			;a2ca
	ld (ix+000h),001h		;a2cb   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ld (ix+015h),000h		;a2cf   ; canal +0x15 el volumen
	ret			;a2d3
o_llama:		; Orden 0x02: llama al guion de la palabra que sigue (la vuelta a la pila)
	pop hl			;a2d4
	inc hl			;a2d5
	ld e,(hl)			;a2d6
	inc hl			;a2d7
	ld d,(hl)			;a2d8
	inc hl			;a2d9
	ex de,hl			;a2da
	ld (ix+011h),l		;a2db   ; canal +0x11 el guion (bajo)
	ld (ix+012h),h		;a2de   ; canal +0x12 el guion (alto)
	call a_la_pila		;a2e1   ; a_la_pila: Mete DE en la pila del canal IX
	ret			;a2e4
o_nota:		; Orden 0x04: una nota (periodo y duracion): rearranca las dos envolventes y acaba las ordenes del cuadro
	pop hl			;a2e5
	ld (ix+000h),081h		;a2e6   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	inc hl			;a2ea
	ld e,(hl)			;a2eb   ; el periodo
	inc hl			;a2ec
	ld d,(hl)			;a2ed
	ld (ix+001h),e		;a2ee   ; canal +0x01 periodo del tono (bajo)
	ld (ix+002h),d		;a2f1   ; canal +0x02 periodo del tono (alto)
	inc hl			;a2f4
	ld e,(hl)			;a2f5   ; la duracion
	inc hl			;a2f6
	ld d,(hl)			;a2f7
	dec de			;a2f8
	ld (ix+003h),e		;a2f9   ; canal +0x03 duracion que queda (baja)
	ld (ix+004h),d		;a2fc   ; canal +0x04 duracion que queda (alta)
	ld a,(ix+016h)		;a2ff   ; el volumen base
	ld (ix+015h),a		;a302   ; canal +0x15 el volumen
	ld e,(ix+005h)		;a305   ; las dos envolventes desde el principio
	ld d,(ix+006h)		;a308   ; canal +0x06 envolvente de volumen: tabla
	ld (ix+007h),e		;a30b   ; canal +0x07 envolvente de volumen: puntero
	ld (ix+008h),d		;a30e   ; canal +0x08 envolvente de volumen: puntero
	ld a,(ix+00ah)		;a311   ; canal +0x0A envolvente de volumen: velocidad
	ld (ix+009h),a		;a314   ; canal +0x09 envolvente de volumen: cuenta
	ld e,(ix+00bh)		;a317   ; canal +0x0B envolvente de tono: tabla
	ld d,(ix+00ch)		;a31a   ; canal +0x0C envolvente de tono: tabla
	ld (ix+00dh),e		;a31d   ; canal +0x0D envolvente de tono: puntero
	ld (ix+00eh),d		;a320   ; canal +0x0E envolvente de tono: puntero
	ld a,(ix+010h)		;a323   ; canal +0x10 envolvente de tono: velocidad
	ld (ix+00fh),a		;a326   ; canal +0x0F envolvente de tono: cuenta
	jp sigue_guion		;a329   ; sigue_guion: Avanza el guion un byte
o_volumen:		; Orden 0x06: el volumen base
	pop hl			;a32c
	inc hl			;a32d
	ld a,(hl)			;a32e
	ld (ix+016h),a		;a32f   ; canal +0x16 el volumen base
	jp sigue_guion		;a332   ; sigue_guion: Avanza el guion un byte
o_ruido_fuera:		; Orden 0x0A: apaga el ruido del canal (bit 3, 4 o 5 del mezclador)
	ld hl,0a84dh		;a335   ; 0xA84D el mezclador del PSG
	ld a,(0a84eh)		;a338   ; 0xA84E el canal que se esta tocando (1-3)
	cp 003h		;a33b
	jr nz,L_A344		;a33d
	set 3,(hl)		;a33f
	jp o_nada		;a341   ; o_nada: Orden 0x16: nada
L_A344:
	cp 002h		;a344
	jr nz,L_A34D		;a346
	set 4,(hl)		;a348
	jp o_nada		;a34a   ; o_nada: Orden 0x16: nada
L_A34D:
	set 5,(hl)		;a34d
	jp o_nada		;a34f   ; o_nada: Orden 0x16: nada
o_ruido:		; Orden 0x08: enciende el ruido del canal
	ld hl,0a84dh		;a352   ; 0xA84D el mezclador del PSG
	ld a,(0a84eh)		;a355   ; 0xA84E el canal que se esta tocando (1-3)
	cp 003h		;a358
	jr nz,L_A361		;a35a
	res 3,(hl)		;a35c
	jp o_nada		;a35e   ; o_nada: Orden 0x16: nada
L_A361:
	cp 002h		;a361
	jr nz,L_A36A		;a363
	res 4,(hl)		;a365
	jp o_nada		;a367   ; o_nada: Orden 0x16: nada
L_A36A:
	res 5,(hl)		;a36a
	jp o_nada		;a36c   ; o_nada: Orden 0x16: nada
o_frec_ruido:		; Orden 0x0C: la frecuencia del ruido
	pop hl			;a36f
	inc hl			;a370
	ld a,(hl)			;a371
	or 080h		;a372
	ld (0a84ch),a		;a374   ; 0xA84C frecuencia del ruido (bit 7: ha cambiado)
	jp sigue_guion		;a377   ; sigue_guion: Avanza el guion un byte
o_env_volumen:		; Orden 0x0E: la envolvente de volumen (velocidad y tabla)
	pop hl			;a37a
	inc hl			;a37b
	ld a,(hl)			;a37c
	ld (ix+00ah),a		;a37d   ; canal +0x0A envolvente de volumen: velocidad
	inc hl			;a380
	ld e,(hl)			;a381
	inc hl			;a382
	ld d,(hl)			;a383
	ld (ix+005h),e		;a384   ; canal +0x05 envolvente de volumen: tabla
	ld (ix+006h),d		;a387   ; canal +0x06 envolvente de volumen: tabla
	jp sigue_guion		;a38a   ; sigue_guion: Avanza el guion un byte
o_env_tono:		; Orden 0x10: la envolvente de tono (velocidad y tabla)
	pop hl			;a38d
	inc hl			;a38e
	ld a,(hl)			;a38f
	ld (ix+010h),a		;a390   ; canal +0x10 envolvente de tono: velocidad
	inc hl			;a393
	ld e,(hl)			;a394
	inc hl			;a395
	ld d,(hl)			;a396
	ld (ix+00bh),e		;a397   ; canal +0x0B envolvente de tono: tabla
	ld (ix+00ch),d		;a39a   ; canal +0x0C envolvente de tono: tabla
	jp sigue_guion		;a39d   ; sigue_guion: Avanza el guion un byte
o_salta:		; Orden 0x12: sigue en el guion de la palabra que sigue
	pop hl			;a3a0
	inc hl			;a3a1
	ld e,(hl)			;a3a2
	inc hl			;a3a3
	ld d,(hl)			;a3a4
	ld (ix+011h),e		;a3a5   ; canal +0x11 el guion (bajo)
	ld (ix+012h),d		;a3a8   ; canal +0x12 el guion (alto)
	ret			;a3ab
o_fin_repite_2:		; Orden 0x1C: fin de la repeticion de 0x1A con vuelta
	call cuenta_de_pila		;a3ac   ; cuenta_de_pila: Saca la cuenta B de la pila del canal
	call de_la_pila		;a3af   ; de_la_pila: Saca DE de la pila del canal
	dec b			;a3b2
	jr z,o_salta		;a3b3
	inc b			;a3b5
	call a_la_pila		;a3b6   ; a_la_pila: Mete DE en la pila del canal IX
	call cuenta_a_pila		;a3b9   ; cuenta_a_pila: Mete la cuenta B en la pila del canal
	pop hl			;a3bc
	inc hl			;a3bd
	inc hl			;a3be
	jp sigue_guion		;a3bf   ; sigue_guion: Avanza el guion un byte
o_vuelve:		; Orden 0x14: vuelve del guion llamado; sin nada en la pila, el canal se para
	pop hl			;a3c2
	ld l,(ix+013h)		;a3c3   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;a3c6   ; canal +0x14 la pila (alta)
	ld e,(ix+017h)		;a3c9   ; canal +0x17 el fondo de la pila (bajo)
	ld d,(ix+018h)		;a3cc   ; canal +0x18 el fondo de la pila (alto)
	or a			;a3cf
	sbc hl,de		;a3d0
	jr z,para_canal		;a3d2
	call de_la_pila		;a3d4   ; de_la_pila: Saca DE de la pila del canal
	ld (ix+011h),e		;a3d7   ; canal +0x11 el guion (bajo)
	ld (ix+012h),d		;a3da   ; canal +0x12 el guion (alto)
	ret			;a3dd
para_canal:		; El canal se para
	ld (ix+000h),001h		;a3de   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ld (ix+015h),000h		;a3e2   ; canal +0x15 el volumen
	ret			;a3e6
o_nada:		; Orden 0x16: nada
	pop hl			;a3e7
sigue_guion:		; Avanza el guion un byte
	inc hl			;a3e8
	ld (ix+011h),l		;a3e9   ; canal +0x11 el guion (bajo)
	ld (ix+012h),h		;a3ec   ; canal +0x12 el guion (alto)
	ret			;a3ef
de_la_pila:		; Saca DE de la pila del canal
	ld l,(ix+013h)		;a3f0   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;a3f3   ; canal +0x14 la pila (alta)
	dec hl			;a3f6
	ld d,(hl)			;a3f7
	dec hl			;a3f8
	ld e,(hl)			;a3f9
	ld (ix+013h),l		;a3fa   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;a3fd   ; canal +0x14 la pila (alta)
	ret			;a400
o_repite:		; Orden 0x18: repite B veces lo que sigue (mete la direccion y la cuenta)
	pop hl			;a401
	inc hl			;a402
	ld b,(hl)			;a403
	ex de,hl			;a404
	call a_la_pila		;a405   ; a_la_pila: Mete DE en la pila del canal IX
	call cuenta_a_pila		;a408   ; cuenta_a_pila: Mete la cuenta B en la pila del canal
	ex de,hl			;a40b
	jr sigue_guion		;a40c
o_fin_repite:		; Orden 0x1A: fin de la repeticion: otra vuelta mientras quede cuenta
	call cuenta_de_pila		;a40e   ; cuenta_de_pila: Saca la cuenta B de la pila del canal
	call de_la_pila		;a411   ; de_la_pila: Saca DE de la pila del canal
	dec b			;a414
	jr z,o_nada		;a415
	pop hl			;a417
	ld l,e			;a418
	ld h,d			;a419
	push hl			;a41a
	call a_la_pila		;a41b   ; a_la_pila: Mete DE en la pila del canal IX
	call cuenta_a_pila		;a41e   ; cuenta_a_pila: Mete la cuenta B en la pila del canal
	jr o_nada		;a421
cuenta_a_pila:		; Mete la cuenta B en la pila del canal
	ld l,(ix+013h)		;a423   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;a426   ; canal +0x14 la pila (alta)
	ld (hl),b			;a429
	inc hl			;a42a
	ld (ix+013h),l		;a42b   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;a42e   ; canal +0x14 la pila (alta)
	ret			;a431
cuenta_de_pila:		; Saca la cuenta B de la pila del canal
	ld l,(ix+013h)		;a432   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;a435   ; canal +0x14 la pila (alta)
	dec hl			;a438
	ld b,(hl)			;a439
	ld (ix+013h),l		;a43a   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;a43d   ; canal +0x14 la pila (alta)
	ret			;a440

; ----------------------------------------------------------------------
; DATOS guion_a441: Guion de musica o efecto de 0xA441 (ordenes del interprete
;   0xA2B7)
;   0xa441..0xa45c  (27 bytes)
DATA_guion_a441:
	defb 00eh,001h,05eh,0a4h,006h,000h,00ch,000h,008h,004h,000h,000h,014h,000h,00eh,003h	; a441  ..^.............
	defb 05ch,0a4h,006h,00fh,004h,000h,000h,032h,000h,00ah,000h	; a451  \......2...

; ----------------------------------------------------------------------
; DATOS env_a45c: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa45c..0xa45e  (2 bytes)
DATA_env_a45c:
	defb 0ffh,080h	; a45c

; ----------------------------------------------------------------------
; DATOS env_a45e: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa45e..0xa460  (2 bytes)
DATA_env_a45e:
	defb 001h,080h	; a45e

; ----------------------------------------------------------------------
; DATOS guion_a460: Guion de musica o efecto de 0xA460 (ordenes del interprete
;   0xA2B7)
;   0xa460..0xa475  (21 bytes)
DATA_guion_a460:
	defb 006h,006h,00ch,01eh,00eh,001h,075h,0a4h,008h,004h,000h,000h,00ah,000h,00ah,004h	; a460  ......u.........
	defb 000h,000h,00ah,000h,000h	; a470

; ----------------------------------------------------------------------
; DATOS env_a475: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa475..0xa477  (2 bytes)
DATA_env_a475:
	defb 002h,080h	; a475

; ----------------------------------------------------------------------
; DATOS guion_a477: Guion de musica o efecto de 0xA477 (ordenes del interprete
;   0xA2B7)
;   0xa477..0xa4ac  (53 bytes)
DATA_guion_a477:
	defb 006h,00fh,00ch,01eh,008h,004h,000h,000h,001h,000h,00ch,019h,004h,000h,000h,001h	; a477  ................
	defb 000h,00ch,014h,004h,000h,000h,001h,000h,00ch,00fh,004h,000h,000h,001h,000h,00ch	; a487  ................
	defb 00ah,004h,000h,000h,001h,000h,00ch,005h,004h,000h,000h,001h,000h,00ch,000h,004h	; a497  ................
	defb 000h,000h,001h,000h,000h	; a4a7

; ----------------------------------------------------------------------
; DATOS guion_a4ac: Guion de musica o efecto de 0xA4AC (ordenes del interprete
;   0xA2B7)
;   0xa4ac..0xa543  (151 bytes)
DATA_guion_a4ac:
	defb 006h,00ch,00eh,001h,0c3h,0a6h,018h,004h,00ch,01eh,008h,018h,004h,004h,000h,000h	; a4ac  ................
	defb 005h,000h,01ah,006h,00eh,00ch,001h,006h,00ch,004h,000h,000h,005h,000h,00ch,01eh	; a4bc  ................
	defb 004h,000h,000h,005h,000h,01ch,0ddh,0a4h,018h,002h,004h,000h,000h,005h,000h,01ah	; a4cc  ................
	defb 01ah,006h,00eh,00ch,001h,004h,000h,000h,005h,000h,006h,00ch,00ch,01eh,004h,000h	; a4dc  ................
	defb 000h,005h,000h,018h,004h,00ch,01eh,018h,004h,004h,000h,000h,005h,000h,01ah,006h	; a4ec  ................
	defb 00eh,00ch,001h,004h,000h,000h,005h,000h,01ch,014h,0a5h,006h,00ch,00ch,01eh,018h	; a4fc  ................
	defb 003h,004h,000h,000h,005h,000h,01ah,01ah,018h,003h,004h,000h,000h,005h,000h,01ah	; a50c  ................
	defb 012h,0ach,0a4h,004h,0aah,001h,005h,000h,004h,0deh,001h,005h,000h,004h,038h,002h	; a51c  ..............8.
	defb 005h,000h,004h,08eh,000h,005h,000h,004h,06ah,000h,00ah,000h,004h,059h,000h,005h	; a52c  ........j....Y..
	defb 000h,004h,05fh,000h,014h,000h,014h	; a53c

; ----------------------------------------------------------------------
; DATOS guion_a543: Guion de musica o efecto de 0xA543 (ordenes del interprete
;   0xA2B7)
;   0xa543..0xa6c3  (384 bytes)
DATA_guion_a543:
	defb 006h,00bh,010h,002h,0c5h,0a6h,018h,004h,002h,01fh,0a5h,004h,05fh,000h,005h,000h	; a543  ............_...
	defb 002h,01fh,0a5h,004h,077h,000h,005h,000h,004h,059h,000h,00ah,000h,004h,05fh,000h	; a553  ....w....Y...._.
	defb 00ah,000h,004h,06ah,000h,00ah,000h,004h,077h,000h,00ah,000h,004h,086h,000h,01eh	; a563  ...j....w.......
	defb 000h,004h,0b3h,000h,00ah,000h,004h,09fh,000h,005h,000h,004h,08eh,000h,00ah,000h	; a573  ................
	defb 004h,086h,000h,00ah,000h,004h,06ah,000h,00fh,000h,01ch,0a5h,0a5h,004h,077h,000h	; a583  ......j.......w.
	defb 014h,000h,004h,086h,000h,014h,000h,004h,08eh,000h,014h,000h,004h,09fh,000h,014h	; a593  ................
	defb 000h,01ah,004h,077h,000h,014h,000h,004h,06ah,000h,014h,000h,004h,05fh,000h,014h	; a5a3  ...w....j...._..
	defb 000h,004h,059h,000h,014h,000h,018h,002h,002h,03dh,0a6h,002h,066h,0a6h,002h,03dh	; a5b3  ..Y......=..f..=
	defb 0a6h,002h,085h,0a6h,002h,03dh,0a6h,002h,0a4h,0a6h,01ch,003h,0a6h,004h,0deh,001h	; a5c3  .....=..........
	defb 00fh,000h,004h,059h,000h,005h,000h,004h,050h,000h,005h,000h,004h,047h,000h,00ah	; a5d3  ...Y....P....G..
	defb 000h,004h,043h,000h,00ah,000h,004h,03ch,000h,005h,000h,004h,043h,000h,00ah,000h	; a5e3  ..C....<....C...
	defb 004h,047h,000h,00ah,000h,004h,050h,000h,005h,000h,004h,000h,000h,005h,000h,01ah	; a5f3  .G....P.........
	defb 004h,0deh,001h,005h,000h,004h,059h,000h,005h,000h,004h,050h,000h,005h,000h,004h	; a603  ......Y....P....
	defb 047h,000h,005h,000h,004h,043h,000h,005h,000h,004h,03fh,000h,005h,000h,004h,03ch	; a613  G....C....?....<
	defb 000h,005h,000h,004h,038h,000h,00fh,000h,004h,047h,000h,00ah,000h,004h,050h,000h	; a623  ....8....G....P.
	defb 00ah,000h,004h,059h,000h,00ah,000h,012h,043h,0a5h,004h,050h,000h,005h,000h,004h	; a633  ...Y....C..P....
	defb 059h,000h,005h,000h,004h,050h,000h,005h,000h,004h,059h,000h,005h,000h,004h,050h	; a643  Y....P....Y....P
	defb 000h,00ah,000h,004h,059h,000h,005h,000h,004h,050h,000h,00ah,000h,004h,047h,000h	; a653  ....Y....P....G.
	defb 005h,000h,014h,004h,0aah,001h,005h,000h,004h,047h,000h,005h,000h,004h,066h,001h	; a663  .........G....f.
	defb 005h,000h,004h,047h,000h,005h,000h,004h,0aah,001h,005h,000h,004h,047h,000h,005h	; a673  ...G.........G..
	defb 000h,014h,004h,066h,001h,005h,000h,004h,047h,000h,005h,000h,004h,0deh,001h,005h	; a683  ...f....G.......
	defb 000h,004h,047h,000h,005h,000h,004h,066h,001h,005h,000h,004h,047h,000h,005h,000h	; a693  ..G....f....G...
	defb 014h,004h,018h,002h,005h,000h,004h,047h,000h,005h,000h,004h,0aah,001h,005h,000h	; a6a3  .......G........
	defb 004h,047h,000h,005h,000h,004h,018h,002h,005h,000h,004h,047h,000h,005h,000h,014h	; a6b3  .G.........G....

; ----------------------------------------------------------------------
; DATOS env_a6c3: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa6c3..0xa6c5  (2 bytes)
DATA_env_a6c3:
	defb 0f4h,081h	; a6c3

; ----------------------------------------------------------------------
; DATOS env_a6c5: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa6c5..0xa6cc  (7 bytes)
DATA_env_a6c5:
	defb 000h,000h,003h,0fdh,003h,0fdh,080h	; a6c5

; ----------------------------------------------------------------------
; DATOS guion_a6cc: Guion de musica o efecto de 0xA6CC (ordenes del interprete
;   0xA2B7)
;   0xa6cc..0xa746  (122 bytes)
DATA_guion_a6cc:
	defb 00eh,001h,047h,0a7h,006h,00fh,008h,00ch,01fh,004h,000h,000h,010h,000h,004h,000h	; a6cc  ..G.............
	defb 000h,008h,000h,00ch,001h,018h,002h,004h,000h,000h,008h,000h,01ah,00ch,01fh,004h	; a6dc  ................
	defb 000h,000h,008h,000h,00ch,01fh,018h,003h,004h,000h,000h,010h,000h,01ah,018h,002h	; a6ec  ................
	defb 00ch,01fh,004h,000h,000h,008h,000h,00ch,001h,004h,000h,000h,008h,000h,00ch,01fh	; a6fc  ................
	defb 004h,000h,000h,008h,000h,01ch,021h,0a7h,00ch,000h,004h,000h,000h,010h,000h,004h	; a70c  ......!.........
	defb 000h,000h,008h,000h,01ah,00ch,000h,004h,000h,000h,008h,000h,018h,002h,004h,000h	; a71c  ................
	defb 000h,004h,000h,01ah,004h,000h,000h,008h,000h,006h,000h,00eh,005h,049h,0a7h,010h	; a72c  .............I..
	defb 003h,04bh,0a7h,00ch,01eh,004h,077h,000h,064h,000h	; a73c  .K....w.d.

; ----------------------------------------------------------------------
; DATOS guion_a746: Guion de musica o efecto de 0xA746 (ordenes del interprete
;   0xA2B7)
;   0xa746..0xa747  (1 bytes)
DATA_guion_a746:
	defb 000h	; a746

; ----------------------------------------------------------------------
; DATOS env_a747: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa747..0xa749  (2 bytes)
DATA_env_a747:
	defb 0f1h,081h	; a747

; ----------------------------------------------------------------------
; DATOS env_a749: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa749..0xa74b  (2 bytes)
DATA_env_a749:
	defb 001h,080h	; a749

; ----------------------------------------------------------------------
; DATOS env_a74b: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa74b..0xa74d  (2 bytes)
DATA_env_a74b:
	defb 0fbh,080h	; a74b

; ----------------------------------------------------------------------
; DATOS guion_a74d: Guion de musica o efecto de 0xA74D (ordenes del interprete
;   0xA2B7)
;   0xa74d..0xa75d  (16 bytes)
DATA_guion_a74d:
	defb 006h,00ch,00eh,001h,05dh,0a7h,00ch,008h,008h,004h,000h,000h,014h,000h,00ah,000h	; a74d  ....]...........

; ----------------------------------------------------------------------
; DATOS env_a75d: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa75d..0xa767  (10 bytes)
DATA_env_a75d:
	defb 001h,002h,0feh,0feh,0feh,0feh,0feh,0feh,0fdh,081h	; a75d  ..........

; ----------------------------------------------------------------------
; DATOS guion_a767: Guion de musica o efecto de 0xA767 (ordenes del interprete
;   0xA2B7)
;   0xa767..0xa777  (16 bytes)
DATA_guion_a767:
	defb 006h,00ch,00eh,003h,05dh,0a7h,00ch,01eh,008h,004h,000h,000h,02dh,000h,00ah,000h	; a767  ....].......-...

; ----------------------------------------------------------------------
; DATOS guion_a777: Guion de musica o efecto de 0xA777 (ordenes del interprete
;   0xA2B7)
;   0xa777..0xa78c  (21 bytes)
DATA_guion_a777:
	defb 006h,00fh,010h,001h,08ch,0a7h,004h,024h,000h,00ah,000h,010h,001h,08fh,0a7h,004h	; a777  .......$........
	defb 0efh,000h,00ah,000h,000h	; a787

; ----------------------------------------------------------------------
; DATOS env_a78c: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa78c..0xa78f  (3 bytes)
DATA_env_a78c:
	defb 0fah,018h,080h	; a78c

; ----------------------------------------------------------------------
; DATOS env_a78f: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa78f..0xa791  (2 bytes)
DATA_env_a78f:
	defb 0d8h,080h	; a78f

; ----------------------------------------------------------------------
; DATOS guion_a791: Guion de musica o efecto de 0xA791 (ordenes del interprete
;   0xA2B7)
;   0xa791..0xa7a1  (16 bytes)
DATA_guion_a791:
	defb 006h,000h,00eh,001h,0a1h,0a7h,010h,002h,0a4h,0a7h,004h,010h,000h,014h,000h,000h	; a791  ................

; ----------------------------------------------------------------------
; DATOS env_a7a1: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa7a1..0xa7a4  (3 bytes)
DATA_env_a7a1:
	defb 00fh,0f1h,080h	; a7a1

; ----------------------------------------------------------------------
; DATOS env_a7a4: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0xa7a4..0xa7a7  (3 bytes)
DATA_env_a7a4:
	defb 014h,0f0h,080h	; a7a4

; ----------------------------------------------------------------------
; DATOS ram: Las variables y las fichas de objetos (0xA7A7-0xAB5D): en la
;   cinta, relleno de 0xFF; el juego lo borra al arrancar
;   0xa7a7..0xab0d  (870 bytes)
DATA_ram:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7a7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7b7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7c7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7d7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7e7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7f7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a807  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a817  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a827  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a837  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a847  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a857  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a867  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a877  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a887  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a897  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a8a7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a8b7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a8c7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a8d7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a8e7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a8f7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a907  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a917  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a927  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a937  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a947  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a957  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a967  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a977  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a987  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a997  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a9a7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a9b7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a9c7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a9d7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a9e7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a9f7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa07  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa17  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa27  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa37  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa47  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa57  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa67  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa77  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa87  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa97  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aaa7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aab7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aac7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aad7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aae7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aaf7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab07

; ----------------------------------------------------------------------
; DATOS dibujos_marcador: Los dibujos del tercio de abajo de la pantalla (el
;   marcador), 0x400 bytes que van a la VRAM 0x1400 antes de que esta memoria
;   pase a ser fichas y bufer
;   0xab0d..0xaf0d  (1024 bytes)
DATA_dibujos_marcador:
	defb 00bh,036h,05ch,064h,0a4h,078h,0fch,07eh	; ab0d  .6\d.x.~
	defb 000h,000h,000h,000h,001h,007h,00fh,00eh	; ab15  ........
	defb 006h,00eh,01eh,00eh,0dah,0e9h,0d8h,0b8h	; ab1d  ........
	defb 0c0h,0e0h,0f0h,0e0h,0b7h,02fh,03bh,03dh	; ab25  ...../;=
	defb 000h,000h,000h,000h,000h,0c0h,0e0h,0e0h	; ab2d  ........
	defb 00ch,01eh,01eh,03ch,038h,038h,013h,006h	; ab35  ...<88..
	defb 018h,034h,04eh,083h,039h,0fch,082h,000h	; ab3d  .4N.9...
	defb 018h,02ch,072h,0c1h,09ch,03fh,041h,000h	; ab45  .,r..?A.
	defb 030h,078h,078h,02ch,01ch,01ch,0c8h,060h	; ab4d  0xx,...`
	defb 000h,000h,000h,01ch,03eh,076h,073h,073h	; ab55  ....>vss
	defb 003h,007h,007h,002h,000h,001h,003h,006h	; ab5d  ........
	defb 087h,0c2h,061h,061h,0c3h,086h,006h,011h	; ab65  ..aa....
	defb 080h,0e0h,030h,058h,058h,0dch,0dch,0dch	; ab6d  ..0XX...
	defb 037h,07ah,0fch,0f5h,03ch,0c2h,094h,0aah	; ab75  7z..<...
	defb 0ffh,000h,0bfh,055h,0aah,000h,000h,000h	; ab7d  ...U....
	defb 0ffh,000h,0ffh,055h,0aah,000h,000h,000h	; ab85  ...U....
	defb 0ffh,000h,0ffh,055h,0aah,000h,000h,000h	; ab8d  ...U....
	defb 0ffh,000h,0fah,055h,0aah,000h,000h,000h	; ab95  ...U....
	defb 0ech,05eh,0bfh,02fh,0bch,043h,029h,055h	; ab9d  .^./.C)U
	defb 001h,007h,00ch,01ah,01ah,03bh,03bh,03bh	; aba5  .....;;;
	defb 0e0h,040h,080h,080h,0c0h,060h,060h,088h	; abad  .@...``.
	defb 020h,079h,00eh,007h,007h,06eh,0eeh,0cch	; abb5   y...n..
	defb 0f0h,0f8h,067h,09fh,00fh,066h,096h,091h	; abbd  ..g..f..
	defb 038h,0c6h,083h,033h,03eh,01ch,000h,0ffh	; abc5  8..3>...
	defb 000h,000h,003h,006h,004h,00ch,00bh,0cfh	; abcd  ........
	defb 000h,078h,086h,001h,001h,0c1h,0c8h,080h	; abd5  .x......
	defb 000h,011h,00bh,0c3h,040h,0c4h,021h,01eh	; abdd  ....@.!.
	defb 0e3h,0f7h,0d5h,036h,036h,063h,0c1h,000h	; abe5  ...66c..
	defb 080h,0c4h,0e8h,061h,001h,011h,0c2h,03ch	; abed  ...a...<
	defb 000h,00fh,030h,0c0h,040h,0c1h,009h,000h	; abf5  ..0.@...
	defb 000h,000h,0e0h,030h,010h,098h,0e8h,0f8h	; abfd  ...0....
	defb 0d0h,06ch,07ah,026h,025h,05eh,07fh,0feh	; ac05  .lz&%^..
	defb 0e1h,040h,0c0h,08ch,09eh,096h,02fh,01fh	; ac0d  .@..../.
	defb 001h,00eh,007h,01ah,01ch,000h,00ch,002h	; ac15  ........
	defb 0fch,086h,07dh,07eh,03ch,001h,01dh,00bh	; ac1d  ..}~<...
	defb 07fh,0c2h,07dh,0fch,078h,000h,070h,0a0h	; ac25  ..}.x.p.
	defb 000h,0e0h,0c0h,0b0h,070h,000h,060h,080h	; ac2d  ....p.`.
	defb 000h,000h,000h,003h,00eh,01fh,034h,07ah	; ac35  ......4z
	defb 007h,03bh,0fdh,0f8h,0c4h,022h,010h,000h	; ac3d  .;..."..
	defb 0e0h,0dch,0bfh,01fh,023h,044h,008h,000h	; ac45  ....#D..
	defb 000h,000h,000h,0c0h,070h,0f8h,02ch,01eh	; ac4d  ....p.,.
	defb 023h,003h,003h,001h,001h,000h,000h,000h	; ac55  #.......
	defb 00ch,008h,018h,098h,08ch,0c2h,060h,000h	; ac5d  ......`.
	defb 033h,033h,069h,078h,03ch,01ch,046h,0fbh	; ac65  33ix<.F.
	defb 0bch,0bch,07ch,0f8h,0f8h,072h,004h,0b8h	; ac6d  ..|..r..
	defb 09ch,0bah,0bch,0bah,0bch,0bah,0bch,0bah	; ac75  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ac7d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ac85  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ac8d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ac95  ........
	defb 039h,05dh,03dh,05dh,03dh,05dh,03dh,05dh	; ac9d  9]=]=]=]
	defb 03dh,03dh,03eh,01fh,01fh,04eh,020h,01dh	; aca5  ==>..N .
	defb 0cch,0cch,096h,01eh,03ch,038h,062h,0dfh	; acad  ....<8b.
	defb 00eh,00ch,00eh,06ch,09eh,08ch,04eh,038h	; acb5  ...l..N8
	defb 095h,091h,095h,091h,095h,091h,095h,091h	; acbd  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; acc5  ........
	defb 047h,040h,040h,04ch,04ch,040h,040h,047h	; accd  G@@LL@@G
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; acd5  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; acdd  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ace5  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aced  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; acf5  ........
	defb 070h,000h,000h,018h,018h,000h,000h,070h	; acfd  p......p
	defb 087h,002h,003h,031h,079h,069h,0f4h,0f8h	; ad05  ...1yi..
	defb 02fh,03fh,08eh,096h,08ch,0c0h,040h,0e1h	; ad0d  /?....@.
	defb 00ch,00ah,00fh,006h,001h,000h,000h,000h	; ad15  ........
	defb 007h,006h,018h,01fh,036h,038h,070h,070h	; ad1d  ....68pp
	defb 0c0h,0c0h,030h,0f0h,0d8h,038h,01ch,01ch	; ad25  ..0..8..
	defb 030h,050h,0f0h,060h,080h,000h,000h,000h	; ad2d  0P.`....
	defb 030h,0c0h,0e0h,0e0h,0e0h,0e0h,0c0h,030h	; ad35  0......0
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad3d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad45  ........
	defb 00ch,003h,007h,007h,007h,007h,003h,00ch	; ad4d  ........
	defb 000h,000h,000h,001h,001h,003h,003h,023h	; ad55  .......#
	defb 000h,060h,0c2h,08ch,098h,018h,008h,00ch	; ad5d  .`......
	defb 0fbh,046h,01ch,03ch,078h,069h,033h,033h	; ad65  .F.<xi33
	defb 0b8h,004h,072h,0f8h,0f8h,07ch,0bch,0bch	; ad6d  ..r..|..
	defb 0bch,0bah,0bch,0bah,0bch,0bah,09ch,0aah	; ad75  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad7d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad85  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad8d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad95  ........
	defb 03dh,05dh,03dh,05dh,03dh,05dh,039h,055h	; ad9d  =]=]=]9U
	defb 01dh,020h,04eh,01fh,01fh,03eh,03dh,03dh	; ada5  . N..>==
	defb 0dfh,062h,038h,03ch,01eh,096h,0cch,0cch	; adad  .b8<....
	defb 03eh,04ch,08eh,09ch,06eh,00ch,00eh,00ch	; adb5  >L..n...
	defb 095h,091h,096h,093h,097h,093h,097h,093h	; adbd  ........
	defb 000h,0f0h,00ch,01eh,09ah,0c2h,062h,01ch	; adc5  ......b.
	defb 04fh,0cbh,00ch,00ch,006h,003h,000h,000h	; adcd  O.......
	defb 080h,0c8h,0c3h,002h,003h,084h,078h,000h	; add5  ......x.
	defb 01eh,061h,084h,080h,083h,00bh,011h,000h	; addd  .a......
	defb 000h,0c1h,063h,036h,036h,0d5h,0f7h,0e3h	; ade5  ..c66...
	defb 03ch,0c3h,010h,000h,060h,0e8h,0c4h,080h	; aded  <...`...
	defb 000h,009h,0e1h,0a0h,0e0h,010h,00fh,000h	; adf5  ........
	defb 0f8h,0e8h,098h,018h,030h,0e0h,000h,000h	; adfd  ....0...
	defb 0f4h,0fch,071h,069h,031h,003h,002h,087h	; ae05  ..qi1...
	defb 07eh,0feh,07ah,0a6h,067h,05fh,037h,00ah	; ae0d  ~.z.g_7.
	defb 000h,000h,000h,000h,000h,080h,0e0h,0fch	; ae15  ........
	defb 038h,018h,004h,01ch,01ch,03eh,0deh,0fah	; ae1d  8....>..
	defb 038h,030h,040h,070h,070h,0f8h,0f6h,0beh	; ae25  80@pp...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae2d  ........
	defb 07ah,034h,01fh,00eh,003h,000h,000h,000h	; ae35  z4......
	defb 000h,010h,022h,0c4h,0f8h,0fdh,03bh,007h	; ae3d  .."...;.
	defb 000h,008h,044h,023h,01fh,0bfh,0dch,0e0h	; ae45  ..D#....
	defb 05eh,02ch,0f8h,070h,0c0h,000h,000h,000h	; ae4d  ^,.p....
	defb 073h,073h,076h,03eh,01ch,000h,000h,000h	; ae55  ssv>....
	defb 006h,003h,001h,000h,002h,007h,007h,003h	; ae5d  ........
	defb 011h,006h,086h,0c3h,061h,061h,0c2h,087h	; ae65  ....aa..
	defb 0dch,0dch,0dch,058h,058h,030h,0e0h,080h	; ae6d  ...XX0..
	defb 094h,0aah,0c2h,03dh,0f4h,0fdh,07ah,037h	; ae75  ...=..z7
	defb 000h,000h,000h,055h,0aah,05fh,000h,0ffh	; ae7d  ...U._..
	defb 000h,000h,000h,055h,0aah,0ffh,000h,0ffh	; ae85  ...U....
	defb 000h,000h,000h,055h,0aah,0ffh,000h,0ffh	; ae8d  ...U....
	defb 000h,000h,000h,055h,0aah,0fdh,000h,0ffh	; ae95  ...U....
	defb 029h,055h,043h,03ch,0afh,03fh,05eh,0ech	; ae9d  )UC<.?^.
	defb 03bh,03bh,03bh,01ah,01ah,00ch,007h,001h	; aea5  ;;;.....
	defb 088h,060h,060h,0c0h,080h,080h,040h,0e0h	; aead  .``...@.
	defb 0ceh,0ech,06eh,007h,007h,00eh,079h,020h	; aeb5  ..n...y 
	defb 097h,093h,067h,00eh,09eh,064h,0f8h,0f0h	; aebd  ..g..d..
	defb 000h,003h,007h,006h,006h,006h,007h,003h	; aec5  ........
	defb 000h,08eh,0dfh,0dbh,0dfh,0deh,0d8h,088h	; aecd  ........
	defb 000h,038h,07dh,061h,079h,061h,07dh,038h	; aed5  .8}aya}8
	defb 000h,0e3h,0f7h,0b6h,0f7h,0e7h,0b6h,0a2h	; aedd  ........
	defb 000h,080h,0c1h,0c1h,0c0h,0c0h,0c2h,081h	; aee5  ........
	defb 000h,0c6h,029h,009h,091h,052h,052h,08ch	; aeed  ..)..RR.
	defb 004h,03fh,044h,044h,074h,088h,088h,088h	; aef5  .?DDt...
	defb 001h,000h,000h,000h,000h,001h,007h,01fh	; aefd  ........
	defb 0feh,0ffh,0deh,0e5h,0e6h,0fah,0ech,050h	; af05  .......P

; ----------------------------------------------------------------------
; DATOS colores_marcador: Los colores del marcador (VRAM 0x3400)
;   0xaf0d..0xb30d  (1024 bytes)
DATA_colores_marcador:
	defb 0b0h,0b0h,030h,030h,030h,030h,030h,030h	; af0d  ..000000
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; af15  PPPPPPPP
	defb 070h,050h,050h,050h,050h,050h,059h,059h	; af1d  pPPPPPYY
	defb 070h,050h,050h,050h,050h,050h,059h,059h	; af25  pPPPPPYY
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; af2d  PPPPPPPP
	defb 0a0h,090h,080h,080h,080h,060h,060h,060h	; af35  .....```
	defb 0a0h,090h,080h,080h,080h,060h,060h,080h	; af3d  .....``.
	defb 0a0h,090h,080h,080h,080h,080h,080h,080h	; af45  ........
	defb 0a0h,090h,080h,080h,080h,060h,060h,060h	; af4d  .....```
	defb 0f0h,0f0h,0f0h,0b0h,030h,020h,020h,0c0h	; af55  ....0  .
	defb 0b0h,030h,020h,020h,0f0h,0c0h,0c0h,0c0h	; af5d  .0  ....
	defb 0b0h,030h,020h,020h,0c0h,0c0h,0c0h,0c0h	; af65  .0  ....
	defb 0b0h,030h,030h,020h,020h,020h,0c0h,0c0h	; af6d  .00   ..
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af75  p.......
	defb 070h,0e0h,050h,040h,040h,0e0h,0e0h,0e0h	; af7d  p.P@@...
	defb 070h,0e0h,050h,040h,040h,0e0h,0e0h,0e0h	; af85  p.P@@...
	defb 070h,0e0h,050h,040h,040h,0e0h,0e0h,0e0h	; af8d  p.P@@...
	defb 070h,0e0h,050h,040h,040h,0e0h,0e0h,0e0h	; af95  p.P@@...
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af9d  p.......
	defb 0b0h,030h,030h,020h,020h,0c0h,0c0h,0c0h	; afa5  .00  ...
	defb 0b0h,030h,030h,020h,020h,0c0h,0c0h,0c0h	; afad  .00  ...
	defb 0f0h,0b0h,0b0h,0b0h,0a0h,0a0h,0a0h,0a0h	; afb5  ........
	defb 0f0h,0b0h,0b0h,0b0h,0a0h,0a0h,0a0h,0a0h	; afbd  ........
	defb 0f0h,0b0h,0b0h,0b0h,0a0h,0a0h,0a0h,0a0h	; afc5  ........
	defb 020h,000h,090h,090h,080h,060h,080h,060h	; afcd   ....`.`
	defb 0f0h,090h,090h,090h,080h,080h,060h,060h	; afd5  ......``
	defb 0f0h,090h,090h,080h,080h,080h,060h,060h	; afdd  ......``
	defb 0a0h,090h,090h,080h,080h,060h,060h,0f0h	; afe5  .....``.
	defb 0a0h,090h,090h,080h,080h,080h,060h,060h	; afed  ......``
	defb 090h,090h,090h,090h,080h,080h,060h,0f0h	; aff5  ......`.
	defb 0f0h,0f0h,090h,090h,080h,080h,080h,060h	; affd  .......`
	defb 0b0h,0b0h,030h,030h,030h,030h,030h,030h	; b005  ..000000
	defb 030h,020h,020h,020h,020h,020h,020h,020h	; b00d  0       
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b015  PPPPPPPP
	defb 059h,050h,050h,050h,050h,050h,050h,050h	; b01d  YPPPPPPP
	defb 059h,050h,050h,050h,050h,050h,050h,050h	; b025  YPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b02d  PPPPPPPP
	defb 0d0h,0d0h,0d0h,090h,090h,090h,0d0h,0d0h	; b035  ........
	defb 0b0h,090h,090h,0d0h,0d0h,0d0h,0d0h,0d0h	; b03d  ........
	defb 0b0h,090h,090h,0d0h,0d0h,0d0h,0d0h,0d0h	; b045  ........
	defb 0d0h,0d0h,0d0h,090h,090h,090h,0d0h,0d0h	; b04d  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0f0h,0f0h,0f0h	; b055  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0f0h	; b05d  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b065  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b06d  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; b075  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b07d  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b085  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b08d  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b095  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; b09d  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b0a5  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b0ad  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b0b5  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b0bd  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b0c5  ........
	defb 060h,060h,0a0h,090h,080h,060h,060h,0a0h	; b0cd  ``...``.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b0d5  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b0dd  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b0e5  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b0ed  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b0f5  ........
	defb 060h,0f0h,0f0h,090h,080h,0f0h,0f0h,0a0h	; b0fd  `.......
	defb 030h,020h,020h,020h,020h,020h,020h,020h	; b105  0       
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b10d          
	defb 090h,090h,090h,090h,090h,090h,090h,090h	; b115  ........
	defb 050h,050h,070h,070h,070h,070h,070h,070h	; b11d  PPpppppp
	defb 050h,050h,070h,070h,070h,070h,070h,070h	; b125  PPpppppp
	defb 090h,090h,090h,090h,090h,090h,090h,090h	; b12d  ........
	defb 090h,090h,0d0h,0d0h,0d0h,0d0h,090h,090h	; b135  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b13d  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b145  ........
	defb 090h,090h,0d0h,0d0h,0d0h,0d0h,090h,090h	; b14d  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b155  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b15d  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b165  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b16d  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; b175  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b17d  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b185  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b18d  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b195  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; b19d  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b1a5  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b1ad  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b1b5  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b1bd  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0b0h,0b0h,0f0h	; b1c5  ........
	defb 090h,090h,080h,080h,080h,060h,0f0h,0f0h	; b1cd  .....`..
	defb 090h,090h,080h,080h,080h,060h,060h,0f0h	; b1d5  .....``.
	defb 090h,090h,080h,080h,080h,080h,060h,0f0h	; b1dd  ......`.
	defb 0f0h,090h,080h,080h,080h,060h,060h,060h	; b1e5  .....```
	defb 090h,090h,080h,0f0h,080h,080h,060h,060h	; b1ed  ......``
	defb 0f0h,090h,080h,080h,080h,080h,060h,0f0h	; b1f5  ......`.
	defb 090h,090h,080h,080h,080h,060h,0f0h,0f0h	; b1fd  .....`..
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b205          
	defb 020h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b20d   .......
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b215  ........
	defb 070h,070h,080h,080h,080h,080h,080h,060h	; b21d  pp.....`
	defb 070h,070h,080h,080h,080h,080h,080h,060h	; b225  pp.....`
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b22d  ........
	defb 0d0h,0d0h,090h,090h,090h,0d0h,0d0h,0d0h	; b235  ........
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,090h,090h,0b0h	; b23d  ........
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,090h,090h,0b0h	; b245  ........
	defb 0d0h,0d0h,090h,090h,090h,0d0h,0d0h,0d0h	; b24d  ........
	defb 0c0h,020h,020h,030h,0b0h,0f0h,0f0h,0f0h	; b255  .  0....
	defb 0c0h,0c0h,0c0h,0f0h,020h,020h,030h,0b0h	; b25d  ....  0.
	defb 0c0h,0c0h,0c0h,0c0h,020h,020h,030h,0b0h	; b265  ....  0.
	defb 0c0h,0c0h,0c0h,020h,020h,030h,030h,0b0h	; b26d  ...  00.
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,070h	; b275  .......p
	defb 0e0h,0e0h,0e0h,040h,040h,050h,070h,070h	; b27d  ...@@Ppp
	defb 0e0h,0e0h,0e0h,040h,040h,050h,0e0h,070h	; b285  ...@@P.p
	defb 0e0h,0e0h,0e0h,040h,040h,050h,0e0h,070h	; b28d  ...@@P.p
	defb 0e0h,0e0h,0e0h,040h,040h,050h,0e0h,070h	; b295  ...@@P.p
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,070h	; b29d  .......p
	defb 0c0h,0c0h,0c0h,020h,020h,030h,030h,0b0h	; b2a5  ...  00.
	defb 0c0h,0c0h,0c0h,0c0h,020h,020h,030h,0b0h	; b2ad  ....  0.
	defb 0a0h,0a0h,0a0h,0a0h,0b0h,0b0h,0b0h,0f0h	; b2b5  ........
	defb 0a0h,0a0h,0a0h,0a0h,0b0h,0b0h,0b0h,0f0h	; b2bd  ........
	defb 0f0h,0f0h,0f0h,0b0h,0a0h,090h,080h,060h	; b2c5  .......`
	defb 0f0h,0f0h,0f0h,0b0h,0a0h,090h,080h,060h	; b2cd  .......`
	defb 0f0h,0f0h,0f0h,0b0h,0a0h,090h,080h,060h	; b2d5  .......`
	defb 0f0h,0f0h,0f0h,0b0h,0a0h,090h,080h,060h	; b2dd  .......`
	defb 0f0h,0f0h,0f0h,0b0h,0a0h,090h,080h,060h	; b2e5  .......`
	defb 0f0h,0f0h,0f0h,0b0h,0a0h,090h,080h,060h	; b2ed  .......`
	defb 0f0h,0f0h,0f0h,0b0h,0a0h,090h,080h,060h	; b2f5  .......`
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b2fd  ........
	defb 020h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b305   .......

; ----------------------------------------------------------------------
; DATOS dibujos_marco: Los dibujos de los caracteres del marco (desde '0', 8
;   bytes)
;   0xb30d..0xb76d  (1120 bytes)
DATA_dibujos_marco:
	defb 000h,000h,000h,001h,006h,00bh,00ch,023h	; b30d  .......#
	defb 000h,000h,000h,063h,0d8h,0f4h,07fh,0bfh	; b315  ...c....
	defb 010h,028h,0d4h,003h,01ch,0e6h,0fah,0fch	; b31d  .(......
	defb 001h,002h,00dh,032h,0c7h,03fh,0ffh,0f8h	; b325  ...2.?..
	defb 001h,086h,059h,067h,09fh,0f0h,00fh,0f7h	; b32d  ..Yg....
	defb 008h,094h,06ah,01bh,0fch,01fh,0e3h,0dch	; b335  ..j.....
	defb 000h,000h,004h,09ah,065h,09ch,0ffh,0ffh	; b33d  ....e...
	defb 000h,000h,000h,000h,020h,0d2h,02dh,0f0h	; b345  .... .-.
	defb 000h,000h,000h,000h,000h,000h,091h,06eh	; b34d  .......n
	defb 000h,000h,000h,000h,000h,005h,03ah,0c1h	; b355  ......:.
	defb 000h,000h,001h,014h,0abh,047h,01fh,0fah	; b35d  .....G..
	defb 000h,020h,01fh,0ffh,0feh,0ebh,055h,0b9h	; b365  . ....U.
	defb 000h,000h,0c0h,0fch,0bfh,05fh,0bfh,09fh	; b36d  ....._..
	defb 000h,000h,007h,03ah,01dh,0c0h,0a0h,0d0h	; b375  ...:....
	defb 000h,02dh,076h,0b6h,0a4h,000h,000h,000h	; b37d  .-v.....
	defb 09bh,0cdh,0cdh,080h,000h,000h,000h,000h	; b385  ........
	defb 070h,0b6h,026h,00dh,000h,000h,000h,000h	; b38d  p.&.....
	defb 000h,080h,0c0h,030h,06ch,003h,006h,001h	; b395  ...0l...
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h	; b39d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,002h	; b3a5  ........
	defb 000h,000h,000h,000h,000h,000h,000h,003h	; b3ad  ........
	defb 000h,000h,000h,000h,001h,03bh,0fbh,0f7h	; b3b5  .....;..
	defb 000h,001h,038h,0feh,0ffh,0e0h,09fh,07eh	; b3bd  ..8....~
	defb 0cdh,097h,0afh,017h,02bh,095h,04bh,08dh	; b3c5  ....+.K.
	defb 0efh,0ffh,0ffh,07dh,0eeh,0dfh,0fbh,01fh	; b3cd  ...}....
	defb 0f9h,0fch,0ffh,0ffh,0fdh,0fbh,07fh,0beh	; b3d5  ........
	defb 0f7h,070h,005h,0bbh,09bh,0ach,01bh,0c7h	; b3dd  .p......
	defb 0dfh,02bh,085h,0e0h,0f8h,07eh,08fh,0f3h	; b3e5  .+...~..
	defb 0fbh,0ffh,0ffh,05fh,0aah,056h,020h,087h	; b3ed  ..._.V .
	defb 037h,0fdh,0efh,057h,0aah,005h,0f0h,0f9h	; b3f5  7..W....
	defb 0ffh,0ffh,0fdh,07dh,0abh,056h,00bh,0c0h	; b3fd  ...}.V..
	defb 091h,0ffh,0feh,06dh,06ah,0d3h,034h,043h	; b405  ...mj.4C
	defb 03fh,0feh,0d5h,0a8h,007h,03bh,0dfh,07fh	; b40d  ?....;..
	defb 0edh,0d0h,00fh,0f5h,05fh,0ffh,0ffh,0bfh	; b415  ...._...
	defb 003h,0ffh,055h,0ffh,0ffh,0ffh,0ffh,0ffh	; b41d  ..U.....
	defb 0bfh,07fh,0ffh,0ffh,0ffh,0ffh,0fdh,0eah	; b425  ........
	defb 0f0h,0e8h,0d2h,0e9h,0b2h,051h,0a2h,0c5h	; b42d  .....Q..
	defb 000h,000h,0a8h,055h,0aah,057h,0bfh,07fh	; b435  ...U.W..
	defb 000h,000h,000h,060h,0ach,0f7h,0ffh,0ffh	; b43d  ...`....
	defb 000h,000h,000h,000h,000h,080h,070h,0efh	; b445  ......p.
	defb 020h,070h,008h,038h,004h,00eh,001h,003h	; b44d   p.8....
	defb 000h,000h,000h,000h,000h,00fh,017h,00fh	; b455  ........
	defb 000h,000h,000h,000h,000h,078h,0f7h,0ffh	; b45d  .....x..
	defb 000h,000h,000h,000h,000h,001h,080h,078h	; b465  .......x
	defb 01bh,031h,020h,080h,0c0h,081h,081h,001h	; b46d  .1 .....
	defb 000h,000h,040h,0c0h,040h,000h,080h,080h	; b475  ..@.@...
	defb 000h,000h,000h,000h,000h,000h,003h,007h	; b47d  ........
	defb 000h,000h,000h,000h,000h,078h,032h,087h	; b485  .....x2.
	defb 000h,000h,000h,000h,000h,000h,001h,001h	; b48d  ........
	defb 00fh,01fh,01fh,00fh,06fh,0dfh,0bfh,0feh	; b495  ....o...
	defb 0f7h,0efh,0eeh,0efh,0f5h,0fah,0fdh,058h	; b49d  .......X
	defb 0f0h,00fh,0feh,0ffh,0fch,0bbh,06fh,0d5h	; b4a5  ......o.
	defb 016h,030h,0b9h,017h,04fh,085h,0d3h,061h	; b4ad  .0..O..a
	defb 067h,073h,069h,064h,0bbh,047h,09dh,0f0h	; b4b5  gsid.G..
	defb 0bch,0f2h,07fh,0ffh,0ffh,0ffh,075h,0d9h	; b4bd  ......u.
	defb 0a3h,049h,087h,0cch,0e0h,0e3h,0e7h,0e2h	; b4c5  .I......
	defb 0ffh,04fh,0fbh,01fh,0cfh,0a6h,0ddh,0b6h	; b4cd  .O......
	defb 0dfh,0dfh,0ffh,09fh,06eh,093h,06fh,01bh	; b4d5  ....n.o.
	defb 0f9h,0fch,0ffh,0ffh,05fh,0e8h,0feh,0afh	; b4dd  ...._...
	defb 0f8h,0beh,0ffh,0feh,0fdh,0f6h,069h,0b0h	; b4e5  ......i.
	defb 031h,0f8h,030h,08fh,07eh,0e9h,0bfh,057h	; b4ed  1.0.~..W
	defb 0fdh,000h,0ffh,0f7h,049h,0bfh,07eh,0cbh	; b4f5  ....I.~.
	defb 055h,02ah,080h,0feh,07fh,092h,0edh,0ffh	; b4fd  U*......
	defb 07dh,0aah,055h,000h,0f8h,0efh,013h,06ch	; b505  }.U....l
	defb 055h,0a8h,002h,000h,07eh,08fh,0f0h,0ffh	; b50d  U...~...
	defb 00bh,057h,0abh,055h,00ah,0e0h,0feh,077h	; b515  .W.U...w
	defb 0feh,0f5h,0eah,050h,0a2h,04dh,017h,0cbh	; b51d  ...P.M..
	defb 0afh,055h,082h,039h,0cch,0e4h,0f2h,0f4h	; b525  .U.9....
	defb 0feh,0ffh,0ffh,05fh,0aah,005h,0a0h,015h	; b52d  ..._....
	defb 0c0h,0f7h,0ffh,0fah,0ach,041h,01ah,0a1h	; b535  .....A..
	defb 0f0h,078h,0fch,0aah,062h,048h,013h,0f8h	; b53d  .x..bH..
	defb 007h,001h,0e0h,0c0h,010h,018h,002h,006h	; b545  ........
	defb 0ffh,0ffh,0ffh,07fh,0fdh,072h,0bch,057h	; b54d  .....r.W
	defb 0fch,094h,0eah,0f7h,0d7h,0afh,01eh,055h	; b555  .......U
	defb 000h,001h,007h,080h,0f0h,0e4h,0aeh,042h	; b55d  .......B
	defb 080h,000h,006h,003h,02ch,0deh,07fh,0bfh	; b565  ....,...
	defb 000h,000h,000h,080h,0c0h,040h,02ah,041h	; b56d  .....@*A
	defb 000h,010h,018h,030h,000h,030h,001h,05ah	; b575  ...0.0.Z
	defb 001h,000h,000h,000h,000h,010h,0a1h,01fh	; b57d  ........
	defb 000h,000h,0c0h,040h,000h,008h,030h,080h	; b585  ...@..0.
	defb 002h,009h,012h,02bh,009h,05ch,03eh,0ddh	; b58d  ...+.\>.
	defb 0f3h,0ffh,0deh,0bdh,0eah,050h,000h,000h	; b595  .....P..
	defb 0f4h,0e8h,0b0h,040h,000h,000h,000h,000h	; b59d  ...@....
	defb 02ah,000h,000h,000h,000h,000h,000h,000h	; b5a5  *.......
	defb 083h,035h,073h,015h,002h,001h,000h,000h	; b5ad  .5s.....
	defb 0a4h,045h,090h,040h,0a0h,0d8h,07fh,007h	; b5b5  .E.@....
	defb 037h,00bh,045h,003h,020h,0f0h,0e0h,080h	; b5bd  7.E. ...
	defb 0c5h,0cah,080h,000h,000h,000h,000h,000h	; b5c5  ........
	defb 058h,0a0h,000h,000h,000h,000h,000h,000h	; b5cd  X.......
	defb 005h,000h,000h,000h,000h,000h,000h,000h	; b5d5  ........
	defb 055h,0abh,000h,001h,002h,001h,000h,000h	; b5dd  U.......
	defb 0c7h,01fh,03fh,07fh,0dfh,0afh,055h,00ah	; b5e5  ..?...U.
	defb 00ah,0e0h,0e4h,09fh,07fh,0ffh,055h,0a0h	; b5ed  ......U.
	defb 0ffh,06ah,015h,0c0h,0ffh,0aah,040h,000h	; b5f5  .j....@.
	defb 0dbh,0ach,041h,01fh,0d5h,0a0h,000h,000h	; b5fd  ..A.....
	defb 083h,032h,0f9h,0f3h,055h,006h,00ch,008h	; b605  .2..U...
	defb 07fh,075h,0d8h,0a3h,0cdh,080h,000h,000h	; b60d  .u......
	defb 0fah,06ch,01bh,0c7h,073h,002h,001h,000h	; b615  .l..s...
	defb 0e5h,053h,039h,02ah,019h,094h,08ch,084h	; b61d  .S9*....
	defb 0f7h,0e2h,0cch,0ffh,0afh,055h,002h,000h	; b625  .....U..
	defb 0e0h,0bfh,015h,0e0h,0ffh,07dh,0aah,015h	; b62d  .....}..
	defb 01fh,0f6h,061h,01dh,0deh,0edh,0d6h,060h	; b635  ..a....`
	defb 066h,01ch,0f8h,0f3h,0d8h,060h,000h,000h	; b63d  f....`..
	defb 010h,060h,0c0h,000h,000h,000h,000h,000h	; b645  .`......
	defb 02ah,015h,0c0h,03ch,01bh,003h,000h,000h	; b64d  *..<....
	defb 0a8h,002h,006h,010h,0b8h,020h,000h,000h	; b655  ..... ..
	defb 000h,004h,00eh,004h,001h,003h,001h,000h	; b65d  ........
	defb 05fh,0beh,0dch,06fh,01ah,005h,030h,06eh	; b665  _..o..0n
	defb 07eh,02bh,0c1h,0feh,0ffh,057h,02ah,001h	; b66d  ~+...W*.
	defb 001h,0ffh,056h,001h,0fdh,0deh,0adh,056h	; b675  ..V....V
	defb 0f6h,061h,01fh,0dfh,0edh,0d6h,060h,000h	; b67d  .a....`.
	defb 001h,006h,08ch,030h,080h,008h,018h,010h	; b685  ...0....
	defb 000h,018h,018h,008h,020h,030h,020h,000h	; b68d  .... 0 .
	defb 010h,070h,020h,000h,060h,060h,040h,000h	; b695  .p .``@.
	defb 020h,030h,000h,018h,018h,010h,000h,004h	; b69d   0......
	defb 00ch,008h,002h,006h,004h,001h,003h,030h	; b6a5  .......0
	defb 069h,0cdh,000h,086h,0c6h,002h,048h,00ch	; b6ad  i.....H.
	defb 004h,000h,00ch,00ch,004h,010h,018h,008h	; b6b5  ........
	defb 000h,018h,018h,008h,000h,030h,030h,020h	; b6bd  .....00 
	defb 000h,030h,030h,010h,040h,060h,060h,024h	; b6c5  .00.@``$
	defb 021h,083h,0c1h,0c4h,086h,034h,038h,000h	; b6cd  !....48.
	defb 020h,018h,010h,004h,00ch,008h,002h,006h	; b6d5   .......
	defb 003h,000h,003h,006h,002h,000h,004h,00ch	; b6dd  ........
	defb 004h,030h,060h,080h,000h,040h,0c0h,080h	; b6e5  .0`..@..
	defb 020h,060h,040h,000h,060h,060h,020h,010h	; b6ed   `@.`` .
	defb 030h,018h,018h,010h,004h,00ch,008h,002h	; b6f5  0.......
	defb 006h,006h,004h,008h,00ch,004h,010h,018h	; b6fd  ........
	defb 008h,020h,030h,030h,010h,040h,060h,060h	; b705  . 00.@``
	defb 020h,080h,040h,0c0h,080h,000h,040h,040h	; b70d   .@...@@
	defb 000h,040h,020h,000h,020h,020h,000h,010h	; b715  .@ .  ..
	defb 010h,010h,000h,008h,008h,000h,06ah,0b7h	; b71d  ......j.
	defb 0f7h,0bfh,07fh,05eh,02eh,01ah,007h,000h	; b725  ...^....
	defb 07bh,0bbh,077h,0ffh,06fh,0efh,07fh,0dfh	; b72d  {.w.o...
	defb 05fh,0feh,05eh,0feh,0aeh,06ch,034h,074h	; b735  _.^..l4t
	defb 034h,078h,038h,058h,038h,018h,039h,01ah	; b73d  4x8X8.9.
	defb 031h,017h,037h,013h,036h,06eh,03eh,05ch	; b745  1.7.6n>\
	defb 0bch,07ch,0ach,05ch,0dch,05ch,02eh,06eh	; b74d  .|.\.\.n
	defb 02eh,06ch,0ceh,0eeh,06eh,056h,035h,017h	; b755  .l..nV5.
	defb 007h,001h,002h,002h,001h,000h,000h,000h	; b75d  ........
	defb 000h,030h,030h,010h,040h,060h,040h,000h	; b765  .00.@`@.

; ----------------------------------------------------------------------
; DATOS colores_marco: Los colores de los caracteres del marco
;   0xb76d..0xbbcd  (1120 bytes)
DATA_colores_marco:
	defb 020h,020h,020h,0b0h,030h,030h,020h,020h	; b76d     .00  
	defb 020h,020h,020h,0b0h,030h,030h,020h,020h	; b775     .00  
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,030h,030h	; b77d  ......00
	defb 0b0h,0b0h,0b0h,0b0h,030h,030h,020h,020h	; b785  ....00  
	defb 0b0h,0b0h,0b0h,030h,030h,020h,020h,020h	; b78d  ...00   
	defb 0b0h,0b0h,0b0h,0b0h,030h,030h,020h,020h	; b795  ....00  
	defb 020h,020h,0b0h,0b0h,0b0h,030h,030h,020h	; b79d    ...00 
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,020h	; b7a5  ....... 
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; b7ad  ........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; b7b5  ........
	defb 0f0h,0f0h,0b0h,0b0h,0b0h,020h,020h,020h	; b7bd  .....   
	defb 020h,0b0h,030h,030h,020h,020h,020h,020h	; b7c5   .00    
	defb 020h,020h,030h,030h,020h,020h,020h,020h	; b7cd    00    
	defb 0d0h,0d0h,070h,070h,050h,020h,020h,020h	; b7d5  ..ppP   
	defb 050h,070h,050h,050h,050h,050h,050h,050h	; b7dd  PpPPPPPP
	defb 070h,050h,050h,050h,050h,050h,050h,050h	; b7e5  pPPPPPPP
	defb 070h,070h,050h,050h,050h,050h,050h,050h	; b7ed  ppPPPPPP
	defb 050h,070h,050h,070h,050h,070h,050h,050h	; b7f5  PpPpPpPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b7fd  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b805  PPPPPPPP
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b80d          
	defb 020h,020h,020h,020h,030h,030h,020h,020h	; b815      00  
	defb 020h,020h,030h,030h,020h,020h,020h,020h	; b81d    00    
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b825          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b82d          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b835          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b83d          
	defb 020h,020h,020h,0b0h,020h,020h,020h,020h	; b845     .    
	defb 020h,020h,020h,020h,0c0h,0c0h,0c0h,0b0h	; b84d      ....
	defb 020h,020h,020h,0c0h,0c0h,0c0h,0b0h,030h	; b855     ....0
	defb 020h,020h,020h,0c0h,020h,0c0h,0c0h,0b0h	; b85d     . ...
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b865          
	defb 020h,020h,0c0h,0c0h,0b0h,0b0h,030h,030h	; b86d    ....00
	defb 020h,0c0h,0b0h,0b0h,030h,030h,020h,020h	; b875   ...00  
	defb 0b0h,0b0h,030h,030h,020h,020h,020h,0c0h	; b87d  ..00   .
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b885        ..
	defb 020h,020h,020h,020h,020h,0c0h,0c0h,0c0h	; b88d       ...
	defb 020h,020h,0c0h,0c0h,0c0h,020h,020h,020h	; b895    ...   
	defb 020h,020h,020h,030h,030h,020h,020h,020h	; b89d     00   
	defb 020h,020h,020h,020h,020h,030h,030h,020h	; b8a5       00 
	defb 070h,050h,070h,050h,070h,050h,070h,050h	; b8ad  pPpPpPpP
	defb 020h,020h,020h,020h,020h,030h,030h,020h	; b8b5       00 
	defb 020h,020h,020h,020h,020h,030h,030h,020h	; b8bd       00 
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,070h,030h,030h	; b8c5  .....p00
	defb 070h,050h,050h,070h,050h,050h,050h,050h	; b8cd  pPPpPPPP
	defb 050h,050h,070h,050h,070h,050h,070h,070h	; b8d5  PPpPpPpp
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b8dd  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,070h,070h	; b8e5  PPPPPPpp
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b8ed          
	defb 030h,020h,020h,020h,020h,020h,020h,020h	; b8f5  0       
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b8fd        ..
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b905        ..
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b90d          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b915          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b91d          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b925          
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b92d        ..
	defb 0b0h,030h,020h,020h,020h,020h,0c0h,0c0h	; b935  .0    ..
	defb 030h,020h,020h,020h,020h,020h,020h,0c0h	; b93d  0      .
	defb 0b0h,030h,030h,020h,020h,020h,0c0h,0c0h	; b945  .00   ..
	defb 0b0h,030h,020h,0b0h,030h,020h,020h,020h	; b94d  .0 .0   
	defb 020h,020h,0b0h,030h,030h,020h,020h,020h	; b955    .00   
	defb 0c0h,0c0h,0b0h,0b0h,030h,030h,020h,020h	; b95d  ....00  
	defb 0c0h,0c0h,0c0h,0f0h,0b0h,030h,030h,020h	; b965  .....00 
	defb 0c0h,0c0h,020h,020h,0b0h,030h,030h,020h	; b96d  ..  .00 
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0b0h,030h,020h	; b975  ......0 
	defb 020h,020h,020h,0c0h,0c0h,020h,020h,020h	; b97d     ..   
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b985          
	defb 020h,020h,020h,0c0h,0c0h,0c0h,030h,030h	; b98d     ...00
	defb 030h,030h,020h,020h,020h,020h,020h,020h	; b995  00      
	defb 030h,030h,020h,020h,020h,020h,020h,020h	; b99d  00      
	defb 020h,020h,070h,050h,070h,050h,070h,050h	; b9a5    pPpPpP
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b9ad        ..
	defb 030h,020h,020h,020h,020h,020h,0c0h,0c0h	; b9b5  0     ..
	defb 0f0h,070h,050h,030h,020h,020h,0c0h,0c0h	; b9bd  .pP0  ..
	defb 050h,020h,030h,030h,030h,030h,020h,020h	; b9c5  P 0000  
	defb 020h,020h,020h,030h,030h,020h,020h,020h	; b9cd     00   
	defb 0d0h,070h,050h,070h,050h,070h,030h,030h	; b9d5  .pPpPp00
	defb 050h,0f0h,0f0h,0f0h,0f0h,030h,030h,030h	; b9dd  P....000
	defb 020h,020h,070h,050h,020h,0e0h,0e0h,020h	; b9e5    pP .. 
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b9ed          
	defb 020h,020h,020h,020h,0c0h,0c0h,020h,020h	; b9f5      ..  
	defb 020h,020h,0c0h,0c0h,020h,020h,020h,020h	; b9fd    ..    
	defb 0c0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ba05  ........
	defb 020h,020h,020h,020h,0c0h,0c0h,020h,020h	; ba0d      ..  
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; ba15        ..
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; ba1d        ..
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; ba25          
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; ba2d  ........
	defb 0c0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0c0h	; ba35  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; ba3d  ........
	defb 020h,020h,020h,020h,0c0h,0c0h,0c0h,0c0h	; ba45      ....
	defb 0c0h,020h,020h,020h,020h,020h,0c0h,0c0h	; ba4d  .     ..
	defb 020h,0c0h,0c0h,020h,020h,0c0h,0c0h,020h	; ba55   ..  .. 
	defb 020h,0c0h,0c0h,020h,0c0h,0c0h,020h,020h	; ba5d   .. ..  
	defb 0c0h,0c0h,0c0h,020h,020h,020h,0e0h,0e0h	; ba65  ...   ..
	defb 020h,020h,020h,0c0h,0c0h,0c0h,020h,020h	; ba6d     ...  
	defb 020h,020h,020h,020h,020h,0e0h,0e0h,020h	; ba75       .. 
	defb 020h,020h,020h,020h,020h,020h,0e0h,0e0h	; ba7d        ..
	defb 020h,020h,020h,020h,0c0h,0c0h,0c0h,020h	; ba85      ... 
	defb 020h,020h,020h,030h,030h,020h,0c0h,0c0h	; ba8d     00 ..
	defb 020h,020h,020h,030h,030h,020h,020h,020h	; ba95     00   
	defb 020h,020h,020h,020h,0c0h,0c0h,020h,020h	; ba9d      ..  
	defb 0e0h,0e0h,020h,0f0h,0f0h,0f0h,0f0h,0f0h	; baa5  .. .....
	defb 0c0h,0c0h,070h,070h,050h,050h,020h,020h	; baad  ..ppPP  
	defb 0c0h,070h,050h,070h,050h,050h,050h,0f0h	; bab5  .pPpPPP.
	defb 050h,070h,050h,070h,070h,050h,070h,050h	; babd  PpPppPpP
	defb 020h,020h,020h,020h,0c0h,0c0h,070h,050h	; bac5      ..pP
	defb 020h,0c0h,020h,020h,020h,0c0h,0c0h,0c0h	; bacd   .   ...
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; bad5        ..
	defb 020h,020h,030h,020h,020h,0c0h,0c0h,020h	; badd    0  .. 
	defb 0e0h,0e0h,020h,020h,020h,070h,050h,070h	; bae5  ..   pPp
	defb 050h,050h,050h,070h,070h,050h,070h,050h	; baed  PPPppPpP
	defb 070h,050h,070h,050h,050h,050h,070h,050h	; baf5  pPpPPPpP
	defb 070h,050h,050h,050h,050h,070h,050h,070h	; bafd  pPPPPpPp
	defb 050h,070h,070h,050h,070h,070h,050h,050h	; bb05  PppPppPP
	defb 070h,050h,050h,050h,050h,070h,070h,050h	; bb0d  pPPPPppP
	defb 070h,050h,050h,050h,070h,070h,050h,070h	; bb15  pPPPppPp
	defb 050h,050h,050h,070h,050h,050h,050h,070h	; bb1d  PPPpPPPp
	defb 050h,050h,050h,070h,070h,050h,050h,070h	; bb25  PPPppPPp
	defb 070h,050h,050h,050h,050h,070h,050h,050h	; bb2d  pPPPPpPP
	defb 070h,050h,070h,070h,050h,070h,070h,050h	; bb35  pPppPppP
	defb 050h,050h,050h,050h,070h,050h,070h,050h	; bb3d  PPPPpPpP
	defb 070h,050h,050h,070h,050h,070h,050h,070h	; bb45  pPPpPpPp
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; bb4d  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; bb55  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; bb5d  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; bb65  ........
	defb 070h,050h,070h,050h,070h,050h,070h,050h	; bb6d  pPpPpPpP
	defb 050h,070h,050h,050h,070h,050h,050h,070h	; bb75  PpPPpPPp
	defb 070h,050h,050h,070h,050h,050h,070h,050h	; bb7d  pPPpPPpP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; bb85  PPPPPPPP
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; bb8d          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; bb95          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; bb9d          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; bba5          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; bbad          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; bbb5          
	defb 020h,020h,0e0h,0e0h,0e0h,020h,020h,020h	; bbbd    ...   
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; bbc5  ........

; ----------------------------------------------------------------------
; DATOS tamano_marco: 0x20 y 0x14: el ancho y el alto del mapa del marco (el
;   codigo los pone a mano)
;   0xbbcd..0xbbcf  (2 bytes)
DATA_tamano_marco:
	defb 020h,014h	; bbcd

; ----------------------------------------------------------------------
; DATOS mapa_marco: El mapa del marco: 20 filas de 32 caracteres ('0' +
;   numero; por debajo de '0', nada)
;   0xbbcf..0xbe4f  (640 bytes)
DATA_mapa_marco:
	defb 000h,000h,000h,000h,030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh,040h,041h,042h,000h,000h,000h,043h,000h,000h,000h,000h,000h	; bbcf  ....0123456789:;<=>?@AB...C.....
	defb 000h,044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,052h,053h,054h,055h,056h,057h,000h,058h,059h,05ah,05bh,05ch,05dh,000h,05eh,05fh,000h	; bbef  .DEFGHIJKLMNOPQRSTUVW.XYZ[\].^_.
	defb 060h,061h,062h,063h,064h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,072h,073h,074h,075h,076h,077h,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh	; bc0f  `abcdefghijklmnopqrstuvwxyz{|}~.
	defb 080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh,090h,091h,092h,093h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh	; bc2f  ................................
	defb 0b4h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a0h	; bc4f  ................................
	defb 0b5h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a1h	; bc6f  ................................
	defb 0b6h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a2h	; bc8f  ................................
	defb 0b7h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a3h	; bcaf  ................................
	defb 0b8h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a4h	; bccf  ................................
	defb 0b9h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a5h	; bcef  ................................
	defb 0bah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a6h	; bd0f  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a7h	; bd2f  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a8h	; bd4f  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a9h	; bd6f  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0aah	; bd8f  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0abh	; bdaf  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h	; bdcf  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b1h	; bdef  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b2h	; be0f  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b3h	; be2f  ................................

; ----------------------------------------------------------------------
; DATOS relleno_final: Relleno de 0xFF hasta el final del bloque (es el bufer
;   de la zona de juego)
;   0xbe4f..0xbfff  (432 bytes)
DATA_relleno_final:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be4f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be5f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be6f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be7f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be8f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be9f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; beaf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bebf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; becf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bedf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; beef  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; beff  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf0f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf1f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf2f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf3f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf4f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf5f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf6f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf7f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf8f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf9f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfaf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfbf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfcf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfdf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfef  ................
