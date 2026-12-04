; ==========================================================================
; MUTAN ZONE - MSX - parte 2 (cara B)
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
l935dh:	equ 0x0935d

; ----------------------------------------------------------------------
; DATOS jp_cargador: jp 0xC000: los tres primeros bytes del bloque; el
;   cargador salta a 0x0103
;   0x0100..0x0103  (3 bytes)
DATA_jp_cargador:
	defb 0c3h,000h,0c0h	; 0100

; ======================================================================
; CODIGO 0x0103..0x0465  (866 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE Y BUCLE PRINCIPAL =====
; ----------------------------------------------------------------------
arranque:		; Entrada desde el cargador: pila propia en 0xC500 y todo el sistema en marcha (0x9891)
	di			;0103   ; sin interrupciones hasta que el juego ponga las suyas
	ld sp,0a7c6h		;0104   ; la pila baja desde 0xC500, justo encima del cargador
	call inicia		;0107   ; inicia: Variables a cero, interrupcion, pantalla, marco y zona de juego en bla
partida_nueva:		; Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambien tras BS o el fin)
	ld sp,0a7c6h		;010a
	call borra_bufer		;010d   ; la zona de juego (el bufer de 0xB000) a cero
	call vidas_iniciales		;0110   ; 5 vidas y 1 vida por muerte
	call dibuja_marcador		;0113   ; marcador: cifra de la barra, vidas y puntos
	call musica_presentacion		;0116   ; la musica de la presentacion
	call color_zona		;0119   ; color_zona: La zona de juego con el color de 0x95DE (dibujo y fondo)
	call presentacion		;011c   ; la presentacion: el laberinto; vuelve al acabar (o con ENTER)
	call color_zona		;011f   ; la zona de juego con el color elegido (teclas 1-9)
	call variables_partida		;0122   ; variables de la partida
	call bandas_fondo		;0125   ; las tres bandas del fondo
	call vacia_objetos		;0128   ; la tabla de objetos vacia
	call crea_objetos		;012b   ; los objetos de la fase, desde la lista de 0x6EDB
	call coloca_jugador		;012e   ; el jugador, en el arranque o en el ultimo punto de control
	call inicia_mira		;0131   ; la mira del principio
	call llena_tira		;0134   ; llena_tira: Llena la tira de caracteres con las 33 columnas que se ven
	call pinta_fondo		;0137   ; el fondo de la pantalla
	call vuelca_zona		;013a   ; la zona de juego, del bufer a la VRAM
bucle_juego:		; Un cuadro de juego: teclas, trucos, pausa, la mira, el reloj y todos los objetos; cada 3 interrupciones
	ld a,(09fd6h)		;013d   ; las teclas del cuadro anterior, para ver que se acaba de pulsar
	ld (09fd7h),a		;0140   ; 0x9FD7 teclas del cuadro anterior
	call truco_egos		;0143   ; truco_egos: Con E+G+O+S pulsadas a la vez (tabla 0x72C7), 0x9FD8 = 0xFF: el choque
	call lee_mandos		;0146   ; lee_mandos: 0x9FD6 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	call teclas_partida		;0149   ; teclas_partida: BS abandona la partida (sin punto de control); STOP la para hasta otra
	call mira_y_reloj		;014c   ; mira_y_reloj: Mueve el visor y descuenta el reloj de la barra
	call cuadro_juego		;014f   ; cuadro_juego: Un cuadro: objetos, desplazamiento del fondo, restaurar fondo, pintar
	ld e,003h		;0152
	call espera_cuadros		;0154   ; espera_cuadros: Espera a que el contador de interrupciones 0xA015 llegue a E, y lo pon
	call teclas_de_color		;0157   ; teclas_de_color: Las teclas 1-9 dan el color de la zona de juego (0x95C2); con el 0 pul
	jr bucle_juego		;015a
espera_cuadros:		; Espera a que el contador de interrupciones 0xA015 llegue a E, y lo pone a cero
	ld a,(0a015h)		;015c   ; 0xA015 sube en cada interrupcion (0x9099)
	cp e			;015f
	jr c,espera_cuadros		;0160
	xor a			;0162
	ld (0a015h),a		;0163   ; 0xA015 contador de interrupciones
	ret			;0166
vidas_iniciales:		; 5 vidas (0x9FFE) y 1 vida por muerte (0x9FDB; el truco C+H+A+R+L+Y la pone a 0)
	ld a,005h		;0167
	ld (09ffeh),a		;0169   ; 0x9FFE las vidas
	ld a,001h		;016c
	ld (09fdbh),a		;016e   ; 0x9FDB vidas que quita una muerte (1; 0 con el truco CHARLY)
variables_partida:		; Pone a su valor de arranque las variables de una partida (y los 9 interruptores de 0x7161)
	ld bc,0061dh		;0171   ; 0x061D: alto y ancho de la aeromoto
	ld (06e6ah),bc		;0174   ; 0x6E6A alto y ancho del jugador (0x20 o 0x0E agachado)
	call apaga_interruptores		;0178   ; los interruptores a cero
	xor a			;017b
	ld (09fdch),a		;017c
	ld (06627h),a		;017f
	set 2,a		;0182   ; 0xA03F = 4
	ld (0a03fh),a		;0184   ; bit 2 de 0xA03F: en el principio del nivel
	ld hl,00000h		;0187   ; el desplazamiento del fondo (0xA033) y los puntos (0x9FFF) a cero
	ld (0a033h),hl		;018a   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld (09fffh),hl		;018d   ; 0x9FFF los puntos
	ld a,032h		;0190   ; 0x9FFB: 50 cuadros por segmento de la barra
	ld (09ffbh),a		;0192   ; 0x9FFB cuadros hasta el siguiente segmento (50)
	ld a,009h		;0195   ; la cifra de la barra empieza en 9
	ld (09ffah),a		;0197   ; 0x9FFA la cifra de la barra (9)
	ld a,014h		;019a   ; y 20 segmentos
	ld (09ff9h),a		;019c   ; 0x9FF9 segmentos de la barra (20)
	ld hl,00400h		;019f   ; 0x9FFC = 0x0400
	ld (09ffch),hl		;01a2   ; 0x9FFC barras vacias
	ret			;01a5
bandas_fondo:		; Las tres bandas del fondo empiezan en 0x0000, 0x0040 y 0x0080
	ld hl,00000h		;01a6
	ld (0a02dh),hl		;01a9   ; 0xA02D origen de las bandas (fila, columna)
	ld hl,00040h		;01ac
	ld (0a02fh),hl		;01af   ; 0xA02F ancho de lo que se ve
	ld hl,00080h		;01b2
	ld (0a031h),hl		;01b5   ; 0xA031 alto de lo que se ve
	ret			;01b8
coloca_jugador:		; El jugador (objeto de 0xA2E5): en el arranque, o en el punto de control 0x9FDA (tabla 0x7009)
	ld ix,0a2e5h		;01b9   ; 0xA2E5 la ficha del jugador
	ld a,(09fdah)		;01bd   ; 0x9FDA: el ultimo punto de control (0 = ninguno)
	or a			;01c0
	jr nz,L_01C8		;01c1
	res 2,(ix+001h)		;01c3   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret			;01c7
L_01C8:
	ld iy,07009h		;01c8   ; con punto de control: su posicion en el fondo sale de la tabla de 0x7009
	ld e,a			;01cc
	ld d,000h		;01cd
	add iy,de		;01cf
	ld l,(iy+000h)		;01d1
	ld h,(iy+001h)		;01d4
	ld (0a2f1h),hl		;01d7   ; la del jugador y la de su copia
	ld (0a301h),hl		;01da   ; 0xA301 la X de la ficha del visor
	jp reaparece		;01dd   ; reaparece: El jugador en el punto de control de su X (tabla de 0x7009, 5 bytes: X
crea_objetos:		; Recorre la lista de objetos de la fase (0x6EDB: tipo, Y, X de 16 bits) y los pone en la tabla de 0xA2F5
	ld iy,06edbh		;01e0
	ld ix,0a2e5h		;01e4   ; 0xA2E5 la ficha del jugador
crea_objetos_desde:		; Crea los objetos de la lista IY a partir de la ficha IX
	ld hl,097b1h		;01e8   ; 0x97B1: la lista de los que quedan fuera de la pantalla
L_01EB:
	ld a,(iy+000h)		;01eb   ; 0xFF acaba la lista
	cp 0ffh		;01ee
	jr z,fin_aparcados		;01f0
	push hl			;01f2
	push iy		;01f3
	ld l,a			;01f5   ; el descriptor del tipo (0x85D3)
	call descriptor_l		;01f6   ; descriptor_l: IY = el descriptor del tipo L (0x64A9 + 7*L), A = su marca
	cp 0ffh		;01f9   ; tipo sin descriptor de pantalla (0xFF): se crea ya
	jr z,L_0219		;01fb
	pop iy		;01fd
	ld l,(iy+002h)		;01ff   ; la X del objeto
	ld h,(iy+003h)		;0202
	call a_la_vista		;0205   ; esta en la pantalla?
	pop hl			;0208
	jr nc,L_0212		;0209
	ld c,080h		;020b   ; fuera por la izquierda: se aparca con la marca 0x80
	call aparca		;020d   ; aparca: Copia la entrada de la lista a la de aparcados (HL): marca C, numero d
	jr siguiente_de_lista		;0210
L_0212:
	ld c,040h		;0212   ; fuera por la derecha: se aparca con la marca 0x40 y se apunta en el objeto
	call aparca_derecha		;0214   ; aparca_derecha: Aparca un objeto por la derecha: lo apunta en su ficha (0x0E/0x0F) y l
	jr crea_objeto		;0217
L_0219:
	pop iy		;0219
	pop hl			;021b
crea_objeto:		; Llena la ficha de 16 bytes del objeto IX con la entrada IY de la lista
	set 7,(ix+000h)		;021c   ; en uso y por arrancar
	set 6,(ix+000h)		;0220   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld a,(iy+000h)		;0224   ; tipo, Y y X
	ld (ix+00ah),a		;0227   ; ficha +0x0A el tipo
	ld a,(iy+001h)		;022a
	ld (ix+00bh),a		;022d   ; ficha +0x0B la Y
	ld a,(iy+002h)		;0230
	ld (ix+00ch),a		;0233   ; ficha +0x0C la X (baja)
	ld a,(iy+003h)		;0236
	ld (ix+00dh),a		;0239   ; ficha +0x0D la X (alta)
	ld de,00010h		;023c   ; siguiente ficha
	add ix,de		;023f
siguiente_de_lista:		; Siguiente entrada de la lista de objetos (4 bytes)
	ld de,00004h		;0241
	add iy,de		;0244
	jr L_01EB		;0246
fin_aparcados:		; Cierra la lista de aparcados con 0xFF
	ld (hl),0ffh		;0248
	ret			;024a
aparca_derecha:		; Aparca un objeto por la derecha: lo apunta en su ficha (0x0E/0x0F) y lo copia
	set 0,(ix+000h)		;024b   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld (ix+00eh),l		;024f   ; ficha +0x0E su entrada de aparcados (baja)
	ld (ix+00fh),h		;0252   ; ficha +0x0F su entrada de aparcados (alta)
aparca:		; Copia la entrada de la lista a la de aparcados (HL): marca C, numero de ficha y los 4 bytes
	ld (hl),c			;0255   ; la marca (0x80 izquierda, 0x40 derecha)
	inc hl			;0256
	ld (hl),a			;0257   ; el numero de ficha
	inc hl			;0258
	ld a,(iy+000h)		;0259   ; tipo
	ld (hl),a			;025c
	inc hl			;025d
	ld a,(iy+001h)		;025e   ; Y
	ld (hl),a			;0261
	inc hl			;0262
	ld a,(iy+002h)		;0263   ; X
	ld (hl),a			;0266
	inc hl			;0267
	ld a,(iy+003h)		;0268
	ld (hl),a			;026b
	inc hl			;026c
	ret			;026d
vacia_objetos:		; Las fichas de objetos (0xA2D5-0xA5C5) a cero y las dos marcas de fin 0xFF
	ld hl,0a2d5h		;026e   ; 0xA2D5 la marca de fin de las fichas (0xFF)
	ld de,0a2d6h		;0271
	ld (hl),000h		;0274
	ld bc,002f0h		;0276
	ldir		;0279
	ld a,0ffh		;027b
	ld (0a2d5h),a		;027d   ; 0xA2D5 la marca de fin de las fichas (0xFF)
	ld (0a5c5h),a		;0280   ; 0xA5C5 la marca de fin de las fichas (0xFF)
	ret			;0283
apaga_interruptores:		; Los 9 interruptores de la tabla 0x7161 (3 bytes: estado y X) a 0
	ld iy,07161h		;0284   ; 9 entradas de 3 bytes
	ld de,00003h		;0288
	ld b,009h		;028b
apaga_uno:		; Un interruptor a 0
	ld (iy+000h),000h		;028d
	add iy,de		;0291
	djnz apaga_uno		;0293
	ret			;0295
teclas_partida:		; BS abandona la partida (sin punto de control); STOP la para hasta otra pulsacion
	ld a,(09fd6h)		;0296   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 7,a		;0299   ; bit 7: BS
	jr z,L_02A4		;029b
	xor a			;029d   ; sin punto de control: la proxima partida empieza de cero
	ld (09fdah),a		;029e   ; 0x9FDA el ultimo punto de control (0 = ninguno)
	jp partida_nueva		;02a1   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
L_02A4:
	bit 6,a		;02a4   ; bit 6: STOP
	ret z			;02a6
	call espera_suelta_stop		;02a7   ; espera a que se suelte y a que se vuelva a pulsar
	call espera_pulsa_stop		;02aa   ; espera_pulsa_stop: Espera a que se pulse STOP
espera_suelta_stop:		; Espera a que se suelte STOP
	call lee_mandos		;02ad   ; lee_mandos: 0x9FD6 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	bit 6,a		;02b0
	jr nz,espera_suelta_stop		;02b2
	ret			;02b4
espera_pulsa_stop:		; Espera a que se pulse STOP
	call lee_mandos		;02b5   ; lee_mandos: 0x9FD6 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	bit 6,a		;02b8
	jr z,espera_pulsa_stop		;02ba
	ret			;02bc
inicia_mira:		; La mira: en (0x34, 0), siguiendo el camino de 0x06B5, cada 4 cuadros, 24 vueltas
	ld hl,00037h		;02bd   ; 0x9FF1/0x9FF2: su posicion
	ld (09ff1h),hl		;02c0   ; 0x9FF1 visor: columna
	xor a			;02c3
	ld (09ff5h),a		;02c4   ; 0x9FF5 = 0: va por el camino; 0x9FF8: pasos que quedan del tramo
	ld (09ff8h),a		;02c7   ; 0x9FF8 visor: pasos que quedan del tramo
	ld a,002h		;02ca
	ld (09ff6h),a		;02cc   ; 0x9FF6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	ld a,01ch		;02cf
	ld (09ff7h),a		;02d1   ; el camino: tramos de 3 bytes (pasos, dy, dx)
	ld hl,006b5h		;02d4
	ld (09ff3h),hl		;02d7   ; y la pinta
	ld de,0b000h		;02da
	jp dibuja_barra		;02dd   ; dibuja_barra: La barra: si el reloj corre (0x66A0), sus 20 caracteres desde DE; si n
fin_de_partida:		; Sin vidas: sin punto de control, partida nueva; con el, cuenta de 9 a 0 y BS sigue desde el
	ld a,(09fdah)		;02e0   ; sin punto de control no hay nada que seguir
	or a			;02e3
	jp z,partida_nueva		;02e4   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
	call borra_barra		;02e7   ; borra la barra
	ld a,039h		;02ea   ; la cuenta empieza en '9'
L_02EC:
	push af			;02ec
	ld b,098h		;02ed   ; la cifra, en el marcador
	ld c,01eh		;02ef
	call escribe_letra		;02f1   ; escribe_letra: Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufe
	call lee_mandos		;02f4   ; lee_mandos: 0x9FD6 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	ld e,019h		;02f7   ; medio segundo por cifra
	call espera_cuadros		;02f9   ; espera_cuadros: Espera a que el contador de interrupciones 0xA015 llegue a E, y lo pon
	pop af			;02fc
	ld de,(09fd6h)		;02fd   ; BS: sigue desde el punto de control
	bit 7,e		;0301
	jp nz,partida_nueva		;0303   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
	cp 030h		;0306   ; al llegar a '0' se pierde el punto de control
	jr z,L_030D		;0308
	dec a			;030a
	jr L_02EC		;030b
L_030D:
	xor a			;030d
	ld (09fdah),a		;030e   ; 0x9FDA el ultimo punto de control (0 = ninguno)
	jp partida_nueva		;0311   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
dibuja_marcador:		; La cifra de la barra, las vidas y los puntos
	call dibuja_cifra_barra		;0314   ; dibuja_cifra_barra: La cifra de la barra (0x9FFA) en el marcador, columna 0x2E, fila 0x98
	call dibuja_vidas		;0317   ; dibuja_vidas: Las vidas (0x9FFE) en el marcador, en dos cifras
	jp dibuja_puntos		;031a   ; dibuja_puntos: Los puntos (0x9FFF) en el marcador, en (0x32, 0x98)
mira_y_reloj:		; Mueve el visor y descuenta el reloj de la barra
	call mueve_mira		;031d   ; mueve_mira: Cada 2 cuadros (salvo en el final, 0xA2EF): el visor sigue su camino o
	jp reloj		;0320   ; reloj: Cada 50 cuadros quita un segmento de la barra; con 20 gastados baja la
mueve_mira:		; Cada 2 cuadros (salvo en el final, 0xA2EF): el visor sigue su camino o va hacia el jugador
	ld a,(0a2efh)		;0323
	or a			;0326
	ret nz			;0327
	ld hl,09ff6h		;0328   ; 0x9FF6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	dec (hl)			;032b
	ret nz			;032c
	ld (hl),002h		;032d
	ld a,(09ff5h)		;032f   ; 0x9FF5 visor: la fila del jugador a la que va (0xFF quieto)
	cp 0ffh		;0332
	ret z			;0334
	or a			;0335
	jr nz,mira_a_destino		;0336   ; tiene destino: va derecha a el
	call visor_ve_jugador		;0338   ; si el jugador la tapa, espera
	ret c			;033b
	ld iy,(09ff3h)		;033c   ; el tramo del camino
	ld a,(09ff8h)		;0340   ; 0x9FF8 visor: pasos que quedan del tramo
	or a			;0343   ; quedan pasos del tramo
	jr nz,paso_de_mira		;0344
	ld de,00003h		;0346   ; el siguiente tramo (3 bytes)
	add iy,de		;0349
	ld (09ff3h),iy		;034b   ; 0x9FF3 visor: el tramo del camino
	ld a,(iy+000h)		;034f   ; 0xFF acaba el camino
	cp 0ffh		;0352
	jr z,L_0373		;0354   ; los pasos del tramo nuevo
	ld (09ff8h),a		;0356   ; 0x9FF8 visor: pasos que quedan del tramo
paso_de_mira:		; Un paso: suma dy y dx del tramo a la posicion de la mira
	ld a,(09ff2h)		;0359   ; 0x9FF2 visor: fila
	add a,(iy+001h)		;035c
	ld (09ff2h),a		;035f   ; 0x9FF2 visor: fila
	ld a,(09ff1h)		;0362   ; 0x9FF1 visor: columna
	add a,(iy+002h)		;0365
	ld (09ff1h),a		;0368   ; 0x9FF1 visor: columna
	ld a,(09ff8h)		;036b   ; 0x9FF8 visor: pasos que quedan del tramo
	dec a			;036e
	ld (09ff8h),a		;036f   ; 0x9FF8 visor: pasos que quedan del tramo
	ret			;0372
L_0373:
	ld a,(09ff7h)		;0373   ; 0x9FF7 visor: vueltas al camino
	dec a			;0376
	jr nz,camino_nuevo		;0377
	ld a,01ch		;0379
	inc iy		;037b
	inc iy		;037d
camino_nuevo:		; Pone el camino de la palabra IY+1: su primer tramo y la cuenta de vueltas
	ld l,(iy+001h)		;037f
	ld h,(iy+002h)		;0382
	ld (09ff3h),hl		;0385   ; 0x9FF3 visor: el tramo del camino
	ld (09ff7h),a		;0388   ; 0x9FF7 visor: vueltas al camino
	ld a,(hl)			;038b
	ld (09ff8h),a		;038c   ; 0x9FF8 visor: pasos que quedan del tramo
	ret			;038f
mira_a_destino:		; La mira va a la columna 0x13 y luego a la fila 0x9FF6; al llegar se para y salta 0x66B1
	ld a,(09ff1h)		;0390   ; 0x9FF1 visor: columna
	cp 013h		;0393   ; primero la columna
	jr z,L_03A2		;0395
	ld e,001h		;0397
	jr c,L_039D		;0399
	ld e,0ffh		;039b
L_039D:
	add a,e			;039d
	ld (09ff1h),a		;039e   ; 0x9FF1 visor: columna
	ret			;03a1
L_03A2:
	ld de,(09ff5h)		;03a2   ; luego la fila
	ld a,(09ff2h)		;03a6   ; 0x9FF2 visor: fila
	cp e			;03a9
	jr z,L_03B7		;03aa
	ld e,001h		;03ac
	jr c,L_03B2		;03ae
	ld e,0ffh		;03b0
L_03B2:
	add a,e			;03b2
	ld (09ff2h),a		;03b3   ; 0x9FF2 visor: fila
	ret			;03b6
L_03B7:
	ld a,0ffh		;03b7   ; en su sitio: quieta para siempre y avisa
	ld (09ff5h),a		;03b9   ; 0x9FF5 visor: la fila del jugador a la que va (0xFF quieto)
	jp visor_llega		;03bc   ; visor_llega: El visor llega a su sitio: suelta 0x709C en las fichas de 0xA305, en l
reloj:		; Cada 50 cuadros quita un segmento de la barra; con 20 gastados baja la cifra y la rellena
	call queda_tiempo		;03bf   ; en pausa o sin jugador no cuenta
	ret z			;03c2
	ld a,(09ffbh)		;03c3   ; 0x9FFB: lo baja la interrupcion
	or a			;03c6
	ret nz			;03c7
	ld a,032h		;03c8   ; otros 50 cuadros
	ld (09ffbh),a		;03ca   ; 0x9FFB cuadros hasta el siguiente segmento (50)
	ld hl,09ff9h		;03cd   ; 0x9FF9 segmentos de la barra (20)
	dec (hl)			;03d0   ; un segmento menos
	jp nz,pinta_barra		;03d1   ; pinta_barra: Pinta la barra: los segmentos gastados (20 - 0x9FF9) con 0x9F y los qu
	ld a,(09ffah)		;03d4   ; con la cifra a 0 la barra se queda vacia
	or a			;03d7
	ret z			;03d8
	dec a			;03d9
	ld (09ffah),a		;03da   ; 0x9FFA la cifra de la barra (9)
	ld (hl),014h		;03dd   ; barra llena otra vez
	call dibuja_cifra_barra		;03df   ; dibuja_cifra_barra: La cifra de la barra (0x9FFA) en el marcador, columna 0x2E, fila 0x98
	jp pinta_barra		;03e2   ; pinta_barra: Pinta la barra: los segmentos gastados (20 - 0x9FF9) con 0x9F y los qu
dibuja_cifra_barra:		; La cifra de la barra (0x9FFA) en el marcador, columna 0x2E, fila 0x98
	ld a,(09ffah)		;03e5   ; 0x9FFA la cifra de la barra (9)
	add a,030h		;03e8
	ld c,02eh		;03ea
	ld b,098h		;03ec
	jp escribe_letra		;03ee   ; escribe_letra: Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufe
dibuja_vidas:		; Las vidas (0x9FFE) en el marcador, en dos cifras
	push ix		;03f1
	ld hl,(09ffeh)		;03f3   ; 0x9FFE las vidas
	ld h,000h		;03f6
	call a_cifras		;03f8   ; a cifras en 0xA006
	ld ix,0a006h		;03fb   ; 0xA006 las dos ultimas cifras
	ld c,00ch		;03ff
	ld b,0a0h		;0401   ; en (0x0C, 0xA0)
	call escribe_cifras		;0403   ; escribe_cifras: Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
	pop ix		;0406
	ret			;0408
dibuja_puntos:		; Los puntos (0x9FFF) en el marcador, en (0x32, 0x98)
	ld hl,(09fffh)		;0409   ; 0x9FFF los puntos
	ld c,032h		;040c
	ld b,098h		;040e
	jp escribe_numero		;0410   ; escribe_numero: Escribe el numero HL en (C, B)
musica_partida:		; ld hl,0x9D8E delante de musica_hl (la musica de la partida de la parte 1): SIN LLAMAR
	ld hl,09d8eh		;0413
musica_hl:		; Toca la musica con el guion HL en el canal 0 y el de 0x9D8E en los otros dos
	ld de,09d8eh		;0416
	ld bc,09d8eh		;0419
	jp toca_musica		;041c   ; toca_musica: Toca una musica: los guiones HL, DE y BC en los canales 0, 1 y 2 (borr
musica_presentacion:		; La musica de la presentacion: canales en 0x9E59, 0x9E00 y 0x9DAA
	ld hl,09e59h		;041f
	ld de,09e00h		;0422
	ld bc,09daah		;0425
	jp toca_musica		;0428   ; toca_musica: Toca una musica: los guiones HL, DE y BC en los canales 0, 1 y 2 (borr
L_042B:
	push ix		;042b
	ld ix,0a2e5h		;042d   ; 0xA2E5 la ficha del jugador
	ld hl,007c0h		;0431
	ld (0a033h),hl		;0434   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld a,00ah		;0437
	ld (0a03fh),a		;0439   ; 0xA03F topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	call fondo_otra_vez		;043c   ; fondo_otra_vez: El fondo quieto, sin rectangulos sucios, y la pantalla entera otra vez
	ld (ix+00ah),02dh		;043f
	xor a			;0443
	ld (09ffah),a		;0444   ; 0x9FFA la cifra de la barra (9)
	ld (09ff9h),a		;0447   ; 0x9FF9 segmentos de la barra (20)
	ld (ix+009h),a		;044a
	ld (ix+002h),a		;044d
	ld hl,007e4h		;0450
	ld (0a2f1h),hl		;0453   ; 0xA2F1 la X del jugador
	ld (ix+00bh),020h		;0456
	ld a,0ffh		;045a
	ld (09fd8h),a		;045c   ; 0x9FD8 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	call musica_presentacion		;045f   ; musica_presentacion: La musica de la presentacion: canales en 0x9E59, 0x9E00 y 0x9DAA
	pop ix		;0462
	ret			;0464

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un ret (0xC9) que no ejecuta nadie, detras de la ultima
;   rutina de la pagina 0
;   0x0465..0x0466  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 0465

; ----------------------------------------------------------------------
; DATOS dibujos_por_tipo: Los dibujos de cada tipo de objeto: 48 palabras,
;   cada una a la tabla de su tipo
;   0x0466..0x04c6  (96 bytes)
DATA_dibujos_por_tipo:
	defb 0c6h,004h,0fah,004h,02ch,005h,030h,005h,03ah,005h,048h,005h,052h,005h,058h,005h	; 0466  ....,.0.:.H.R.X.
	defb 060h,005h,068h,005h,070h,005h,074h,005h,074h,005h,07ch,005h,08ch,005h,094h,005h	; 0476  `.h.p.t.t.|.....
	defb 094h,005h,098h,005h,098h,005h,0a8h,005h,0a8h,005h,0b8h,005h,0c4h,005h,0c6h,005h	; 0486  ................
	defb 0deh,005h,0e8h,005h,0eah,005h,0ech,005h,0f0h,005h,0f4h,005h,0f4h,005h,0fch,005h	; 0496  ................
	defb 0fch,005h,00ch,006h,034h,006h,03ch,006h,06ch,006h,078h,006h,07ch,006h,08ch,006h	; 04a6  ....4.<.l.x.|...
	defb 09ah,006h,09eh,006h,0a2h,006h,0a6h,006h,0aah,006h,0aeh,006h,0b0h,006h,0b0h,006h	; 04b6  ................

; ----------------------------------------------------------------------
; DATOS dibujos_t00: Los dibujos del tipo 0: 26 palabras (bit 15: se pinta
;   girado)
;   0x04c6..0x04fa  (52 bytes)
DATA_dibujos_t00:
	defw 00bc1h,00bc1h,08bc1h,08bc1h,00ad7h,00ad7h,08ad7h,08ad7h	; 04c6
	defw 00cabh,00cabh,08cabh,08cabh,00e76h,00f08h,00f9ah,0102ch	; 04d6
	defw 08e76h,08f08h,08f9ah,0902ch,006efh,086efh,010beh,011a0h	; 04e6
	defw 006f6h,006fdh	; 04f6  -> DATA_comp_06f6 DATA_comp_06fd

; ----------------------------------------------------------------------
; DATOS dibujos_t01: Los dibujos del tipo 1: 25 palabras (bit 15: se pinta
;   girado)
;   0x04fa..0x052c  (50 bytes)
DATA_dibujos_t01:
	defw 00d95h,00db2h,00dbeh,00ddbh,00de7h,00e04h,08d95h,08db2h	; 04fa
	defw 08dbeh,08ddbh,08de7h,08e04h,006dah,006e1h,006e8h,006e1h	; 050a
	defw 086dah,086e1h,086e8h,086e1h,00704h,0070bh,00712h,0070bh	; 051a
	defw 00704h	; 052a  -> DATA_comp_0704

; ----------------------------------------------------------------------
; DATOS dibujos_t02: Los dibujos del tipo 2: 2 palabras (bit 15: se pinta
;   girado)
;   0x052c..0x0530  (4 bytes)
DATA_dibujos_t02:
	defw 01322h,01322h	; 052c  -> DATA_dib_1322 DATA_dib_1322

; ----------------------------------------------------------------------
; DATOS dibujos_t03: Los dibujos del tipo 3: 5 palabras (bit 15: se pinta
;   girado)
;   0x0530..0x053a  (10 bytes)
DATA_dibujos_t03:
	defw 0148fh,00739h,00740h,00739h,0148fh	; 0530

; ----------------------------------------------------------------------
; DATOS dibujos_t04: Los dibujos del tipo 4: 7 palabras (bit 15: se pinta
;   girado)
;   0x053a..0x0548  (14 bytes)
DATA_dibujos_t04:
	defw 00704h,0070bh,00712h,00723h,00712h,0070bh,00704h	; 053a

; ----------------------------------------------------------------------
; DATOS dibujos_t05: Los dibujos del tipo 5: 5 palabras (bit 15: se pinta
;   girado)
;   0x0548..0x0552  (10 bytes)
DATA_dibujos_t05:
	defw 00704h,0070bh,00712h,0070bh,00704h	; 0548

; ----------------------------------------------------------------------
; DATOS dibujos_t06: Los dibujos del tipo 6: 3 palabras (bit 15: se pinta
;   girado)
;   0x0552..0x0558  (6 bytes)
DATA_dibujos_t06:
	defw 00704h,0070bh,00704h	; 0552  -> DATA_comp_0704 DATA_comp_070b DATA_comp_0704

; ----------------------------------------------------------------------
; DATOS dibujos_t07: Los dibujos del tipo 7: 4 palabras (bit 15: se pinta
;   girado)
;   0x0558..0x0560  (8 bytes)
DATA_dibujos_t07:
	defw 01559h,0156ah,09559h,0956ah	; 0558  -> DATA_dib_1559 DATA_dib_156a 0x9559 0x956a

; ----------------------------------------------------------------------
; DATOS dibujos_t08: Los dibujos del tipo 8: 4 palabras (bit 15: se pinta
;   girado)
;   0x0560..0x0568  (8 bytes)
DATA_dibujos_t08:
	defw 0157bh,0157bh,0957bh,0957bh	; 0560  -> DATA_dib_157b DATA_dib_157b 0x957b 0x957b

; ----------------------------------------------------------------------
; DATOS dibujos_t09: Los dibujos del tipo 9: 4 palabras (bit 15: se pinta
;   girado)
;   0x0568..0x0570  (8 bytes)
DATA_dibujos_t09:
	defw 01593h,00747h,0074eh,00755h	; 0568  -> DATA_dib_1593 DATA_comp_0747 DATA_comp_074e DATA_comp_0755

; ----------------------------------------------------------------------
; DATOS dibujos_t10: Los dibujos del tipo 10: 2 palabras (bit 15: se pinta
;   girado)
;   0x0570..0x0574  (4 bytes)
DATA_dibujos_t10:
	defw 01637h,01637h	; 0570  -> DATA_dib_1637 DATA_dib_1637

; ----------------------------------------------------------------------
; DATOS dibujos_t11: Los dibujos del tipo 11, 12: 4 palabras (bit 15: se pinta
;   girado)
;   0x0574..0x057c  (8 bytes)
DATA_dibujos_t11:
	defw 0166dh,016afh,016f1h,01733h	; 0574  -> DATA_dib_166d DATA_dib_16af DATA_dib_16f1 DATA_dib_1733

; ----------------------------------------------------------------------
; DATOS dibujos_t13: Los dibujos del tipo 13: 8 palabras (bit 15: se pinta
;   girado)
;   0x057c..0x058c  (16 bytes)
DATA_dibujos_t13:
	defw 0075ch,0076dh,0077eh,0078fh,0875ch,0876dh,0877eh,0878fh	; 057c

; ----------------------------------------------------------------------
; DATOS dibujos_t14: Los dibujos del tipo 14: 4 palabras (bit 15: se pinta
;   girado)
;   0x058c..0x0594  (8 bytes)
DATA_dibujos_t14:
	defw 01985h,019a3h,09985h,099a3h	; 058c  -> DATA_dib_1985 DATA_dib_19a3 0x9985 0x99a3

; ----------------------------------------------------------------------
; DATOS dibujos_t15: Los dibujos del tipo 15, 16: 2 palabras (bit 15: se pinta
;   girado)
;   0x0594..0x0598  (4 bytes)
DATA_dibujos_t15:
	defw 019c1h,019e1h	; 0594  -> DATA_dib_19c1 DATA_dib_19e1

; ----------------------------------------------------------------------
; DATOS dibujos_t17: Los dibujos del tipo 17, 18: 8 palabras (bit 15: se pinta
;   girado)
;   0x0598..0x05a8  (16 bytes)
DATA_dibujos_t17:
	defw 01a01h,007a0h,007a7h,007a0h,09a01h,087a0h,087a7h,087a0h	; 0598

; ----------------------------------------------------------------------
; DATOS dibujos_t19: Los dibujos del tipo 19, 20: 8 palabras (bit 15: se pinta
;   girado)
;   0x05a8..0x05b8  (16 bytes)
DATA_dibujos_t19:
	defw 01bdfh,007aeh,007b5h,007bch,09bdfh,087aeh,087b5h,087bch	; 05a8

; ----------------------------------------------------------------------
; DATOS dibujos_t21: Los dibujos del tipo 21: 6 palabras (bit 15: se pinta
;   girado)
;   0x05b8..0x05c4  (12 bytes)
DATA_dibujos_t21:
	defw 007c3h,007c3h,01dc9h,087c3h,087c3h,09dc9h	; 05b8

; ----------------------------------------------------------------------
; DATOS dibujos_t22: Los dibujos del tipo 22: 1 palabras (bit 15: se pinta
;   girado)
;   0x05c4..0x05c6  (2 bytes)
DATA_dibujos_t22:
	defw 01e97h	; 05c4  -> DATA_dib_1e97

; ----------------------------------------------------------------------
; DATOS dibujos_t23: Los dibujos del tipo 23: 12 palabras (bit 15: se pinta
;   girado)
;   0x05c6..0x05de  (24 bytes)
DATA_dibujos_t23:
	defw 007cah,087cah,007e5h,087e5h,0080fh,0880fh,00834h,08834h	; 05c6
	defw 00859h,08859h,01ea9h,09ea9h	; 05d6  -> DATA_comp_0859 0x8859 DATA_dib_1ea9 0x9ea9

; ----------------------------------------------------------------------
; DATOS dibujos_t24: Los dibujos del tipo 24: 5 palabras (bit 15: se pinta
;   girado)
;   0x05de..0x05e8  (10 bytes)
DATA_dibujos_t24:
	defw 02194h,021abh,021d5h,02213h,02275h	; 05de

; ----------------------------------------------------------------------
; DATOS dibujos_t25: Los dibujos del tipo 25: 1 palabras (bit 15: se pinta
;   girado)
;   0x05e8..0x05ea  (2 bytes)
DATA_dibujos_t25:
	defw 0204ch	; 05e8  -> DATA_dib_204c

; ----------------------------------------------------------------------
; DATOS dibujos_t26: Los dibujos del tipo 26: 1 palabras (bit 15: se pinta
;   girado)
;   0x05ea..0x05ec  (2 bytes)
DATA_dibujos_t26:
	defw 0210eh	; 05ea  -> DATA_dib_210e

; ----------------------------------------------------------------------
; DATOS dibujos_t27: Los dibujos del tipo 27: 2 palabras (bit 15: se pinta
;   girado)
;   0x05ec..0x05f0  (4 bytes)
DATA_dibujos_t27:
	defw 022fch,0086fh	; 05ec  -> DATA_dib_22fc DATA_comp_086f

; ----------------------------------------------------------------------
; DATOS dibujos_t28: Los dibujos del tipo 28: 2 palabras (bit 15: se pinta
;   girado)
;   0x05f0..0x05f4  (4 bytes)
DATA_dibujos_t28:
	defw 00876h,08876h	; 05f0  -> DATA_comp_0876 0x8876

; ----------------------------------------------------------------------
; DATOS dibujos_t29: Los dibujos del tipo 29, 30: 4 palabras (bit 15: se pinta
;   girado)
;   0x05f4..0x05fc  (8 bytes)
DATA_dibujos_t29:
	defw 02410h,02452h,0a410h,0a452h	; 05f4  -> DATA_dib_2410 DATA_dib_2452 0xa410 0xa452

; ----------------------------------------------------------------------
; DATOS dibujos_t31: Los dibujos del tipo 31, 32: 8 palabras (bit 15: se pinta
;   girado)
;   0x05fc..0x060c  (16 bytes)
DATA_dibujos_t31:
	defw 02494h,00896h,02528h,00896h,0a494h,08896h,0a528h,08896h	; 05fc

; ----------------------------------------------------------------------
; DATOS dibujos_t33: Los dibujos del tipo 33: 20 palabras (bit 15: se pinta
;   girado)
;   0x060c..0x0634  (40 bytes)
DATA_dibujos_t33:
	defw 0089dh,008aeh,008bfh,008aeh,0889dh,088aeh,088bfh,088aeh	; 060c
	defw 008bfh,008d0h,008e1h,008f2h,00903h,00914h,088bfh,088d0h	; 061c
	defw 088e1h,088f2h,08903h,08914h	; 062c

; ----------------------------------------------------------------------
; DATOS dibujos_t34: Los dibujos del tipo 34: 4 palabras (bit 15: se pinta
;   girado)
;   0x0634..0x063c  (8 bytes)
DATA_dibujos_t34:
	defw 02828h,0284eh,0a828h,0a84eh	; 0634  -> DATA_dib_2828 DATA_dib_284e 0xa828 0xa84e

; ----------------------------------------------------------------------
; DATOS dibujos_t35: Los dibujos del tipo 35: 24 palabras (bit 15: se pinta
;   girado)
;   0x063c..0x066c  (48 bytes)
DATA_dibujos_t35:
	defw 00925h,00931h,0093dh,08925h,08931h,0893dh,0096dh,00979h	; 063c
	defw 00985h,0896dh,08979h,08985h,00949h,00955h,00961h,08949h	; 064c
	defw 08955h,08961h,00991h,0099dh,009a9h,08991h,0899dh,089a9h	; 065c

; ----------------------------------------------------------------------
; DATOS dibujos_t36: Los dibujos del tipo 36: 6 palabras (bit 15: se pinta
;   girado)
;   0x066c..0x0678  (12 bytes)
DATA_dibujos_t36:
	defw 02a76h,02a80h,02a8eh,0aa76h,0aa80h,0aa8eh	; 066c

; ----------------------------------------------------------------------
; DATOS dibujos_t37: Los dibujos del tipo 37: 2 palabras (bit 15: se pinta
;   girado)
;   0x0678..0x067c  (4 bytes)
DATA_dibujos_t37:
	defw 02a9ch,02b64h	; 0678  -> DATA_dib_2a9c DATA_dib_2b64

; ----------------------------------------------------------------------
; DATOS dibujos_t38: Los dibujos del tipo 38: 8 palabras (bit 15: se pinta
;   girado)
;   0x067c..0x068c  (16 bytes)
DATA_dibujos_t38:
	defw 009b5h,009c6h,089b5h,089c6h,009d7h,009e3h,089d7h,089e3h	; 067c

; ----------------------------------------------------------------------
; DATOS dibujos_t39: Los dibujos del tipo 39: 7 palabras (bit 15: se pinta
;   girado)
;   0x068c..0x069a  (14 bytes)
DATA_dibujos_t39:
	defw 009efh,00a05h,0148fh,00739h,00740h,00739h,0148fh	; 068c

; ----------------------------------------------------------------------
; DATOS dibujos_t40: Los dibujos del tipo 40: 2 palabras (bit 15: se pinta
;   girado)
;   0x069a..0x069e  (4 bytes)
DATA_dibujos_t40:
	defw 02ebdh,02ef5h	; 069a  -> DATA_dib_2ebd DATA_dib_2ef5

; ----------------------------------------------------------------------
; DATOS dibujos_t41: Los dibujos del tipo 41: 2 palabras (bit 15: se pinta
;   girado)
;   0x069e..0x06a2  (4 bytes)
DATA_dibujos_t41:
	defw 00a1bh,00a3bh	; 069e  -> DATA_comp_0a1b DATA_comp_0a3b

; ----------------------------------------------------------------------
; DATOS dibujos_t42: Los dibujos del tipo 42: 2 palabras (bit 15: se pinta
;   girado)
;   0x06a2..0x06a6  (4 bytes)
DATA_dibujos_t42:
	defw 00a5bh,00a7bh	; 06a2  -> DATA_comp_0a5b DATA_comp_0a7b

; ----------------------------------------------------------------------
; DATOS dibujos_t43: Los dibujos del tipo 43: 2 palabras (bit 15: se pinta
;   girado)
;   0x06a6..0x06aa  (4 bytes)
DATA_dibujos_t43:
	defw 00a9bh,00aa7h	; 06a6  -> DATA_comp_0a9b DATA_comp_0aa7

; ----------------------------------------------------------------------
; DATOS dibujos_t44: Los dibujos del tipo 44: 2 palabras (bit 15: se pinta
;   girado)
;   0x06aa..0x06ae  (4 bytes)
DATA_dibujos_t44:
	defw 00ab3h,00abfh	; 06aa  -> DATA_comp_0ab3 DATA_comp_0abf

; ----------------------------------------------------------------------
; DATOS dibujos_t45: Los dibujos del tipo 45: 1 palabras (bit 15: se pinta
;   girado)
;   0x06ae..0x06b0  (2 bytes)
DATA_dibujos_t45:
	defw 00acbh	; 06ae  -> DATA_comp_0acb

; ----------------------------------------------------------------------
; DATOS dibujos_t46: Los dibujos del tipo 46, 47: 4 palabras (bit 15: se pinta
;   girado)
;   0x06b0..0x06b8  (8 bytes)
DATA_dibujos_t46:
	defw 034efh,0351eh,03544h,034efh	; 06b0  -> DATA_dib_34ef DATA_dib_351e DATA_dib_3544 DATA_dib_34ef

; ----------------------------------------------------------------------
; DATOS camino_visor: El camino del visor: tramos (pasos, dy, dx) hasta 0xFF y
;   dos palabras (el mismo camino y el siguiente); dos zigzags, 0x06B8 y
;   0x06C9
;   0x06b8..0x06da  (34 bytes)
DATA_camino_visor:
	defb 00dh,008h,000h,001h,000h,0ffh,00dh,0f8h,000h,001h,000h,0ffh,0ffh,0b8h,006h,0c9h	; 06b8  ................
	defb 006h,00dh,008h,000h,001h,000h,001h,00dh,0f8h,000h,001h,000h,001h,0ffh,0c9h,006h	; 06c8  ................
	defb 0b8h,006h	; 06d8

; ----------------------------------------------------------------------
; DATOS comp_06da: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x06da..0x06e1  (7 bytes)
DATA_comp_06da:
	defb 080h,001h	; 06da
	defb 019h,0feh,006h,010h,00eh	; 06dc

; ----------------------------------------------------------------------
; DATOS comp_06e1: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x06e1..0x06e8  (7 bytes)
DATA_comp_06e1:
	defb 080h,001h	; 06e1
	defb 019h,0feh,006h,032h,00eh	; 06e3

; ----------------------------------------------------------------------
; DATOS comp_06e8: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x06e8..0x06ef  (7 bytes)
DATA_comp_06e8:
	defb 080h,001h	; 06e8
	defb 019h,0feh,006h,054h,00eh	; 06ea

; ----------------------------------------------------------------------
; DATOS comp_06ef: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x06ef..0x06f6  (7 bytes)
DATA_comp_06ef:
	defb 080h,001h	; 06ef
	defb 009h,000h,000h,05eh,035h	; 06f1

; ----------------------------------------------------------------------
; DATOS comp_06f6: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x06f6..0x06fd  (7 bytes)
DATA_comp_06f6:
	defb 080h,001h	; 06f6
	defb 005h,001h,001h,082h,012h	; 06f8

; ----------------------------------------------------------------------
; DATOS comp_06fd: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x06fd..0x0704  (7 bytes)
DATA_comp_06fd:
	defb 080h,001h	; 06fd
	defb 009h,002h,002h,0f0h,012h	; 06ff

; ----------------------------------------------------------------------
; DATOS comp_0704: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0704..0x070b  (7 bytes)
DATA_comp_0704:
	defb 080h,001h	; 0704
	defb 000h,000h,000h,061h,014h	; 0706

; ----------------------------------------------------------------------
; DATOS comp_070b: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x070b..0x0712  (7 bytes)
DATA_comp_070b:
	defb 080h,001h	; 070b
	defb 0fch,0ffh,000h,0edh,013h	; 070d

; ----------------------------------------------------------------------
; DATOS comp_0712: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x0712..0x0723  (17 bytes)
DATA_comp_0712:
	defb 080h,003h	; 0712
	defb 0f9h,0feh,000h,0edh,013h	; 0714
	defb 0f9h,000h,000h,079h,013h	; 0719
	defb 000h,0ffh,000h,079h,013h	; 071e

; ----------------------------------------------------------------------
; DATOS comp_0723: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x0723..0x0739  (22 bytes)
DATA_comp_0723:
	defb 080h,004h	; 0723
	defb 0f4h,0fdh,000h,079h,013h	; 0725
	defb 0f4h,001h,000h,0edh,013h	; 072a
	defb 004h,0fdh,000h,0edh,013h	; 072f
	defb 004h,001h,000h,079h,013h	; 0734

; ----------------------------------------------------------------------
; DATOS comp_0739: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0739..0x0740  (7 bytes)
DATA_comp_0739:
	defb 080h,001h	; 0739
	defb 004h,001h,001h,00fh,015h	; 073b

; ----------------------------------------------------------------------
; DATOS comp_0740: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0740..0x0747  (7 bytes)
DATA_comp_0740:
	defb 080h,001h	; 0740
	defb 006h,002h,002h,045h,015h	; 0742

; ----------------------------------------------------------------------
; DATOS comp_0747: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0747..0x074e  (7 bytes)
DATA_comp_0747:
	defb 080h,001h	; 0747
	defb 004h,000h,000h,0d5h,015h	; 0749

; ----------------------------------------------------------------------
; DATOS comp_074e: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x074e..0x0755  (7 bytes)
DATA_comp_074e:
	defb 080h,001h	; 074e
	defb 005h,000h,000h,0f7h,015h	; 0750

; ----------------------------------------------------------------------
; DATOS comp_0755: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0755..0x075c  (7 bytes)
DATA_comp_0755:
	defb 080h,001h	; 0755
	defb 004h,000h,000h,015h,016h	; 0757

; ----------------------------------------------------------------------
; DATOS comp_075c: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x075c..0x076d  (17 bytes)
DATA_comp_075c:
	defb 080h,003h	; 075c
	defb 00ch,000h,008h,0bbh,018h	; 075e
	defb 00eh,004h,002h,059h,018h	; 0763
	defb 000h,004h,000h,075h,017h	; 0768

; ----------------------------------------------------------------------
; DATOS comp_076d: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x076d..0x077e  (17 bytes)
DATA_comp_076d:
	defb 080h,003h	; 076d
	defb 00dh,000h,008h,005h,019h	; 076f
	defb 00eh,004h,002h,059h,018h	; 0774
	defb 000h,004h,000h,075h,017h	; 0779

; ----------------------------------------------------------------------
; DATOS comp_077e: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x077e..0x078f  (17 bytes)
DATA_comp_077e:
	defb 080h,003h	; 077e
	defb 010h,000h,008h,04bh,019h	; 0780
	defb 00eh,004h,002h,059h,018h	; 0785
	defb 000h,004h,000h,075h,017h	; 078a

; ----------------------------------------------------------------------
; DATOS comp_078f: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x078f..0x07a0  (17 bytes)
DATA_comp_078f:
	defb 080h,003h	; 078f
	defb 00ch,000h,008h,0bbh,018h	; 0791
	defb 00eh,004h,002h,059h,018h	; 0796
	defb 000h,004h,000h,0e7h,017h	; 079b

; ----------------------------------------------------------------------
; DATOS comp_07a0: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x07a0..0x07a7  (7 bytes)
DATA_comp_07a0:
	defb 080h,001h	; 07a0
	defb 007h,000h,000h,0b3h,01ah	; 07a2

; ----------------------------------------------------------------------
; DATOS comp_07a7: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x07a7..0x07ae  (7 bytes)
DATA_comp_07a7:
	defb 080h,001h	; 07a7
	defb 006h,000h,000h,045h,01bh	; 07a9

; ----------------------------------------------------------------------
; DATOS comp_07ae: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x07ae..0x07b5  (7 bytes)
DATA_comp_07ae:
	defb 080h,001h	; 07ae
	defb 002h,000h,000h,047h,01ch	; 07b0

; ----------------------------------------------------------------------
; DATOS comp_07b5: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x07b5..0x07bc  (7 bytes)
DATA_comp_07b5:
	defb 080h,001h	; 07b5
	defb 005h,000h,000h,097h,01ch	; 07b7

; ----------------------------------------------------------------------
; DATOS comp_07bc: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x07bc..0x07c3  (7 bytes)
DATA_comp_07bc:
	defb 080h,001h	; 07bc
	defb 002h,000h,000h,0c3h,01ch	; 07be

; ----------------------------------------------------------------------
; DATOS comp_07c3: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x07c3..0x07ca  (7 bytes)
DATA_comp_07c3:
	defb 080h,001h	; 07c3
	defb 004h,000h,000h,013h,01dh	; 07c5

; ----------------------------------------------------------------------
; DATOS comp_07ca: Dibujo compuesto de 5 piezas (dy, dx, dx girado, dibujo)
;   0x07ca..0x07e5  (27 bytes)
DATA_comp_07ca:
	defb 080h,005h	; 07ca
	defb 000h,000h,000h,0cdh,01eh	; 07cc
	defb 005h,000h,000h,038h,01fh	; 07d1
	defb 01bh,000h,000h,038h,01fh	; 07d6
	defb 025h,000h,000h,038h,01fh	; 07db
	defb 03bh,000h,000h,0deh,01eh	; 07e0

; ----------------------------------------------------------------------
; DATOS comp_07e5: Dibujo compuesto de 8 piezas (dy, dx, dx girado, dibujo)
;   0x07e5..0x080f  (42 bytes)
DATA_comp_07e5:
	defb 080h,008h	; 07e5
	defb 000h,000h,003h,025h,01fh	; 07e7
	defb 003h,000h,003h,0bch,01fh	; 07ec
	defb 013h,000h,003h,0bch,01fh	; 07f1
	defb 037h,000h,003h,025h,01fh	; 07f6
	defb 000h,003h,000h,0cdh,01eh	; 07fb
	defb 005h,003h,000h,038h,01fh	; 0800
	defb 016h,003h,000h,038h,01fh	; 0805
	defb 02ch,003h,000h,0deh,01eh	; 080a

; ----------------------------------------------------------------------
; DATOS comp_080f: Dibujo compuesto de 7 piezas (dy, dx, dx girado, dibujo)
;   0x080f..0x0834  (37 bytes)
DATA_comp_080f:
	defb 080h,007h	; 080f
	defb 000h,000h,002h,025h,01fh	; 0811
	defb 003h,000h,002h,0bch,01fh	; 0816
	defb 027h,000h,002h,025h,01fh	; 081b
	defb 000h,003h,000h,007h,01fh	; 0820
	defb 004h,003h,000h,07ch,01fh	; 0825
	defb 00eh,003h,000h,07ch,01fh	; 082a
	defb 021h,003h,000h,011h,01fh	; 082f

; ----------------------------------------------------------------------
; DATOS comp_0834: Dibujo compuesto de 7 piezas (dy, dx, dx girado, dibujo)
;   0x0834..0x0859  (37 bytes)
DATA_comp_0834:
	defb 080h,007h	; 0834
	defb 000h,000h,002h,030h,01fh	; 0836
	defb 003h,000h,002h,02ah,020h	; 083b
	defb 00dh,000h,002h,02ah,020h	; 0840
	defb 01dh,000h,002h,030h,01fh	; 0845
	defb 000h,002h,000h,007h,01fh	; 084a
	defb 004h,002h,000h,07ch,01fh	; 084f
	defb 017h,002h,000h,011h,01fh	; 0854

; ----------------------------------------------------------------------
; DATOS comp_0859: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x0859..0x086f  (22 bytes)
DATA_comp_0859:
	defb 080h,004h	; 0859
	defb 000h,000h,001h,030h,01fh	; 085b
	defb 003h,000h,001h,02ah,020h	; 0860
	defb 013h,000h,001h,030h,01fh	; 0865
	defb 000h,002h,000h,0a4h,01fh	; 086a

; ----------------------------------------------------------------------
; DATOS comp_086f: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x086f..0x0876  (7 bytes)
DATA_comp_086f:
	defb 080h,001h	; 086f
	defb 007h,000h,000h,05eh,023h	; 0871

; ----------------------------------------------------------------------
; DATOS comp_0876: Dibujo compuesto de 6 piezas (dy, dx, dx girado, dibujo)
;   0x0876..0x0896  (32 bytes)
DATA_comp_0876:
	defb 080h,006h	; 0876
	defb 000h,000h,000h,0ceh,023h	; 0878
	defb 010h,001h,001h,0a4h,023h	; 087d
	defb 024h,001h,001h,0a4h,023h	; 0882
	defb 038h,001h,001h,0a4h,023h	; 0887
	defb 04ch,001h,001h,0a4h,023h	; 088c
	defb 060h,000h,000h,0ceh,023h	; 0891

; ----------------------------------------------------------------------
; DATOS comp_0896: Dibujo compuesto de 1 piezas (dy, dx, dx girado, dibujo)
;   0x0896..0x089d  (7 bytes)
DATA_comp_0896:
	defb 080h,001h	; 0896
	defb 002h,000h,000h,0eah,024h	; 0898

; ----------------------------------------------------------------------
; DATOS comp_089d: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x089d..0x08ae  (17 bytes)
DATA_comp_089d:
	defb 080h,003h	; 089d
	defb 002h,001h,004h,07eh,025h	; 089f
	defb 00ch,000h,000h,0deh,025h	; 08a4
	defb 021h,000h,002h,088h,026h	; 08a9

; ----------------------------------------------------------------------
; DATOS comp_08ae: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x08ae..0x08bf  (17 bytes)
DATA_comp_08ae:
	defb 080h,003h	; 08ae
	defb 000h,001h,004h,09eh,025h	; 08b0
	defb 00ah,000h,000h,0deh,025h	; 08b5
	defb 01fh,001h,002h,020h,027h	; 08ba

; ----------------------------------------------------------------------
; DATOS comp_08bf: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x08bf..0x08d0  (17 bytes)
DATA_comp_08bf:
	defb 080h,003h	; 08bf
	defb 002h,001h,004h,0beh,025h	; 08c1
	defb 00ch,000h,000h,0deh,025h	; 08c6
	defb 021h,001h,002h,0a9h,027h	; 08cb

; ----------------------------------------------------------------------
; DATOS comp_08d0: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x08d0..0x08e1  (17 bytes)
DATA_comp_08d0:
	defb 080h,003h	; 08d0
	defb 002h,001h,004h,09eh,025h	; 08d2
	defb 00ch,000h,000h,0deh,025h	; 08d7
	defb 021h,000h,002h,088h,026h	; 08dc

; ----------------------------------------------------------------------
; DATOS comp_08e1: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x08e1..0x08f2  (17 bytes)
DATA_comp_08e1:
	defb 080h,003h	; 08e1
	defb 002h,001h,004h,0beh,025h	; 08e3
	defb 00ch,000h,000h,0deh,025h	; 08e8
	defb 021h,000h,002h,088h,026h	; 08ed

; ----------------------------------------------------------------------
; DATOS comp_08f2: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x08f2..0x0903  (17 bytes)
DATA_comp_08f2:
	defb 080h,003h	; 08f2
	defb 002h,001h,004h,0beh,0a5h	; 08f4
	defb 00ch,000h,000h,0deh,025h	; 08f9
	defb 021h,000h,002h,088h,026h	; 08fe

; ----------------------------------------------------------------------
; DATOS comp_0903: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x0903..0x0914  (17 bytes)
DATA_comp_0903:
	defb 080h,003h	; 0903
	defb 002h,001h,004h,09eh,0a5h	; 0905
	defb 00ch,000h,000h,0deh,025h	; 090a
	defb 021h,000h,002h,088h,026h	; 090f

; ----------------------------------------------------------------------
; DATOS comp_0914: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x0914..0x0925  (17 bytes)
DATA_comp_0914:
	defb 080h,003h	; 0914
	defb 002h,001h,004h,07eh,0a5h	; 0916
	defb 00ch,000h,000h,0deh,025h	; 091b
	defb 021h,000h,002h,088h,026h	; 0920

; ----------------------------------------------------------------------
; DATOS comp_0925: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0925..0x0931  (12 bytes)
DATA_comp_0925:
	defb 080h,002h	; 0925
	defb 000h,000h,000h,074h,028h	; 0927
	defb 008h,006h,0fch,0a4h,029h	; 092c

; ----------------------------------------------------------------------
; DATOS comp_0931: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0931..0x093d  (12 bytes)
DATA_comp_0931:
	defb 080h,002h	; 0931
	defb 000h,000h,000h,074h,028h	; 0933
	defb 002h,006h,0fch,0beh,029h	; 0938

; ----------------------------------------------------------------------
; DATOS comp_093d: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x093d..0x0949  (12 bytes)
DATA_comp_093d:
	defb 080h,002h	; 093d
	defb 000h,000h,000h,074h,028h	; 093f
	defb 008h,006h,0fch,0f0h,029h	; 0944

; ----------------------------------------------------------------------
; DATOS comp_0949: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0949..0x0955  (12 bytes)
DATA_comp_0949:
	defb 080h,002h	; 0949
	defb 000h,000h,000h,074h,028h	; 094b
	defb 008h,006h,0fdh,022h,02ah	; 0950

; ----------------------------------------------------------------------
; DATOS comp_0955: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0955..0x0961  (12 bytes)
DATA_comp_0955:
	defb 080h,002h	; 0955
	defb 000h,000h,000h,074h,028h	; 0957
	defb 004h,006h,0fdh,036h,02ah	; 095c

; ----------------------------------------------------------------------
; DATOS comp_0961: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0961..0x096d  (12 bytes)
DATA_comp_0961:
	defb 080h,002h	; 0961
	defb 000h,000h,000h,074h,028h	; 0963
	defb 008h,006h,0fdh,056h,02ah	; 0968

; ----------------------------------------------------------------------
; DATOS comp_096d: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x096d..0x0979  (12 bytes)
DATA_comp_096d:
	defb 080h,002h	; 096d
	defb 000h,000h,000h,00ch,029h	; 096f
	defb 008h,006h,0fch,0a4h,029h	; 0974

; ----------------------------------------------------------------------
; DATOS comp_0979: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0979..0x0985  (12 bytes)
DATA_comp_0979:
	defb 080h,002h	; 0979
	defb 000h,000h,000h,00ch,029h	; 097b
	defb 002h,006h,0fch,0beh,029h	; 0980

; ----------------------------------------------------------------------
; DATOS comp_0985: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0985..0x0991  (12 bytes)
DATA_comp_0985:
	defb 080h,002h	; 0985
	defb 000h,000h,000h,00ch,029h	; 0987
	defb 008h,006h,0fch,0f0h,029h	; 098c

; ----------------------------------------------------------------------
; DATOS comp_0991: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0991..0x099d  (12 bytes)
DATA_comp_0991:
	defb 080h,002h	; 0991
	defb 000h,000h,000h,00ch,029h	; 0993
	defb 008h,006h,0fdh,022h,02ah	; 0998

; ----------------------------------------------------------------------
; DATOS comp_099d: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x099d..0x09a9  (12 bytes)
DATA_comp_099d:
	defb 080h,002h	; 099d
	defb 000h,000h,000h,00ch,029h	; 099f
	defb 004h,006h,0fdh,036h,02ah	; 09a4

; ----------------------------------------------------------------------
; DATOS comp_09a9: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09a9..0x09b5  (12 bytes)
DATA_comp_09a9:
	defb 080h,002h	; 09a9
	defb 000h,000h,000h,00ch,029h	; 09ab
	defb 008h,006h,0fdh,056h,02ah	; 09b0

; ----------------------------------------------------------------------
; DATOS comp_09b5: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x09b5..0x09c6  (17 bytes)
DATA_comp_09b5:
	defb 080h,003h	; 09b5
	defb 000h,000h,000h,07eh,025h	; 09b7
	defb 00ah,0fdh,0fch,02ch,02ch	; 09bc
	defb 00dh,0fah,006h,095h,00dh	; 09c1

; ----------------------------------------------------------------------
; DATOS comp_09c6: Dibujo compuesto de 3 piezas (dy, dx, dx girado, dibujo)
;   0x09c6..0x09d7  (17 bytes)
DATA_comp_09c6:
	defb 080h,003h	; 09c6
	defb 000h,000h,000h,09eh,025h	; 09c8
	defb 00ah,0fdh,0fch,02ch,02ch	; 09cd
	defb 00dh,0fah,006h,0b2h,00dh	; 09d2

; ----------------------------------------------------------------------
; DATOS comp_09d7: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09d7..0x09e3  (12 bytes)
DATA_comp_09d7:
	defb 080h,002h	; 09d7
	defb 00ah,0fdh,0fch,02ch,02ch	; 09d9
	defb 00dh,0fah,006h,0beh,00dh	; 09de

; ----------------------------------------------------------------------
; DATOS comp_09e3: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x09e3..0x09ef  (12 bytes)
DATA_comp_09e3:
	defb 080h,002h	; 09e3
	defb 00ah,0fdh,0fch,02ch,02ch	; 09e5
	defb 00dh,0fah,006h,0dbh,00dh	; 09ea

; ----------------------------------------------------------------------
; DATOS comp_09ef: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x09ef..0x0a05  (22 bytes)
DATA_comp_09ef:
	defb 080h,004h	; 09ef
	defb 000h,000h,000h,0d8h,02ch	; 09f1
	defb 00dh,002h,000h,02eh,02eh	; 09f6
	defb 00dh,005h,000h,076h,02dh	; 09fb
	defb 027h,006h,000h,099h,02eh	; 0a00

; ----------------------------------------------------------------------
; DATOS comp_0a05: Dibujo compuesto de 4 piezas (dy, dx, dx girado, dibujo)
;   0x0a05..0x0a1b  (22 bytes)
DATA_comp_0a05:
	defb 080h,004h	; 0a05
	defb 000h,000h,000h,0d8h,02ch	; 0a07
	defb 00dh,002h,000h,02eh,02eh	; 0a0c
	defb 00dh,005h,000h,076h,02dh	; 0a11
	defb 027h,006h,000h,0abh,02eh	; 0a16

; ----------------------------------------------------------------------
; DATOS comp_0a1b: Dibujo compuesto de 6 piezas (dy, dx, dx girado, dibujo)
;   0x0a1b..0x0a3b  (32 bytes)
DATA_comp_0a1b:
	defb 080h,006h	; 0a1b
	defb 000h,000h,000h,02dh,02fh	; 0a1d
	defb 016h,001h,000h,04fh,030h	; 0a22
	defb 024h,001h,000h,089h,030h	; 0a27
	defb 016h,000h,000h,0b3h,02fh	; 0a2c
	defb 016h,004h,000h,0b3h,02fh	; 0a31
	defb 036h,000h,000h,0f5h,02fh	; 0a36

; ----------------------------------------------------------------------
; DATOS comp_0a3b: Dibujo compuesto de 6 piezas (dy, dx, dx girado, dibujo)
;   0x0a3b..0x0a5b  (32 bytes)
DATA_comp_0a3b:
	defb 080h,006h	; 0a3b
	defb 000h,000h,000h,02dh,0afh	; 0a3d
	defb 016h,001h,000h,04fh,030h	; 0a42
	defb 024h,001h,000h,089h,030h	; 0a47
	defb 016h,000h,000h,0b3h,02fh	; 0a4c
	defb 016h,004h,000h,0b3h,02fh	; 0a51
	defb 036h,000h,000h,0f5h,02fh	; 0a56

; ----------------------------------------------------------------------
; DATOS comp_0a5b: Dibujo compuesto de 6 piezas (dy, dx, dx girado, dibujo)
;   0x0a5b..0x0a7b  (32 bytes)
DATA_comp_0a5b:
	defb 080h,006h	; 0a5b
	defb 000h,000h,000h,02dh,02fh	; 0a5d
	defb 016h,001h,000h,015h,030h	; 0a62
	defb 024h,001h,000h,089h,030h	; 0a67
	defb 016h,000h,000h,0b3h,02fh	; 0a6c
	defb 016h,004h,000h,0b3h,02fh	; 0a71
	defb 036h,000h,000h,0f5h,02fh	; 0a76

; ----------------------------------------------------------------------
; DATOS comp_0a7b: Dibujo compuesto de 6 piezas (dy, dx, dx girado, dibujo)
;   0x0a7b..0x0a9b  (32 bytes)
DATA_comp_0a7b:
	defb 080h,006h	; 0a7b
	defb 000h,000h,000h,02dh,0afh	; 0a7d
	defb 016h,001h,000h,015h,030h	; 0a82
	defb 024h,001h,000h,089h,030h	; 0a87
	defb 016h,000h,000h,0b3h,02fh	; 0a8c
	defb 016h,004h,000h,0b3h,02fh	; 0a91
	defb 036h,000h,000h,0f5h,02fh	; 0a96

; ----------------------------------------------------------------------
; DATOS comp_0a9b: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0a9b..0x0aa7  (12 bytes)
DATA_comp_0a9b:
	defb 080h,002h	; 0a9b
	defb 016h,0ffh,0ffh,057h,032h	; 0a9d
	defb 036h,000h,000h,0f5h,02fh	; 0aa2

; ----------------------------------------------------------------------
; DATOS comp_0aa7: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0aa7..0x0ab3  (12 bytes)
DATA_comp_0aa7:
	defb 080h,002h	; 0aa7
	defb 016h,0ffh,0ffh,019h,033h	; 0aa9
	defb 036h,000h,000h,0f5h,02fh	; 0aae

; ----------------------------------------------------------------------
; DATOS comp_0ab3: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0ab3..0x0abf  (12 bytes)
DATA_comp_0ab3:
	defb 080h,002h	; 0ab3
	defb 016h,0ffh,0ffh,0d3h,030h	; 0ab5
	defb 036h,000h,000h,0f5h,02fh	; 0aba

; ----------------------------------------------------------------------
; DATOS comp_0abf: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0abf..0x0acb  (12 bytes)
DATA_comp_0abf:
	defb 080h,002h	; 0abf
	defb 016h,0ffh,0ffh,095h,031h	; 0ac1
	defb 036h,000h,000h,0f5h,02fh	; 0ac6

; ----------------------------------------------------------------------
; DATOS comp_0acb: Dibujo compuesto de 2 piezas (dy, dx, dx girado, dibujo)
;   0x0acb..0x0ad7  (12 bytes)
DATA_comp_0acb:
	defb 080h,002h	; 0acb
	defb 000h,000h,000h,0dbh,033h	; 0acd
	defb 000h,00ch,000h,065h,034h	; 0ad2

; ----------------------------------------------------------------------
; DATOS dib_0ad7: Dibujo de 116 x 8 puntos (8 filas de 29 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0ad7..0x0bc1  (234 bytes)
DATA_dib_0ad7:
	defb 008h,01dh	; 0ad7
	defb 000h,00fh,008h,000h,000h,000h,000h,000h,001h,0f0h,084h,000h,000h,000h,000h,000h,012h,078h,0c2h,000h,000h,000h,000h,000h,025h,0f0h,0e1h,000h,000h	; 0ad9  .................x......%....
	defb 000h,000h,000h,016h,0d2h,0e1h,000h,000h,000h,000h,000h,025h,0f0h,069h,000h,000h,000h,000h,000h,016h,0e1h,0a5h,000h,000h,000h,000h,000h,003h,0d2h	; 0af6  ...........%.i...............
	defb 0c2h,000h,000h,000h,008h,000h,001h,02dh,00eh,000h,000h,001h,084h,000h,001h,0d2h,0e1h,003h,000h,000h,04ah,000h,012h,0b4h,0f0h,03ch,008h,000h,069h	; 0b13  .......-............J....<..i
	defb 000h,012h,0b4h,0c3h,04bh,086h,001h,078h,008h,012h,0b4h,096h,0b4h,02dh,012h,0f0h,084h,001h,0c3h,0b4h,069h,0d2h,00fh,0f0h,086h,002h,069h,00fh,0d2h	; 0b30  ....K..x.....-......i.....i..
	defb 0b4h,069h,078h,02dh,025h,03ch,0d2h,00dh,02dh,0f0h,03ch,078h,012h,096h,0a5h,084h,003h,03ch,03ch,0a5h,001h,0c3h,078h,049h,00ch,069h,078h,0c2h,001h	; 0b4d  .ix-%<..-.<x.....<<...xI.ix..
	defb 0d2h,087h,096h,0c3h,00fh,0f0h,084h,003h,02dh,0e1h,078h,0e1h,0f0h,0e1h,084h,034h,0b4h,0d2h,0e1h,069h,078h,0d2h,008h,069h,01eh,078h,087h,0e1h,05ah	; 0b6a  ........-.x....4...ix..i.x..Z
	defb 069h,000h,0d2h,04bh,00fh,04bh,0c3h,0a5h,086h,000h,02dh,0e1h,0a5h,0e1h,00fh,00fh,008h,000h,012h,04bh,00fh,00fh,0c3h,0c2h,000h,000h,001h,085h,05ah	; 0b87  i..K.K....-........K........Z
	defb 0e1h,078h,0c2h,000h,000h,000h,009h,0b4h,0e1h,0f0h,084h,000h,000h,000h,000h,05ah,069h,0e1h,008h,000h,000h,000h,000h,007h,00eh,00eh,000h,000h,000h	; 0ba4  .x.............Zi............

; ----------------------------------------------------------------------
; DATOS dib_0bc1: Dibujo de 116 x 8 puntos (8 filas de 29 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0bc1..0x0cab  (234 bytes)
DATA_dib_0bc1:
	defb 008h,01dh	; 0bc1
	defb 000h,000h,000h,007h,00ch,000h,000h,000h,000h,000h,000h,078h,0c2h,000h,000h,000h,000h,000h,001h,0b4h,0e1h,000h,000h,000h,000h,000h,012h,078h,0f0h	; 0bc3  ...........x...............x.
	defb 008h,000h,000h,000h,000h,003h,0e1h,0f0h,008h,000h,000h,000h,000h,012h,078h,0b4h,008h,000h,000h,000h,000h,016h,0f0h,05ah,008h,000h,000h,000h,000h	; 0be0  ..............x........Z.....
	defb 069h,0e1h,0e1h,000h,008h,000h,000h,001h,0c3h,01eh,0e1h,001h,084h,000h,000h,012h,0b4h,0c3h,0c2h,000h,04ah,000h,000h,012h,078h,0e1h,00ch,000h,069h	; 0bfd  i...................J...x...i
	defb 000h,000h,034h,078h,00fh,0c2h,001h,078h,008h,000h,034h,069h,069h,084h,012h,0f0h,084h,000h,034h,0a5h,0d2h,00fh,007h,0f0h,086h,002h,034h,04bh,0b4h	; 0c1a  ..4x...x..4ii.....4.......4K.
	defb 078h,069h,078h,02dh,025h,01ah,0b4h,069h,0a5h,0f0h,03ch,078h,012h,096h,0e1h,096h,0c3h,03ch,03ch,0a5h,001h,0c3h,078h,04bh,00ch,069h,078h,0c2h,001h	; 0c37  xix-%..i..<x.....<<...xK.ix..
	defb 0d2h,087h,087h,00fh,00fh,0f0h,084h,003h,02dh,0e1h,03ch,0c3h,0f0h,0e1h,084h,034h,0b4h,0d2h,0f0h,0e1h,078h,0d2h,008h,069h,01eh,078h,087h,0e1h,05ah	; 0c54  ........-.<....4....x..i.x..Z
	defb 069h,000h,0d2h,04bh,00fh,05ah,0c3h,0a5h,086h,000h,02dh,0e1h,0a5h,0a5h,096h,087h,008h,000h,012h,04bh,00fh,03ch,00fh,04ah,000h,000h,001h,085h,04bh	; 0c71  i..K.Z....-........K.<.J....K
	defb 078h,096h,084h,000h,000h,000h,009h,087h,0f0h,0e1h,008h,000h,000h,000h,000h,04bh,0b4h,0e1h,000h,000h,000h,000h,000h,007h,00fh,00eh,000h,000h,000h	; 0c8e  x..............K.............

; ----------------------------------------------------------------------
; DATOS dib_0cab: Dibujo de 116 x 8 puntos (8 filas de 29 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0cab..0x0d95  (234 bytes)
DATA_dib_0cab:
	defb 008h,01dh	; 0cab
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,00eh,000h,000h,000h,000h,000h,000h,034h	; 0cad  ............................4
	defb 0e1h,000h,000h,000h,000h,000h,000h,05ah,0f0h,008h,000h,000h,000h,000h,001h,0b4h,0f0h,084h,000h,000h,000h,000h,001h,078h,078h,084h,000h,000h,000h	; 0cca  .......Z...............xx....
	defb 000h,001h,0b4h,0d2h,084h,000h,000h,000h,000h,007h,078h,0a5h,084h,000h,000h,000h,000h,04bh,03ch,078h,04ah,000h,000h,000h,001h,0b4h,0c3h,0f0h,069h	; 0ce7  ..........x......K<xJ.......i
	defb 000h,000h,000h,012h,078h,0e1h,069h,078h,008h,000h,000h,034h,00fh,0e1h,01eh,0f0h,084h,000h,000h,034h,069h,069h,00fh,0f0h,086h,002h,000h,069h,0b4h	; 0d04  ....x.ix...4.......4ii.....i.
	defb 04bh,069h,078h,02dh,025h,008h,069h,0c3h,02dh,0f0h,03ch,078h,012h,085h,0a5h,0e1h,0d2h,03ch,03ch,0a5h,001h,0c3h,078h,01eh,0b4h,069h,078h,0c2h,001h	; 0d21  Kix-%.i.-.<x.....<<...x..ix..
	defb 0d2h,087h,087h,00fh,00fh,0f0h,084h,003h,02dh,0e1h,00fh,03ch,0f0h,0e1h,084h,034h,0b4h,0d2h,0f0h,096h,0f0h,0d2h,008h,069h,01eh,078h,0e1h,0c3h,0d2h	; 0d3e  ........-..<...4.......i.x...
	defb 069h,000h,0d2h,04bh,00fh,05ah,0c3h,0a5h,086h,000h,02dh,0e1h,096h,0b4h,096h,087h,008h,000h,012h,04bh,078h,0c3h,00fh,04ah,000h,000h,001h,085h,0f0h	; 0d5b  i..K.Z....-........Kx..J.....
	defb 087h,078h,084h,000h,000h,000h,009h,078h,0b4h,078h,008h,000h,000h,000h,000h,01eh,0f0h,069h,000h,000h,000h,000h,000h,007h,00fh,00eh,000h,000h,000h	; 0d78  .x.....x.x.......i...........

; ----------------------------------------------------------------------
; DATOS dib_0d95: Dibujo de 36 x 3 puntos (3 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0d95..0x0db2  (29 bytes)
DATA_dib_0d95:
	defb 003h,009h	; 0d95
	defb 000h,002h,000h,002h,025h,000h,025h,078h,00ch	; 0d97  ....%.%x.
	defb 01eh,087h,0c2h,0e1h,02dh,069h,01eh,096h,0c2h	; 0da0  ....-i...
	defb 001h,078h,00ch,001h,0a5h,000h,000h,00ah,000h	; 0da9  .x.......

; ----------------------------------------------------------------------
; DATOS dib_0db2: Dibujo de 20 x 2 puntos (2 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0db2..0x0dbe  (12 bytes)
DATA_dib_0db2:
	defb 002h,005h	; 0db2
	defb 000h,00ch,00bh,0c2h,0b4h	; 0db4
	defb 069h,00bh,0c2h,000h,00ch	; 0db9

; ----------------------------------------------------------------------
; DATOS dib_0dbe: Dibujo de 36 x 3 puntos (3 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0dbe..0x0ddb  (29 bytes)
DATA_dib_0dbe:
	defb 003h,009h	; 0dbe
	defb 000h,001h,00ch,001h,016h,04ah,012h,069h,0a5h	; 0dc0  .....J.i.
	defb 001h,087h,02dh,012h,05ah,04ah,012h,02dh,084h	; 0dc9  ..-.ZJ.-.
	defb 034h,0c3h,008h,04bh,00eh,000h,004h,000h,000h	; 0dd2  4..K.....

; ----------------------------------------------------------------------
; DATOS dib_0ddb: Dibujo de 20 x 2 puntos (2 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0ddb..0x0de7  (12 bytes)
DATA_dib_0ddb:
	defb 002h,005h	; 0ddb
	defb 000h,00eh,001h,0c3h,012h	; 0ddd
	defb 02dh,034h,0c2h,04bh,00ch	; 0de2

; ----------------------------------------------------------------------
; DATOS dib_0de7: Dibujo de 36 x 3 puntos (3 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0de7..0x0e04  (29 bytes)
DATA_dib_0de7:
	defb 003h,009h	; 0de7
	defb 004h,000h,000h,04bh,00ch,000h,034h,0c2h,008h	; 0de9  ...K..4..
	defb 012h,02dh,084h,012h,05ah,04ah,001h,087h,02dh	; 0df2  .-..ZJ..-
	defb 000h,069h,0a5h,000h,016h,04ah,000h,001h,004h	; 0dfb  .i...J...

; ----------------------------------------------------------------------
; DATOS dib_0e04: Dibujo de 20 x 2 puntos (2 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0e04..0x0e10  (12 bytes)
DATA_dib_0e04:
	defb 002h,005h	; 0e04
	defb 04bh,00ch,034h,0c2h,012h	; 0e06
	defb 02dh,001h,0c2h,000h,00ch	; 0e0b

; ----------------------------------------------------------------------
; DATOS dib_0e10: Dibujo de 32 x 4 puntos (4 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0e10..0x0e32  (34 bytes)
DATA_dib_0e10:
	defb 004h,008h	; 0e10
	defb 000h,000h,000h,000h,000h,000h,004h,000h	; 0e12  ........
	defb 000h,002h,04ah,000h,000h,02dh,004h,000h	; 0e1a  ..J..-..
	defb 001h,086h,008h,000h,000h,009h,084h,000h	; 0e22  ........
	defb 000h,000h,008h,000h,000h,000h,000h,000h	; 0e2a  ........

; ----------------------------------------------------------------------
; DATOS dib_0e32: Dibujo de 32 x 4 puntos (4 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0e32..0x0e54  (34 bytes)
DATA_dib_0e32:
	defb 004h,008h	; 0e32
	defb 000h,004h,000h,000h,000h,04ah,000h,004h	; 0e34  .....J..
	defb 002h,005h,001h,04ah,025h,012h,01ah,00ch	; 0e3c  ...J%...
	defb 002h,025h,085h,004h,001h,012h,00ah,04ah	; 0e44  .%.....J
	defb 012h,009h,025h,004h,001h,000h,002h,000h	; 0e4c  ..%.....

; ----------------------------------------------------------------------
; DATOS dib_0e54: Dibujo de 32 x 4 puntos (4 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0e54..0x0e76  (34 bytes)
DATA_dib_0e54:
	defb 004h,008h	; 0e54
	defb 004h,002h,002h,000h,04ah,025h,025h,004h	; 0e56  ....J%%.
	defb 006h,006h,05ah,04ah,025h,04ah,02dh,004h	; 0e5e  ..ZJ%J-.
	defb 05ah,00dh,096h,00ah,025h,01ah,04bh,02dh	; 0e66  Z...%.K-
	defb 003h,085h,085h,086h,000h,008h,008h,008h	; 0e6e  ........

; ----------------------------------------------------------------------
; DATOS dib_0e76: Dibujo de 96 x 6 puntos (6 filas de 24 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0e76..0x0f08  (146 bytes)
DATA_dib_0e76:
	defb 006h,018h	; 0e76
	defb 000h,000h,000h,007h,008h,000h,000h,000h,001h,078h,084h,000h,000h,000h,012h,0b4h,0c2h,000h,000h,000h,00fh,0f0h,0e1h,000h	; 0e78  .........x..............
	defb 000h,001h,0c3h,03ch,0e1h,000h,000h,012h,0b4h,0d2h,0a5h,000h,000h,034h,078h,0e1h,0e1h,000h,000h,034h,00fh,0e1h,0c2h,00ah	; 0e90  ...<.........4x....4....
	defb 000h,078h,069h,069h,085h,0a5h,000h,069h,0b4h,04bh,00dh,0c2h,000h,05ah,0c3h,02dh,05ah,084h,001h,096h,0e1h,0c3h,05ah,084h	; 0ea8  .xii...i.K...Z.-Z.....Z.
	defb 003h,069h,01eh,00fh,00fh,0c2h,012h,096h,069h,0b4h,008h,00ch,025h,0f0h,096h,078h,084h,000h,034h,0d2h,0e1h,04bh,04ah,000h	; 0ec0  .i......i...%..x..4..KJ.
	defb 012h,078h,01eh,0b4h,00ch,000h,001h,007h,078h,087h,085h,008h,000h,001h,0f0h,03ch,096h,084h,000h,003h,04bh,034h,0b4h,084h	; 0ed8  .x......x......<....K4..
	defb 000h,034h,086h,034h,078h,008h,000h,078h,00eh,034h,0c3h,000h,001h,0f0h,0e1h,012h,084h,000h,000h,05ah,0e1h,001h,008h,000h	; 0ef0  .4.4x..x.4.........Z....

; ----------------------------------------------------------------------
; DATOS dib_0f08: Dibujo de 96 x 6 puntos (6 filas de 24 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0f08..0x0f9a  (146 bytes)
DATA_dib_0f08:
	defb 006h,018h	; 0f08
	defb 000h,003h,0e1h,000h,000h,000h,000h,034h,0f0h,008h,000h,000h,000h,078h,0f0h,008h,000h,000h,001h,0b4h,03ch,087h,008h,000h	; 0f0a  .......4.....x......<...
	defb 012h,0c3h,034h,0b4h,084h,000h,012h,0f0h,012h,05ah,0c2h,000h,034h,0b4h,087h,0f0h,04bh,000h,078h,0b4h,069h,0f0h,01eh,008h	; 0f22  ..4......Z..4...K.x.i...
	defb 078h,00bh,0d2h,0e1h,03ch,084h,025h,000h,078h,0c3h,078h,04ah,002h,000h,034h,03ch,0b4h,0c2h,000h,000h,003h,012h,078h,0e1h	; 0f3a  x...<.%.x.xJ..4<......x.
	defb 001h,00ch,000h,012h,0e1h,0e1h,012h,0c2h,000h,025h,01eh,0e1h,034h,084h,007h,01eh,0e1h,0e1h,034h,085h,078h,069h,0f0h,00eh	; 0f52  .........%..4.....4.xi..
	defb 012h,05ah,069h,0e1h,0f0h,04ah,001h,05ah,0a5h,05ah,0f0h,069h,000h,005h,00fh,087h,0e1h,0c3h,000h,000h,05ah,05ah,01eh,0e1h	; 0f6a  .Zi..J.Z.Z.i........ZZ..
	defb 000h,002h,069h,096h,0f0h,0c2h,000h,025h,0c2h,009h,0f0h,084h,000h,012h,00ch,000h,00fh,008h,000h,001h,000h,000h,000h,000h	; 0f82  ..i....%................

; ----------------------------------------------------------------------
; DATOS dib_0f9a: Dibujo de 96 x 6 puntos (6 filas de 24 bytes: mascara y
;   dibujo de 4 puntos)
;   0x0f9a..0x102c  (146 bytes)
DATA_dib_0f9a:
	defb 006h,018h	; 0f9a
	defb 000h,001h,078h,03ch,008h,000h,000h,012h,0f0h,078h,084h,000h,000h,034h,0f0h,0b4h,084h,000h,000h,012h,087h,096h,0c2h,000h	; 0f9c  ..x<.....x...4..........
	defb 000h,001h,01eh,078h,0e1h,000h,000h,008h,05ah,03ch,0c2h,000h,003h,084h,02dh,087h,00eh,008h,025h,085h,0f0h,04bh,0e1h,084h	; 0fb4  ...x....Z<....-...%..K..
	defb 016h,04ah,00fh,0a5h,0b4h,0c2h,078h,0a5h,05ah,069h,078h,04ah,007h,04bh,0c3h,078h,01eh,084h,000h,016h,0f0h,087h,069h,008h	; 0fcc  .J....x.ZixJ.K.x......i.
	defb 000h,012h,0f0h,078h,096h,008h,000h,001h,0c3h,03ch,0a5h,000h,000h,001h,02dh,0d2h,069h,000h,000h,012h,069h,069h,0e1h,000h	; 0fe4  ...x.....<....-.i...ii..
	defb 000h,034h,078h,00fh,0c2h,000h,000h,078h,078h,0e1h,0c2h,000h,000h,05ah,0b4h,0d2h,084h,000h,000h,078h,0c3h,03ch,008h,000h	; 0ffc  .4x....xx....Z.....x.<..
	defb 000h,078h,0f0h,00fh,000h,000h,000h,034h,0d2h,084h,000h,000h,000h,012h,0e1h,008h,000h,000h,000h,001h,00eh,000h,000h,000h	; 1014  .x.....4................

; ----------------------------------------------------------------------
; DATOS dib_102c: Dibujo de 96 x 6 puntos (6 filas de 24 bytes: mascara y
;   dibujo de 4 puntos)
;   0x102c..0x10be  (146 bytes)
DATA_dib_102c:
	defb 006h,018h	; 102c
	defb 000h,000h,000h,000h,008h,000h,001h,00fh,000h,003h,084h,000h,012h,0f0h,009h,03ch,04ah,000h,034h,0f0h,096h,069h,004h,000h	; 102e  ...............<J.4..i..
	defb 078h,087h,0a5h,0a5h,000h,000h,03ch,078h,01eh,00fh,00ah,000h,069h,0f0h,0a5h,05ah,0a5h,008h,025h,0f0h,078h,069h,0a5h,084h	; 1046  x.....<x....i..Z..%.xi..
	defb 007h,0f0h,069h,0e1h,01ah,0c2h,078h,078h,086h,00eh,012h,0c2h,078h,087h,04ah,000h,034h,084h,078h,078h,084h,000h,003h,008h	; 105e  ..i...xx....x.J.4.xx....
	defb 078h,0e1h,084h,00ch,000h,000h,034h,0d2h,0c3h,0c2h,000h,004h,025h,0e1h,03ch,0e1h,000h,04ah,012h,0c3h,078h,0b4h,009h,0e1h	; 1076  x.....4.....%.<..J..x...
	defb 001h,087h,0f0h,069h,096h,0e1h,000h,02dh,0f0h,01eh,0f0h,0c2h,000h,034h,0a5h,085h,0f0h,00ch,000h,012h,0d2h,0c2h,03ch,084h	; 108e  ...i...-.....4........<.
	defb 000h,001h,01eh,0c3h,0d2h,008h,000h,000h,001h,0f0h,0e1h,000h,000h,000h,000h,078h,0c2h,000h,000h,000h,000h,034h,00ch,000h	; 10a6  ...............x.....4..

; ----------------------------------------------------------------------
; DATOS dib_10be: Dibujo de 112 x 8 puntos (8 filas de 28 bytes: mascara y
;   dibujo de 4 puntos)
;   0x10be..0x11a0  (226 bytes)
DATA_dib_10be:
	defb 008h,01ch	; 10be
	defb 002h,000h,001h,000h,000h,000h,000h,002h,025h,008h,012h,008h,002h,000h,000h,02dh,012h,086h,012h,00ch,02dh,000h,003h,0c2h,001h,0e1h,02dh,087h	; 10c0  ........%......-....-.....-.
	defb 0d2h,009h,03ch,084h,001h,096h,04bh,03ch,00fh,01eh,069h,084h,000h,00fh,00fh,00fh,00dh,069h,01eh,008h,000h,04bh,02dh,007h,006h,00fh,01eh,008h	; 10dc  ..<...K<..i......i...K-.....
	defb 000h,025h,00ah,069h,00dh,007h,007h,00ch,000h,025h,00ch,03ch,009h,000h,00bh,084h,000h,007h,04ah,078h,00fh,00bh,085h,00fh,001h,04bh,005h,0c3h	; 10f8  .%.i.....%.<......Jx.....K..
	defb 078h,084h,00bh,03ch,007h,086h,016h,085h,0b4h,0c2h,025h,02dh,078h,00eh,05ah,01ah,069h,02dh,069h,04ah,016h,087h,070h,00fh,069h,069h,005h,084h	; 1114  x..<......%-x.Z.i-iJ..p.ii..
	defb 001h,04bh,025h,078h,0b4h,0c2h,00bh,00ch,000h,025h,00bh,0f0h,04bh,0e1h,005h,0c2h,000h,04bh,012h,0e1h,03ch,04ah,009h,069h,000h,04bh,016h,0f0h	; 1130  .K%x.....%..K....K..<J.i.K..
	defb 01eh,0c2h,007h,086h,003h,086h,012h,0d2h,085h,00dh,01eh,008h,034h,00dh,049h,0f0h,0c2h,00bh,096h,008h,003h,087h,0c2h,078h,0e1h,001h,02dh,000h	; 114c  ............4.I........x..-.
	defb 000h,04bh,068h,034h,0c2h,007h,00fh,000h,000h,04bh,00fh,00fh,00eh,00fh,03ch,008h,001h,096h,04bh,069h,02dh,02dh,0d2h,008h,001h,0e1h,02dh,096h	; 1168  .Kh4.....K....<...Ki--....-.
	defb 00fh,087h,03ch,084h,012h,086h,012h,009h,05ah,008h,003h,04ah,025h,008h,001h,000h,025h,000h,000h,02dh,002h,000h,000h,000h,025h,000h,000h,002h	; 1184  ..<.....Z..J%...%..-....%...

; ----------------------------------------------------------------------
; DATOS dib_11a0: Dibujo de 112 x 8 puntos (8 filas de 28 bytes: mascara y
;   dibujo de 4 puntos)
;   0x11a0..0x1282  (226 bytes)
DATA_dib_11a0:
	defb 008h,01ch	; 11a0
	defb 000h,000h,001h,00dh,001h,000h,00fh,000h,000h,000h,012h,0d2h,01ah,009h,0f0h,008h,000h,007h,034h,0e1h,085h,012h,078h,084h,001h,078h,01ah,069h	; 11a2  ..................4...x..x.i
	defb 0c2h,025h,0c3h,04ah,012h,0b4h,085h,087h,0c3h,034h,0c3h,0c2h,034h,0f0h,084h,034h,0f0h,03ch,078h,084h,025h,0f0h,008h,012h,0a5h,01ah,096h,0c2h	; 11be  .%.J.....4..4..4.<x.%.......
	defb 012h,087h,002h,001h,0c3h,085h,069h,084h,003h,008h,025h,000h,05ah,008h,034h,084h,034h,008h,002h,000h,004h,00ch,003h,00eh,012h,084h,002h,000h	; 11da  ......i...%.Z.4.4...........
	defb 009h,0c2h,003h,069h,003h,00ch,025h,081h,084h,00dh,001h,0e1h,034h,04ah,003h,048h,009h,012h,009h,0e1h,078h,084h,002h,02ch,012h,01ah,084h,04ah	; 11f6  ...i..%.....4J.H....x..,...J
	defb 034h,084h,009h,006h,001h,001h,008h,004h,05ah,085h,085h,00ch,000h,000h,000h,04ah,078h,008h,008h,000h,000h,000h,001h,0e1h,025h,003h,00ch,000h	; 1212  4.......Z......Jx.......%...
	defb 007h,080h,012h,0e1h,002h,034h,0c2h,004h,00bh,02dh,083h,0e1h,000h,078h,085h,04bh,052h,04bh,012h,069h,001h,0f0h,01eh,085h,02dh,008h,007h,0c2h	; 122e  .....4...-...x.KRK.i....-...
	defb 001h,0f0h,0a5h,008h,00ch,001h,069h,00ch,001h,0e1h,0c3h,003h,001h,012h,0b4h,008h,001h,0f0h,0e1h,034h,0d2h,03ch,0f0h,008h,000h,05ah,0e1h,078h	; 124a  ......i............4.<...Z.x
	defb 0e1h,025h,0e1h,000h,000h,025h,0c2h,05ah,0f0h,01ah,096h,008h,000h,003h,00ch,025h,0e1h,001h,009h,000h,000h,000h,000h,003h,00eh,000h,000h,000h	; 1266  .%...%.Z.......%............

; ----------------------------------------------------------------------
; DATOS dib_1282: Dibujo de 72 x 6 puntos (6 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1282..0x12f0  (110 bytes)
DATA_dib_1282:
	defb 006h,012h	; 1282
	defb 000h,000h,003h,00dh,000h,000h,001h,00ch,034h,0d2h,009h,00ch,012h,0c2h,05ah,0e1h,012h,0c2h	; 1284  ........4.....Z...
	defb 034h,0e1h,025h,0e1h,034h,0e1h,034h,0e1h,012h,0c2h,025h,0e1h,05ah,0c2h,009h,00ch,003h,069h	; 1296  4.%.4.4...%.Z....i
	defb 078h,00dh,085h,085h,001h,0c2h,025h,004h,00ch,01eh,008h,00ch,002h,008h,04ah,04bh,004h,004h	; 12a8  x.....%.......JK..
	defb 003h,004h,005h,004h,008h,04ah,034h,008h,01ah,04ah,005h,0e1h,05ah,087h,085h,005h,003h,0e1h	; 12ba  .....J4..J..Z.....
	defb 03ch,0e1h,009h,01eh,02dh,069h,05ah,078h,01ah,0c3h,078h,00fh,007h,0e1h,034h,0e1h,05ah,0c2h	; 12cc  <...-iZx..x...4.Z.
	defb 012h,0c2h,05ah,0e1h,025h,084h,001h,00ch,025h,0c2h,003h,008h,000h,000h,003h,00ch,000h,000h	; 12de  ..Z.%...%.........

; ----------------------------------------------------------------------
; DATOS dib_12f0: Dibujo de 48 x 4 puntos (4 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x12f0..0x1322  (50 bytes)
DATA_dib_12f0:
	defb 004h,00ch	; 12f0
	defb 000h,00ch,000h,000h,001h,0c2h,003h,008h,012h,0e1h,03ch,084h	; 12f2  ..........<.
	defb 012h,078h,05ah,0c2h,001h,03ch,0b4h,0c2h,000h,01eh,0f0h,084h	; 12fe  .xZ..<......
	defb 000h,03ch,078h,008h,001h,0f0h,0b4h,084h,012h,03ch,01eh,084h	; 130a  .<x......<..
	defb 012h,078h,03ch,008h,001h,0a5h,003h,000h,000h,00eh,000h,000h	; 1316  .x<.........

; ----------------------------------------------------------------------
; DATOS dib_1322: Dibujo de 68 x 5 puntos (5 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1322..0x1379  (87 bytes)
DATA_dib_1322:
	defb 005h,011h	; 1322
	defb 000h,003h,00fh,008h,000h,000h,03ch,0b4h,086h,000h,001h,0c3h,04bh,069h,000h,012h,00ch	; 1324  ......<.....Ki...
	defb 04ah,016h,008h,025h,002h,004h,009h,084h,025h,025h,005h,085h,084h,04ah,012h,05ah,008h	; 1335  J..%....%%...J.Z.
	defb 04ah,04bh,001h,0a5h,001h,04ah,03ch,01ah,01eh,01ah,086h,04bh,001h,0a5h,001h,04ah,04ah	; 1346  JK...J<....K...JJ
	defb 012h,05ah,008h,04ah,025h,025h,005h,085h,084h,025h,002h,004h,009h,084h,012h,00ch,04ah	; 1357  .Z.J%%...%......J
	defb 016h,008h,001h,0c3h,04bh,069h,000h,000h,03ch,0b4h,086h,000h,000h,003h,00fh,008h,000h	; 1368  ....Ki..<........

; ----------------------------------------------------------------------
; DATOS dib_1379: Dibujo de 76 x 6 puntos (6 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1379..0x13ed  (116 bytes)
DATA_dib_1379:
	defb 006h,013h	; 1379
	defb 000h,00ch,00eh,000h,000h,000h,001h,0c3h,0e1h,008h,003h,002h,012h,0b4h,0f0h,084h,034h,02dh,034h	; 137b  ................4-4
	defb 078h,0f0h,0c2h,05ah,0c2h,034h,01eh,0f0h,0e1h,03ch,0e1h,03ch,0c3h,0f0h,0a5h,03ch,0e1h,05ah,0f0h	; 138e  x..Z.4...<.<...<.Z.
	defb 0f0h,04ah,016h,0c2h,025h,0f0h,0f0h,04ah,003h,00ch,003h,096h,0e1h,084h,000h,000h,001h,009h,078h	; 13a1  .J..%..J..........x
	defb 00fh,007h,00ch,000h,000h,007h,078h,01ah,0c2h,000h,000h,012h,0f0h,0b4h,0e1h,003h,002h,025h,0f0h	; 13b4  ......x..........%.
	defb 0d2h,0e1h,034h,02dh,05ah,0f0h,0f0h,0e1h,05ah,0c2h,03ch,0f0h,0c3h,0c2h,03ch,0e1h,016h,078h,00fh	; 13c7  ..4-Z...Z.<...<..x.
	defb 00ch,03ch,0e1h,003h,0e1h,034h,008h,016h,0c2h,000h,00eh,003h,000h,003h,00ch,000h,000h,000h,000h	; 13da  .<...4.............

; ----------------------------------------------------------------------
; DATOS dib_13ed: Dibujo de 76 x 6 puntos (6 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x13ed..0x1461  (116 bytes)
DATA_dib_13ed:
	defb 006h,013h	; 13ed
	defb 003h,00ch,000h,000h,006h,00ch,034h,0c2h,001h,00ch,069h,0c2h,078h,0e1h,016h,0c3h,0f0h,0e1h,078h	; 13ef  ......4...i.x.....x
	defb 0c2h,078h,0e1h,0b4h,0e1h,034h,00dh,0f0h,0e1h,05ah,0e1h,003h,003h,078h,0c3h,01eh,0c2h,000h,016h	; 1402  .x...4...Z...x.....
	defb 0b4h,0b4h,085h,00ch,003h,03ch,0c3h,078h,0c2h,04ah,034h,03ch,0d2h,0f0h,0c3h,0e1h,078h,03ch,0d2h	; 1415  .....<.x.J4<....x<.
	defb 0f0h,0a5h,0e1h,025h,016h,0e1h,0f0h,0a5h,04ah,006h,04bh,0f0h,0f0h,0a5h,00ch,069h,078h,069h,0f0h	; 1428  ...%....J.K....ixi.
	defb 05ah,0c2h,04ah,03ch,0c3h,0f0h,0d2h,0e1h,007h,01ah,0a5h,03ch,0b4h,0e1h,034h,087h,078h,087h,078h	; 143b  Z.J<.......<..4.x.x
	defb 0c2h,034h,0c2h,078h,096h,0b4h,0c2h,012h,084h,034h,009h,078h,084h,001h,008h,003h,000h,007h,008h	; 144e  .4.x.....4.x.......

; ----------------------------------------------------------------------
; DATOS dib_1461: Dibujo de 44 x 4 puntos (4 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1461..0x148f  (46 bytes)
DATA_dib_1461:
	defb 004h,00bh	; 1461
	defb 000h,00ch,00eh,000h,001h,0c3h,0e1h,008h,012h,0b4h,0f0h	; 1463  ...........
	defb 084h,034h,078h,0f0h,0c2h,034h,01eh,0f0h,0e1h,03ch,0c3h	; 146e  .4x..4...<.
	defb 0f0h,0a5h,05ah,0f0h,0f0h,04ah,025h,0f0h,0f0h,04ah,012h	; 1479  ..Z..J%..J.
	defb 01eh,0e1h,084h,001h,009h,078h,008h,000h,000h,007h,000h	; 1484  .....x.....

; ----------------------------------------------------------------------
; DATOS dib_148f: Dibujo de 84 x 6 puntos (6 filas de 21 bytes: mascara y
;   dibujo de 4 puntos)
;   0x148f..0x150f  (128 bytes)
DATA_dib_148f:
	defb 006h,015h	; 148f
	defb 003h,000h,000h,000h,001h,00ch,034h,008h,008h,002h,012h,0c2h,078h,085h,084h,025h,034h,0e1h,05ah,0d2h,04bh	; 1491  ......4.....x..%4.Z.K
	defb 00ah,069h,0e1h,034h,0c3h,096h,084h,04bh,069h,003h,02dh,02dh,0c3h,0a5h,0c2h,000h,006h,034h,04bh,0f0h,084h	; 14a6  .i.4...Ki.--.....4K..
	defb 007h,04bh,016h,085h,0e1h,008h,078h,00eh,069h,05ah,00eh,000h,0b4h,085h,0b4h,005h,084h,00ch,0f0h,009h,0d2h	; 14bb  .K....x.iZ...........
	defb 000h,00bh,0c2h,069h,006h,069h,086h,034h,0e1h,006h,025h,00eh,00eh,05ah,069h,000h,007h,086h,069h,00dh,0c2h	; 14d0  ...i.i.4..%..Zi...i..
	defb 001h,078h,02dh,034h,0c2h,00ch,012h,0b4h,02dh,025h,0e1h,000h,025h,069h,069h,025h,078h,008h,025h,0e1h,0f0h	; 14e5  .x-4....-%..%ii%x.%..
	defb 01ah,03ch,008h,012h,0c3h,0f0h,01ah,078h,008h,001h,00ch,069h,001h,0e1h,000h,000h,000h,006h,000h,00eh,000h	; 14fa  .<.....x...i.........

; ----------------------------------------------------------------------
; DATOS dib_150f: Dibujo de 52 x 4 puntos (4 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x150f..0x1545  (54 bytes)
DATA_dib_150f:
	defb 004h,00dh	; 150f
	defb 069h,004h,012h,00eh,0b4h,04bh,009h,069h,05ah,01eh,085h,0b4h,016h	; 1511  i....K.iZ....
	defb 0a5h,04bh,0b4h,025h,04bh,069h,0e1h,05ah,04bh,02dh,086h,025h,025h	; 151e  .K.%Ki.ZK-.%%
	defb 05ah,03ch,007h,04bh,00bh,069h,078h,03ch,02dh,00eh,0d2h,05ah,0b4h	; 152b  Z<.K.ix<-..Z.
	defb 0c2h,0b4h,069h,087h,068h,069h,03ch,05ah,068h,007h,087h,005h,0c2h	; 1538  ..i.hi<Zh....

; ----------------------------------------------------------------------
; DATOS dib_1545: Dibujo de 36 x 2 puntos (2 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1545..0x1559  (20 bytes)
DATA_dib_1545:
	defb 002h,009h	; 1545
	defb 000h,00ch,007h,0c3h,04bh,05ah,01eh,04bh,0b4h	; 1547  ....KZ.K.
	defb 00fh,01eh,0a5h,04bh,00ah,069h,02dh,007h,002h	; 1550  ...K.i-..

; ----------------------------------------------------------------------
; DATOS dib_1559: Dibujo de 20 x 3 puntos (3 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1559..0x156a  (17 bytes)
DATA_dib_1559:
	defb 003h,005h	; 1559
	defb 000h,001h,00eh,000h,016h	; 155b
	defb 069h,000h,05ah,078h,000h	; 1560
	defb 016h,069h,000h,001h,00eh	; 1565

; ----------------------------------------------------------------------
; DATOS dib_156a: Dibujo de 20 x 3 puntos (3 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x156a..0x157b  (17 bytes)
DATA_dib_156a:
	defb 003h,005h	; 156a
	defb 002h,001h,00eh,02dh,016h	; 156c
	defb 069h,0d2h,05ah,078h,02dh	; 1571
	defb 016h,069h,002h,001h,00eh	; 1576

; ----------------------------------------------------------------------
; DATOS dib_157b: Dibujo de 44 x 2 puntos (2 filas de 11 bytes: mascara y
;   dibujo de 4 puntos)
;   0x157b..0x1593  (24 bytes)
DATA_dib_157b:
	defb 002h,00bh	; 157b
	defb 001h,008h,012h,084h,025h,04ah,012h,084h,001h,00ch,021h	; 157d  ....%J....!
	defb 0c2h,007h,00eh,05ah,0e1h,007h,00eh,012h,084h,001h,008h	; 1588  ...Z.......

; ----------------------------------------------------------------------
; DATOS dib_1593: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1593..0x15d5  (66 bytes)
DATA_dib_1593:
	defb 004h,010h	; 1593
	defb 000h,003h,00ch,000h,000h,03ch,0c3h,000h,001h,0c3h,03ch,008h,003h,00ch,003h,084h	; 1595  .....<....<.....
	defb 025h,084h,012h,04ah,007h,04bh,02dh,04ah,04ah,016h,086h,025h,00eh,034h,0c2h,025h	; 15a5  %..J.K-JJ..%.4.%
	defb 04ah,025h,0c2h,025h,00eh,016h,086h,025h,025h,04bh,02dh,04ah,007h,00ch,012h,04ah	; 15b5  J%.%...%%K-J...J
	defb 012h,00ch,003h,084h,001h,04bh,01eh,008h,000h,01eh,04bh,000h,000h,003h,00ch,000h	; 15c5  .....K....K.....

; ----------------------------------------------------------------------
; DATOS dib_15d5: Dibujo de 32 x 4 puntos (4 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x15d5..0x15f7  (34 bytes)
DATA_dib_15d5:
	defb 004h,008h	; 15d5
	defb 000h,00fh,00fh,000h,003h,0e1h,078h,00ch	; 15d7  ......x.
	defb 034h,01eh,087h,0c2h,00fh,030h,0c0h,02dh	; 15df  4....0.-
	defb 04bh,007h,086h,02dh,016h,04bh,02dh,0c2h	; 15e7  K..-.K-.
	defb 003h,0a5h,0b4h,00ch,000h,00fh,00fh,000h	; 15ef  ........

; ----------------------------------------------------------------------
; DATOS dib_15f7: Dibujo de 28 x 4 puntos (4 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x15f7..0x1615  (30 bytes)
DATA_dib_15f7:
	defb 004h,007h	; 15f7
	defb 000h,001h,008h,000h,000h,012h,084h	; 15f9
	defb 000h,007h,00fh,00fh,00eh,05ah,05ah	; 1600
	defb 0f0h,0e1h,007h,00fh,00fh,00eh,000h	; 1607
	defb 012h,084h,000h,000h,001h,008h,000h	; 160e

; ----------------------------------------------------------------------
; DATOS dib_1615: Dibujo de 32 x 4 puntos (4 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1615..0x1637  (34 bytes)
DATA_dib_1615:
	defb 004h,008h	; 1615
	defb 000h,00fh,00fh,000h,003h,0f0h,0f0h,00ch	; 1617  ........
	defb 034h,00fh,00fh,0c2h,00fh,034h,0c2h,02dh	; 161f  4....4.-
	defb 04bh,025h,0c2h,02dh,016h,05ah,0a5h,0c2h	; 1627  K%.-.Z..
	defb 003h,087h,05ah,00ch,000h,00fh,00fh,000h	; 162f  ..Z.....

; ----------------------------------------------------------------------
; DATOS dib_1637: Dibujo de 52 x 4 puntos (4 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1637..0x166d  (54 bytes)
DATA_dib_1637:
	defb 004h,00dh	; 1637
	defb 000h,008h,012h,008h,001h,084h,003h,008h,001h,00fh,01eh,00fh,001h	; 1639  .............
	defb 0b4h,0d2h,04bh,003h,0a5h,069h,0a5h,034h,078h,0f0h,069h,00fh,00fh	; 1646  ..K..i.4x.i..
	defb 00fh,0e1h,078h,0f0h,0e1h,0e1h,02dh,00fh,069h,0e1h,069h,00fh,069h	; 1653  ..x...-.i.i.i
	defb 0c2h,03ch,0f0h,0e1h,084h,05ah,05ah,0e1h,008h,007h,00fh,00fh,000h	; 1660  .<...ZZ......

; ----------------------------------------------------------------------
; DATOS dib_166d: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x166d..0x16af  (66 bytes)
DATA_dib_166d:
	defb 004h,010h	; 166d
	defb 000h,012h,04bh,000h,000h,034h,0b4h,008h,000h,05ah,0b4h,084h,001h,0f0h,078h,084h	; 166f  ..K..4...Z....x.
	defb 001h,078h,078h,04ah,012h,078h,078h,04ah,034h,0f0h,078h,0c2h,034h,0e1h,096h,0c2h	; 167f  .xxJ.xxJ4.x.4...
	defb 05ah,0d2h,0e1h,0c2h,034h,0b4h,0f0h,04ah,078h,0b4h,0f0h,084h,078h,078h,0e1h,084h	; 168f  Z...4..Jx...xx..
	defb 025h,0f0h,0b4h,008h,012h,0f0h,04bh,000h,001h,0e1h,084h,000h,000h,03ch,008h,000h	; 169f  %.....K......<..

; ----------------------------------------------------------------------
; DATOS dib_16af: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x16af..0x16f1  (66 bytes)
DATA_dib_16af:
	defb 004h,010h	; 16af
	defb 001h,0f0h,008h,000h,012h,0c3h,086h,000h,025h,0f0h,0e1h,000h,069h,0f0h,0f0h,008h	; 16b1  ........%...i...
	defb 034h,078h,0c3h,084h,078h,078h,03ch,084h,078h,0a5h,0f0h,00ch,04bh,0d2h,0f0h,084h	; 16c1  4x..xx<.x...K...
	defb 016h,0d2h,0f0h,084h,034h,0d2h,0f0h,04ah,034h,0e1h,0f0h,086h,012h,069h,0f0h,04ah	; 16d1  ....4..J4....i.J
	defb 012h,069h,0e1h,084h,001h,0d2h,0f0h,008h,000h,03ch,0c3h,000h,000h,012h,084h,000h	; 16e1  .i.......<......

; ----------------------------------------------------------------------
; DATOS dib_16f1: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x16f1..0x1733  (66 bytes)
DATA_dib_16f1:
	defb 004h,010h	; 16f1
	defb 000h,000h,034h,008h,000h,001h,05ah,084h,000h,012h,0b4h,04ah,000h,025h,0f0h,069h	; 16f3  ..4...Z....J.%.i
	defb 000h,078h,0e1h,0e1h,001h,0b4h,0e1h,0c2h,001h,0f0h,0d2h,0a5h,012h,03ch,0b4h,0e1h	; 1703  .x...........<..
	defb 034h,0c3h,0b4h,0c2h,034h,0f0h,03ch,04ah,025h,0f0h,078h,00ch,025h,0f0h,078h,084h	; 1713  4...4.<J%.x.%.x.
	defb 012h,0f0h,078h,084h,012h,0e1h,0d2h,008h,001h,0e1h,0e1h,000h,000h,05ah,0c2h,000h	; 1723  ..x..........Z..

; ----------------------------------------------------------------------
; DATOS dib_1733: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1733..0x1775  (66 bytes)
DATA_dib_1733:
	defb 004h,010h	; 1733
	defb 000h,078h,00ch,000h,001h,0f0h,0c2h,000h,001h,03ch,0a5h,000h,012h,0d2h,0b4h,008h	; 1735  .x.......<......
	defb 012h,0e1h,0e1h,00ch,025h,0f0h,069h,0c2h,016h,0f0h,078h,086h,025h,0f0h,0b4h,0e1h	; 1745  ....%.i...x.%...
	defb 012h,0f0h,00fh,0e1h,012h,069h,0f0h,02dh,001h,0e1h,0f0h,0c2h,001h,0d2h,0f0h,0c2h	; 1755  .....i.-........
	defb 000h,05ah,0f0h,084h,000h,034h,0f0h,084h,000h,034h,03ch,008h,000h,012h,0c3h,000h	; 1765  .Z...4...4<.....

; ----------------------------------------------------------------------
; DATOS dib_1775: Dibujo de 56 x 8 puntos (8 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1775..0x17e7  (114 bytes)
DATA_dib_1775:
	defb 008h,00eh	; 1775
	defb 000h,034h,008h,00ch,000h,000h,000h,000h,000h,012h,085h,0c2h,000h,000h	; 1777  .4............
	defb 000h,000h,003h,00dh,0c2h,069h,003h,000h,000h,000h,034h,0c2h,00fh,069h	; 1785  .....i....4..i
	defb 034h,008h,000h,000h,003h,0e1h,05ah,02dh,069h,000h,000h,000h,000h,01eh	; 1793  4.....Z-i.....
	defb 0a5h,0c3h,069h,00ch,000h,000h,007h,025h,0f0h,0a5h,087h,0c2h,000h,000h	; 17a1  ..i....%......
	defb 078h,05ah,087h,0f0h,05ah,02dh,00eh,000h,0c3h,03ch,008h,03ch,096h,078h	; 17af  xZ..Z-...<.<.x
	defb 069h,008h,00dh,05ah,008h,003h,0f0h,0b4h,0d2h,084h,012h,0b4h,084h,001h	; 17bd  i..Z..........
	defb 0f0h,078h,0f0h,0c2h,034h,02dh,0c3h,000h,078h,096h,0f0h,0a5h,003h,016h	; 17cb  .x..4-..x.....
	defb 078h,008h,016h,0c3h,01eh,0c2h,000h,025h,0f0h,086h,001h,00eh,001h,00ch	; 17d9  x......%......

; ----------------------------------------------------------------------
; DATOS dib_17e7: Dibujo de 56 x 8 puntos (8 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x17e7..0x1859  (114 bytes)
DATA_dib_17e7:
	defb 008h,00eh	; 17e7
	defb 000h,034h,009h,0c2h,003h,000h,000h,000h,000h,012h,084h,069h,034h,008h	; 17e9  .4.........i4.
	defb 000h,000h,003h,00dh,0c2h,069h,069h,000h,007h,000h,034h,0c2h,00fh,02dh	; 17f7  .....ii...4..-
	defb 069h,00ch,078h,00ch,003h,0e1h,05ah,04bh,087h,0c3h,0d2h,0c2h,000h,01eh	; 1805  i.x...ZK......
	defb 0a5h,0b4h,05ah,03ch,0f0h,0a5h,007h,025h,0f0h,0d2h,096h,078h,087h,0c2h	; 1813  ..Z<...%...x..
	defb 078h,05ah,087h,0f0h,0f0h,0e1h,008h,00ch,0c3h,03ch,008h,00fh,0e1h,086h	; 1821  xZ.......<....
	defb 000h,000h,00dh,05ah,008h,000h,078h,008h,000h,000h,012h,0b4h,084h,000h	; 182f  ...Z..x.......
	defb 016h,008h,000h,000h,034h,02dh,0c3h,000h,012h,084h,000h,000h,003h,016h	; 183d  ....4-........
	defb 078h,008h,001h,0c2h,000h,000h,000h,025h,0f0h,086h,000h,00ch,000h,000h	; 184b  x......%......

; ----------------------------------------------------------------------
; DATOS dib_1859: Dibujo de 64 x 6 puntos (6 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1859..0x18bb  (98 bytes)
DATA_dib_1859:
	defb 006h,010h	; 1859
	defb 000h,04bh,069h,0e1h,008h,000h,000h,016h,0e1h,0f0h,084h,000h,000h,034h,0c3h,078h	; 185b  .Ki..........4.x
	defb 0c2h,000h,000h,078h,01eh,0b4h,0c2h,000h,00eh,03ch,0e1h,01eh,084h,000h,0a5h,04bh	; 186b  ...x.....<.....K
	defb 078h,096h,00ch,000h,05ah,01eh,01eh,0d2h,086h,000h,0a5h,087h,0c3h,0d2h,0a5h,000h	; 187b  x...Z...........
	defb 0d2h,04bh,05ah,096h,0b4h,008h,05ah,0a5h,0e1h,02dh,0b4h,008h,0d2h,0e1h,0b4h,0f0h	; 188b  .KZ...Z..-......
	defb 069h,000h,069h,0d2h,078h,0d2h,069h,000h,0a5h,069h,0f0h,0a5h,05ah,00ch,0e1h,034h	; 189b  i.i.x.i..i..Z..4
	defb 0a5h,0c3h,0f0h,0c2h,096h,00bh,0d2h,01eh,02dh,0a5h,009h,000h,00fh,001h,003h,096h	; 18ab  ........-.......

; ----------------------------------------------------------------------
; DATOS dib_18bb: Dibujo de 72 x 4 puntos (4 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x18bb..0x1905  (74 bytes)
DATA_dib_18bb:
	defb 004h,012h	; 18bb
	defb 04ah,000h,000h,000h,084h,000h,000h,000h,086h,000h,000h,000h,069h,000h,000h,000h,034h,008h	; 18bd  J...........i...4.
	defb 000h,000h,003h,084h,000h,000h,012h,084h,000h,000h,003h,084h,000h,001h,034h,008h,000h,012h	; 18cf  ..............4...
	defb 069h,000h,003h,01ah,02dh,000h,02dh,087h,069h,001h,0d2h,069h,078h,01ah,078h,0e1h,034h,02dh	; 18e1  i...-.-.i..ix.x.4-
	defb 0f0h,0c3h,012h,096h,0c3h,01eh,001h,0f0h,00ch,078h,000h,00fh,001h,0a5h,000h,000h,012h,02dh	; 18f3  .........x.......-

; ----------------------------------------------------------------------
; DATOS dib_1905: Dibujo de 68 x 4 puntos (4 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1905..0x194b  (70 bytes)
DATA_dib_1905:
	defb 004h,011h	; 1905
	defb 000h,034h,008h,000h,000h,069h,084h,000h,000h,04bh,084h,000h,001h,084h,04ah,000h,001h	; 1907  .4...i...K....J..
	defb 0c2h,004h,000h,001h,04ah,000h,000h,001h,0c2h,000h,001h,001h,04ah,000h,012h,001h,084h	; 1918  ....J.......J....
	defb 003h,01ah,012h,084h,02dh,087h,034h,009h,0d2h,069h,034h,01ah,078h,0e1h,034h,02dh,0f0h	; 1929  ....-.4..i4.x.4-.
	defb 0c3h,012h,096h,0c3h,01eh,001h,0f0h,00ch,078h,000h,00fh,001h,0a5h,000h,000h,012h,02dh	; 193a  ........x.......-

; ----------------------------------------------------------------------
; DATOS dib_194b: Dibujo de 56 x 4 puntos (4 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x194b..0x1985  (58 bytes)
DATA_dib_194b:
	defb 004h,00eh	; 194b
	defb 000h,003h,012h,008h,000h,034h,02dh,000h,000h,04bh,0c2h,000h,001h,084h	; 194d  .....4-..K....
	defb 00ch,001h,001h,084h,000h,012h,012h,084h,003h,01ah,012h,084h,02dh,087h	; 195b  ............-.
	defb 034h,009h,0d2h,069h,034h,01ah,078h,0e1h,034h,02dh,0f0h,0c3h,012h,096h	; 1969  4..i4.x.4-....
	defb 0c3h,01eh,001h,0f0h,00ch,078h,000h,00fh,001h,0a5h,000h,000h,012h,02dh	; 1977  .....x.......-

; ----------------------------------------------------------------------
; DATOS dib_1985: Dibujo de 28 x 4 puntos (4 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1985..0x19a3  (30 bytes)
DATA_dib_1985:
	defb 004h,007h	; 1985
	defb 000h,000h,003h,000h,001h,000h,03ch	; 1987
	defb 00ch,012h,029h,0d2h,086h,005h,096h	; 198e
	defb 0f0h,069h,05ah,02dh,0a5h,0c2h,005h	; 1995
	defb 083h,05ah,00ch,000h,000h,007h,000h	; 199c

; ----------------------------------------------------------------------
; DATOS dib_19a3: Dibujo de 28 x 4 puntos (4 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x19a3..0x19c1  (30 bytes)
DATA_dib_19a3:
	defb 004h,007h	; 19a3
	defb 000h,000h,003h,000h,000h,000h,03ch	; 19a5
	defb 00ch,000h,001h,0d2h,086h,000h,016h	; 19ac
	defb 0f0h,069h,000h,04bh,0a5h,0c2h,000h	; 19b3
	defb 005h,05ah,00ch,000h,000h,007h,000h	; 19ba

; ----------------------------------------------------------------------
; DATOS dib_19c1: Dibujo de 60 x 2 puntos (2 filas de 15 bytes: mascara y
;   dibujo de 4 puntos)
;   0x19c1..0x19e1  (32 bytes)
DATA_dib_19c1:
	defb 002h,00fh	; 19c1
	defb 006h,004h,069h,04bh,0b4h,0f0h,05ah,0e1h,034h,086h,003h,008h,002h,00ch,025h	; 19c3  ..iK..Z.4.....%
	defb 0c2h,012h,084h,001h,008h,001h,000h,012h,008h,001h,000h,000h,008h,001h,084h	; 19d2  ...............

; ----------------------------------------------------------------------
; DATOS dib_19e1: Dibujo de 60 x 2 puntos (2 filas de 15 bytes: mascara y
;   dibujo de 4 puntos)
;   0x19e1..0x1a01  (32 bytes)
DATA_dib_19e1:
	defb 002h,00fh	; 19e1
	defb 001h,00ch,016h,0c2h,078h,0e1h,0b4h,0f0h,069h,04bh,006h,004h,001h,008h,012h	; 19e3  ....x...iK.....
	defb 084h,034h,04ah,003h,004h,000h,008h,001h,084h,000h,008h,001h,000h,012h,008h	; 19f2  .4J............

; ----------------------------------------------------------------------
; DATOS dib_1a01: Dibujo de 88 x 8 puntos (8 filas de 22 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1a01..0x1ab3  (178 bytes)
DATA_dib_1a01:
	defb 008h,016h	; 1a01
	defb 000h,000h,00fh,00fh,000h,000h,000h,000h,000h,007h,0f0h,0f0h,00ch,000h,000h,000h,001h,078h,03ch,00fh,0c3h,000h	; 1a03  .................x<...
	defb 000h,000h,012h,096h,0c3h,078h,03ch,00ch,000h,000h,025h,069h,03ch,087h,00fh,0c2h,000h,000h,002h,016h,0c3h,0e1h	; 1a19  .....x<...%i<.........
	defb 0e1h,069h,00eh,000h,000h,025h,03ch,03ch,00fh,087h,0e1h,008h,000h,002h,069h,0c3h,0d2h,03ch,01eh,086h,000h,000h	; 1a2f  .i...%<<......i..<....
	defb 016h,02dh,0a5h,00fh,0f0h,0e1h,000h,000h,025h,0d2h,04bh,078h,00fh,00eh,000h,000h,002h,069h,096h,087h,000h,000h	; 1a45  .-......%.Kx.....i....
	defb 000h,000h,000h,025h,096h,008h,002h,000h,000h,00ch,008h,034h,00fh,000h,02dh,000h,001h,0c3h,084h,012h,01eh,00dh	; 1a5b  ...%.......4..-.......
	defb 096h,008h,012h,03ch,008h,034h,0f0h,0c3h,04bh,008h,025h,003h,001h,078h,03ch,0f0h,03ch,084h,025h,000h,012h,0f0h	; 1a71  ...<.4..K.%..x<.<.%...
	defb 087h,02dh,0e1h,0c2h,012h,008h,03ch,096h,0e1h,087h,0f0h,069h,012h,087h,0f0h,00fh,0d2h,008h,05ah,0d2h,001h,0f0h	; 1a87  .-....<....i......Z...
	defb 0c3h,012h,087h,000h,025h,02dh,000h,078h,00ch,012h,0f0h,008h,012h,086h,000h,007h,008h,025h,0a5h,084h,001h,008h	; 1a9d  ....%-.x.........%....

; ----------------------------------------------------------------------
; DATOS dib_1ab3: Dibujo de 72 x 8 puntos (8 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1ab3..0x1b45  (146 bytes)
DATA_dib_1ab3:
	defb 008h,012h	; 1ab3
	defb 000h,000h,007h,007h,000h,000h,000h,000h,000h,007h,078h,078h,00eh,000h,000h,000h,001h,078h	; 1ab5  ..........xx.....x
	defb 078h,05ah,069h,000h,000h,000h,012h,078h,087h,0a5h,078h,008h,002h,000h,034h,087h,069h,00fh	; 1ac7  xZi....x..x...4.i.
	defb 096h,084h,02dh,007h,04bh,078h,03ch,02dh,078h,0c3h,096h,078h,004h,001h,0c3h,0a5h,00fh,087h	; 1ad9  ..-.Kx<-x..x......
	defb 04bh,02dh,000h,012h,00ch,05ah,0c3h,01eh,03ch,087h,000h,001h,001h,05ah,03ch,069h,0e1h,0e1h	; 1aeb  K-...Z..<....Z<i..
	defb 000h,000h,012h,03ch,087h,00fh,0f0h,05ah,004h,000h,03ch,096h,0d2h,00bh,05ah,096h,04ah,001h	; 1afd  ...<...Z..<...Z.J.
	defb 0f0h,01eh,0a5h,025h,02dh,009h,084h,012h,0c3h,034h,086h,003h,0a5h,000h,084h,034h,084h,078h	; 1b0f  ...%-....4.....4.x
	defb 0c2h,000h,01ah,008h,087h,078h,008h,016h,069h,000h,001h,000h,05ah,0e1h,000h,001h,016h,008h	; 1b21  .....x..i...Z.....
	defb 000h,000h,034h,086h,000h,000h,001h,000h,000h,000h,003h,008h,000h,000h,000h,000h,000h,000h	; 1b33  ..4...............

; ----------------------------------------------------------------------
; DATOS dib_1b45: Dibujo de 76 x 8 puntos (8 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1b45..0x1bdf  (154 bytes)
DATA_dib_1b45:
	defb 008h,013h	; 1b45
	defb 000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,000h,000h,02dh,000h,000h,000h,000h	; 1b47  ..............-....
	defb 000h,000h,001h,096h,008h,000h,000h,000h,003h,00ch,000h,04bh,008h,000h,000h,001h,01eh,0d2h,00ch	; 1b5a  ...........K.......
	defb 03ch,084h,000h,000h,007h,0d2h,0c3h,0c3h,0e1h,0c2h,000h,003h,069h,0e1h,0e1h,069h,0f0h,069h,001h	; 1b6d  <...........i..i.i.
	defb 03ch,0b4h,078h,0f0h,02dh,05ah,0d2h,016h,0d2h,0f0h,0f0h,04bh,00fh,025h,02dh,069h,069h,069h,0d2h	; 1b80  <.x.-Z.....K.%-iii.
	defb 087h,096h,01ah,086h,086h,007h,01eh,0e1h,05ah,078h,087h,008h,008h,001h,087h,00fh,078h,00fh,0e1h	; 1b93  ........Zx......x..
	defb 000h,000h,012h,0e1h,0b4h,00fh,012h,03ch,008h,000h,034h,086h,069h,008h,001h,003h,000h,008h,034h	; 1ba6  .......<..4.i.....4
	defb 008h,069h,084h,000h,000h,000h,084h,078h,008h,034h,04ah,000h,000h,000h,04ah,069h,000h,012h,069h	; 1bb9  .i.....x.4J...Ji..i
	defb 000h,000h,000h,04bh,0c2h,000h,012h,00eh,000h,000h,000h,034h,084h,000h,001h,000h,000h,000h,000h	; 1bcc  ...K.......4.......

; ----------------------------------------------------------------------
; DATOS dib_1bdf: Dibujo de 68 x 6 puntos (6 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1bdf..0x1c47  (104 bytes)
DATA_dib_1bdf:
	defb 006h,011h	; 1bdf
	defb 000h,000h,000h,016h,008h,000h,000h,000h,001h,078h,084h,000h,000h,000h,016h,0c3h,008h	; 1be1  .........x.......
	defb 000h,000h,000h,078h,01eh,008h,000h,000h,000h,007h,00bh,008h,000h,001h,003h,01ah,01eh	; 1bf2  ...x.............
	defb 086h,000h,016h,03ch,096h,069h,069h,00ch,05ah,00fh,01eh,078h,0e1h,0c3h,05ah,078h,096h	; 1c03  ...<.ii.Z..x..Zx.
	defb 03ch,0e1h,0f0h,01eh,00fh,01eh,01eh,0c3h,04bh,007h,02dh,087h,00fh,02dh,00ch,001h,003h	; 1c14  <.......K.-..-...
	defb 01ah,00fh,086h,000h,000h,000h,007h,00bh,008h,000h,000h,000h,03ch,096h,008h,000h,000h	; 1c25  ............<....
	defb 000h,007h,069h,008h,000h,000h,000h,001h,01eh,084h,000h,000h,000h,000h,007h,008h,000h	; 1c36  ..i..............

; ----------------------------------------------------------------------
; DATOS dib_1c47: Dibujo de 52 x 6 puntos (6 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1c47..0x1c97  (80 bytes)
DATA_dib_1c47:
	defb 006h,00dh	; 1c47
	defb 000h,000h,000h,007h,008h,000h,000h,000h,007h,078h,084h,000h,000h	; 1c49  .........x...
	defb 000h,078h,0e1h,084h,000h,001h,003h,02dh,087h,00eh,000h,016h,03ch	; 1c56  .x.....-....<
	defb 00fh,00fh,069h,00ch,05ah,00fh,01eh,078h,0e1h,0c3h,05ah,078h,096h	; 1c63  ..i.Z..x..Zx.
	defb 03ch,0e1h,0f0h,01eh,00fh,01eh,01eh,0c3h,04bh,007h,02dh,087h,00fh	; 1c70  <.......K.-..
	defb 02dh,00ch,001h,003h,00fh,00fh,00eh,000h,000h,000h,02dh,0c3h,00ch	; 1c7d  -.........-..
	defb 000h,000h,000h,007h,02dh,084h,000h,000h,000h,000h,007h,008h,000h	; 1c8a  ....-........

; ----------------------------------------------------------------------
; DATOS dib_1c97: Dibujo de 28 x 6 puntos (6 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1c97..0x1cc3  (44 bytes)
DATA_dib_1c97:
	defb 006h,007h	; 1c97
	defb 001h,003h,00bh,00fh,00eh,000h,016h	; 1c99
	defb 03ch,00fh,00fh,069h,00ch,05ah,00fh	; 1ca0
	defb 078h,0f0h,0a5h,0c3h,05ah,078h,02dh	; 1ca7
	defb 0a5h,0a5h,0f0h,01eh,00fh,00fh,01eh	; 1cae
	defb 00fh,04bh,007h,02dh,087h,00fh,02dh	; 1cb5
	defb 00ch,001h,003h,01ah,00fh,00eh,000h	; 1cbc

; ----------------------------------------------------------------------
; DATOS dib_1cc3: Dibujo de 52 x 6 puntos (6 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1cc3..0x1d13  (80 bytes)
DATA_dib_1cc3:
	defb 006h,00dh	; 1cc3
	defb 000h,000h,000h,007h,008h,000h,000h,000h,007h,078h,084h,000h,000h	; 1cc5  .........x...
	defb 000h,04bh,00fh,084h,000h,001h,003h,01eh,00fh,00eh,000h,016h,03ch	; 1cd2  .K..........<
	defb 01eh,078h,0e1h,00ch,05ah,00fh,01eh,078h,0e1h,0c3h,05ah,078h,096h	; 1cdf  .x..Z..x..Zx.
	defb 03ch,0e1h,0f0h,01eh,00fh,01eh,01eh,0c3h,04bh,007h,02dh,087h,00fh	; 1cec  <.......K.-..
	defb 02dh,00ch,001h,003h,078h,087h,00eh,000h,000h,000h,05ah,0f0h,084h	; 1cf9  -...x.....Z..
	defb 000h,000h,000h,007h,05ah,00ch,000h,000h,000h,000h,007h,008h,000h	; 1d06  ....Z........

; ----------------------------------------------------------------------
; DATOS dib_1d13: Dibujo de 120 x 6 puntos (6 filas de 30 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1d13..0x1dc9  (182 bytes)
DATA_dib_1d13:
	defb 006h,01eh	; 1d13
	defb 000h,012h,008h,004h,000h,000h,002h,012h,008h,04ah,000h,000h,025h,01ah,084h,04ah,000h,000h,012h,087h,00fh,0c2h,000h,000h,001h,0c3h,0a5h,04ah,000h,000h	; 1d15  .........J..%..J...........J..
	defb 000h,03ch,05ah,084h,008h,008h,00fh,05ah,0f0h,04bh,085h,084h,0e1h,0b4h,00fh,0c2h,04bh,04ah,00fh,069h,096h,069h,016h,0a5h,001h,0a5h,04bh,00fh,078h,0d2h	; 1d33  .<Z....Z.K......KJ.i.i....K.x.
	defb 012h,078h,069h,01eh,0c3h,0d2h,025h,05ah,00fh,05ah,0a5h,01eh,003h,02dh,01eh,0a5h,02dh,009h,000h,007h,078h,0a5h,04bh,084h,000h,016h,0b4h,078h,0b4h,008h	; 1d51  .xi...%Z.Z...-..-...x.K....x..
	defb 000h,069h,0e1h,03ch,00bh,000h,001h,0b4h,087h,025h,000h,000h,000h,069h,04bh,02dh,000h,000h,001h,00fh,0b4h,02dh,000h,000h,012h,00fh,0c3h,0c2h,000h,000h	; 1d6f  .i.<.....%...iK-.....-........
	defb 001h,096h,069h,00ch,000h,000h,002h,02dh,096h,04bh,000h,000h,025h,078h,03ch,0f0h,00eh,000h,012h,02dh,04bh,0f0h,0e1h,000h,003h,04bh,078h,00fh,0c2h,000h	; 1d8d  ..i....-.K..%x<....-K....Kx...
	defb 025h,05ah,02dh,012h,084h,000h,003h,096h,0a5h,034h,00bh,000h,025h,04bh,078h,03ch,03ch,008h,016h,069h,034h,03ch,0e1h,084h,069h,012h,02dh,04bh,0a5h,04ah	; 1dab  %Z-......4..%Kx<<..i4<..i.-K.J

; ----------------------------------------------------------------------
; DATOS dib_1dc9: Dibujo de 136 x 6 puntos (6 filas de 34 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1dc9..0x1e97  (206 bytes)
DATA_dib_1dc9:
	defb 006h,022h	; 1dc9
	defb 000h,025h,000h,008h,000h,000h,000h,012h,009h,084h,000h,000h,003h,01ah,085h,04ah,000h,000h,034h,087h,00fh,0c2h,000h,000h,003h,0c3h,0a5h,04ah,000h,000h,000h,03ch,05ah,084h	; 1dcb  .%.............J..4........J...<Z.
	defb 008h,008h,007h,05ah,0f0h,04bh,085h,084h,069h,0b4h,00fh,0c2h,04bh,04ah,087h,069h,096h,069h,016h,0a5h,009h,0a5h,04bh,00fh,078h,0d2h,012h,078h,069h,01eh,0c3h,0d2h,025h,05ah	; 1ded  ...Z.K..i...KJ.i.i....K.x..xi...%Z
	defb 00fh,05ah,0a5h,01eh,003h,02dh,01eh,0a5h,02dh,009h,000h,007h,078h,0a5h,04bh,084h,000h,016h,0b4h,078h,0b4h,008h,000h,069h,0e1h,03ch,00bh,000h,001h,0b4h,087h,025h,000h,000h	; 1e0f  .Z...-..-...x.K....x...i.<.....%..
	defb 000h,069h,04bh,02dh,000h,000h,001h,00fh,0b4h,02dh,000h,000h,012h,00fh,0c3h,0c2h,000h,000h,001h,096h,069h,00ch,000h,000h,001h,02dh,096h,008h,000h,000h,012h,078h,03ch,084h	; 1e31  .iK-.....-..........i....-.....x<.
	defb 000h,000h,001h,0a5h,034h,084h,000h,000h,001h,02dh,012h,0c2h,000h,000h,012h,02dh,001h,0e1h,000h,000h,001h,04ah,012h,069h,000h,000h,012h,04ah,025h,0c2h,000h,000h,003h,084h	; 1e53  ....4....-.....-.....J.i...J%.....
	defb 05ah,084h,000h,000h,034h,008h,05ah,008h,000h,000h,000h,001h,0b4h,00bh,000h,000h,000h,001h,0b4h,03ch,008h,000h,000h,001h,0b4h,0e1h,084h,000h,000h,012h,04bh,0a5h,04ah,000h	; 1e75  Z...4.Z............<..........K.J.

; ----------------------------------------------------------------------
; DATOS dib_1e97: Dibujo de 32 x 2 puntos (2 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1e97..0x1ea9  (18 bytes)
DATA_dib_1e97:
	defb 002h,008h	; 1e97
	defb 001h,008h,012h,084h,034h,0c2h,078h,0e1h	; 1e99  ....4.x.
	defb 05ah,0e1h,025h,0c2h,012h,084h,001h,008h	; 1ea1  Z.%.....

; ----------------------------------------------------------------------
; DATOS dib_1ea9: Dibujo de 68 x 2 puntos (2 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1ea9..0x1ecd  (36 bytes)
DATA_dib_1ea9:
	defb 002h,011h	; 1ea9
	defb 00fh,00fh,0a5h,0f0h,00fh,00fh,0a5h,069h,05ah,078h,0a5h,069h,05ah,078h,0a5h,069h,05ah	; 1eab  .......iZx.iZx.iZ
	defb 078h,0a5h,069h,05ah,078h,0a5h,069h,05ah,05ah,0a5h,02dh,00fh,04ah,0a5h,084h,00fh,008h	; 1ebc  x.iZx.iZZ.-.J....

; ----------------------------------------------------------------------
; DATOS dib_1ecd: Dibujo de 20 x 3 puntos (3 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1ecd..0x1ede  (17 bytes)
DATA_dib_1ecd:
	defb 003h,005h	; 1ecd
	defb 00fh,000h,000h,0f0h,00fh	; 1ecf
	defb 000h,00fh,0f0h,00fh,078h	; 1ed4
	defb 00fh,0f0h,078h,0f0h,00fh	; 1ed9

; ----------------------------------------------------------------------
; DATOS dib_1ede: Dibujo de 52 x 3 puntos (3 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1ede..0x1f07  (41 bytes)
DATA_dib_1ede:
	defb 003h,00dh	; 1ede
	defb 078h,0f0h,0d2h,078h,0f0h,0a5h,078h,0f0h,04ah,078h,0e1h,084h,078h	; 1ee0  x..x..x.Jx..x
	defb 0d2h,008h,078h,0a5h,000h,078h,04ah,000h,069h,084h,000h,05ah,008h	; 1eed  ..x..xJ.i..Z.
	defb 000h,02dh,000h,000h,04ah,000h,000h,084h,000h,000h,008h,000h,000h	; 1efa  .-..J........

; ----------------------------------------------------------------------
; DATOS dib_1f07: Dibujo de 16 x 2 puntos (2 filas de 4 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1f07..0x1f11  (10 bytes)
DATA_dib_1f07:
	defb 002h,004h	; 1f07
	defb 00fh,000h,0f0h,00fh	; 1f09
	defb 00fh,0f0h,078h,00fh	; 1f0d

; ----------------------------------------------------------------------
; DATOS dib_1f11: Dibujo de 36 x 2 puntos (2 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1f11..0x1f25  (20 bytes)
DATA_dib_1f11:
	defb 002h,009h	; 1f11
	defb 078h,0d2h,078h,0a5h,078h,04ah,069h,084h,05ah	; 1f13  x.x.xJi.Z
	defb 008h,02dh,000h,04ah,000h,084h,000h,008h,000h	; 1f1c  .-.J.....

; ----------------------------------------------------------------------
; DATOS dib_1f25: Dibujo de 12 x 3 puntos (3 filas de 3 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1f25..0x1f30  (11 bytes)
DATA_dib_1f25:
	defb 003h,003h	; 1f25
	defb 00fh,00fh,00fh	; 1f27
	defb 0a5h,0a5h,0a5h	; 1f2a
	defb 00fh,00fh,00fh	; 1f2d

; ----------------------------------------------------------------------
; DATOS dib_1f30: Dibujo de 12 x 2 puntos (2 filas de 3 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1f30..0x1f38  (8 bytes)
DATA_dib_1f30:
	defb 002h,003h	; 1f30
	defb 00fh,00fh,0a5h	; 1f32
	defb 0a5h,00fh,00fh	; 1f35

; ----------------------------------------------------------------------
; DATOS dib_1f38: Dibujo de 88 x 3 puntos (3 filas de 22 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1f38..0x1f7c  (68 bytes)
DATA_dib_1f38:
	defb 003h,016h	; 1f38
	defb 078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h	; 1f3a  x..x..x..x..x..x..x..x
	defb 0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h	; 1f50  ..x..x..x..x..x..x..x.
	defb 0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h,078h,0f0h,0e1h,078h,0f0h,0f0h	; 1f66  .x..x..x..x..x..x..x..

; ----------------------------------------------------------------------
; DATOS dib_1f7c: Dibujo de 76 x 2 puntos (2 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1f7c..0x1fa4  (40 bytes)
DATA_dib_1f7c:
	defb 002h,013h	; 1f7c
	defb 078h,0e1h,078h,0f0h,078h,0e1h,078h,0f0h,078h,0e1h,078h,0f0h,078h,0e1h,078h,0f0h,078h,0e1h,078h	; 1f7e  x.x.x.x.x.x.x.x.x.x
	defb 0f0h,078h,0e1h,078h,0f0h,078h,0e1h,078h,0f0h,078h,0e1h,078h,0f0h,078h,0e1h,078h,0f0h,078h,0e1h	; 1f91  .x.x.x.x.x.x.x.x.x.

; ----------------------------------------------------------------------
; DATOS dib_1fa4: Dibujo de 88 x 1 puntos (1 filas de 22 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1fa4..0x1fbc  (24 bytes)
DATA_dib_1fa4:
	defb 001h,016h	; 1fa4
	defb 00fh,0f0h,00fh,078h,069h,078h,069h,078h,069h,078h,069h,078h,069h,078h,069h,078h,069h,05ah,02dh,04ah,084h,008h	; 1fa6  ...xixixixixixixiZ-J..

; ----------------------------------------------------------------------
; DATOS dib_1fbc: Dibujo de 144 x 3 puntos (3 filas de 36 bytes: mascara y
;   dibujo de 4 puntos)
;   0x1fbc..0x202a  (110 bytes)
DATA_dib_1fbc:
	defb 003h,024h	; 1fbc
	defb 0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah	; 1fbe  ...ZZZ...ZZZ...ZZZ...ZZZ...ZZZ...ZZZ
	defb 0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah	; 1fe2  ...ZZZ...ZZZ...ZZZ...ZZZ...ZZZ...ZZZ
	defb 0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah,0a5h,0a5h,0a5h,05ah,05ah,05ah	; 2006  ...ZZZ...ZZZ...ZZZ...ZZZ...ZZZ...ZZZ

; ----------------------------------------------------------------------
; DATOS dib_202a: Dibujo de 64 x 2 puntos (2 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x202a..0x204c  (34 bytes)
DATA_dib_202a:
	defb 002h,010h	; 202a
	defb 0a5h,0a5h,05ah,05ah,0a5h,0a5h,05ah,05ah,0a5h,0a5h,05ah,05ah,0a5h,0a5h,05ah,05ah	; 202c  ..ZZ..ZZ..ZZ..ZZ
	defb 0a5h,0a5h,05ah,05ah,0a5h,0a5h,05ah,05ah,0a5h,0a5h,05ah,05ah,0a5h,0a5h,05ah,05ah	; 203c  ..ZZ..ZZ..ZZ..ZZ

; ----------------------------------------------------------------------
; DATOS dib_204c: Dibujo de 64 x 12 puntos (12 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x204c..0x210e  (194 bytes)
DATA_dib_204c:
	defb 00ch,010h	; 204c
	defb 040h,000h,080h,080h,080h,0f0h,0e0h,010h,0e0h,030h,080h,0f0h,0a0h,010h,0d0h,080h	; 204e  @........0......
	defb 0d0h,0f0h,0f0h,020h,0f0h,010h,0c0h,070h,070h,030h,0d0h,080h,0d0h,0b0h,0b0h,050h	; 205e  ... ...pp0.....P
	defb 030h,0b0h,0e0h,070h,0b0h,0f0h,0c0h,0d0h,0c0h,050h,0c0h,030h,0f0h,090h,070h,0f0h	; 206e  0..p.....P.0..p.
	defb 050h,0e0h,0d0h,070h,0c0h,0b0h,0e0h,050h,030h,0b0h,030h,0f0h,0c0h,0c0h,080h,0a0h	; 207e  P..p...P0.0.....
	defb 080h,050h,040h,020h,010h,030h,090h,070h,040h,000h,000h,000h,000h,000h,000h,000h	; 208e  .P@ .0.p@.......
	defb 000h,000h,000h,0f0h,0c0h,0f0h,0f0h,0e0h,010h,0c0h,070h,090h,0e0h,0f0h,0e0h,0b0h	; 209e  ..........p.....
	defb 050h,0f0h,0f0h,0f0h,020h,0e0h,050h,0c0h,0e0h,0a0h,060h,070h,0d0h,060h,0b0h,0f0h	; 20ae  P... .P...`p.`..
	defb 050h,0f0h,030h,0e0h,060h,070h,000h,050h,040h,0c0h,070h,0c0h,020h,0f0h,060h,070h	; 20be  P.0.`p.P@.p. .`p
	defb 0e0h,0b0h,000h,030h,0c0h,010h,0f0h,000h,050h,070h,030h,030h,0e0h,060h,060h,030h	; 20ce  ...0....Pp00.``0
	defb 040h,070h,0c0h,000h,020h,0a0h,050h,090h,0e0h,0b0h,0e0h,010h,090h,0f0h,000h,000h	; 20de  @p.. .P.........
	defb 000h,000h,000h,000h,000h,000h,000h,010h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 20ee  ........`.......
	defb 0f0h,0f0h,0f0h,090h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,040h	; 20fe  ....PPPPPPPPPPP@

; ----------------------------------------------------------------------
; DATOS dib_210e: Dibujo de 88 x 6 puntos (6 filas de 22 bytes: mascara y
;   dibujo de 4 puntos)
;   0x210e..0x2194  (134 bytes)
DATA_dib_210e:
	defb 006h,016h	; 210e
	defb 000h,000h,050h,0e0h,000h,000h,000h,010h,030h,050h,080h,000h,000h,060h,060h,0a0h,0e0h,000h,000h,090h,080h,010h	; 2110  ..P.....0P...``.......
	defb 050h,000h,000h,060h,000h,040h,040h,080h,020h,080h,060h,080h,010h,0c0h,020h,010h,070h,0c0h,080h,0e0h,050h,030h	; 2126  P..`.@@. .`... .p...P0
	defb 090h,060h,020h,0e0h,0a0h,030h,000h,0a0h,000h,070h,020h,060h,040h,060h,040h,030h,080h,070h,010h,0c0h,0e0h,060h	; 213c  .` ..0...p `@`@0.p...`
	defb 020h,020h,010h,080h,070h,030h,0a0h,080h,030h,000h,0e0h,070h,0c0h,000h,0a0h,000h,040h,070h,070h,020h,030h,030h	; 2152    ..p0..0..p....@pp 00
	defb 080h,0e0h,040h,010h,030h,0f0h,020h,0e0h,010h,080h,010h,0c0h,010h,0c0h,010h,060h,000h,0c0h,070h,080h,000h,0a0h	; 2168  ..@.0. ........`..p...
	defb 080h,010h,0f0h,000h,000h,070h,0d0h,060h,0e0h,000h,000h,010h,090h,030h,080h,000h,000h,000h,060h,060h,000h,000h	; 217e  .....p.`.....0....``..

; ----------------------------------------------------------------------
; DATOS dib_2194: Dibujo de 28 x 3 puntos (3 filas de 7 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2194..0x21ab  (23 bytes)
DATA_dib_2194:
	defb 003h,007h	; 2194
	defb 000h,001h,084h,005h,001h,0c2h,05ah	; 2196
	defb 00bh,0a5h,0e1h,03ch,0c2h,04bh,096h	; 219d
	defb 084h,016h,069h,008h,001h,00eh,000h	; 21a4

; ----------------------------------------------------------------------
; DATOS dib_21ab: Dibujo de 40 x 4 puntos (4 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x21ab..0x21d5  (42 bytes)
DATA_dib_21ab:
	defb 004h,00ah	; 21ab
	defb 000h,000h,000h,008h,000h,000h,001h,084h,002h,000h	; 21ad  ..........
	defb 001h,0c3h,025h,008h,012h,0d2h,016h,084h,003h,0e1h	; 21b7  ..%.......
	defb 069h,00fh,02dh,0c2h,0e1h,0b4h,0d2h,084h,04ah,00fh	; 21c1  i.-.....J.
	defb 03ch,008h,004h,025h,0c3h,000h,000h,003h,00ch,000h	; 21cb  <..%......

; ----------------------------------------------------------------------
; DATOS dib_21d5: Dibujo de 48 x 5 puntos (5 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x21d5..0x2213  (62 bytes)
DATA_dib_21d5:
	defb 005h,00ch	; 21d5
	defb 000h,000h,000h,000h,008h,000h,000h,000h,001h,084h,000h,000h	; 21d7  ............
	defb 000h,001h,0c2h,003h,000h,000h,012h,0c3h,034h,00eh,000h,001h	; 21e3  ........4...
	defb 0d2h,012h,0e1h,000h,012h,0e1h,016h,086h,003h,03ch,0c2h,05ah	; 21ef  .........<.Z
	defb 00fh,03ch,04bh,084h,0e1h,078h,0e1h,0b4h,008h,02dh,007h,00fh	; 21fb  .<K..x...-..
	defb 087h,000h,002h,012h,0f0h,008h,000h,000h,001h,00fh,000h,000h	; 2207  ............

; ----------------------------------------------------------------------
; DATOS dib_2213: Dibujo de 64 x 6 puntos (6 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2213..0x2275  (98 bytes)
DATA_dib_2213:
	defb 006h,010h	; 2213
	defb 000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,025h,000h,000h,000h,000h,000h	; 2215  ..........%.....
	defb 012h,008h,000h,000h,000h,000h,012h,084h,000h,000h,000h,000h,034h,0c2h,002h,000h	; 2225  ............4...
	defb 000h,000h,01ah,087h,025h,008h,000h,001h,085h,0b4h,012h,085h,00ch,000h,01eh,0e1h	; 2235  ....%...........
	defb 012h,0d2h,0c2h,000h,03ch,0c2h,034h,05ah,00ch,00dh,0f0h,084h,069h,02dh,00fh,0d2h	; 2245  ....<.4Z....i-..
	defb 0c3h,0c2h,0a5h,096h,0f0h,069h,0b4h,00ch,01eh,009h,078h,0c3h,04bh,000h,001h,012h	; 2255  .....i....x.K...
	defb 00fh,03ch,084h,000h,000h,001h,0b4h,0f0h,008h,000h,000h,000h,00fh,00fh,000h,000h	; 2265  .<..............

; ----------------------------------------------------------------------
; DATOS dib_2275: Dibujo de 76 x 7 puntos (7 filas de 19 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2275..0x22fc  (135 bytes)
DATA_dib_2275:
	defb 007h,013h	; 2275
	defb 000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,000h,04ah,000h,000h,000h,000h,000h,000h	; 2277  ............J......
	defb 025h,000h,000h,000h,000h,000h,000h,034h,008h,000h,000h,000h,000h,000h,078h,086h,000h,000h,000h	; 228a  %......4......x....
	defb 000h,000h,034h,0a5h,001h,000h,000h,000h,003h,012h,078h,012h,00ch,000h,000h,034h,01ah,0a5h,001h	; 229d  ..4.......x....4...
	defb 0c2h,000h,000h,003h,0b4h,0c2h,001h,0e1h,00fh,000h,003h,078h,084h,001h,01eh,0f0h,008h,034h,0f0h	; 22b0  ...........x.....4.
	defb 00ch,012h,0a5h,087h,003h,078h,0e1h,084h,034h,01eh,00fh,03ch,078h,0b4h,008h,069h,0d2h,0f0h,096h	; 22c3  .....x..4..<x..i...
	defb 0a5h,04bh,000h,016h,04bh,01eh,0f0h,01eh,00ch,000h,001h,087h,0a5h,00fh,069h,000h,000h,000h,01ah	; 22d6  .K..K.........i....
	defb 078h,0f0h,0c2h,000h,000h,000h,001h,0a5h,0f0h,00ch,000h,000h,000h,000h,00fh,00fh,000h,000h,000h	; 22e9  x..................

; ----------------------------------------------------------------------
; DATOS dib_22fc: Dibujo de 96 x 4 puntos (4 filas de 24 bytes: mascara y
;   dibujo de 4 puntos)
;   0x22fc..0x235e  (98 bytes)
DATA_dib_22fc:
	defb 004h,018h	; 22fc
	defb 00fh,00fh,00fh,000h,078h,0f0h,0e1h,008h,01eh,0f0h,069h,086h,04bh,0f0h,02dh,0a5h,03ch,0f0h,0e1h,086h,05ah,00fh,0e1h,008h	; 22fe  ....x.....i.K.-.<...Z...
	defb 03ch,069h,0e1h,000h,05ah,00fh,0e1h,0c0h,03ch,0f0h,0e1h,02ch,05ah,0f0h,069h,024h,00fh,0f0h,02dh,024h,05ah,05ah,0e1h,048h	; 2316  <i..Z...<..,Z.i$..-$ZZ.H
	defb 00fh,00fh,00fh,048h,001h,00fh,008h,024h,000h,03ch,009h,092h,001h,078h,01ah,05ah,000h,03ch,01ah,024h,001h,078h,009h,0d2h	; 232e  ...H...$.<...x.Z.<.$.x..
	defb 000h,03ch,008h,012h,001h,078h,008h,012h,003h,00fh,00ch,024h,025h,0f0h,0c2h,024h,05ah,0f0h,0e1h,024h,03ch,0f0h,0e1h,012h	; 2346  .<...x.....$%..$Z..$<...

; ----------------------------------------------------------------------
; DATOS dib_235e: Dibujo de 68 x 4 puntos (4 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x235e..0x23a4  (70 bytes)
DATA_dib_235e:
	defb 004h,011h	; 235e
	defb 000h,00dh,000h,000h,001h,04ah,005h,004h,00bh,0a5h,04ah,004h,0a5h,04bh,00ch,008h,00fh	; 2360  .....J....J..K...
	defb 085h,085h,006h,069h,096h,01ah,02dh,01eh,04bh,02dh,086h,087h,0a5h,0c2h,008h,01eh,05ah	; 2371  ...i..-.K-......Z
	defb 02dh,000h,001h,03ch,00eh,000h,001h,069h,008h,000h,001h,02dh,008h,000h,001h,05ah,008h	; 2382  -..<...i...-...Z.
	defb 000h,003h,00fh,00ch,002h,025h,096h,04ah,025h,05ah,0b4h,0a5h,012h,03ch,069h,0c3h,012h	; 2393  .....%.J%Z...<i..

; ----------------------------------------------------------------------
; DATOS dib_23a4: Dibujo de 80 x 2 puntos (2 filas de 20 bytes: mascara y
;   dibujo de 4 puntos)
;   0x23a4..0x23ce  (42 bytes)
DATA_dib_23a4:
	defb 002h,014h	; 23a4
	defb 025h,025h,04ah,04ah,085h,084h,04ah,04ah,025h,025h,025h,04ah,04bh,084h,025h,04ah,012h,02dh,025h,04ah	; 23a6  %%JJ..JJ%%%JK.%J.-%J
	defb 025h,025h,04ah,04ah,085h,084h,04ah,04ah,025h,025h,025h,04ah,04bh,084h,025h,04ah,012h,02dh,025h,04ah	; 23ba  %%JJ..JJ%%%JK.%J.-%J

; ----------------------------------------------------------------------
; DATOS dib_23ce: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x23ce..0x2410  (66 bytes)
DATA_dib_23ce:
	defb 004h,010h	; 23ce
	defb 000h,003h,00ch,000h,000h,03ch,0c3h,000h,001h,0d2h,0f0h,008h,012h,078h,0f0h,084h	; 23d0  .....<.......x..
	defb 025h,0c3h,03ch,0c2h,034h,05ah,0f0h,0c2h,01eh,0f0h,0f0h,0e1h,069h,0a5h,0a5h,0a5h	; 23e0  %.<.4Z......i...
	defb 00fh,00fh,00fh,00fh,05ah,05ah,05ah,069h,034h,0f0h,0f0h,0c2h,025h,0e1h,078h,0c2h	; 23f0  ....ZZZi4...%.x.
	defb 012h,04bh,03ch,084h,001h,0e1h,078h,008h,000h,02dh,0c3h,000h,000h,003h,00ch,000h	; 2400  .K<...x..-......

; ----------------------------------------------------------------------
; DATOS dib_2410: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2410..0x2452  (66 bytes)
DATA_dib_2410:
	defb 004h,010h	; 2410
	defb 000h,000h,000h,000h,000h,007h,00ch,000h,001h,078h,0c3h,000h,012h,0b4h,0f0h,008h	; 2412  .........x......
	defb 025h,0f0h,0f0h,084h,05ah,0f0h,0f0h,0c2h,078h,0f0h,0f0h,0e1h,0b4h,0f0h,0f0h,0e1h	; 2422  %...Z...x.......
	defb 078h,0d2h,069h,078h,0b4h,069h,02dh,02dh,069h,069h,00fh,086h,034h,0c3h,0d2h,0c2h	; 2432  x.ix.i--ii..4...
	defb 003h,01eh,0f0h,0c2h,000h,001h,01eh,084h,000h,000h,001h,008h,000h,000h,000h,000h	; 2442  ................

; ----------------------------------------------------------------------
; DATOS dib_2452: Dibujo de 64 x 4 puntos (4 filas de 16 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2452..0x2494  (66 bytes)
DATA_dib_2452:
	defb 004h,010h	; 2452
	defb 000h,00fh,00ch,000h,001h,0f0h,0c3h,008h,012h,078h,0f0h,086h,025h,0f0h,0f0h,0e1h	; 2454  .........x..%...
	defb 034h,0f0h,0f0h,0f0h,05ah,0f0h,0f0h,069h,03ch,0f0h,0b4h,02dh,069h,0e1h,096h,00ah	; 2464  4...Z..i<..-i...
	defb 05ah,0e1h,009h,000h,034h,0b4h,008h,000h,034h,03ch,00ch,008h,012h,0e1h,04bh,082h	; 2474  Z...4...4<....K.
	defb 001h,00fh,0f0h,0a5h,000h,001h,078h,0e1h,000h,000h,007h,0c2h,000h,000h,000h,00ch	; 2484  ......x.........

; ----------------------------------------------------------------------
; DATOS dib_2494: Dibujo de 56 x 6 puntos (6 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2494..0x24ea  (86 bytes)
DATA_dib_2494:
	defb 006h,00eh	; 2494
	defb 000h,000h,00fh,00fh,000h,000h,000h,007h,0e1h,078h,00eh,000h,001h,078h	; 2496  .........x...x
	defb 096h,096h,0e1h,008h,012h,0e1h,078h,0e1h,078h,084h,034h,04bh,0b4h,0f0h	; 24a4  ......x.x.4K..
	defb 02dh,0c2h,069h,096h,078h,0f0h,096h,069h,078h,01eh,0b4h,0f0h,087h,0e1h	; 24b2  -.i.x..ix.....
	defb 069h,087h,0f0h,0f0h,01eh,069h,03ch,069h,00fh,00fh,069h,0c3h,05ah,0d2h	; 24c0  i....i<i..i.Z.
	defb 0b4h,05ah,0b4h,0a5h,025h,078h,0d2h,0b4h,0e1h,04ah,012h,087h,0f0h,0f0h	; 24ce  .Z..%x...J....
	defb 01eh,084h,001h,078h,00fh,00fh,0e1h,008h,000h,007h,0f0h,0f0h,00eh,000h	; 24dc  ...x..........

; ----------------------------------------------------------------------
; DATOS dib_24ea: Dibujo de 40 x 6 puntos (6 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x24ea..0x2528  (62 bytes)
DATA_dib_24ea:
	defb 006h,00ah	; 24ea
	defb 000h,000h,003h,00ch,000h,000h,000h,000h,03ch,0c3h	; 24ec  ........<.
	defb 000h,000h,000h,001h,0d2h,0f0h,008h,000h,007h,00fh	; 24f6  ..........
	defb 00fh,00fh,00fh,00eh,078h,0f0h,0f0h,0f0h,0f0h,0e1h	; 2500  ....x.....
	defb 00fh,00fh,00fh,00fh,00fh,00fh,078h,0f0h,0f0h,0f0h	; 250a  ......x...
	defb 0f0h,0e1h,007h,00fh,00fh,00fh,00fh,00eh,000h,001h	; 2514  ..........
	defb 0d2h,0f0h,008h,000h,000h,000h,03ch,0c3h,000h,000h	; 251e  ......<...

; ----------------------------------------------------------------------
; DATOS dib_2528: Dibujo de 56 x 6 puntos (6 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2528..0x257e  (86 bytes)
DATA_dib_2528:
	defb 006h,00eh	; 2528
	defb 000h,007h,0f0h,0f0h,00eh,000h,001h,078h,00fh,00fh,0e1h,008h,012h,087h	; 252a  .......x......
	defb 0f0h,0f0h,01eh,084h,025h,078h,0d2h,0b4h,0e1h,04ah,05ah,0d2h,0a5h,0d2h	; 2538  ....%x...JZ...
	defb 0b4h,0a5h,03ch,069h,00fh,00fh,069h,0c3h,069h,087h,0f0h,0f0h,01eh,069h	; 2546  ..<i..i.i....i
	defb 078h,01eh,0b4h,0f0h,087h,0e1h,069h,096h,078h,0f0h,096h,069h,034h,04bh	; 2554  x.....i.x..i4K
	defb 0b4h,0f0h,02dh,0c2h,012h,0e1h,078h,0e1h,078h,084h,001h,078h,096h,096h	; 2562  ..-...x.x..x..
	defb 0e1h,008h,000h,007h,0e1h,078h,00eh,000h,000h,000h,00fh,00fh,000h,000h	; 2570  .....x........

; ----------------------------------------------------------------------
; DATOS dib_257e: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x257e..0x259e  (32 bytes)
DATA_dib_257e:
	defb 003h,00ah	; 257e
	defb 001h,00fh,000h,012h,05ah,008h,025h,0b4h,084h,05ah	; 2580  ....Z.%..Z
	defb 078h,0c2h,02dh,0f0h,00eh,05ah,078h,04ah,02dh,0b4h	; 258a  x.-..ZxJ-.
	defb 04ah,05ah,03ch,00eh,02dh,0f0h,0c2h,05ah,078h,0c2h	; 2594  JZ<.-..Zx.

; ----------------------------------------------------------------------
; DATOS dib_259e: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x259e..0x25be  (32 bytes)
DATA_dib_259e:
	defb 003h,00ah	; 259e
	defb 001h,00fh,000h,012h,078h,008h,025h,0f0h,084h,05ah	; 25a0  ....x.%..Z
	defb 0f0h,0c2h,03ch,0c3h,00eh,05ah,0d2h,084h,02dh,0d2h	; 25aa  ..<..Z..-.
	defb 084h,04bh,0c3h,00eh,03ch,0f0h,0c2h,05ah,0f0h,0c2h	; 25b4  .K..<..Z..

; ----------------------------------------------------------------------
; DATOS dib_25be: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x25be..0x25de  (32 bytes)
DATA_dib_25be:
	defb 003h,00ah	; 25be
	defb 001h,00fh,000h,012h,0f0h,008h,034h,0f0h,084h,078h	; 25c0  ......4..x
	defb 0f0h,0c2h,078h,00fh,00eh,078h,078h,084h,0b4h,078h	; 25ca  ..x..xx..x
	defb 084h,03ch,00fh,00eh,078h,0f0h,0c2h,078h,0f0h,0c2h	; 25d4  .<..x..x..

; ----------------------------------------------------------------------
; DATOS dib_25de: Dibujo de 84 x 8 puntos (8 filas de 21 bytes: mascara y
;   dibujo de 4 puntos)
;   0x25de..0x2688  (170 bytes)
DATA_dib_25de:
	defb 008h,015h	; 25de
	defb 000h,007h,00fh,00ch,000h,004h,012h,00ch,000h,012h,069h,000h,000h,04ah,007h,086h,000h,003h,00fh,000h,001h	; 25e0  ..........i..J.......
	defb 0a5h,03ch,04ah,000h,007h,069h,000h,001h,04bh,078h,04bh,000h,078h,087h,008h,012h,0f0h,0e1h,0a5h,001h,0f0h	; 25f5  .<J..i..KxK.x........
	defb 0d2h,00ch,025h,0c3h,0f0h,087h,003h,0b4h,0e1h,0c2h,016h,0a5h,02dh,0a5h,003h,078h,087h,0e1h,003h,087h,01eh	; 260a  ..%.........-..x.....
	defb 00fh,003h,05ah,02dh,069h,003h,00fh,00fh,00eh,012h,03ch,04bh,02dh,03ch,03ch,0e1h,000h,003h,096h,01eh,00fh	; 261f  ..Z-i.....<K-<<......
	defb 0c3h,078h,0a5h,000h,001h,0c3h,02dh,04bh,01eh,03ch,04ah,000h,001h,069h,0c3h,096h,04bh,096h,084h,000h,000h	; 2634  .x....-K.<J..i..K....
	defb 05ah,0e1h,03ch,02dh,00bh,00ch,000h,000h,02dh,0f0h,01eh,086h,001h,084h,000h,000h,034h,00fh,087h,00ch,007h	; 2649  Z.<-....-.......4....
	defb 00eh,000h,000h,02dh,00fh,069h,087h,02dh,04ah,000h,000h,04bh,0b4h,02dh,04bh,087h,084h,000h,000h,00eh,00fh	; 265e  ...-.i.-J..K.-K......
	defb 01eh,01eh,009h,008h,000h,000h,000h,05ah,087h,00bh,000h,000h,000h,000h,000h,007h,00eh,000h,000h,000h,000h	; 2673  .......Z.............

; ----------------------------------------------------------------------
; DATOS dib_2688: Dibujo de 100 x 6 puntos (6 filas de 25 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2688..0x2720  (152 bytes)
DATA_dib_2688:
	defb 006h,019h	; 2688
	defb 000h,000h,03ch,0e1h,000h,000h,000h,001h,078h,0f0h,008h,000h,000h,003h,0b4h,03ch,084h,000h,000h,003h,0e1h,096h,084h,000h,000h	; 268a  ..<.....x......<.........
	defb 001h,069h,02dh,008h,000h,000h,000h,02dh,04bh,008h,000h,000h,000h,00fh,00fh,084h,000h,000h,000h,00fh,01eh,00eh,000h,000h,000h	; 26a3  .i-....-K................
	defb 03ch,00bh,02dh,00ch,000h,000h,00fh,009h,04bh,0c2h,000h,000h,03ch,008h,03ch,0e1h,000h,001h,087h,00dh,0f0h,0e1h,000h,000h,078h	; 26bc  <.-.....K...<.<.........x
	defb 0c2h,00fh,0c2h,000h,000h,01eh,0c2h,025h,00ch,000h,001h,087h,0c2h,016h,008h,000h,003h,04bh,084h,04bh,000h,000h,012h,00eh,008h	; 26d5  .......%.........K.K.....
	defb 02dh,000h,000h,007h,084h,001h,086h,000h,000h,007h,008h,001h,04ah,000h,000h,02dh,000h,003h,00ch,000h,000h,00fh,000h,003h,00ch	; 26ee  -...........J..-.........
	defb 000h,001h,04bh,00ch,016h,00fh,000h,001h,0d2h,087h,034h,069h,00ch,001h,096h,0f0h,02dh,078h,0c2h,001h,0f0h,0f0h,0b4h,0f0h,0e1h	; 2707  ..K.......4i....-x.......

; ----------------------------------------------------------------------
; DATOS dib_2720: Dibujo de 108 x 5 puntos (5 filas de 27 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2720..0x27a9  (137 bytes)
DATA_dib_2720:
	defb 005h,01bh	; 2720
	defb 000h,03ch,0e1h,000h,000h,001h,078h,0f0h,008h,000h,003h,0b4h,03ch,084h,000h,003h,0e1h,01eh,084h,000h,001h,069h,0c3h,008h,000h,000h,02dh	; 2722  .<....x.....<........i....-
	defb 00fh,000h,000h,000h,007h,069h,000h,000h,000h,012h,00fh,008h,000h,000h,012h,03ch,008h,000h,000h,001h,087h,00ch,000h,000h,001h,096h,084h	; 273d  .....i.........<...........
	defb 000h,000h,000h,04bh,00fh,000h,000h,000h,00fh,078h,008h,000h,000h,034h,0f0h,084h,000h,000h,00fh,0f0h,084h,000h,000h,00fh,078h,008h,000h	; 2758  ...K.....x...4..........x..
	defb 001h,0a5h,00fh,000h,000h,001h,01eh,008h,000h,000h,003h,04bh,000h,000h,000h,016h,02dh,000h,000h,000h,007h,00eh,000h,000h,000h,02dh,0c2h	; 2773  ...........K....-........-.
	defb 000h,000h,001h,00fh,00ch,000h,000h,001h,0d2h,00fh,000h,000h,003h,0b4h,069h,00ch,000h,012h,02dh,078h,0c2h,000h,012h,0b4h,0f0h,0e1h,000h	; 278e  ..............i...-x.......

; ----------------------------------------------------------------------
; DATOS dib_27a9: Dibujo de 100 x 5 puntos (5 filas de 25 bytes: mascara y
;   dibujo de 4 puntos)
;   0x27a9..0x2828  (127 bytes)
DATA_dib_27a9:
	defb 005h,019h	; 27a9
	defb 001h,078h,0c3h,000h,000h,003h,0f0h,0f0h,008h,000h,003h,0a5h,078h,084h,000h,001h,04bh,0b4h,084h,000h,000h,00fh,01eh,008h,000h	; 27ab  .x..........x...K........
	defb 000h,016h,0c3h,008h,000h,000h,003h,00fh,084h,000h,000h,001h,0e1h,00ch,000h,000h,001h,00fh,0c2h,000h,000h,003h,02dh,00eh,000h	; 27c4  ......................-..
	defb 000h,012h,0c3h,00fh,000h,000h,001h,0f0h,096h,008h,000h,003h,078h,096h,008h,000h,003h,0b4h,02dh,000h,000h,025h,00fh,00eh,000h	; 27dd  ............x.....-..%...
	defb 000h,016h,03ch,008h,000h,000h,04bh,007h,008h,000h,000h,02dh,02dh,008h,000h,001h,086h,00fh,000h,000h,001h,04bh,069h,000h,000h	; 27f6  ..<...K....--........Ki..
	defb 001h,00fh,00eh,000h,000h,012h,00fh,00fh,00ch,000h,034h,069h,01eh,087h,000h,025h,078h,0d2h,0f0h,008h,034h,0f0h,0e1h,0f0h,084h	; 280f  ..........4i...%x...4....

; ----------------------------------------------------------------------
; DATOS dib_2828: Dibujo de 36 x 4 puntos (4 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2828..0x284e  (38 bytes)
DATA_dib_2828:
	defb 004h,009h	; 2828
	defb 000h,007h,00eh,000h,002h,078h,0e1h,004h,025h	; 282a  .....x..%
	defb 034h,0c2h,04ah,078h,01eh,087h,0e1h,078h,0e1h	; 2833  4.Jx...x.
	defb 078h,0e1h,078h,01eh,087h,0e1h,025h,034h,0c2h	; 283c  x.x...%4.
	defb 04ah,002h,078h,0e1h,004h,000h,007h,00eh,000h	; 2845  J.x......

; ----------------------------------------------------------------------
; DATOS dib_284e: Dibujo de 36 x 4 puntos (4 filas de 9 bytes: mascara y
;   dibujo de 4 puntos)
;   0x284e..0x2874  (38 bytes)
DATA_dib_284e:
	defb 004h,009h	; 284e
	defb 001h,00ch,003h,008h,012h,0c2h,034h,084h,034h	; 2850  ......4.4
	defb 0c3h,03ch,0c2h,003h,0f0h,0f0h,00ch,000h,02dh	; 2859  .<......-
	defb 04bh,000h,003h,0f0h,0f0h,00ch,034h,0c3h,03ch	; 2862  K.....4.<
	defb 0c2h,012h,0c2h,034h,084h,001h,00ch,003h,008h	; 286b  ...4.....

; ----------------------------------------------------------------------
; DATOS dib_2874: Dibujo de 100 x 6 puntos (6 filas de 25 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2874..0x290c  (152 bytes)
DATA_dib_2874:
	defb 006h,019h	; 2874
	defb 000h,001h,04bh,00eh,000h,000h,000h,012h,02dh,0e1h,008h,000h,000h,007h,096h,078h,086h,000h,000h,078h,04bh,0b4h,0e1h,000h,001h	; 2876  ..K.....-......x...xK....
	defb 0f0h,04bh,0b4h,0f0h,00ah,012h,0f0h,0a5h,05ah,0f0h,0a5h,034h,0f0h,0a5h,05ah,0f0h,04ah,034h,0f0h,0a5h,05ah,0c3h,086h,078h,0f0h	; 288f  .K......Z..4..Z.J4..Z..x.
	defb 0a5h,04bh,03ch,00fh,078h,0f0h,0a5h,03ch,0c3h,04bh,078h,0f0h,0a5h,087h,00fh,087h,078h,0f0h,04bh,0c3h,03ch,04bh,078h,0f0h,05ah	; 28a8  .K<.x..<.Kx.....x.K.<Kx.Z
	defb 0f0h,0f0h,087h,0b4h,0c3h,096h,0c3h,0d2h,04bh,04bh,03ch,03ch,00fh,096h,086h,034h,0c3h,04bh,00fh,0e1h,086h,003h,00fh,0c3h,0c3h	; 28c1  ........KK<<...4.K.......
	defb 0d2h,00ch,001h,0b4h,0d2h,03ch,069h,008h,000h,078h,0c3h,0d2h,087h,000h,000h,016h,0f0h,0a5h,00eh,000h,000h,001h,05ah,00fh,008h	; 28da  .....<i..x............Z..
	defb 000h,000h,001h,00fh,00fh,008h,000h,000h,012h,0f0h,0a5h,084h,000h,000h,007h,00fh,00fh,00eh,000h,000h,078h,0f0h,0e1h,0a5h,000h	; 28f3  ....................x....

; ----------------------------------------------------------------------
; DATOS dib_290c: Dibujo de 100 x 6 puntos (6 filas de 25 bytes: mascara y
;   dibujo de 4 puntos)
;   0x290c..0x29a4  (152 bytes)
DATA_dib_290c:
	defb 006h,019h	; 290c
	defb 000h,001h,04bh,007h,000h,000h,000h,012h,03ch,078h,009h,000h,000h,003h,087h,02dh,00ah,000h,000h,03ch,04bh,04bh,086h,008h,001h	; 290e  ..K.....<x.....-...<KK...
	defb 0f0h,04bh,085h,085h,084h,000h,01eh,0a5h,05ah,0c3h,086h,000h,003h,0a5h,02dh,04bh,02dh,002h,007h,04bh,087h,087h,086h,001h,012h	; 2927  .K......Z.....-K-..K.....
	defb 00fh,04bh,0a5h,00fh,002h,034h,04bh,02dh,04bh,04bh,025h,003h,02dh,087h,00fh,087h,069h,012h,04bh,0c3h,03ch,04bh,04bh,005h,096h	; 2940  .K...4K-KK%.-...i.K.<KK..
	defb 0f0h,0f0h,087h,096h,00fh,01eh,0c3h,0d2h,04bh,05ah,03ch,03ch,00fh,096h,086h,025h,04bh,04bh,00fh,0e1h,086h,003h,00fh,0c3h,0c3h	; 2959  ........KZ<<...%KK.......
	defb 0d2h,00ch,001h,0b4h,0d2h,03ch,069h,008h,000h,078h,0c3h,0d2h,087h,000h,000h,016h,0f0h,0a5h,00eh,000h,000h,001h,05ah,00fh,008h	; 2972  .....<i..x............Z..
	defb 000h,000h,001h,00fh,00fh,008h,000h,000h,012h,0f0h,0a5h,084h,000h,000h,007h,00fh,00fh,00eh,000h,000h,078h,0f0h,0e1h,0a5h,000h	; 298b  ....................x....

; ----------------------------------------------------------------------
; DATOS dib_29a4: Dibujo de 24 x 4 puntos (4 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x29a4..0x29be  (26 bytes)
DATA_dib_29a4:
	defb 004h,006h	; 29a4
	defb 008h,000h,000h,007h,086h,00ah	; 29a6
	defb 00ch,05ah,0a5h,0a5h,0c3h,0d2h	; 29ac
	defb 0a5h,0a5h,087h,087h,086h,00ah	; 29b2
	defb 00ch,05ah,008h,000h,000h,007h	; 29b8

; ----------------------------------------------------------------------
; DATOS dib_29be: Dibujo de 48 x 4 puntos (4 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x29be..0x29f0  (50 bytes)
DATA_dib_29be:
	defb 004h,00ch	; 29be
	defb 000h,000h,000h,008h,000h,000h,001h,084h,000h,000h,012h,04ah	; 29c0  ...........J
	defb 000h,000h,00fh,0a5h,000h,003h,087h,00eh,000h,02dh,04bh,000h	; 29cc  .........-K.
	defb 00bh,096h,00ch,000h,0a5h,04bh,000h,000h,096h,00ch,000h,000h	; 29d8  .....K......
	defb 04bh,000h,000h,000h,04ah,000h,000h,000h,004h,000h,000h,000h	; 29e4  K...J.......

; ----------------------------------------------------------------------
; DATOS dib_29f0: Dibujo de 48 x 4 puntos (4 filas de 12 bytes: mascara y
;   dibujo de 4 puntos)
;   0x29f0..0x2a22  (50 bytes)
DATA_dib_29f0:
	defb 004h,00ch	; 29f0
	defb 004h,000h,000h,000h,04ah,000h,000h,000h,04bh,000h,000h,000h	; 29f2  ....J...K...
	defb 096h,00ch,000h,000h,0a5h,04bh,000h,000h,00bh,096h,00eh,000h	; 29fe  .....K......
	defb 000h,02dh,069h,00ch,000h,003h,087h,086h,000h,000h,01eh,02dh	; 2a0a  .-i........-
	defb 000h,000h,012h,04bh,000h,000h,001h,04ah,000h,000h,000h,004h	; 2a16  ...K...J....

; ----------------------------------------------------------------------
; DATOS dib_2a22: Dibujo de 24 x 3 puntos (3 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a22..0x2a36  (20 bytes)
DATA_dib_2a22:
	defb 003h,006h	; 2a22
	defb 008h,000h,00ah,086h,009h,0a5h	; 2a24
	defb 0a5h,096h,0a5h,0a5h,096h,00fh	; 2a2a
	defb 086h,009h,0a5h,008h,000h,00ah	; 2a30

; ----------------------------------------------------------------------
; DATOS dib_2a36: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a36..0x2a56  (32 bytes)
DATA_dib_2a36:
	defb 003h,00ah	; 2a36
	defb 000h,000h,008h,000h,001h,084h,000h,012h,04ah,000h	; 2a38  ........J.
	defb 00fh,0a5h,00bh,087h,00eh,0a5h,04bh,000h,096h,00ch	; 2a42  ......K...
	defb 000h,04bh,000h,000h,04ah,000h,000h,004h,000h,000h	; 2a4c  .K..J.....

; ----------------------------------------------------------------------
; DATOS dib_2a56: Dibujo de 40 x 3 puntos (3 filas de 10 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a56..0x2a76  (32 bytes)
DATA_dib_2a56:
	defb 003h,00ah	; 2a56
	defb 004h,000h,000h,04ah,000h,000h,04bh,000h,000h,096h	; 2a58  ...J..K...
	defb 00eh,000h,0a5h,069h,00ch,00bh,087h,086h,000h,01eh	; 2a62  ...i......
	defb 02dh,000h,012h,04bh,000h,001h,04ah,000h,000h,004h	; 2a6c  -..K..J...

; ----------------------------------------------------------------------
; DATOS dib_2a76: Dibujo de 16 x 2 puntos (2 filas de 4 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a76..0x2a80  (10 bytes)
DATA_dib_2a76:
	defb 002h,004h	; 2a76
	defb 007h,00eh,05ah,0e1h	; 2a78
	defb 05ah,0e1h,007h,00eh	; 2a7c

; ----------------------------------------------------------------------
; DATOS dib_2a80: Dibujo de 24 x 2 puntos (2 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a80..0x2a8e  (14 bytes)
DATA_dib_2a80:
	defb 002h,006h	; 2a80
	defb 000h,004h,001h,04ah,016h,0e1h	; 2a82
	defb 069h,0c2h,025h,00ch,003h,000h	; 2a88

; ----------------------------------------------------------------------
; DATOS dib_2a8e: Dibujo de 24 x 2 puntos (2 filas de 6 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a8e..0x2a9c  (14 bytes)
DATA_dib_2a8e:
	defb 002h,006h	; 2a8e
	defb 003h,000h,034h,00ch,04bh,0c2h	; 2a90
	defb 016h,0e1h,001h,04ah,000h,004h	; 2a96

; ----------------------------------------------------------------------
; DATOS dib_2a9c: Dibujo de 132 x 6 puntos (6 filas de 33 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2a9c..0x2b64  (200 bytes)
DATA_dib_2a9c:
	defb 006h,021h	; 2a9c
	defb 000h,000h,000h,001h,00ch,000h,000h,000h,000h,003h,0c3h,000h,000h,000h,000h,00dh,078h,008h,000h,000h,00fh,0c2h,078h,008h,000h,001h,0d2h,02dh,0f0h,008h,000h,012h,02dh	; 2a9e  ................x.....x....-....-
	defb 003h,069h,008h,003h,00bh,007h,008h,025h,000h,025h,084h,078h,00ch,025h,000h,078h,085h,0f0h,086h,025h,000h,078h,087h,05ah,0c2h,025h,000h,03ch,01eh,02dh,0c3h,04bh,000h	; 2abf  .i.....%.%.x.%.x...%.x.Z.%.<.-.K.
	defb 016h,00bh,078h,0c3h,0c2h,000h,012h,01ah,0b4h,0d2h,086h,000h,016h,00bh,078h,05ah,00dh,008h,034h,01eh,0d2h,04bh,04bh,084h,016h,0e1h,078h,0c3h,0c3h,04ah,003h,087h,0f0h	; 2ae0  ..x...........xZ..4..KK...x..J...
	defb 069h,04bh,0a5h,001h,03ch,078h,03ch,05ah,0c3h,000h,025h,0f0h,0a5h,05ah,0c2h,000h,007h,0d2h,0c3h,02dh,084h,000h,016h,0b4h,086h,016h,00ch,000h,03ch,00fh,00ch,012h,084h	; 2b01  iK..<x<Z..%..Z.....-........<....
	defb 000h,069h,000h,000h,012h,084h,000h,069h,000h,000h,003h,00ch,003h,02dh,000h,000h,001h,008h,025h,0b4h,008h,000h,000h,000h,05ah,03ch,008h,000h,000h,000h,03ch,069h,000h	; 2b22  .i.....i.....-....%.....Z<....<i.
	defb 000h,000h,000h,016h,04ah,000h,000h,000h,000h,003h,086h,000h,000h,000h,000h,001h,0c2h,000h,000h,000h,000h,001h,04ah,000h,000h,000h,000h,000h,00eh,000h,000h,000h,000h	; 2b43  ....J.................J..........

; ----------------------------------------------------------------------
; DATOS dib_2b64: Dibujo de 132 x 6 puntos (6 filas de 33 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2b64..0x2c2c  (200 bytes)
DATA_dib_2b64:
	defb 006h,021h	; 2b64
	defb 000h,000h,000h,001h,00ch,000h,000h,000h,000h,003h,0c3h,000h,000h,000h,000h,001h,078h,008h,000h,007h,000h,001h,078h,008h,000h,069h,000h,001h,0f0h,008h,001h,086h,000h	; 2b66  ................x.....x..i.......
	defb 001h,069h,008h,003h,087h,00eh,000h,02dh,000h,012h,05ah,0c3h,000h,025h,000h,025h,03ch,0e1h,008h,025h,000h,025h,078h,0f0h,00ch,025h,000h,006h,069h,078h,086h,04bh,000h	; 2b87  .i.....-..Z..%.%<..%.%x..%..ix.K.
	defb 000h,05ah,0f0h,087h,0c2h,000h,000h,00fh,0f0h,0d2h,086h,008h,000h,025h,0e1h,0d2h,00dh,00ch,000h,012h,0b4h,04bh,04bh,086h,000h,003h,078h,0c3h,0c3h,04bh,000h,003h,0f0h	; 2ba8  .Z...........%.......KK...x..K...
	defb 069h,04bh,0a5h,000h,016h,0b4h,03ch,05ah,0c3h,000h,078h,078h,0a5h,05ah,0c2h,000h,069h,0d2h,0c3h,02dh,084h,001h,0c3h,0d2h,086h,016h,00ch,003h,0c3h,0c3h,00ch,012h,084h	; 2bc9  iK....<Z..xx.Z..i..-.............
	defb 016h,096h,084h,000h,012h,084h,03ch,0d2h,084h,000h,003h,00ch,078h,096h,086h,000h,001h,008h,04bh,009h,0e1h,008h,000h,000h,00ch,000h,03ch,00eh,000h,000h,000h,000h,003h	; 2bea  ......<.....x.....K.......<......
	defb 0c3h,000h,000h,000h,000h,012h,0c3h,000h,000h,000h,000h,034h,00eh,000h,000h,000h,000h,04bh,008h,000h,000h,000h,001h,0a5h,000h,000h,000h,000h,001h,00eh,000h,000h,000h	; 2c0b  ...........4.....K...............

; ----------------------------------------------------------------------
; DATOS dib_2c2c: Dibujo de 68 x 10 puntos (10 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2c2c..0x2cd8  (172 bytes)
DATA_dib_2c2c:
	defb 00ah,011h	; 2c2c
	defb 000h,002h,000h,001h,0f0h,009h,008h,000h,000h,000h,000h,025h,000h,005h,00fh,009h,084h	; 2c2e  ...........%.....
	defb 000h,000h,000h,000h,078h,009h,04bh,096h,085h,04ah,000h,000h,000h,001h,0c3h,096h,04bh	; 2c3f  ....x.K..J......K
	defb 0a5h,04bh,069h,000h,000h,000h,00eh,01eh,03ch,0a5h,0c3h,096h,03ch,00fh,008h,000h,0a5h	; 2c50  .Ki.....<...<....
	defb 00fh,03ch,0d2h,02dh,02dh,03ch,0a5h,084h,000h,0a5h,0a5h,096h,0e1h,0c3h,087h,03ch,0a5h	; 2c61  .<.--<.........<.
	defb 0c2h,000h,0a5h,02dh,096h,0d2h,03ch,078h,096h,02dh,069h,00ch,00fh,00fh,00fh,069h,0c3h	; 2c72  ...-..<x.-i....i.
	defb 00fh,00fh,05ah,0a5h,0c2h,00eh,001h,069h,03ch,096h,0f0h,0c3h,0a5h,0d2h,0a5h,000h,016h	; 2c83  ..Z....i<........
	defb 087h,03ch,03ch,0f0h,0e1h,078h,03ch,05ah,001h,069h,0c3h,078h,03ch,096h,0e1h,00fh,069h	; 2c94  .<<..x<Z.i.x<...i
	defb 0a5h,012h,0b4h,00eh,007h,05ah,05ah,087h,05ah,02dh,086h,025h,0d2h,008h,001h,087h,0a5h	; 2ca5  .....ZZ.Z-.%.....
	defb 00fh,0d2h,087h,008h,025h,04bh,000h,000h,01eh,00fh,01eh,0d2h,084h,000h,012h,084h,000h	; 2cb6  ....%K...........
	defb 000h,025h,007h,001h,05ah,008h,000h,001h,008h,000h,000h,006h,000h,000h,00fh,000h,000h	; 2cc7  .%..Z............

; ----------------------------------------------------------------------
; DATOS dib_2cd8: Dibujo de 52 x 12 puntos (12 filas de 13 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2cd8..0x2d76  (158 bytes)
DATA_dib_2cd8:
	defb 00ch,00dh	; 2cd8
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,008h,000h	; 2cda  .............
	defb 000h,000h,000h,00fh,008h,000h,000h,000h,006h,03ch,084h,000h,000h	; 2ce7  .........<...
	defb 000h,001h,0e1h,084h,000h,000h,000h,069h,078h,0c2h,000h,000h,000h	; 2cf4  .......ix....
	defb 012h,0d2h,008h,000h,000h,001h,0f0h,0f0h,0c2h,000h,000h,00fh,00fh	; 2d01  .............
	defb 00fh,00dh,000h,000h,001h,0d2h,069h,069h,00bh,00dh,0d2h,0b4h,069h	; 2d0e  ......ii....i
	defb 0d2h,008h,000h,003h,0a5h,0f0h,069h,0b4h,0d2h,0b4h,069h,0d2h,0b4h	; 2d1b  ......i...i..
	defb 084h,000h,025h,05ah,0d2h,0c3h,0b4h,0d2h,0f0h,0f0h,0f0h,0b4h,008h	; 2d28  ..%Z.........
	defb 000h,078h,0f0h,0e1h,0e1h,00bh,00fh,00fh,0a5h,087h,00bh,000h,000h	; 2d35  .x...........
	defb 078h,0f0h,0b4h,04bh,000h,012h,03ch,05ah,05ah,008h,000h,000h,01eh	; 2d42  x..K..<ZZ....
	defb 087h,0d2h,069h,000h,001h,0d2h,087h,069h,084h,000h,001h,0d2h,008h	; 2d4f  ..i....i.....
	defb 04bh,0c3h,000h,000h,01eh,0f0h,069h,0c2h,000h,001h,0a5h,002h,05ah	; 2d5c  K.....i.....Z
	defb 0c2h,000h,000h,001h,0f0h,0e1h,0c2h,000h,000h,069h,025h,0d2h,04ah	; 2d69  .........i%.J

; ----------------------------------------------------------------------
; DATOS dib_2d76: Dibujo de 104 x 7 puntos (7 filas de 26 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2d76..0x2e2e  (184 bytes)
DATA_dib_2d76:
	defb 007h,01ah	; 2d76
	defb 04ah,000h,000h,025h,012h,0b4h,086h,02dh,008h,000h,002h,001h,02dh,0c2h,096h,084h,000h,000h,000h,078h,00ch,0c3h,0c2h,000h,000h,000h	; 2d78  J..%...-....-......x......
	defb 05ah,084h,0e1h,069h,001h,00fh,001h,0e1h,008h,0f0h,00fh,00fh,078h,01eh,0b4h,008h,078h,096h,0e1h,0f0h,0b4h,0c3h,000h,078h,0f0h,0c3h	; 2d92  Z..i........x...x......x..
	defb 0f0h,0b4h,04ah,000h,03ch,05ah,0f0h,0f0h,0e1h,086h,00ch,087h,007h,0f0h,078h,0f0h,00dh,0c2h,03ch,03ch,00fh,096h,0d2h,01ah,0a5h,0c3h	; 2dac  ..J.<Z........x...<<......
	defb 078h,0d2h,078h,0f0h,00bh,0e1h,0e1h,078h,069h,0f0h,0a5h,070h,02dh,0f0h,02dh,0f0h,096h,0e1h,070h,04ah,078h,0f0h,0b4h,05ah,04ah,069h	; 2dc6  x.x....xi..p-.-...pJx..ZJi
	defb 084h,0f0h,069h,0d2h,0e1h,094h,096h,008h,0e1h,0b4h,0a5h,087h,03ch,0a5h,000h,05ah,05ah,05ah,01eh,03ch,04ah,000h,0a5h,087h,0a5h,078h	; 2de0  ..i.........<..ZZZ.<J....x
	defb 0c3h,084h,000h,04bh,02dh,00fh,0b4h,05ah,008h,000h,00fh,0d2h,0f0h,0d2h,0a5h,084h,000h,05ah,0e1h,0a5h,0d2h,05ah,008h,000h,0a5h,0c3h	; 2dfa  ...K-..Z.........Z...Z....
	defb 05ah,087h,0a5h,000h,000h,00fh,00fh,00fh,00fh,04ah,000h,000h,078h,0f0h,0f0h,0f0h,084h,000h,000h,007h,00fh,00fh,00fh,008h,000h,000h	; 2e14  Z........J..x.............

; ----------------------------------------------------------------------
; DATOS dib_2e2e: Dibujo de 140 x 3 puntos (3 filas de 35 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2e2e..0x2e99  (107 bytes)
DATA_dib_2e2e:
	defb 003h,023h	; 2e2e
	defb 000h,01eh,0c3h,000h,025h,03ch,000h,012h,096h,000h,001h,01ah,000h,006h,001h,000h,069h,009h,000h,01eh,086h,001h,087h,0e1h,012h,0f0h,03ch,012h,0f0h,0c3h,001h,0f0h,0f0h,012h,096h	; 2e30  ....%<..........i.........<........
	defb 0f0h,012h,0c3h,0e1h,012h,0c3h,069h,012h,0a5h,00fh,012h,0c3h,087h,012h,0a5h,087h,012h,0c3h,085h,001h,0e1h,085h,001h,0d2h,008h,001h,0d2h,009h,000h,05ah,01ah,000h,05ah,009h,000h	; 2e53  ......i......................Z..Z..
	defb 069h,084h,001h,0f0h,04ah,012h,0e1h,02dh,034h,087h,0c2h,034h,00fh,069h,04bh,05ah,00eh,069h,0d2h,008h,069h,069h,008h,04ah,03ch,084h,0e1h,096h,008h,069h,085h,000h,006h,008h,000h	; 2e76  i...J..-4..4.iKZ.i..ii.J<....i.....

; ----------------------------------------------------------------------
; DATOS dib_2e99: Dibujo de 32 x 2 puntos (2 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2e99..0x2eab  (18 bytes)
DATA_dib_2e99:
	defb 002h,008h	; 2e99
	defb 034h,0c2h,012h,084h,001h,00ch,001h,04ah	; 2e9b  4......J
	defb 016h,00ch,04bh,004h,005h,04ah,012h,00ch	; 2ea3  ..K..J..

; ----------------------------------------------------------------------
; DATOS dib_2eab: Dibujo de 32 x 2 puntos (2 filas de 8 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2eab..0x2ebd  (18 bytes)
DATA_dib_2eab:
	defb 002h,008h	; 2eab
	defb 034h,0c2h,012h,084h,001h,008h,001h,000h	; 2ead  4.......
	defb 012h,00ch,025h,04ah,012h,00ch,001h,000h	; 2eb5  ..%J....

; ----------------------------------------------------------------------
; DATOS dib_2ebd: Dibujo de 72 x 3 puntos (3 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2ebd..0x2ef5  (56 bytes)
DATA_dib_2ebd:
	defb 003h,012h	; 2ebd
	defb 000h,000h,00ch,000h,001h,0c2h,000h,012h,02dh,000h,012h,02dh,001h,02dh,012h,012h,04ah,003h	; 2ebf  ........-..-.-..J.
	defb 034h,0a5h,02dh,078h,04bh,0a5h,078h,0a5h,0a5h,078h,0c3h,02dh,078h,04bh,087h,034h,0a5h,02dh	; 2ed1  4.-xK.x..x.-xK.4.-
	defb 012h,04ah,003h,001h,02dh,012h,000h,00eh,02dh,000h,04bh,086h,000h,025h,00ch,000h,001h,000h	; 2ee3  .J..-...-.K..%....

; ----------------------------------------------------------------------
; DATOS dib_2ef5: Dibujo de 72 x 3 puntos (3 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2ef5..0x2f2d  (56 bytes)
DATA_dib_2ef5:
	defb 003h,012h	; 2ef5
	defb 000h,000h,00ch,000h,001h,0c2h,000h,012h,02dh,000h,012h,02dh,000h,025h,012h,001h,04ah,003h	; 2ef7  ........-..-.%..J.
	defb 012h,00fh,02dh,025h,005h,0a5h,025h,00bh,0a5h,025h,00dh,02dh,025h,005h,087h,012h,00fh,02dh	; 2f09  ..-%..%..%.-%....-
	defb 001h,04ah,003h,000h,025h,012h,000h,00eh,02dh,000h,04bh,086h,000h,025h,00ch,000h,001h,000h	; 2f1b  .J..%...-.K..%....

; ----------------------------------------------------------------------
; DATOS dib_2f2d: Dibujo de 88 x 6 puntos (6 filas de 22 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2f2d..0x2fb3  (134 bytes)
DATA_dib_2f2d:
	defb 006h,016h	; 2f2d
	defb 000h,000h,007h,00eh,000h,000h,000h,001h,078h,0e1h,008h,000h,000h,016h,087h,01eh,086h,000h,000h,069h,008h,001h	; 2f2f  ........x..........i..
	defb 069h,000h,001h,086h,000h,000h,016h,008h,012h,008h,000h,000h,001h,084h,025h,000h,000h,000h,000h,04ah,025h,002h	; 2f45  i.............%....J%.
	defb 002h,000h,000h,04ah,04ah,025h,025h,008h,000h,02dh,04ah,00ah,003h,084h,005h,0a5h,04bh,085h,012h,008h,04ah,02dh	; 2f5b  ...JJ%%..-J.....K...J-
	defb 04bh,01ah,01ah,084h,00dh,0a5h,05ah,085h,034h,009h,096h,0a5h,04bh,0d2h,069h,096h,069h,02dh,025h,0f0h,0c3h,069h	; 2f71  K.....Z.4...K.i.i-%..i
	defb 069h,04ah,025h,0d2h,0e1h,0f0h,0b4h,04ah,012h,03ch,0f0h,0d2h,0c3h,084h,003h,0c3h,078h,0f0h,03ch,00ch,012h,078h	; 2f87  iJ%....J.<......x.<..x
	defb 00fh,00fh,0e1h,084h,003h,01eh,0f0h,0f0h,087h,00ch,012h,085h,078h,0e1h,01ah,084h,003h,00ch,007h,00eh,003h,00ch	; 2f9d  ............x.........

; ----------------------------------------------------------------------
; DATOS dib_2fb3: Dibujo de 128 x 2 puntos (2 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2fb3..0x2ff5  (66 bytes)
DATA_dib_2fb3:
	defb 002h,020h	; 2fb3
	defb 012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch	; 2fb5  ................................
	defb 012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch	; 2fd5  ................................

; ----------------------------------------------------------------------
; DATOS dib_2ff5: Dibujo de 20 x 6 puntos (6 filas de 5 bytes: mascara y
;   dibujo de 4 puntos)
;   0x2ff5..0x3015  (32 bytes)
DATA_dib_2ff5:
	defb 006h,005h	; 2ff5
	defb 012h,05ah,0c3h,03ch,0f0h	; 2ff7
	defb 084h,007h,00fh,00fh,087h	; 2ffc
	defb 00fh,00eh,05ah,078h,096h	; 3001
	defb 0d2h,0f0h,0e1h,00fh,00fh	; 3006
	defb 00fh,087h,00fh,00fh,05ah	; 300b
	defb 078h,0c3h,03ch,0f0h,0e1h	; 3010

; ----------------------------------------------------------------------
; DATOS dib_3015: Dibujo de 56 x 4 puntos (4 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3015..0x304f  (58 bytes)
DATA_dib_3015:
	defb 004h,00eh	; 3015
	defb 000h,03ch,04bh,000h,001h,0d2h,0d2h,008h,003h,078h,00fh,084h,034h,00fh	; 3017  .<K......x..4.
	defb 0f0h,04ah,04bh,0b4h,01eh,086h,05ah,05ah,096h,0a5h,025h,0d2h,03ch,04ah	; 3025  .JK...ZZ..%.<J
	defb 012h,0e1h,069h,0e1h,012h,0b4h,096h,04ah,003h,01eh,069h,069h,025h,04bh	; 3033  ..i....J..ii%K
	defb 0c3h,0a5h,078h,0b4h,02dh,00ah,05ah,0e1h,0f0h,008h,025h,0d2h,0d2h,008h	; 3041  ..x.-.Z...%...

; ----------------------------------------------------------------------
; DATOS dib_304f: Dibujo de 56 x 4 puntos (4 filas de 14 bytes: mascara y
;   dibujo de 4 puntos)
;   0x304f..0x3089  (58 bytes)
DATA_dib_304f:
	defb 004h,00eh	; 304f
	defb 000h,00fh,00ch,000h,001h,0f0h,0c2h,000h,012h,03ch,0a5h,000h,012h,0e1h	; 3051  .........<....
	defb 078h,008h,003h,087h,0b4h,008h,034h,0a5h,096h,008h,078h,0d2h,02dh,084h	; 305f  x.....4...x.-.
	defb 069h,069h,086h,008h,007h,0f0h,04ah,000h,012h,03ch,04ah,000h,034h,0a5h	; 306d  ii....J..<J.4.
	defb 0c2h,000h,012h,0d2h,02dh,000h,001h,02dh,0f0h,008h,000h,016h,0d2h,008h	; 307b  ....-..-......

; ----------------------------------------------------------------------
; DATOS dib_3089: Dibujo de 72 x 4 puntos (4 filas de 18 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3089..0x30d3  (74 bytes)
DATA_dib_3089:
	defb 004h,012h	; 3089
	defb 000h,03ch,0d2h,084h,001h,096h,0b4h,084h,001h,0b4h,096h,0c2h,001h,0a5h,05ah,084h,012h,078h	; 308b  .<............Z..x
	defb 0c3h,008h,012h,03ch,0e1h,000h,012h,078h,0e1h,000h,012h,078h,0c3h,000h,034h,03ch,01eh,008h	; 309d  ...<...x...x..4<..
	defb 012h,078h,0f0h,008h,034h,078h,0f0h,008h,012h,0b4h,0f0h,008h,025h,096h,0a5h,000h,012h,0b4h	; 30af  .x..4x......%.....
	defb 0c3h,000h,016h,0d2h,0f0h,008h,069h,0d2h,087h,084h,016h,05ah,078h,04ah,070h,087h,0f0h,084h	; 30c1  ......i....ZxJp...

; ----------------------------------------------------------------------
; DATOS dib_30d3: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x30d3..0x3195  (194 bytes)
DATA_dib_30d3:
	defb 006h,020h	; 30d3
	defb 000h,04ah,008h,03ch,04bh,000h,000h,04bh,085h,0d2h,0d2h,008h,001h,05ah,00bh,078h,00fh,084h,012h,069h,034h,00fh,0f0h,04ah,025h,02dh,04bh,0b4h,01eh,086h,034h,0c2h	; 30d5  .J.<K..K.....Z.x...i4..J%-K...4.
	defb 05ah,04bh,01eh,0a5h,012h,084h,025h,0c3h,03ch,04ah,001h,02ch,012h,0e1h,069h,0e1h,001h,0e0h,012h,0b4h,096h,04ah,000h,069h,003h,01eh,069h,069h,000h,03ch,02dh,04bh	; 30f5  ZK....%.<J.,..i......J.i..ii.<-K
	defb 0c3h,0a5h,000h,078h,078h,0b4h,02dh,00ah,000h,034h,05ah,0e1h,0f0h,008h,000h,003h,0a5h,0d2h,0d2h,008h,000h,000h,01eh,03ch,0d2h,084h,000h,000h,003h,096h,0b4h,084h	; 3115  ...xx.-..4Z............<........
	defb 000h,000h,001h,0b4h,096h,0c2h,000h,000h,001h,0a5h,05ah,084h,000h,000h,012h,078h,0c3h,008h,000h,000h,012h,03ch,0e1h,000h,000h,000h,012h,078h,0c3h,000h,000h,000h	; 3135  ..........Z....x.....<.....x....
	defb 012h,078h,096h,008h,000h,000h,034h,03ch,078h,008h,000h,000h,012h,078h,0f0h,008h,000h,000h,034h,078h,069h,008h,000h,000h,012h,0b4h,087h,000h,000h,000h,025h,096h	; 3155  .x....4<x....x....4xi.........%.
	defb 078h,008h,000h,000h,012h,0b4h,087h,084h,000h,000h,016h,0d2h,078h,04ah,000h,000h,069h,0d2h,078h,084h,000h,000h,016h,04bh,0d2h,008h,000h,000h,078h,086h,069h,000h	; 3175  x...........xJ..i.x....K....x.i.

; ----------------------------------------------------------------------
; DATOS dib_3195: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3195..0x3257  (194 bytes)
DATA_dib_3195:
	defb 006h,020h	; 3195
	defb 005h,084h,000h,03ch,04bh,000h,04bh,084h,001h,0d2h,0d2h,008h,025h,086h,003h,078h,00fh,084h,012h,0e1h,034h,00fh,0f0h,04ah,034h,02dh,04bh,0b4h,01eh,086h,025h,0c2h	; 3197  ...<K.K.....%..x....4..J4-K...%.
	defb 05ah,05ah,096h,0a5h,003h,084h,025h,0d2h,03ch,04ah,001h,04ah,012h,0e1h,069h,0e1h,012h,0c2h,012h,0b4h,096h,04ah,001h,0e1h,003h,01eh,069h,069h,001h,0a5h,02dh,04bh	; 31b7  ZZ....%.<J.J..i......J....ii..-K
	defb 0c3h,0a5h,000h,078h,078h,0b4h,02dh,00ah,000h,034h,05ah,0e1h,0f0h,008h,000h,003h,0a5h,0d2h,0d2h,008h,000h,000h,01eh,03ch,0d2h,084h,000h,000h,003h,096h,0b4h,084h	; 31d7  ...xx.-..4Z............<........
	defb 000h,000h,001h,0b4h,096h,0c2h,000h,000h,001h,0a5h,05ah,084h,000h,000h,012h,078h,0c3h,008h,000h,000h,012h,03ch,0e1h,000h,000h,000h,012h,078h,0e1h,000h,000h,000h	; 31f7  ..........Z....x.....<.....x....
	defb 012h,078h,0c3h,000h,000h,000h,034h,03ch,01eh,008h,000h,000h,012h,078h,0f0h,008h,000h,000h,034h,078h,0f0h,008h,000h,000h,012h,0b4h,0f0h,008h,000h,000h,025h,096h	; 3217  .x....4<.....x....4x..........%.
	defb 0a5h,000h,000h,000h,012h,0b4h,0c3h,000h,000h,000h,016h,0d2h,0f0h,008h,000h,000h,069h,0d2h,087h,084h,000h,000h,016h,05ah,078h,04ah,000h,000h,078h,087h,0f0h,084h	; 3237  ................i......ZxJ..x...

; ----------------------------------------------------------------------
; DATOS dib_3257: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3257..0x3319  (194 bytes)
DATA_dib_3257:
	defb 006h,020h	; 3257
	defb 000h,000h,000h,00fh,00ch,000h,000h,000h,001h,0f0h,0c2h,000h,000h,000h,012h,03ch,0a5h,000h,000h,000h,012h,0e1h,078h,008h,000h,000h,003h,087h,0b4h,008h,000h,000h	; 3259  ...............<......x.........
	defb 034h,0a5h,096h,008h,000h,000h,078h,0d2h,02dh,084h,000h,004h,069h,069h,086h,008h,000h,04ah,007h,096h,04ah,000h,001h,084h,012h,01eh,04ah,000h,003h,084h,034h,0a5h	; 3279  4.....x.-...ii...J..J.....J...4.
	defb 0c2h,000h,025h,084h,012h,0d2h,02dh,000h,069h,0c2h,001h,02dh,0f0h,008h,04bh,0c2h,001h,01eh,0d2h,008h,034h,02dh,012h,03ch,0d2h,084h,003h,04bh,02dh,096h,0b4h,084h	; 3299  ..%...-.i..-..K.....4-.<...K-...
	defb 000h,03ch,069h,0b4h,096h,0c2h,000h,016h,0c3h,0a5h,05ah,084h,000h,001h,01eh,078h,0c3h,008h,000h,000h,012h,03ch,0e1h,000h,000h,000h,012h,078h,0e1h,000h,000h,000h	; 32b9  .<i.......Z....x.....<.....x....
	defb 012h,078h,0c3h,000h,000h,000h,034h,03ch,01eh,008h,000h,000h,012h,078h,0f0h,008h,000h,000h,003h,078h,0f0h,008h,000h,000h,025h,03ch,0f0h,008h,000h,000h,05ah,096h	; 32d9  .x....4<.....x.....x....%<....Z.
	defb 0a5h,000h,000h,000h,025h,0b4h,0c3h,000h,000h,000h,078h,05ah,0f0h,008h,000h,000h,078h,096h,087h,084h,000h,000h,025h,05ah,078h,04ah,000h,000h,012h,085h,0f0h,084h	; 32f9  ....%.....xZ....x.....%ZxJ......

; ----------------------------------------------------------------------
; DATOS dib_3319: Dibujo de 128 x 6 puntos (6 filas de 32 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3319..0x33db  (194 bytes)
DATA_dib_3319:
	defb 006h,020h	; 3319
	defb 000h,000h,000h,00fh,00ch,000h,000h,000h,001h,0f0h,0c2h,000h,000h,000h,012h,03ch,0a5h,000h,000h,000h,012h,0e1h,078h,008h,000h,000h,003h,087h,0b4h,008h,000h,000h	; 331b  ...............<......x.........
	defb 034h,0a5h,096h,008h,000h,000h,078h,0d2h,02dh,084h,000h,000h,069h,069h,086h,008h,000h,000h,007h,0b4h,04ah,000h,002h,000h,012h,01eh,04ah,000h,025h,000h,034h,0a5h	; 333b  4.....x.-...ii......J.....J.%.4.
	defb 0c2h,000h,025h,000h,012h,0d2h,02dh,000h,016h,008h,001h,02dh,0f0h,008h,04bh,084h,000h,01eh,0d2h,008h,0c3h,0c2h,001h,03ch,0d2h,084h,069h,0c2h,007h,096h,0b4h,084h	; 335b  ..%...-....-..K........<..i.....
	defb 034h,02dh,069h,0b4h,096h,0c2h,003h,078h,0c3h,0a5h,05ah,084h,000h,02dh,096h,078h,0c3h,008h,000h,003h,01ah,03ch,0e1h,000h,000h,000h,012h,078h,0e1h,000h,000h,000h	; 337b  4-i....x..Z..-.x.....<.....x....
	defb 012h,078h,0c3h,000h,000h,000h,034h,03ch,01eh,008h,000h,000h,012h,078h,0f0h,008h,000h,000h,034h,078h,0f0h,008h,000h,000h,012h,0b4h,0f0h,008h,000h,000h,025h,096h	; 339b  .x....4<.....x....4x..........%.
	defb 0a5h,000h,000h,000h,012h,0b4h,0c3h,000h,000h,000h,016h,0d2h,0f0h,008h,000h,000h,069h,0d2h,087h,084h,000h,000h,016h,05ah,078h,04ah,000h,000h,070h,087h,0f0h,084h	; 33bb  ................i......ZxJ..p...

; ----------------------------------------------------------------------
; DATOS dib_33db: Dibujo de 68 x 8 puntos (8 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x33db..0x3465  (138 bytes)
DATA_dib_33db:
	defb 008h,011h	; 33db
	defb 078h,0f0h,092h,0e0h,078h,092h,0f0h,0f0h,078h,0f0h,081h,0c0h,034h,001h,0f0h,0f0h,04bh	; 33dd  x...x...x...4...K
	defb 0c3h,081h,0c0h,034h,001h,0c3h,03ch,009h,0c0h,009h,0c0h,034h,001h,0c0h,012h,001h,0c0h	; 33ee  ...4..<....4.....
	defb 001h,0c0h,034h,001h,0c0h,080h,001h,0c0h,001h,0f0h,0b4h,001h,0f0h,080h,001h,0c0h,001h	; 33ff  ..4..............
	defb 0f0h,0b4h,001h,0f0h,080h,001h,0c0h,001h,0c3h,03ch,001h,0c3h,080h,001h,0c0h,001h,0c0h	; 3410  .........<.......
	defb 034h,001h,0c0h,008h,001h,0c0h,001h,0c0h,034h,001h,0c0h,000h,001h,0c0h,001h,0c0h,034h	; 3421  4.......4.......4
	defb 001h,0c0h,000h,001h,0c0h,001h,0c0h,034h,001h,0c0h,000h,001h,0c0h,001h,0c0h,034h,001h	; 3432  .......4.......4.
	defb 0c0h,000h,001h,0c0h,001h,0c0h,034h,001h,0c0h,010h,001h,0c0h,001h,0c0h,034h,001h,0c0h	; 3443  ......4.......4..
	defb 030h,001h,0c0h,001h,0c0h,034h,001h,0f0h,0f0h,012h,0e0h,012h,0e0h,078h,092h,0f0h,0f0h	; 3454  0....4.......x...

; ----------------------------------------------------------------------
; DATOS dib_3465: Dibujo de 68 x 8 puntos (8 filas de 17 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3465..0x34ef  (138 bytes)
DATA_dib_3465:
	defb 008h,011h	; 3465
	defb 078h,0f0h,092h,0e0h,078h,092h,0f0h,000h,034h,0f0h,081h,0c0h,034h,001h,0f0h,0c0h,034h	; 3467  x...x...4...4...4
	defb 01eh,081h,0e0h,034h,001h,0c3h,0e0h,034h,001h,081h,0f0h,034h,001h,0c0h,078h,034h,020h	; 3478  ...4...4...4..x4 
	defb 009h,0f0h,0b4h,001h,0c0h,034h,034h,0e0h,001h,0d2h,0b4h,001h,0c0h,034h,034h,0e0h,001h	; 3489  .....44......44..
	defb 0c1h,0b4h,001h,0c0h,034h,034h,02ch,001h,0c0h,03ch,001h,0c0h,034h,034h,002h,001h,0c0h	; 349a  ....44,..<..44...
	defb 034h,001h,0c0h,034h,034h,000h,001h,0c0h,034h,001h,0c0h,034h,034h,000h,001h,0c0h,034h	; 34ab  4..44...4..44...4
	defb 001h,0c0h,034h,034h,000h,001h,0c0h,034h,001h,0c0h,034h,034h,000h,001h,0c0h,034h,001h	; 34bc  ..44...4..44...4.
	defb 0c0h,034h,034h,000h,081h,0c0h,034h,001h,0c0h,078h,034h,010h,081h,0c0h,034h,001h,0c3h	; 34cd  .44...4..x4...4..
	defb 0e0h,034h,0f0h,081h,0c0h,034h,001h,0f0h,0c0h,078h,0f0h,092h,0e0h,078h,092h,0f0h,000h	; 34de  .4...4...x...x...

; ----------------------------------------------------------------------
; DATOS dib_34ef: Dibujo de 12 x 15 puntos (15 filas de 3 bytes: mascara y
;   dibujo de 4 puntos)
;   0x34ef..0x351e  (47 bytes)
DATA_dib_34ef:
	defb 00fh,003h	; 34ef
	defb 050h,060h,0d0h	; 34f1
	defb 0a0h,050h,060h	; 34f4
	defb 040h,000h,000h	; 34f7
	defb 000h,000h,010h	; 34fa
	defb 0b0h,060h,090h	; 34fd
	defb 0c0h,060h,090h	; 3500
	defb 0a0h,070h,050h	; 3503
	defb 040h,090h,020h	; 3506
	defb 040h,090h,010h	; 3509
	defb 030h,060h,0d0h	; 350c
	defb 0d0h,060h,0d0h	; 350f
	defb 030h,050h,060h	; 3512
	defb 040h,000h,000h	; 3515
	defb 000h,000h,010h	; 3518
	defb 030h,040h,0d0h	; 351b

; ----------------------------------------------------------------------
; DATOS dib_351e: Dibujo de 12 x 12 puntos (12 filas de 3 bytes: mascara y
;   dibujo de 4 puntos)
;   0x351e..0x3544  (38 bytes)
DATA_dib_351e:
	defb 00ch,003h	; 351e
	defb 0c0h,0d0h,0d0h	; 3520
	defb 090h,030h,040h	; 3523
	defb 000h,000h,000h	; 3526
	defb 090h,0a0h,060h	; 3529
	defb 060h,0d0h,050h	; 352c
	defb 050h,0a0h,040h	; 352f
	defb 090h,020h,040h	; 3532
	defb 0d0h,0b0h,060h	; 3535
	defb 040h,080h,0c0h	; 3538
	defb 090h,0a0h,080h	; 353b
	defb 000h,000h,000h	; 353e
	defb 0c0h,0d0h,050h	; 3541

; ----------------------------------------------------------------------
; DATOS dib_3544: Dibujo de 12 x 8 puntos (8 filas de 3 bytes: mascara y
;   dibujo de 4 puntos)
;   0x3544..0x355e  (26 bytes)
DATA_dib_3544:
	defb 008h,003h	; 3544
	defb 090h,090h,060h	; 3546
	defb 000h,000h,030h	; 3549
	defb 040h,0d0h,0d0h	; 354c
	defb 030h,060h,040h	; 354f
	defb 090h,030h,060h	; 3552
	defb 0d0h,0d0h,090h	; 3555
	defb 040h,000h,000h	; 3558
	defb 010h,040h,090h	; 355b

; ----------------------------------------------------------------------
; DATOS dib_355e: Dibujo de 60 x 8 puntos (8 filas de 15 bytes: mascara y
;   dibujo de 4 puntos)
;   0x355e..0x35d8  (122 bytes)
DATA_dib_355e:
	defb 008h,00fh	; 355e
	defb 000h,000h,004h,000h,000h,000h,000h,000h,000h,001h,04ah,000h,000h,000h,000h	; 3560  ..........J....
	defb 000h,000h,012h,0a5h,000h,000h,006h,000h,000h,000h,034h,00ah,000h,000h,069h	; 356f  ..........4...i
	defb 00ch,000h,001h,01eh,008h,000h,001h,0c3h,0c2h,000h,012h,0e1h,009h,008h,001h	; 357e  ...............
	defb 0b4h,0c2h,000h,034h,0d2h,096h,084h,012h,078h,0e1h,000h,078h,0b4h,00fh,04bh	; 358d  ...4....x..x..K
	defb 025h,0f0h,0c3h,000h,078h,0c3h,0f0h,078h,01eh,0e1h,0a5h,000h,078h,05ah,0e1h	; 359c  %...x..x....xZ.
	defb 087h,069h,0c3h,01eh,008h,05ah,096h,0d2h,0d2h,00fh,00fh,0e1h,008h,025h,096h	; 35ab  .i...Z.......%.
	defb 0d2h,0b4h,0a5h,0b4h,096h,00eh,012h,04bh,0e1h,03ch,069h,0d2h,00fh,0e1h,001h	; 35ba  .......K.<i....
	defb 01eh,00fh,0c3h,086h,00dh,05ah,0e1h,000h,003h,009h,00eh,008h,000h,00fh,00fh	; 35c9  .....Z.........

; ======================================================================
; CODIGO 0x35d8..0x436f  (3479 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA AEROMOTO =====
; ----------------------------------------------------------------------
aeromoto_teclas:		; Arranque de la aeromoto (tipo 0): con algo pulsado elige movimiento de la lista 0x7029 (sin A ni disparo); sin nada, frena
	res 3,(ix+001h)		;35d8   ; deja de estar en una secuencia
	ld a,(09fd6h)		;35dc   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	or a			;35df   ; nada pulsado: frena
	jp z,aeromoto_frena		;35e0   ; aeromoto_frena: Sin teclas: frena y vuelve a la recta (0x7041)
	res 4,a		;35e3
	res 1,a		;35e5   ; sin disparo ni bombas: solo la direccion
	ld iy,07029h		;35e7
	jp busca_en_lista		;35eb   ; busca_en_lista: Busca A en la lista IY (clave, direccion; 0xFF acaba) y salta a su rut
busca_en_lista:		; Busca A en la lista IY (clave, direccion; 0xFF acaba) y salta a su rutina
	ld e,a			;35ee
L_35EF:
	ld a,(iy+000h)		;35ef
	cp 0ffh		;35f2
	ret z			;35f4
	cp e			;35f5   ; encontrada
	jr z,L_3600		;35f6
	inc iy		;35f8   ; 3 bytes por entrada
	inc iy		;35fa
	inc iy		;35fc
	jr L_35EF		;35fe
L_3600:
	ld l,(iy+001h)		;3600
	ld h,(iy+002h)		;3603
	jp (hl)			;3606
aeromoto_derecha:		; Derecha: misiles, bombas y acelera hacia la derecha (dy +1)
	call misiles		;3607   ; misiles si se pulsa disparo
	call bombas		;360a   ; bombas si se pulsa A
	ld b,001h		;360d
acelera_derecha:		; dx +1; parada, empieza a girar hacia la derecha (0xA00F = 15)
	ld c,001h		;360f
	ld a,(ix+007h)		;3611   ; ficha +0x07 dx
	or a			;3614
	jr nz,gira_derecha		;3615
	ld a,00fh		;3617   ; estaba parada: el giro
	ld (0a00fh),a		;3619
	res 2,(ix+001h)		;361c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jp aeromoto_mueve		;3620   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
gira_derecha:		; Iba hacia la izquierda: gira (0xA00F = -15)
	bit 7,a		;3623
	jp z,aeromoto_mueve		;3625   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
	ld a,0f1h		;3628
	ld (0a00fh),a		;362a
	jp aeromoto_mueve		;362d   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
aeromoto_izquierda:		; Izquierda: misiles, bombas y acelera hacia la izquierda
	call misiles		;3630   ; misiles: Al pulsar disparo (no si ya estaba pulsado): un misil (0x70A8 o 0x70AE
	call bombas		;3633   ; bombas: Al pulsar A: una bomba (0x70B9 o 0x70BF) en las 2 fichas de 0xA4A5, co
	ld b,001h		;3636
acelera_izquierda:		; dx -1; parada, empieza a girar hacia la izquierda
	ld c,0ffh		;3638
	ld a,(ix+007h)		;363a   ; ficha +0x07 dx
	or a			;363d
	jr nz,gira_izquierda		;363e
	ld a,00fh		;3640
	ld (0a00fh),a		;3642
	set 2,(ix+001h)		;3645   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jp aeromoto_mueve		;3649   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
gira_izquierda:		; Iba hacia la derecha: gira
	bit 7,a		;364c
	jp nz,aeromoto_mueve		;364e   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
	ld a,0f1h		;3651
	ld (0a00fh),a		;3653
	jp aeromoto_mueve		;3656   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
aeromoto_arriba:		; Arriba: misiles, bombas y sube (dy -1)
	call misiles		;3659   ; misiles: Al pulsar disparo (no si ya estaba pulsado): un misil (0x70A8 o 0x70AE
	call bombas		;365c   ; bombas: Al pulsar A: una bomba (0x70B9 o 0x70BF) en las 2 fichas de 0xA4A5, co
	call sentido		;365f   ; sentido: C = el sentido del movimiento: 0 parada, 1 o -1
	ld b,0ffh		;3662
	jp aeromoto_mueve		;3664   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
aeromoto_arriba_der:		; Arriba y derecha
	call misiles		;3667   ; misiles: Al pulsar disparo (no si ya estaba pulsado): un misil (0x70A8 o 0x70AE
	call bombas		;366a   ; bombas: Al pulsar A: una bomba (0x70B9 o 0x70BF) en las 2 fichas de 0xA4A5, co
	ld b,0ffh		;366d
	jp acelera_derecha		;366f   ; acelera_derecha: dx +1; parada, empieza a girar hacia la derecha (0xA00F = 15)
aeromoto_arriba_izq:		; Arriba e izquierda
	call misiles		;3672   ; misiles: Al pulsar disparo (no si ya estaba pulsado): un misil (0x70A8 o 0x70AE
	call bombas		;3675   ; bombas: Al pulsar A: una bomba (0x70B9 o 0x70BF) en las 2 fichas de 0xA4A5, co
	ld b,0ffh		;3678
	jp acelera_izquierda		;367a   ; acelera_izquierda: dx -1; parada, empieza a girar hacia la izquierda
aeromoto_mueve:		; Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 girando), dx de -3 a 3, dy de -4 a 4, choques
	ld a,(ix+004h)		;367d   ; con impulso: frena
	or a			;3680
	call nz,sentido		;3681   ; sentido: C = el sentido del movimiento: 0 parada, 1 o -1
	ld a,(0a00fh)		;3684   ; girando?
	or a			;3687
	jr nz,girando_izq		;3688
	ld iy,0703ch		;368a   ; recta
	jp aeromoto_dxdy		;368e   ; aeromoto_dxdy: Anima y ajusta la velocidad: dx + C entre -3 y 3, dy + B entre -4 y 4
girando_izq:		; Gira hacia un lado (0xA00F sube hasta 0)
	bit 7,a		;3691
	jr z,girando_der		;3693
	ld iy,0704bh		;3695
	inc a			;3699
	ld (0a00fh),a		;369a
	jp aeromoto_dxdy		;369d   ; aeromoto_dxdy: Anima y ajusta la velocidad: dx + C entre -3 y 3, dy + B entre -4 y 4
girando_der:		; Gira hacia el otro (0xA00F baja hasta 0)
	ld iy,07046h		;36a0
	dec a			;36a4
	ld (0a00fh),a		;36a5
	jp aeromoto_dxdy		;36a8   ; aeromoto_dxdy: Anima y ajusta la velocidad: dx + C entre -3 y 3, dy + B entre -4 y 4
aeromoto_dxdy:		; Anima y ajusta la velocidad: dx + C entre -3 y 3, dy + B entre -4 y 4
	push bc			;36ab   ; el dibujo
	call anima_lado		;36ac   ; anima_lado: Anima con la animacion del lado al que mira
	pop bc			;36af
	jp nc,aeromoto_dy		;36b0   ; aeromoto_dy: La brujula y dy + B entre -4 y 4
	ld a,(ix+007h)		;36b3   ; dx + C
	add a,c			;36b6
	bit 7,a		;36b7
	jr z,tope_dx		;36b9
	cp 0fch		;36bb   ; como mucho -3
	jr nz,pon_dx		;36bd
	ld a,0fdh		;36bf
	jr pon_dx		;36c1
tope_dx:		; dx no pasa de 3
	cp 004h		;36c3   ; como mucho 3
	jr nz,pon_dx		;36c5
	ld a,003h		;36c7
pon_dx:		; Guarda dx
	ld (ix+007h),a		;36c9   ; ficha +0x07 dx
aeromoto_dy:		; La brujula y dy + B entre -4 y 4
	push bc			;36cc
	call brujula_giro		;36cd   ; la brujula del marcador
	pop bc			;36d0
	ld a,(ix+008h)		;36d1   ; ficha +0x08 dy
	add a,b			;36d4   ; dy + B
	bit 7,a		;36d5
	jr z,tope_dy		;36d7
	cp 0fbh		;36d9
	jr nz,pon_dy		;36db
	ld a,0fch		;36dd
	jr pon_dy		;36df
tope_dy:		; dy no pasa de 4
	cp 005h		;36e1
	jr nz,pon_dy		;36e3
	ld a,004h		;36e5
pon_dy:		; Guarda dy, mueve y mira los choques (y si se estrella)
	ld (ix+008h),a		;36e7   ; ficha +0x08 dy
	call mueve		;36ea   ; mueve
	call mueve_choca_y		;36ed   ; choques arriba y abajo
	call choca_lados		;36f0   ; choques de lado
	call se_estrella		;36f3   ; se estrella?
	jp impulso		;36f6   ; impulso: Pisando suelo y con dx, cuenta el impulso (ix+4); sin suelo, a cero
aeromoto_abajo:		; Abajo: bombas, misiles y frena
	call bombas		;36f9   ; bombas: Al pulsar A: una bomba (0x70B9 o 0x70BF) en las 2 fichas de 0xA4A5, co
	call misiles		;36fc   ; misiles: Al pulsar disparo (no si ya estaba pulsado): un misil (0x70A8 o 0x70AE
	jp aeromoto_frena		;36ff   ; aeromoto_frena: Sin teclas: frena y vuelve a la recta (0x7041)
misiles:		; Al pulsar disparo (no si ya estaba pulsado): un misil (0x70A8 o 0x70AE segun el lado) en las 4 fichas de 0xA465
	ld a,(09fd6h)		;3702   ; disparo pulsado...
	bit 4,a		;3705
	ret z			;3707   ; ...y antes no
	ld a,(09fd7h)		;3708   ; 0x9FD7 teclas del cuadro anterior
	bit 4,a		;370b
	ret nz			;370d
	ld hl,070a8h		;370e   ; el misil hacia la derecha
	bit 2,(ix+001h)		;3711   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,misil_lanza		;3715
	ld hl,070aeh		;3717
misil_lanza:		; Lanza el misil HL hacia donde mira la aeromoto
	ld iy,0a465h		;371a   ; 4 misiles como mucho
	ld b,004h		;371e
	call dispara_objeto		;3720   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;3723
	set 1,(iy+000h)		;3724
	ld a,(ix+001h)		;3728   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 004h		;372b
	ld (iy+001h),a		;372d
	ld hl,09f23h		;3730   ; el sonido 0x9F23
	jp efecto		;3733   ; efecto: Toca el guion HL en el primer canal libre
bombas:		; Al pulsar A: una bomba (0x70B9 o 0x70BF) en las 2 fichas de 0xA4A5, con la velocidad de la aeromoto
	ld a,(09fd6h)		;3736   ; A pulsada...
	bit 1,a		;3739
	ret z			;373b   ; ...y antes no
	ld a,(09fd7h)		;373c   ; 0x9FD7 teclas del cuadro anterior
	bit 1,a		;373f
	ret nz			;3741
	ld hl,070b9h		;3742
	bit 2,(ix+001h)		;3745   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,bomba_lanza		;3749
	ld hl,070bfh		;374b
bomba_lanza:		; Lanza la bomba HL
	ld iy,0a4a5h		;374e   ; 2 bombas como mucho
	ld b,002h		;3752
	call dispara_objeto		;3754   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;3757
	ld a,(ix+001h)		;3758   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 004h		;375b
	ld (iy+001h),a		;375d
	ld a,(ix+007h)		;3760   ; lleva la dx de la aeromoto
	ld (iy+007h),a		;3763
	ld (iy+004h),002h		;3766
	ld (iy+008h),001h		;376a
	ld a,002h		;376e
	ld hl,09f3bh		;3770   ; su sonido por el canal 2 (0x9F3B)
	jp prepara_canal		;3773   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
aeromoto_frena:		; Sin teclas: frena y vuelve a la recta (0x7041)
	ld b,001h		;3776
	ld a,(ix+004h)		;3778   ; ficha +0x04 cuenta
	or a			;377b
	jp nz,aeromoto_mueve		;377c   ; aeromoto_mueve: Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0x7046 gira
	xor a			;377f
	ld (0a00fh),a		;3780
	call sentido		;3783   ; sentido: C = el sentido del movimiento: 0 parada, 1 o -1
	ld iy,07041h		;3786
	jp aeromoto_dxdy		;378a   ; aeromoto_dxdy: Anima y ajusta la velocidad: dx + C entre -3 y 3, dy + B entre -4 y 4
sentido:		; C = el sentido del movimiento: 0 parada, 1 o -1
	ld c,000h		;378d
	ld a,(ix+007h)		;378f   ; ficha +0x07 dx
	or a			;3792
	ret z			;3793
	ld c,001h		;3794
	bit 2,(ix+001h)		;3796   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;379a
	ld c,0ffh		;379b
	ret			;379d
impulso:		; Pisando suelo y con dx, cuenta el impulso (ix+4); sin suelo, a cero
	bit 6,(ix+001h)		;379e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,cuenta_impulso		;37a2
	ld (ix+004h),000h		;37a4   ; ficha +0x04 cuenta
	ret			;37a8
cuenta_impulso:		; Con suelo y en movimiento: el giro y una cuenta mas
	ld a,(ix+007h)		;37a9   ; ficha +0x07 dx
	or a			;37ac
	ret z			;37ad
	ld hl,0a00fh		;37ae
	bit 7,(hl)		;37b1
	jr nz,L_37B7		;37b3
	ld (hl),0f1h		;37b5
L_37B7:
	inc (ix+004h)		;37b7   ; ficha +0x04 cuenta
	ret			;37ba
se_estrella:		; Si choca de lado a toda velocidad (dx +-3): se estrella (estado 3 y el piloto sale despedido); si no, estado 2
	ld a,(ix+007h)		;37bb   ; parada: nada
	or a			;37be
	ret z			;37bf
	ld a,(ix+001h)		;37c0   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 030h		;37c3   ; ha chocado de lado?
	ret z			;37c5
	ld a,003h		;37c6   ; dx a toda velocidad, segun el lado
	bit 2,(ix+001h)		;37c8   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,choque_lado		;37cc
	ld a,0fdh		;37ce
choque_lado:		; Estado 2 (choque) o 3 (estrellada, con el piloto fuera)
	ld c,002h		;37d0   ; a toda velocidad: estrellada
	cp (ix+007h)		;37d2   ; ficha +0x07 dx
	jr nz,para_aeromoto		;37d5
	call piloto_sale		;37d7   ; piloto_sale: El piloto (ficha 0xA2F5) sale despedido: animacion 0x7085, la caja de
	ld c,003h		;37da
para_aeromoto:		; Parada: impulso, giro y dx a cero
	ld (ix+002h),c		;37dc   ; ficha +0x02 el estado
	xor a			;37df
	ld (ix+004h),a		;37e0   ; ficha +0x04 cuenta
	ld (0a00fh),a		;37e3
	ld (ix+007h),a		;37e6   ; ficha +0x07 dx
	ret			;37e9
piloto_sale:		; El piloto (ficha 0xA2F5) sale despedido: animacion 0x7085, la caja de choque pasa a 0x18 x 6 y ya tocado
	push ix		;37ea
	push bc			;37ec
	ld ix,0a2f5h		;37ed   ; 0xA2F5 la ficha del visor
	ld iy,07085h		;37f1
	call piloto_en_sitio		;37f5   ; piloto_en_sitio: El piloto en la posicion de la aeromoto (0xA2F0, 0xA2F1), mirando dond
	ld (ix+002h),001h		;37f8   ; ficha +0x02 el estado
	ld a,018h		;37fc
	ld (06e6ah),a		;37fe   ; la caja del piloto
	ld a,006h		;3801
	ld (06e6bh),a		;3803   ; 0x6E6B ancho del jugador
	ld a,0ffh		;3806
	ld (09fd8h),a		;3808   ; el choque ya no mata (va a morir igual)
	pop bc			;380b
	pop ix		;380c
	ret			;380e
piloto:		; El piloto (tipo 1): va sobre la aeromoto, con el dibujo segun el giro (0x7068, 0x706B, 0x706E) y su posicion
	set 5,(ix+000h)		;380f   ; no se pinta...
	ld a,(0a2ech)		;3813   ; ...hasta que la partida empieza
	or a			;3816
	ret z			;3817
	ld a,(09fd8h)		;3818   ; ni si la aeromoto esta tocada
	cp 0ffh		;381b
	ret z			;381d
	res 5,(ix+000h)		;381e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld a,(0a2e9h)		;3822   ; 0xA2E9 la cuenta del jugador
	or a			;3825
	jr nz,piloto_tocado		;3826   ; estrellada: el piloto por su cuenta
	ld iy,07068h		;3828
	ld a,(0a2edh)		;382c   ; el dibujo segun la dy de la aeromoto
	bit 7,a		;382f
	jr nz,L_383D		;3831
	cp 002h		;3833
	jr c,L_3845		;3835
	ld iy,0706bh		;3837
	jr L_3845		;383b
L_383D:
	cp 0ffh		;383d
	jr nc,L_3845		;383f
	ld iy,0706eh		;3841
L_3845:
	ld c,(iy+000h)		;3845   ; encima de la aeromoto, 3 a la izquierda u 8 a la derecha
	ld de,0fffdh		;3848
	res 2,(ix+001h)		;384b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,(0a2e6h)		;384f
	bit 2,a		;3852
	jr z,L_385D		;3854
	set 2,(ix+001h)		;3856   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld de,00008h		;385a
L_385D:
	ld hl,(0a2f1h)		;385d   ; 0xA2F1 la X del jugador
	add hl,de			;3860
	ld (0a301h),hl		;3861   ; 0xA301 la X de la ficha del visor
	ld a,(0a2f0h)		;3864   ; 0xA2F0 la Y del jugador
	add a,c			;3867
	ld (0a300h),a		;3868
	ld c,(iy+001h)		;386b
	ld b,(iy+002h)		;386e
	push bc			;3871
	pop iy		;3872
	jp anima_lado		;3874   ; anima_lado: Anima con la animacion del lado al que mira
piloto_tocado:		; El piloto con la animacion 0x7080
	ld iy,07080h		;3877
piloto_en_sitio:		; El piloto en la posicion de la aeromoto (0xA2F0, 0xA2F1), mirando donde ella
	res 2,(ix+001h)		;387b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,(0a2e6h)		;387f
	bit 2,a		;3882
	jr z,L_388A		;3884
	set 2,(ix+001h)		;3886   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_388A:
	ld hl,(0a2f1h)		;388a   ; 0xA2F1 la X del jugador
	ld (ix+00ch),l		;388d   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;3890   ; ficha +0x0D la X (alta)
	ld a,(0a2f0h)		;3893   ; 0xA2F0 la Y del jugador
	ld (ix+00bh),a		;3896   ; ficha +0x0B la Y
	jp anima_lado		;3899   ; anima_lado: Anima con la animacion del lado al que mira
piloto_cae:		; Estado 1 del piloto: cae con la animacion 0x7085 y deja de pintarse al acabar
	ld iy,07085h		;389c
	call anima_lado		;38a0   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;38a3
	or a			;38a4
	ret z			;38a5
	set 5,(ix+000h)		;38a6   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;38aa
aeromoto_estrellada:		; Estado 1 de la aeromoto: anima 0x7065 y pierde una vida
	ld iy,07065h		;38ab
	call anima_o_sale		;38af   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
pierde_vida:		; Pierde una vida (0x9FDB; sin vidas, fin de partida) y reaparece en el ultimo punto de control
	xor a			;38b2
	ld (ix+007h),a		;38b3   ; ficha +0x07 dx
	ld (ix+008h),a		;38b6   ; ficha +0x08 dy
	ld (ix+002h),a		;38b9   ; ficha +0x02 el estado
	ld (ix+006h),a		;38bc   ; ficha +0x06 dato del objeto
	ld (ix+001h),040h		;38bf   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,(09ffeh)		;38c3   ; sin vidas: fin de partida
	or a			;38c6
	jp z,fin_de_partida		;38c7   ; fin_de_partida: Sin vidas: sin punto de control, partida nueva; con el, cuenta de 9 a
	ld de,(09fdbh)		;38ca   ; menos 0x9FDB vidas (1; 0 con el truco CHARLY)
	sub e			;38ce
	ld (09ffeh),a		;38cf   ; 0x9FFE las vidas
	call dibuja_vidas		;38d2   ; dibuja_vidas: Las vidas (0x9FFE) en el marcador, en dos cifras
	call reaparece		;38d5   ; reaparece: El jugador en el punto de control de su X (tabla de 0x7009, 5 bytes: X
	ld iy,07041h		;38d8
	jp anima_lado		;38dc   ; anima_lado: Anima con la animacion del lado al que mira
reaparece:		; El jugador en el punto de control de su X (tabla de 0x7009, 5 bytes: X, Y, bandas, punto), el fondo redibujado
	xor a			;38df   ; el choque vuelve a matar (se quita el truco EGOS)
	ld (09fd8h),a		;38e0   ; 0x9FD8 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	ld a,0ffh		;38e3   ; 0x9FD9 = 0xFF: corta el bucle de objetos de este cuadro
	ld (09fd9h),a		;38e5   ; 0x9FD9 corte del bucle de objetos (0xFF al reaparecer)
	ld iy,07004h		;38e8   ; la tabla de puntos de control, menos una entrada
L_38EC:
	ld l,(ix+00ch)		;38ec   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;38ef   ; ficha +0x0D la X (alta)
L_38F2:
	ld de,00005h		;38f2   ; la siguiente entrada (5 bytes)
	add iy,de		;38f5
	ld e,(iy+000h)		;38f7   ; su X
	ld d,(iy+001h)		;38fa
	push hl			;38fd
	or a			;38fe
	sbc hl,de		;38ff   ; el jugador esta antes de ella?
	pop hl			;3901
	jr c,L_38F2		;3902
	ld e,(iy+005h)		;3904   ; la X de la siguiente
	ld d,(iy+006h)		;3907
	sbc hl,de		;390a   ; y despues de esta?
	jr nc,L_38EC		;390c   ; el desplazamiento del fondo del punto
	ld l,(iy+000h)		;390e   ; el fondo empieza en la X del punto
	ld h,(iy+001h)		;3911
	ld (0a033h),hl		;3914   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld a,(iy+003h)		;3917
	ld (0a03fh),a		;391a   ; las bandas que se pueden mover
	ld a,(iy+004h)		;391d
	ld (09fdah),a		;3920   ; el punto de control
	ld de,00014h		;3923   ; el jugador, 0x14 mas alla del borde izquierdo
	add hl,de			;3926
	ld (ix+00ch),l		;3927   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;392a   ; ficha +0x0D la X (alta)
	ld de,(06e6ah)		;392d   ; la Y del punto menos el alto del jugador
	ld a,(iy+002h)		;3931   ; la Y del punto
	sub e			;3934
	ld (ix+00bh),a		;3935   ; ficha +0x0B la Y
fondo_otra_vez:		; El fondo quieto, sin rectangulos sucios, y la pantalla entera otra vez
	xor a			;3938   ; el fondo quieto, sin rectangulos sucios ni media columna
	ld (0a040h),a		;3939   ; 0xA040 medias columnas que se ha movido el fondo
	ld (06627h),a		;393c
	ld (09fe5h),a		;393f   ; 0x9FE5 media columna del pintado del fondo
	push ix		;3942
	call llena_tira		;3944   ; el fondo y la pantalla otra vez
	call pinta_fondo		;3947   ; pinta_fondo: Pinta el fondo entero: la tira de 0xC501 (16 filas de 32 caracteres) e
	call vuelca_zona		;394a   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	pop ix		;394d
	ret			;394f
aeromoto_choque:		; Estado 2: el choque de lado; al acabar la animacion, estado 0
	ld iy,07050h		;3950
	call anima_lado		;3954   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;3957
	or a			;3958
	ret z			;3959
	ld (ix+002h),000h		;395a
	ret			;395e
aeromoto_rebota:		; Estado 3: un salto de 6 pasos hacia atras (0x7055) y luego el estado 4
	ld c,006h		;395f
	ld iy,07055h		;3961
	call salto		;3965   ; salto: Salto de C pasos: sube con dy de la animacion y baja despues; Cy al pi
	ret nc			;3968
	ld (ix+002h),004h		;3969
	ret			;396d
aeromoto_rota:		; Estado 4: anima 0x7060, recupera la caja de 0x1D x 8 y pierde una vida
	ld iy,07060h		;396e
	call anima_lado		;3972   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;3975
	or a			;3976
	ret z			;3977
	ld a,01dh		;3978
	ld (06e6ah),a		;397a   ; 0x6E6A alto y ancho del jugador (0x20 o 0x0E agachado)
	ld a,008h		;397d
	ld (06e6bh),a		;397f   ; 0x6E6B ancho del jugador
	xor a			;3982
	ld (0a2f7h),a		;3983
	jp pierde_vida		;3986   ; pierde_vida: Pierde una vida (0x9FDB; sin vidas, fin de partida) y reaparece en el
cuadro_minijuego:		; Borra el rectangulo D, E y hace un cuadro de objetos
	call borra_rect_de		;3989   ; borra_rect_de: Borra en el bufer el rectangulo de la fila/columna DE con el tamano BC
	jr L_3994		;398c
cuadro_minijuego_2:		; Borra el rectangulo y hace un cuadro de objetos
	call borra_rect_de		;398e   ; borra_rect_de: Borra en el bufer el rectangulo de la fila/columna DE con el tamano BC
	call L_399A		;3991
L_3994:
	call objetos		;3994   ; objetos: El manejador de cada objeto en uso, de 0xA2E5 a la marca 0xFF
	jp pinta_objetos		;3997   ; pinta_objetos: Pinta los objetos de atras adelante (0xA5B5 hacia abajo): borra los ma
L_399A:
	ld bc,(0a2d7h)		;399a   ; 0xA2D7 rectangulo a borrar: fila y columna
	call direccion_bufer		;399e   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	ex de,hl			;39a1
	ld bc,(0a2d9h)		;39a2   ; 0xA2D9 rectangulo a borrar: alto y ancho
	ld a,(0a2dbh)		;39a6
	jp rellena_bufer		;39a9   ; rellena_bufer: Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
borra_rect_de:		; Borra en el bufer el rectangulo de la fila/columna DE con el tamano BC
	push de			;39ac
	call direccion_bufer		;39ad   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	ex de,hl			;39b0
	pop bc			;39b1
	xor a			;39b2
	ld (06627h),a		;39b3
	jp rellena_bufer		;39b6   ; rellena_bufer: Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
cuadro_juego:		; Un cuadro: objetos, desplazamiento del fondo, restaurar fondo, pintar objetos, decorados, visor y volcar
	call objetos		;39b9   ; el manejador de cada objeto
	call sigue_al_jugador		;39bc   ; el fondo sigue al jugador
	call restaura_fondo		;39bf   ; el fondo de donde estaban los objetos
	call pinta_objetos		;39c2   ; los objetos encima
	call decorados		;39c5   ; los decorados fijos (0x624A)
	call entran_objetos		;39c8   ; los objetos que entran por los lados
	call pinta_visor		;39cb   ; el visor del marcador
	jp vuelca_zona		;39ce   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
sigue_al_jugador:		; El fondo sigue al jugador: lo mantiene a 0x14 del borde izquierdo, salvo en los topes (0xA03F)
	ld hl,(0a2f1h)		;39d1   ; X del jugador menos el desplazamiento menos 0x14
	ld de,(0a033h)		;39d4   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	or a			;39d8
	sbc hl,de		;39d9
	ld de,00014h		;39db
	sbc hl,de		;39de
	jp z,fondo_quieto		;39e0   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA040 = 0)
	jr c,L_39FA		;39e3
	ld a,(0a03fh)		;39e5   ; 0xA03F topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	and 00ah		;39e8
	jp nz,fondo_quieto		;39ea   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA040 = 0)
	ld a,l			;39ed
	ld (0a037h),a		;39ee   ; 0xA037 lo que avanza el fondo en el cuadro
	xor a			;39f1
	set 5,a		;39f2
	ld (0a03fh),a		;39f4   ; 0xA03F topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	jp fondo_avanza		;39f7   ; fondo_avanza: El fondo avanza 0xA037 medias columnas: corre el bufer y mete las colu
L_39FA:
	ld a,(0a03fh)		;39fa   ; 0xA03F topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	and 006h		;39fd
	jp nz,fondo_quieto		;39ff   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA040 = 0)
	ld a,l			;3a02
	neg		;3a03
	ld (0a037h),a		;3a05   ; 0xA037 lo que avanza el fondo en el cuadro
	xor a			;3a08
	set 4,a		;3a09
	ld (0a03fh),a		;3a0b   ; 0xA03F topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
	jp fondo_retrocede		;3a0e   ; fondo_retrocede: El fondo retrocede: corre el bufer a la derecha y mete columnas por la
restaura_fondo:		; Repinta el fondo en los rectangulos sucios del cuadro anterior (0x6627: cuantos, y 4 bytes cada uno)
	ld iy,06627h		;3a11   ; la lista de rectangulos sucios
	ld a,(iy+000h)		;3a15   ; cuantos
	or a			;3a18
	ret z			;3a19
	inc iy		;3a1a   ; el primero
	ld b,a			;3a1c
L_3A1D:
	push bc			;3a1d   ; cada rectangulo sucio
	push iy		;3a1e
	call restaura_uno		;3a20   ; restaura_uno: Repinta el fondo de un rectangulo, corrido lo que haya avanzado el fon
	pop iy		;3a23
	ld bc,00004h		;3a25   ; 4 bytes cada uno
	add iy,bc		;3a28
	pop bc			;3a2a
	djnz L_3A1D		;3a2b
	xor a			;3a2d   ; la lista vacia para el cuadro siguiente
	ld (06627h),a		;3a2e
	ret			;3a31
restaura_uno:		; Repinta el fondo de un rectangulo, corrido lo que haya avanzado el fondo (0xA040)
	ld a,(0a040h)		;3a32   ; 0xA040 medias columnas que se ha movido el fondo
restaura_corrido:		; Repinta el fondo del rectangulo IY corrido A columnas
	ld e,(iy+001h)		;3a35   ; la columna del rectangulo
	bit 7,a		;3a38   ; el fondo avanza o retrocede
	jr nz,restaura_atras		;3a3a
	add a,e			;3a3c   ; la columna corrida
	ld c,a			;3a3d   ; fuera de la zona
	cp 040h		;3a3e
	ret nc			;3a40   ; lo que se sale por la derecha
	add a,(iy+003h)		;3a41
	sub 040h		;3a44
	jr z,restaura_trozo		;3a46
	jr c,restaura_trozo		;3a48
	neg		;3a4a   ; lo que queda dentro
	add a,(iy+003h)		;3a4c
	ld (iy+003h),a		;3a4f
	ret z			;3a52
	jr c,restaura_trozo		;3a53
	ret			;3a55
restaura_atras:		; El fondo ha retrocedido: lo que se sale por la izquierda
	add a,e			;3a56
	ld c,a			;3a57
	bit 7,a		;3a58
	jr z,restaura_trozo		;3a5a   ; se sale entero?
	ld c,000h		;3a5c   ; desde la columna 0
	ld a,(0a040h)		;3a5e   ; 0xA040 medias columnas que se ha movido el fondo
	add a,(iy+003h)		;3a61
	ld (iy+003h),a		;3a64
	ret nc			;3a67
	ret z			;3a68
restaura_trozo:		; Repinta del fondo el trozo del rectangulo que queda dentro (columnas, filas)
	ld a,(iy+000h)		;3a69   ; la fila en multiplos de 8
	and 0f8h		;3a6c
	ld b,a			;3a6e
	ld a,(iy+000h)		;3a6f   ; empieza a mitad de caracter: una fila de caracteres mas
	and 007h		;3a72
	jr z,restaura_desde		;3a74
	inc (iy+002h)		;3a76
restaura_desde:		; Desde la fila y columna del rectangulo, las filas que caben en las 16 de la zona
	push bc			;3a79
	call direccion_bufer		;3a7a   ; la direccion en el bufer
	pop bc			;3a7d
	srl b		;3a7e   ; en filas de caracteres
	srl b		;3a80
	srl b		;3a82
	ld a,b			;3a84   ; las que caben
	add a,(iy+002h)		;3a85
	sub 010h		;3a88
	jr c,restaura_tira		;3a8a
	neg		;3a8c
	add a,(iy+002h)		;3a8e
	ld (iy+002h),a		;3a91
restaura_tira:		; Repinta desde la tira de caracteres del fondo (0xC501, 0x22 por fila)
	ld a,(0a033h)		;3a94   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	and 001h		;3a97   ; la paridad del desplazamiento del fondo
	add a,c			;3a99
	ld c,a			;3a9a   ; media columna
	srl c		;3a9b   ; en columnas enteras
	push af			;3a9d
	push de			;3a9e
	ld l,b			;3a9f   ; la fila * 34: su sitio en la tira
	ld h,000h		;3aa0
	add hl,hl			;3aa2
	ld e,l			;3aa3
	ld d,h			;3aa4
	add hl,hl			;3aa5
	add hl,hl			;3aa6
	add hl,hl			;3aa7
	add hl,hl			;3aa8
	add hl,de			;3aa9
	ld b,000h		;3aaa
	add hl,bc			;3aac   ; + la columna
	ex de,hl			;3aad
	ld ix,0a0b6h		;3aae   ; 0xA0B6 la tira de caracteres del fondo
	add ix,de		;3ab2   ; + la tira
	pop de			;3ab4
	pop af			;3ab5
	jr nc,restaura_enteras		;3ab6   ; empieza en media columna?
	ld a,001h		;3ab8
	ld (09fe5h),a		;3aba   ; empieza en media columna: una columna corrida primero
	push ix		;3abd
	push de			;3abf
	ld a,(iy+002h)		;3ac0
	call pinta_caracter_medio		;3ac3   ; pinta_caracter_medio: Pinta un caracter del fondo en media columna (mascaras segun 0x9FE5 y
	pop de			;3ac6
	pop ix		;3ac7
	inc ix		;3ac9
	dec (iy+003h)		;3acb   ; una columna menos
	ret z			;3ace
	ld a,(04803h)		;3acf   ; 0x4803 media columna impar (0xFF)
	xor 0ffh		;3ad2   ; cambia de media columna
	ld (04803h),a		;3ad4   ; 0x4803 media columna impar (0xFF)
	jr nz,restaura_enteras		;3ad7
	inc de			;3ad9
restaura_enteras:		; Sigue de dos en dos medias columnas
	xor a			;3ada
	ld (09fe5h),a		;3adb   ; 0x9FE5 media columna del pintado del fondo
restaura_dos:		; Dos medias columnas del rectangulo
	ld a,(iy+003h)		;3ade
	cp 002h		;3ae1   ; queda una: la ultima, corrida
	jr c,restaura_ultima		;3ae3
	push ix		;3ae5
	push de			;3ae7
	ld a,(iy+002h)		;3ae8   ; dos medias columnas
	call pinta_columnas_dos		;3aeb   ; pinta_columnas_dos: Dos medias columnas: enteras o corridas medio caracter
	pop de			;3aee   ; vuelve la columna y su sitio
	pop ix		;3aef
	inc de			;3af1   ; la siguiente media columna doble del bufer
	inc ix		;3af2   ; y de la tira
	ld a,(iy+003h)		;3af4
	sub 002h		;3af7   ; dos menos
	ld (iy+003h),a		;3af9
	jr nz,restaura_dos		;3afc
	ret			;3afe
restaura_ultima:		; La ultima media columna
	xor a			;3aff
	ld (09fe5h),a		;3b00   ; 0x9FE5 media columna del pintado del fondo
	ld a,(iy+002h)		;3b03
	jp pinta_caracter_medio		;3b06   ; pinta_caracter_medio: Pinta un caracter del fondo en media columna (mascaras segun 0x9FE5 y
pinta_objetos:		; Pinta los objetos de atras adelante (0xA5B5 hacia abajo): borra los marcados y pinta los que estan en uso
	ld ix,0a5b5h		;3b09   ; 0xA5B5 la ultima ficha
L_3B0D:
	ld a,(ix+000h)		;3b0d   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	cp 0ffh		;3b10
	ret z			;3b12
	bit 2,a		;3b13   ; bit 2: se borra la ficha
	jr z,L_3B1D		;3b15
	ld (ix+000h),000h		;3b17   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr L_3B37		;3b1b
L_3B1D:
	bit 7,a		;3b1d
	jr z,L_3B37		;3b1f
	bit 4,(ix+000h)		;3b21   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	push af			;3b25
	push ix		;3b26
	call pisa_interruptor		;3b28   ; pisa_interruptor: Si el objeto pisa un bloque de la tabla 0x72D0 (los interruptores), lo
	call pinta_objeto		;3b2b   ; pinta_objeto: Pinta el objeto IX: su dibujo (tipo, dibujo) y, si es compuesto, sus p
	pop ix		;3b2e
	pop af			;3b30
	jr nz,L_3B37		;3b31
	res 4,(ix+000h)		;3b33   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
L_3B37:
	ld de,0fff0h		;3b37
	add ix,de		;3b3a   ; la ficha anterior (16 bytes)
	jr L_3B0D		;3b3c
pisa_interruptor:		; Si el objeto pisa un bloque de la tabla 0x72D0 (los interruptores), lo apunta
	ret nz			;3b3e
	bit 0,(ix+001h)		;3b3f   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;3b43
	ld bc,072d0h		;3b44
	ld de,00000h		;3b47
	call bloques_de_columna		;3b4a   ; bloques_de_columna: La lista de bloques de la columna del objeto + DE en la tabla BC (una
	ret z			;3b4d
	ld b,a			;3b4e
	call tamano_objeto		;3b4f   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld e,(ix+00ch)		;3b52   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;3b55   ; ficha +0x0D la X (alta)
L_3B58:
	push bc			;3b58   ; cada bloque de la columna
	ld iy,(09fdeh)		;3b59   ; 0x9FDE la lista de bloques de la columna
	inc iy		;3b5d   ; el siguiente de la lista
	inc iy		;3b5f
	ld (09fdeh),iy		;3b61   ; 0x9FDE la lista de bloques de la columna
	ld c,(iy+000h)		;3b65   ; su direccion
	ld b,(iy+001h)		;3b68
	ld iy,00000h		;3b6b
	add iy,bc		;3b6f
	ld l,(iy+002h)		;3b71   ; su X derecha
	ld h,(iy+003h)		;3b74
	or a			;3b77
	sbc hl,de		;3b78   ; el objeto a su izquierda?
	jr c,L_3BA2		;3b7a
	push de			;3b7c
	ld hl,(09feah)		;3b7d   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld h,000h		;3b80
	add hl,de			;3b82
	ex de,hl			;3b83
	ld l,(iy+000h)		;3b84   ; su X izquierda
	ld h,(iy+001h)		;3b87
	sbc hl,de		;3b8a   ; el objeto a su derecha?
	pop de			;3b8c
	jr nc,L_3BA2		;3b8d
	ld b,(iy+004h)		;3b8f   ; su Y de arriba y de abajo
	ld c,(iy+005h)		;3b92
	ld h,(ix+00bh)		;3b95   ; ficha +0x0B la Y
	ld a,(09fe9h)		;3b98   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	add a,h			;3b9b
	ld l,a			;3b9c
	call se_cruzan		;3b9d   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
	jr c,L_3BA6		;3ba0
L_3BA2:
	pop bc			;3ba2
	djnz L_3B58		;3ba3
	ret			;3ba5
L_3BA6:
	pop bc			;3ba6
	set 4,(ix+000h)		;3ba7   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;3bab
pinta_objeto:		; Pinta el objeto IX: su dibujo (tipo, dibujo) y, si es compuesto, sus piezas
	ld a,(ix+00bh)		;3bac   ; ficha +0x0B la Y
	ld (0a044h),a		;3baf   ; 0xA044 la Y donde se pinta
	ld l,(ix+00ch)		;3bb2   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;3bb5   ; ficha +0x0D la X (alta)
	ld (0a042h),hl		;3bb8   ; 0xA042 la X donde se pinta
	ld l,(ix+00ah)		;3bbb   ; ficha +0x0A el tipo
	ld c,(ix+009h)		;3bbe   ; el dibujo del tipo L, numero C
	call busca_dibujo		;3bc1   ; busca_dibujo: HL = el dibujo C del tipo L (tabla 0x0466); bit 7 de la palabra: girad
	bit 7,b		;3bc4   ; bit 7 de B: dibujo compuesto
	jp z,pinta_dibujo		;3bc6   ; pinta_dibujo: Pinta el dibujo HL (B alto, C ancho) en (0xA042, 0xA044): recorta, apu
	res 7,b		;3bc9
	ld a,b			;3bcb
	or a			;3bcc
	jr nz,compuesto		;3bcd
	ld b,c			;3bcf
	call pieza_n		;3bd0   ; pieza_n: HL + 5*(B-1): la pieza B de la lista (si el objeto esta girado)
	push hl			;3bd3
	pop iy		;3bd4   ; la ficha en HL
	ld a,(0a03eh)		;3bd6   ; 0xA03E dibujo girado (0x80)
	jr pinta_pieza		;3bd9
compuesto:		; Un dibujo compuesto: el primero y luego (ix+6) piezas de 5 bytes (dy, dx, dx girado, dibujo)
	push ix		;3bdb
	dec hl			;3bdd
	push hl			;3bde
	pop iy		;3bdf   ; la ficha en HL
	ld l,(iy+000h)		;3be1
	ld h,(iy+001h)		;3be4
	push iy		;3be7
	call tamano_dibujo		;3be9   ; tamano_dibujo: B = alto y C = ancho del dibujo HL (bit 7 de C: 0xA02C)
	call pinta_dibujo		;3bec   ; pinta_dibujo: Pinta el dibujo HL (B alto, C ancho) en (0xA042, 0xA044): recorta, apu
	pop iy		;3bef
	pop ix		;3bf1
	ld e,(iy+002h)		;3bf3
	ld d,(iy+003h)		;3bf6
	ld iy,00000h		;3bf9
	add iy,de		;3bfd
	ld a,(ix+006h)		;3bff   ; ficha +0x06 dato del objeto
	or a			;3c02
	ret z			;3c03
	ld b,a			;3c04
	call pieza_n		;3c05   ; pieza_n: HL + 5*(B-1): la pieza B de la lista (si el objeto esta girado)
	ld a,(0a03eh)		;3c08   ; 0xA03E dibujo girado (0x80)
pinta_pieza:		; Una pieza del dibujo compuesto: su posicion relativa y su dibujo
	push bc			;3c0b
	push iy		;3c0c
	push ix		;3c0e
	push af			;3c10
	ld c,(iy+001h)		;3c11   ; dx, o el dx girado si el objeto mira al otro lado
	ld e,a			;3c14
	or a			;3c15
	jr z,L_3C1B		;3c16
	ld c,(iy+002h)		;3c18
L_3C1B:
	ld a,(iy+000h)		;3c1b   ; dy + la Y del objeto
	add a,(ix+00bh)		;3c1e   ; ficha +0x0B la Y
	ld (0a044h),a		;3c21   ; 0xA044 la Y donde se pinta
	ld b,000h		;3c24
	bit 7,c		;3c26
	jr z,L_3C2B		;3c28
	dec b			;3c2a
L_3C2B:
	ld l,(ix+00ch)		;3c2b   ; dx + la X del objeto
	ld h,(ix+00dh)		;3c2e   ; ficha +0x0D la X (alta)
	add hl,bc			;3c31
	ld (0a042h),hl		;3c32   ; 0xA042 la X donde se pinta
	ld l,(iy+003h)		;3c35   ; el dibujo de la pieza
	ld h,(iy+004h)		;3c38
	ld a,e			;3c3b   ; girado si una y otra cosa no coinciden
	xor h			;3c3c
	and 080h		;3c3d
	ld (0a03eh),a		;3c3f   ; 0xA03E dibujo girado (0x80)
	res 7,h		;3c42
	ld b,(hl)			;3c44   ; su alto y su ancho
	inc hl			;3c45
	ld c,(hl)			;3c46
	inc hl			;3c47
	call pinta_dibujo		;3c48   ; la pinta
	pop af			;3c4b
	pop ix		;3c4c
	pop iy		;3c4e
	ld de,00005h		;3c50   ; la siguiente (5 bytes; hacia atras si el objeto esta girado)
	bit 4,(ix+000h)		;3c53   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr z,L_3C5C		;3c57
	ld de,0fffbh		;3c59
L_3C5C:
	add iy,de		;3c5c
	pop bc			;3c5e
	djnz pinta_pieza		;3c5f
	ret			;3c61
pieza_n:		; HL + 5*(B-1): la pieza B de la lista (si el objeto esta girado)
	bit 4,(ix+000h)		;3c62   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret z			;3c66   ; sin girar: tal cual
	ld a,b			;3c67   ; (B-1) * 5
	dec a			;3c68
	ld e,a			;3c69
	add a,a			;3c6a
	add a,a			;3c6b
	add a,e			;3c6c
	ld e,a			;3c6d
	ld d,000h		;3c6e
	add hl,de			;3c70   ; dentro de la lista
	ret			;3c71
pinta_dibujo:		; Pinta el dibujo HL (B alto, C ancho) en (0xA042, 0xA044): recorta, apunta el rectangulo sucio y lo pinta
	ld (0a038h),bc		;3c72   ; 0xA038 alto del dibujo
	push hl			;3c76
	call recorta		;3c77   ; fuera de la pantalla: nada
	jr c,fuera_de_pantalla		;3c7a
	res 6,(ix+000h)		;3c7c   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	bit 5,(ix+000h)		;3c80   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,L_3CF1		;3c84   ; bit 5: no se pinta
	ld a,(0a03bh)		;3c86   ; 0xA03B filas recortadas arriba
	ld b,a			;3c89
	ld a,(0a03ah)		;3c8a   ; 0xA03A columnas recortadas a la izquierda
	ld c,a			;3c8d
	call direccion_banda		;3c8e   ; direccion_banda: La direccion en el bufer de (B, C) mas el origen de la banda (0xA02D)
	push de			;3c91
	call apunta_sucio		;3c92   ; apunta_sucio: Apunta el rectangulo del dibujo en la lista de 0x6627 (30 como mucho;
	jr c,L_3CF3		;3c95
	ld hl,00000h		;3c97
	ld de,(0a03dh)		;3c9a   ; 0xA03D filas que se ven
	ld a,(0a038h)		;3c9e   ; 0xA038 alto del dibujo
	sub e			;3ca1
	jr z,L_3CB5		;3ca2
	ex af,af'			;3ca4
	ld a,(0a03bh)		;3ca5   ; 0xA03B filas recortadas arriba
	or a			;3ca8
	jr nz,L_3CB5		;3ca9
	ex af,af'			;3cab
	ld de,(0a039h)		;3cac   ; 0xA039 ancho del dibujo
	ld d,000h		;3cb0
	call multiplica		;3cb2   ; multiplica: HL = A * DE
L_3CB5:
	ld de,(0a03ch)		;3cb5   ; 0xA03C columnas que se ven
	ld a,(0a039h)		;3cb9   ; 0xA039 ancho del dibujo
	ld d,a			;3cbc
	dec d			;3cbd
	ld bc,(0a03eh)		;3cbe   ; 0xA03E dibujo girado (0x80)
	bit 7,c		;3cc2
	jr z,L_3CD6		;3cc4
	sub e			;3cc6
	jr z,L_3CD3		;3cc7
	ld e,a			;3cc9
	ld a,(0a03ah)		;3cca   ; 0xA03A columnas recortadas a la izquierda
	or a			;3ccd
	jr nz,L_3CD3		;3cce
	ld a,d			;3cd0
	sub e			;3cd1
	ld d,a			;3cd2
L_3CD3:
	ld e,d			;3cd3
	jr L_3CE0		;3cd4
L_3CD6:
	sub e			;3cd6
	jr z,L_3CE3		;3cd7
	ld e,a			;3cd9
	ld a,(0a03ah)		;3cda   ; 0xA03A columnas recortadas a la izquierda
	or a			;3cdd
	jr nz,L_3CE3		;3cde
L_3CE0:
	ld d,000h		;3ce0
	add hl,de			;3ce2
L_3CE3:
	pop de			;3ce3
	pop bc			;3ce4
	add hl,bc			;3ce5
	ld bc,(0a038h)		;3ce6   ; 0xA038 alto del dibujo
	jp pinta_recortado		;3cea   ; pinta_recortado: Pinta en el bufer el trozo visible del dibujo, fila a fila
fuera_de_pantalla:		; Fuera: se marca con el bit 6
	set 6,(ix+000h)		;3ced   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
L_3CF1:
	pop hl			;3cf1
	ret			;3cf2
L_3CF3:
	pop hl			;3cf3
	pop hl			;3cf4
	ret			;3cf5
apunta_sucio:		; Apunta el rectangulo del dibujo en la lista de 0x6627 (30 como mucho; no en el final)
	ld a,(0a02dh)		;3cf6   ; 0xA02D origen de las bandas (fila, columna)
	or a			;3cf9
	ret nz			;3cfa
	ld a,(06627h)		;3cfb   ; cuantos hay
	cp 01eh		;3cfe   ; 30 como mucho
	jr z,L_3D19		;3d00
	add a,a			;3d02   ; 4 bytes por rectangulo
	add a,a			;3d03
	ld e,a			;3d04
	ld d,000h		;3d05
	ld iy,06628h		;3d07   ; la lista
	add iy,de		;3d0b
	call rectangulo		;3d0d   ; rectangulo: Los 4 bytes del rectangulo: fila, columna, columnas y filas
	ld a,(06627h)		;3d10   ; uno mas
	inc a			;3d13
	ld (06627h),a		;3d14
	or a			;3d17
	ret			;3d18
L_3D19:
	scf			;3d19
	ret			;3d1a
rectangulo:		; Los 4 bytes del rectangulo: fila, columna, columnas y filas
	ld a,(0a03bh)		;3d1b   ; 0xA03B filas recortadas arriba
	ld (iy+000h),a		;3d1e
	ld a,(0a03ah)		;3d21   ; 0xA03A columnas recortadas a la izquierda
	ld (iy+001h),a		;3d24
	ld a,(0a03dh)		;3d27   ; 0xA03D filas que se ven
	srl a		;3d2a
	srl a		;3d2c
	srl a		;3d2e
	ld (iy+002h),a		;3d30
	ld a,(0a03dh)		;3d33   ; 0xA03D filas que se ven
	and 007h		;3d36
	jr z,L_3D3D		;3d38
	inc (iy+002h)		;3d3a
L_3D3D:
	ld a,(0a03ch)		;3d3d   ; 0xA03C columnas que se ven
	ld (iy+003h),a		;3d40
	ret			;3d43
direccion_vram:		; La direccion de VRAM de la fila B (tabla 0x4463) y la columna C (medias columnas: 0x4803)
	ld de,04463h		;3d44   ; la direccion de la fila del marcador (tabla de 0x4463)
	ld l,b			;3d47
	ld h,000h		;3d48
	add hl,hl			;3d4a
	add hl,de			;3d4b
	ld e,(hl)			;3d4c
	inc hl			;3d4d
	ld h,(hl)			;3d4e
	ld l,e			;3d4f   ; media columna impar
	xor a			;3d50
	srl c		;3d51
	jr nc,direccion_vram_col		;3d53
	ld a,0ffh		;3d55
direccion_vram_col:		; + 8 por columna
	ld (04803h),a		;3d57   ; 0x4803 media columna impar (0xFF)
	sla c		;3d5a
	sla c		;3d5c
	sla c		;3d5e
	ld b,000h		;3d60
	add hl,bc			;3d62
	ex de,hl			;3d63
	ret			;3d64
direccion_banda:		; La direccion en el bufer de (B, C) mas el origen de la banda (0xA02D)
	ld hl,(0a02dh)		;3d65   ; + el origen de la banda
	add hl,bc			;3d68
	ld c,l			;3d69
	ld b,h			;3d6a
direccion_bufer:		; DE = la direccion en el bufer de la fila B y la media columna C (fila >= 0x81: en la VRAM)
	ld a,b			;3d6b   ; la fila 0x81 en adelante esta en el marcador
	cp 081h		;3d6c
	jr nc,direccion_vram		;3d6e
	ld l,b			;3d70
	ld h,000h		;3d71   ; fila * 32
	add hl,hl			;3d73
	add hl,hl			;3d74
	add hl,hl			;3d75
	add hl,hl			;3d76
	add hl,hl			;3d77
	xor a			;3d78
	srl c		;3d79   ; la columna, en medias columnas
	jr nc,direccion_bufer_col		;3d7b   ; media columna impar: 0x4803 = 0xFF
	ld a,0ffh		;3d7d
direccion_bufer_col:		; + la columna + 0xB000
	ld (04803h),a		;3d7f   ; 0x4803 media columna impar (0xFF)
	ld b,000h		;3d82
	add hl,bc			;3d84
	ld bc,0b000h		;3d85
	add hl,bc			;3d88
	ex de,hl			;3d89
	ret			;3d8a
decorados:		; Pinta los decorados fijos de la lista 0x624A (Y, X de 16 bits, alto, ancho; 0xFF acaba) que esten a la vista
	ld ix,0624ah		;3d8b
L_3D8F:
	ld a,(ix+000h)		;3d8f
	ld (0a044h),a		;3d92   ; 0xA044 la Y donde se pinta
	cp 0ffh		;3d95
	ret z			;3d97
	ld a,(ix+003h)		;3d98
	ld (0a038h),a		;3d9b   ; 0xA038 alto del dibujo
	ld a,(ix+004h)		;3d9e
	ld (0a039h),a		;3da1   ; 0xA039 ancho del dibujo
	push ix		;3da4
	ld l,(ix+001h)		;3da6
	ld h,(ix+002h)		;3da9
	ld (0a042h),hl		;3dac   ; 0xA042 la X donde se pinta
	call recorta		;3daf   ; recorta: Cy si el dibujo no se ve; si no, deja en 0xA039-0xA03D lo que se ve de
	jr c,L_3DBF		;3db2
	ld iy,0a045h		;3db4   ; 0xA045 el rectangulo del decorado
	call rectangulo		;3db8   ; rectangulo: Los 4 bytes del rectangulo: fila, columna, columnas y filas
	xor a			;3dbb
	call restaura_corrido		;3dbc   ; restaura_corrido: Repinta el fondo del rectangulo IY corrido A columnas
L_3DBF:
	pop ix		;3dbf
	ld de,00005h		;3dc1
	add ix,de		;3dc4
	jr L_3D8F		;3dc6
busca_dibujo:		; HL = el dibujo C del tipo L (tabla 0x0466); bit 7 de la palabra: girado (0xA03E = 0x80)
	xor a			;3dc8   ; sin girar
	ld (0a03eh),a		;3dc9   ; 0xA03E dibujo girado (0x80)
	ld h,a			;3dcc   ; la tabla del tipo (palabra en 0x0466 + 2*L)
	add hl,hl			;3dcd
	ld de,00466h		;3dce
	add hl,de			;3dd1
	ld e,(hl)			;3dd2
	inc hl			;3dd3
	ld d,(hl)			;3dd4   ; la palabra del dibujo C
	ld l,c			;3dd5
	ld h,a			;3dd6
	add hl,hl			;3dd7
	add hl,de			;3dd8
	ld a,(hl)			;3dd9
	inc hl			;3dda
	ld h,(hl)			;3ddb
	ld l,a			;3ddc
	bit 7,h		;3ddd   ; bit 7 de la direccion: girado
	jr z,L_3DE6		;3ddf
	ld a,080h		;3de1
	ld (0a03eh),a		;3de3   ; 0xA03E dibujo girado (0x80)
L_3DE6:
	res 7,h		;3de6
tamano_dibujo:		; B = alto y C = ancho del dibujo HL (bit 7 de C: 0xA02C)
	ld b,(hl)			;3de8   ; el alto
	inc hl			;3de9
	ld c,(hl)			;3dea   ; el ancho, con su bit 7
	ld a,c			;3deb
	ld (0a02ch),a		;3dec   ; 0xA02C ancho del dibujo con su bit 7
	res 7,c		;3def
	inc hl			;3df1   ; el dibujo empieza detras
	ret			;3df2
recorta:		; Cy si el dibujo no se ve; si no, deja en 0xA039-0xA03D lo que se ve de el
	call recorta_x		;3df3   ; recorta_x: El recorte en horizontal contra el fondo (0xA033, ancho 0xA02F)
	ret c			;3df6
	jr recorta_y		;3df7
recorta_x:		; El recorte en horizontal contra el fondo (0xA033, ancho 0xA02F)
	ld hl,(0a042h)		;3df9   ; 0xA042 la X donde se pinta
	ld de,(0a039h)		;3dfc   ; 0xA039 ancho del dibujo
	ld d,000h		;3e00   ; el ancho
	add hl,de			;3e02   ; donde acaba el dibujo
	bit 7,h		;3e03   ; negativo: fuera
	jr nz,L_3E59		;3e05
	ld bc,(0a033h)		;3e07   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	or a			;3e0b
	sbc hl,bc		;3e0c   ; antes del borde izquierdo: fuera
	ret c			;3e0e
	jr z,L_3E59		;3e0f
	ld hl,(0a02fh)		;3e11   ; 0xA02F ancho de lo que se ve
	add hl,bc			;3e14   ; el borde derecho
	ld de,(0a042h)		;3e15   ; 0xA042 la X donde se pinta
	bit 7,d		;3e19
	jr nz,L_3E36		;3e1b
	sbc hl,de		;3e1d   ; despues del borde derecho: fuera
	ret c			;3e1f
	jr z,L_3E59		;3e20
	ld hl,(0a033h)		;3e22   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ex de,hl			;3e25
	sbc hl,de		;3e26   ; cuanto se sale
	jr nc,L_3E39		;3e28
L_3E2A:
	ld a,(0a039h)		;3e2a   ; 0xA039 ancho del dibujo
	add a,l			;3e2d
	ld (0a03ch),a		;3e2e   ; 0xA03C columnas que se ven
	xor a			;3e31
	ld (0a03ah),a		;3e32   ; 0xA03A columnas recortadas a la izquierda
	ret			;3e35
L_3E36:
	ld l,e			;3e36
	jr L_3E2A		;3e37
L_3E39:
	ld a,l			;3e39
	ld (0a03ah),a		;3e3a   ; 0xA03A columnas recortadas a la izquierda
	ld de,(0a039h)		;3e3d   ; 0xA039 ancho del dibujo
	ld d,000h		;3e41
	add hl,de			;3e43
	ld de,(0a02fh)		;3e44   ; 0xA02F ancho de lo que se ve
	ex de,hl			;3e48
	ld a,(0a039h)		;3e49   ; 0xA039 ancho del dibujo
	sbc hl,de		;3e4c
	jr nc,L_3E54		;3e4e
	ld a,(0a039h)		;3e50   ; 0xA039 ancho del dibujo
	add a,l			;3e53
L_3E54:
	ld (0a03ch),a		;3e54   ; 0xA03C columnas que se ven
	or a			;3e57
	ret			;3e58
L_3E59:
	scf			;3e59
	ret			;3e5a
recorta_y:		; El recorte en vertical (0xA035, alto 0xA031)
	ld hl,(0a044h)		;3e5b   ; 0xA044 la Y donde se pinta
	ld h,000h		;3e5e
	bit 7,l		;3e60
	jr z,L_3E65		;3e62
	dec h			;3e64
L_3E65:
	ld de,(0a038h)		;3e65   ; el ancho del dibujo
	ld d,000h		;3e69
	add hl,de			;3e6b
	bit 7,h		;3e6c   ; a la izquierda del todo: fuera
	jr nz,L_3E59		;3e6e
	ld bc,(0a035h)		;3e70   ; 0xA035 el desplazamiento vertical
	or a			;3e74
	sbc hl,bc		;3e75   ; antes del borde: fuera
	ret c			;3e77
	jr z,L_3E59		;3e78
	ld hl,(0a031h)		;3e7a   ; 0xA031 alto de lo que se ve
	add hl,bc			;3e7d   ; el borde derecho
	ld de,(0a044h)		;3e7e   ; 0xA044 la Y donde se pinta
	ld d,000h		;3e82
	bit 7,e		;3e84
	jr nz,L_3EA1		;3e86
	sbc hl,de		;3e88   ; despues: fuera
	ret c			;3e8a
	jr z,L_3E59		;3e8b
	ld hl,(0a035h)		;3e8d   ; 0xA035 el desplazamiento vertical
	ex de,hl			;3e90
	sbc hl,de		;3e91   ; lo que asoma
	jr nc,L_3EA4		;3e93
L_3E95:
	ld a,(0a038h)		;3e95   ; 0xA038 alto del dibujo
	add a,l			;3e98
	ld (0a03dh),a		;3e99   ; 0xA03D filas que se ven
	xor a			;3e9c
	ld (0a03bh),a		;3e9d   ; 0xA03B filas recortadas arriba
	ret			;3ea0
L_3EA1:
	ld l,e			;3ea1
	jr L_3E95		;3ea2
L_3EA4:
	ld a,l			;3ea4
	ld (0a03bh),a		;3ea5   ; 0xA03B filas recortadas arriba
	ld de,(0a038h)		;3ea8   ; 0xA038 alto del dibujo
	ld d,000h		;3eac
	add hl,de			;3eae
	ld de,(0a031h)		;3eaf   ; 0xA031 alto de lo que se ve
	ex de,hl			;3eb3
	ld a,(0a038h)		;3eb4   ; 0xA038 alto del dibujo
	sbc hl,de		;3eb7
	jr nc,L_3EBF		;3eb9
	ld a,(0a038h)		;3ebb   ; 0xA038 alto del dibujo
	add a,l			;3ebe
L_3EBF:
	ld (0a03dh),a		;3ebf   ; 0xA03D filas que se ven
	or a			;3ec2
	ret			;3ec3
pinta_recortado:		; Pinta en el bufer el trozo visible del dibujo, fila a fila
	xor a			;3ec4
	bit 4,(ix+000h)		;3ec5   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr z,L_3ECC		;3ec9
	inc a			;3ecb
L_3ECC:
	ld (0a041h),a		;3ecc   ; 0xA041 pieza girada
	ld a,(0a03dh)		;3ecf   ; 0xA03D filas que se ven
L_3ED2:
	ex af,af'			;3ed2
	push bc			;3ed3   ; una fila del dibujo
	push hl			;3ed4
	push de			;3ed5
	ld a,(0a03ch)		;3ed6   ; las columnas que se ven
	ld b,a			;3ed9
	ex de,hl			;3eda
	call pinta_fila		;3edb   ; pinta_fila: Una fila del dibujo: mascara y dibujo por medias columnas (o al reves
	pop hl			;3ede
	ld de,00020h		;3edf   ; la fila siguiente del bufer
	add hl,de			;3ee2
	ex de,hl			;3ee3
	pop hl			;3ee4
	pop bc			;3ee5
	ld a,b			;3ee6   ; la fila siguiente del dibujo: + su ancho
	add a,l			;3ee7
	ld l,a			;3ee8
	jr nc,L_3EEC		;3ee9
	inc h			;3eeb
L_3EEC:
	ex af,af'			;3eec
	dec a			;3eed
	jr nz,L_3ED2		;3eee
	ret			;3ef0
pinta_fila:		; Una fila del dibujo: mascara y dibujo por medias columnas (o al reves si esta girado)
	ld a,(0a03eh)		;3ef1   ; girado?
	or a			;3ef4
	jp nz,L_3F6C		;3ef5
	ld a,(0a041h)		;3ef8   ; media columna impar?
	or a			;3efb
	jp nz,L_3F2C		;3efc
	ld a,(04803h)		;3eff   ; 0x4803 media columna impar (0xFF)
	or a			;3f02
	jr nz,pinta_impar		;3f03
pinta_par:		; Media columna par: la mitad baja del dibujo hace de mascara para la alta
	ld a,(de)			;3f05   ; la mascara, en la mitad alta
	and 00fh		;3f06
	cpl			;3f08
	rlca			;3f09
	rlca			;3f0a
	rlca			;3f0b
	rlca			;3f0c
	and (hl)			;3f0d   ; borra lo que tapa
	ld c,a			;3f0e
	ld a,(de)			;3f0f   ; y pone el dibujo
	and 0f0h		;3f10
	or c			;3f12
	ld (hl),a			;3f13
	inc de			;3f14
	djnz pinta_impar		;3f15
	ret			;3f17
pinta_impar:		; Media columna impar: la mascara y el dibujo en la mitad baja
	ld a,(de)			;3f18   ; la mascara
	and 00fh		;3f19
	cpl			;3f1b
	and (hl)			;3f1c   ; borra lo que tapa
	ld c,a			;3f1d
	ld a,(de)			;3f1e   ; el dibujo, a la mitad baja
	rlca			;3f1f
	rlca			;3f20
	rlca			;3f21
	rlca			;3f22
	and 00fh		;3f23
	or c			;3f25
	ld (hl),a			;3f26   ; pone el dibujo
	inc de			;3f27
	inc hl			;3f28
	djnz pinta_par		;3f29
	ret			;3f2b
L_3F2C:
	ld ix,04783h		;3f2c
	ld a,(hl)			;3f30
	push hl			;3f31
	call bajar_fila_hl		;3f32   ; bajar_fila_hl: HL + 32 (con acarreo)
	or (hl)			;3f35
	pop hl			;3f36
	and 00fh		;3f37
	ld (03f64h),a		;3f39
	ld a,(04803h)		;3f3c   ; 0x4803 media columna impar (0xFF)
	or a			;3f3f
	jr nz,L_3F5B		;3f40
L_3F42:
	ld a,(hl)			;3f42   ; la fila del dibujo...
	push hl			;3f43
	call bajar_fila_hl		;3f44   ; bajar_fila_hl: HL + 32 (con acarreo)
	or (hl)			;3f47   ; ...y la de abajo: la silueta
	pop hl			;3f48
	ld (03f54h),a		;3f49   ; hace de desplazamiento de dos instrucciones
	ld (03f64h),a		;3f4c
	ld a,(de)			;3f4f   ; el dibujo, mitad alta
	and 0f0h		;3f50
	and (ix+000h)		;3f52   ; con la mascara
	or (hl)			;3f55
	ld (hl),a			;3f56   ; al bufer
	inc de			;3f57   ; adelante en el dibujo
	djnz L_3F5B		;3f58
	ret			;3f5a
L_3F5B:
	ld a,(de)			;3f5b   ; el dibujo, mitad baja
	rlca			;3f5c
	rlca			;3f5d
	rlca			;3f5e
	rlca			;3f5f
	and 00fh		;3f60
	and (ix+000h)		;3f62   ; con la mascara
	or (hl)			;3f65
	ld (hl),a			;3f66   ; al bufer
	inc de			;3f67   ; adelante en el dibujo
	inc hl			;3f68   ; y en el bufer
	djnz L_3F42		;3f69
	ret			;3f6b
L_3F6C:
	ld iy,04683h		;3f6c
	ld a,(0a041h)		;3f70   ; 0xA041 pieza girada
	or a			;3f73
	jp nz,L_3FBA		;3f74
	ld a,(04803h)		;3f77   ; 0x4803 media columna impar (0xFF)
	or a			;3f7a
	jr nz,L_3F9B		;3f7b
L_3F7D:
	ld a,(de)			;3f7d
	ld (03f86h),a		;3f7e   ; el byte del dibujo hace de desplazamiento de las dos instrucciones de abajo
	ld (03f92h),a		;3f81
	ld a,(iy+000h)		;3f84
	and 00fh		;3f87
	cpl			;3f89
	rlca			;3f8a
	rlca			;3f8b
	rlca			;3f8c
	rlca			;3f8d
	and (hl)			;3f8e
	ld c,a			;3f8f
	ld a,(iy+000h)		;3f90
	and 0f0h		;3f93
	or c			;3f95
	ld (hl),a			;3f96   ; hacia atras: el dibujo girado se lee del final
	dec de			;3f97
	djnz L_3F9B		;3f98
	ret			;3f9a
L_3F9B:
	ld a,(de)			;3f9b   ; el byte del dibujo hace de desplazamiento de las dos instrucciones de abajo (dibujo girado)
	ld (03fa4h),a		;3f9c   ; tambien aqui se escribe en el codigo
	ld (03fach),a		;3f9f
	ld a,(iy+000h)		;3fa2   ; la mitad derecha, dada la vuelta, como mascara
	and 00fh		;3fa5
	cpl			;3fa7
	and (hl)			;3fa8   ; borra lo que tapa
	ld c,a			;3fa9
	ld a,(iy+000h)		;3faa   ; y la izquierda como dibujo
	rlca			;3fad
	rlca			;3fae
	rlca			;3faf
	rlca			;3fb0
	and 00fh		;3fb1
	or c			;3fb3
	ld (hl),a			;3fb4   ; al bufer
	dec de			;3fb5   ; hacia atras en el dibujo
	inc hl			;3fb6   ; adelante en el bufer
	djnz L_3F7D		;3fb7
	ret			;3fb9
L_3FBA:
	ld ix,04783h		;3fba
	ld a,(hl)			;3fbe
	push hl			;3fbf
	call bajar_fila_hl		;3fc0   ; bajar_fila_hl: HL + 32 (con acarreo)
	or (hl)			;3fc3
	pop hl			;3fc4
	and 00fh		;3fc5
	ld (03ffeh),a		;3fc7
	ld a,(04803h)		;3fca   ; 0x4803 media columna impar (0xFF)
	or a			;3fcd
	jr nz,L_3FEF		;3fce
L_3FD0:
	ld a,(de)			;3fd0   ; el desplazamiento de la instruccion de abajo
	ld (03fe3h),a		;3fd1
	ld a,(hl)			;3fd4   ; la fila de arriba...
	push hl			;3fd5
	call bajar_fila_hl		;3fd6   ; bajar_fila_hl: HL + 32 (con acarreo)
	or (hl)			;3fd9   ; ...y la de abajo, juntas: la silueta
	pop hl			;3fda
	ld (03fe8h),a		;3fdb   ; desplazamientos de otras dos instrucciones
	ld (03ffeh),a		;3fde
	ld a,(iy+000h)		;3fe1   ; el byte dado la vuelta
	and 0f0h		;3fe4
	and (ix+000h)		;3fe6   ; con la silueta como mascara
	or (hl)			;3fe9
	ld (hl),a			;3fea   ; al bufer
	dec de			;3feb   ; hacia atras en el dibujo
	djnz L_3FEF		;3fec
	ret			;3fee
L_3FEF:
	ld a,(de)			;3fef   ; el desplazamiento de la instruccion de abajo
	ld (03ff5h),a		;3ff0
	ld a,(iy+000h)		;3ff3   ; el byte dado la vuelta
	rlca			;3ff6   ; su mitad alta, abajo
	rlca			;3ff7
	rlca			;3ff8
	rlca			;3ff9
	and 00fh		;3ffa
	and (ix+000h)		;3ffc   ; con la mascara
	or (hl)			;3fff
	ld (hl),a			;4000   ; al bufer
	dec de			;4001   ; hacia atras en el dibujo
	inc hl			;4002   ; adelante en el bufer
	djnz L_3FD0		;4003
	ret			;4005
bajar_fila_hl:		; HL + 32 (con acarreo)
	push af			;4006   ; HL + 32
	ld a,l			;4007
	add a,020h		;4008
	ld l,a			;400a
	jr nc,L_400E		;400b   ; pasa de pagina
	inc h			;400d
L_400E:
	pop af			;400e
	ret			;400f
fondo_quieto:		; El fondo no se ha movido en este cuadro (0xA040 = 0)
	xor a			;4010
	ld (0a040h),a		;4011   ; 0xA040 medias columnas que se ha movido el fondo
	ret			;4014
fondo_avanza:		; El fondo avanza 0xA037 medias columnas: corre el bufer y mete las columnas nuevas por la derecha
	call tope_derecho		;4015   ; tope_derecho: No deja pasar del final (0x07C0)
	ld a,(0a037h)		;4018   ; 0xA037 lo que avanza el fondo en el cuadro
	neg		;401b
	ld (0a040h),a		;401d   ; 0xA040 medias columnas que se ha movido el fondo
	call corre_izquierda		;4020   ; corre_izquierda: Corre el bufer a la izquierda lo que avanza el fondo (bytes enteros y
	ld bc,(0a036h)		;4023   ; 0xA036 lo que avanza el fondo
L_4027:
	push bc			;4027   ; una media columna mas
	ld ix,0a0d6h		;4028   ; 0xA0D6 la tira de caracteres del fondo, columna 0x20
	ld a,(0a033h)		;402c   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld (09fe5h),a		;402f   ; 0x9FE5 media columna del pintado del fondo
	ld hl,0b000h		;4032   ; la columna nueva del bufer: por la derecha
	ld a,040h		;4035
	sub b			;4037
	ld e,a			;4038
	ld d,000h		;4039
	add hl,de			;403b
	ex de,hl			;403c
	ld a,010h		;403d   ; 16 caracteres de alto
	call pinta_columna		;403f   ; pinta_columna: Pinta A caracteres de la columna IX del fondo en el bufer DE (enteros
	ld hl,(0a033h)		;4042   ; el fondo avanza
	inc hl			;4045
	ld (0a033h),hl		;4046   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	bit 0,l		;4049   ; cada dos medias columnas
	push hl			;404b
	call z,columna_nueva_der		;404c   ; columna_nueva_der: La tira de caracteres del fondo (0xC500) corre una columna y se mete l
	pop hl			;404f
	ld de,007c0h		;4050   ; 0x07C0: el final del nivel
	or a			;4053   ; al final del nivel?
	sbc hl,de		;4054
	jr nz,L_405E		;4056
	xor a			;4058   ; bit 3 de 0xA03F: no se avanza mas
	set 3,a		;4059
	ld (0a03fh),a		;405b   ; 0xA03F topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
L_405E:
	pop bc			;405e
	djnz L_4027		;405f
	ret			;4061
tope_derecho:		; No deja pasar del final (0x07C0)
	ld hl,(0a033h)		;4062   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld de,(0a037h)		;4065   ; 0xA037 lo que avanza el fondo en el cuadro
	ld d,000h		;4069
	add hl,de			;406b
	ld de,007c0h		;406c
	sbc hl,de		;406f
	ret c			;4071
	ret z			;4072
	ld a,(0a037h)		;4073   ; 0xA037 lo que avanza el fondo en el cuadro
	sub l			;4076
	ld (0a037h),a		;4077   ; 0xA037 lo que avanza el fondo en el cuadro
	ret			;407a
fondo_retrocede:		; El fondo retrocede: corre el bufer a la derecha y mete columnas por la izquierda
	call tope_izquierdo		;407b   ; tope_izquierdo: No deja pasar del principio
	ld a,(0a037h)		;407e   ; 0xA037 lo que avanza el fondo en el cuadro
	ld (0a040h),a		;4081   ; 0xA040 medias columnas que se ha movido el fondo
	call corre_derecha		;4084   ; corre_derecha: Corre el bufer a la derecha lo que retrocede el fondo
	ld bc,(0a036h)		;4087   ; 0xA036 lo que avanza el fondo
L_408B:
	push bc			;408b
	ld ix,0a0b5h		;408c
	ld a,(0a033h)		;4090   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	xor 001h		;4093
	ld (09fe5h),a		;4095   ; 0x9FE5 media columna del pintado del fondo
	bit 0,a		;4098
	jr nz,L_409E		;409a
	inc ix		;409c
L_409E:
	ld de,0b000h		;409e
	ld a,0ffh		;40a1
	add a,b			;40a3
	ld e,a			;40a4
	ld a,010h		;40a5
	call pinta_columna		;40a7   ; pinta_columna: Pinta A caracteres de la columna IX del fondo en el bufer DE (enteros
	ld hl,(0a033h)		;40aa   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	dec hl			;40ad
	ld (0a033h),hl		;40ae   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	bit 0,l		;40b1
	push hl			;40b3
	call nz,columna_nueva_izq		;40b4   ; columna_nueva_izq: La tira de caracteres corre a la derecha y se mete la columna nueva a
	pop hl			;40b7
	ld a,l			;40b8
	or h			;40b9
	jr nz,L_40C2		;40ba
	xor a			;40bc   ; en el principio: bit 2 de 0xA03F
	set 2,a		;40bd
	ld (0a03fh),a		;40bf   ; 0xA03F topes del fondo (bit 2 principio, 3 final; 4/5 sentido)
L_40C2:
	pop bc			;40c2
	djnz L_408B		;40c3
	ret			;40c5
tope_izquierdo:		; No deja pasar del principio
	ld hl,(0a033h)		;40c6   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld de,(0a037h)		;40c9   ; 0xA037 lo que avanza el fondo en el cuadro
	ld d,000h		;40cd
	or a			;40cf
	sbc hl,de		;40d0
	ret nc			;40d2
	ret z			;40d3
	ld a,(0a037h)		;40d4   ; 0xA037 lo que avanza el fondo en el cuadro
	add a,l			;40d7
	ld (0a037h),a		;40d8   ; 0xA037 lo que avanza el fondo en el cuadro
	ret			;40db
corre_izquierda:		; Corre el bufer a la izquierda lo que avanza el fondo (bytes enteros y medio byte)
	ld a,(0a037h)		;40dc   ; de medio en medio
	cp 001h		;40df
	jr z,corre_medio_izq		;40e1
	srl a		;40e3   ; bytes enteros, y medio si es impar
	jr nc,corre_bytes_izq		;40e5
	call corre_bytes_izq		;40e7   ; corre_bytes_izq: Corre el bufer entero A bytes a la izquierda (ldir)
	jp corre_medio_izq		;40ea   ; corre_medio_izq: Corre las 128 filas medio byte a la izquierda (0x439F)
corre_bytes_izq:		; Corre el bufer entero A bytes a la izquierda (ldir)
	ld c,a			;40ed   ; desde 0xB000 + A
	ld b,000h		;40ee
	ld hl,0b000h		;40f0
	add hl,bc			;40f3
	ld de,0b000h		;40f4
	ld bc,01000h		;40f7   ; 0x1000 - A bytes
	ld c,a			;40fa   ; BC = 0x1000 - A
	xor a			;40fb
	sub c			;40fc
	ld c,a			;40fd
	dec b			;40fe
	ldir		;40ff   ; el bufer entero A bytes atras
	ret			;4101
corre_medio_izq:		; Corre las 128 filas medio byte a la izquierda (0x439F)
	ld hl,0b000h		;4102   ; las 128 filas del bufer
	ld b,080h		;4105
	ld de,00020h		;4107
L_410A:
	push bc			;410a   ; desde el ultimo byte de la fila
	push hl			;410b
	ld bc,0001fh		;410c
	add hl,bc			;410f
	call medio_byte_izq		;4110   ; medio_byte_izq: Corre 32 bytes de una fila medio byte a la izquierda (HL al final de l
	pop hl			;4113
	add hl,de			;4114
	pop bc			;4115
	djnz L_410A		;4116
	ret			;4118
corre_derecha:		; Corre el bufer a la derecha lo que retrocede el fondo
	ld a,(0a037h)		;4119   ; cuanto retrocede
	bit 7,a		;411c
	jr z,L_4122		;411e
	neg		;4120
L_4122:
	cp 001h		;4122
	jr z,corre_medio_der		;4124
	srl a		;4126
	jr nc,corre_bytes_der		;4128
	call corre_bytes_der		;412a   ; corre_bytes_der: Corre el bufer entero A bytes a la derecha (lddr)
	jp corre_medio_der		;412d   ; corre_medio_der: Corre las 128 filas medio byte a la derecha (0x4401)
corre_bytes_der:		; Corre el bufer entero A bytes a la derecha (lddr)
	or a			;4130   ; desde el final del bufer
	ld c,a			;4131
	ld b,000h		;4132
	ld hl,0bfffh		;4134
	sbc hl,bc		;4137
	ld de,0bfffh		;4139
	ld b,00fh		;413c
	ld a,000h		;413e
	sub c			;4140
	ld c,a			;4141
	lddr		;4142   ; hacia atras: el bufer A bytes adelante
	ret			;4144
corre_medio_der:		; Corre las 128 filas medio byte a la derecha (0x4401)
	ld hl,0b000h		;4145
	ld b,080h		;4148
	ld de,00020h		;414a
L_414D:
	push hl			;414d
	call medio_byte_der		;414e   ; medio_byte_der: Corre 32 bytes de una fila medio byte a la derecha (HL al principio)
	pop hl			;4151
	add hl,de			;4152
	djnz L_414D		;4153
	ret			;4155
columna_nueva_der:		; La tira de caracteres del fondo (0xC500) corre una columna y se mete la nueva a la derecha
	ld de,0a0b5h		;4156
	ld hl,0a0b6h		;4159   ; 0xA0B6 la tira de caracteres del fondo
	ld bc,0021fh		;415c
	ldir		;415f
	ld ix,0a0d6h		;4161   ; 0xA0D6 la tira de caracteres del fondo, columna 0x20
	ld de,00020h		;4165
	jp columna_del_mapa		;4168   ; columna_del_mapa: La columna DE del nivel: 8 bloques del mapa de 0x4E72 (fila cada 0x200
columna_nueva_izq:		; La tira de caracteres corre a la derecha y se mete la columna nueva a la izquierda
	ld de,0a2d4h		;416b
	ld hl,0a2d3h		;416e
	ld bc,0021fh		;4171
	lddr		;4174
columna_izq:		; Mete la columna de la izquierda (0xC500)
	ld de,0ffffh		;4176
	ld ix,0a0b5h		;4179
	jp columna_del_mapa		;417d   ; columna_del_mapa: La columna DE del nivel: 8 bloques del mapa de 0x4E72 (fila cada 0x200
pinta_caracter_medio:		; Pinta un caracter del fondo en media columna (mascaras segun 0x9FE5 y 0x4803)
	ex af,af'			;4180
	ld a,(09fe5h)		;4181   ; 0x9FE5 media columna del pintado del fondo
	bit 0,a		;4184
	ld a,(04803h)		;4186   ; 0x4803 media columna impar (0xFF)
	ld b,0f0h		;4189
	ld c,00fh		;418b
	jr z,L_419E		;418d
	ld b,00fh		;418f
	ld c,0f0h		;4191
	bit 0,a		;4193
	jr nz,L_41AA		;4195
	ld b,0f0h		;4197
	ld c,00fh		;4199
	jp L_41A6		;419b
L_419E:
	bit 0,a		;419e
	jr z,L_41AA		;41a0
	ld b,00fh		;41a2
	ld c,0f0h		;41a4
L_41A6:
	ex af,af'			;41a6
	jp pinta_columna_girada		;41a7   ; pinta_columna_girada: Los caracteres de la columna con las mitades cambiadas
L_41AA:
	ex af,af'			;41aa
	jp pinta_columna_entera		;41ab   ; pinta_columna_entera: Los caracteres de la columna, uno debajo de otro (0x100 = 8 filas)
pinta_columna:		; Pinta A caracteres de la columna IX del fondo en el bufer DE (enteros o en media columna)
	ex af,af'			;41ae   ; media columna de la tira par o impar
	ld a,(09fe5h)		;41af   ; 0x9FE5 media columna del pintado del fondo
	bit 0,a		;41b2
	ld b,0f0h		;41b4
	ld c,00fh		;41b6
	jr z,pinta_columna_par		;41b8
	ld b,00fh		;41ba
	ld c,0f0h		;41bc   ; la fila: media columna en el bufer
	srl e		;41be
	jr c,L_41D4		;41c0
	ld b,0f0h		;41c2
	ld c,00fh		;41c4
	jp L_41FA		;41c6
pinta_columna_par:		; Columna par: entera o girada segun el bufer
	srl e		;41c9
	jr nc,L_41D4		;41cb
	ld b,00fh		;41cd
	ld c,0f0h		;41cf
	jp L_41FA		;41d1
L_41D4:
	ex af,af'			;41d4
pinta_columna_entera:		; Los caracteres de la columna, uno debajo de otro (0x100 = 8 filas)
	push bc			;41d5   ; el caracter de la tira
	ex af,af'			;41d6   ; el caracter de la tira
	ld l,(ix+000h)		;41d7
	ld h,000h		;41da   ; 8 bytes por caracter, desde 0x76AF
	add hl,hl			;41dc
	add hl,hl			;41dd
	add hl,hl			;41de
	ld bc,076afh		;41df   ; desde 0x76AF
	add hl,bc			;41e2   ; lo pinta con su mascara
	pop bc			;41e3
	push bc			;41e4
	push de			;41e5   ; el caracter de debajo en la tira (0x22)
	call pinta_8		;41e6   ; pinta_8: Pinta 8 filas de DE en el bufer HL: lo de HL se queda con la mascara C
	ld bc,00022h		;41e9   ; el de debajo en la tira
	add ix,bc		;41ec
	pop de			;41ee
	ld hl,00100h		;41ef   ; 8 filas de pixeles mas abajo en el bufer
	add hl,de			;41f2
	ex de,hl			;41f3   ; uno menos
	pop bc			;41f4
	ex af,af'			;41f5
	dec a			;41f6   ; uno menos
	jr nz,pinta_columna_entera		;41f7
	ret			;41f9
L_41FA:
	ex af,af'			;41fa
pinta_columna_girada:		; Los caracteres de la columna con las mitades cambiadas
	push bc			;41fb   ; el caracter de la tira
	ex af,af'			;41fc   ; el caracter de la tira
	ld l,(ix+000h)		;41fd
	ld h,000h		;4200   ; desde 0x76AF
	add hl,hl			;4202
	add hl,hl			;4203
	add hl,hl			;4204
	ld bc,076afh		;4205   ; desde los caracteres del fondo (0x76AF)
	add hl,bc			;4208   ; con las mitades cambiadas
	pop bc			;4209
	push bc			;420a
	push de			;420b   ; el de debajo en la tira
	call pinta_8_girado		;420c   ; pinta_8_girado: Pinta 8 filas de DE en el bufer HL con las mitades de cada byte cambia
	ld bc,00022h		;420f   ; el de debajo en la tira
	add ix,bc		;4212
	pop de			;4214
	ld hl,00100h		;4215   ; 8 filas mas abajo
	add hl,de			;4218
	ex de,hl			;4219
	pop bc			;421a
	ex af,af'			;421b
	dec a			;421c   ; uno menos
	jr nz,pinta_columna_girada		;421d
	ret			;421f
pinta_columnas_dos:		; Dos medias columnas: enteras o corridas medio caracter
	ex af,af'			;4220   ; media columna impar: corrido
	ld a,(04803h)		;4221   ; 0x4803 media columna impar (0xFF)
	or a			;4224
	jr z,L_422B		;4225
	ex af,af'			;4227
	jp pinta_columna_media		;4228   ; pinta_columna_media: Los caracteres de la columna corridos medio caracter
L_422B:
	ex af,af'			;422b
pinta_columna_sin_mascara:		; Los caracteres de la columna, copiados tal cual
	ex af,af'			;422c
	push de			;422d   ; el caracter
	ld l,(ix+000h)		;422e
	ld h,000h		;4231
	add hl,hl			;4233
	add hl,hl			;4234
	add hl,hl			;4235
	ld bc,076afh		;4236   ; copiado
	add hl,bc			;4239   ; el de debajo
	call copia_8_filas		;423a   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
	ld bc,00022h		;423d
	add ix,bc		;4240
	pop de			;4242
	ld hl,00100h		;4243   ; 8 filas mas abajo
	add hl,de			;4246
	ex de,hl			;4247
	ex af,af'			;4248
	dec a			;4249
	jr nz,pinta_columna_sin_mascara		;424a
	ret			;424c
pinta_columna_media:		; Los caracteres de la columna corridos medio caracter
	ex af,af'			;424d
	push de			;424e   ; el caracter
	ld l,(ix+000h)		;424f
	ld h,000h		;4252
	add hl,hl			;4254
	add hl,hl			;4255
	add hl,hl			;4256
	ld bc,076afh		;4257   ; corrido 4 pixeles
	add hl,bc			;425a   ; el de debajo
	call letra_media		;425b   ; letra_media: La letra HL pintada medio caracter a la derecha: 4 pixeles en el byte
	ld bc,00022h		;425e
	add ix,bc		;4261
	pop de			;4263
	ld hl,00100h		;4264   ; 8 filas mas abajo
	add hl,de			;4267
	ex de,hl			;4268
	ex af,af'			;4269
	dec a			;426a
	jr nz,pinta_columna_media		;426b
	ret			;426d
pinta_fondo:		; Pinta el fondo entero: la tira de 0xC501 (16 filas de 32 caracteres) en el bufer
	ld ix,0a0b6h		;426e   ; la tira de caracteres, desde la columna 1
	ld c,010h		;4272   ; 16 filas de caracteres
	ld de,0b000h		;4274
pinta_fondo_fila:		; Una fila de 32 caracteres
	ld b,020h		;4277
	push de			;4279
pinta_fondo_caracter:		; Un caracter de la tira al bufer
	push bc			;427a
	push de			;427b
	ld l,(ix+000h)		;427c   ; el caracter de la tira
	ld h,000h		;427f   ; sus 8 bytes
	add hl,hl			;4281   ; * 8
	add hl,hl			;4282
	add hl,hl			;4283
	ld bc,076afh		;4284   ; + los dibujos del fondo
	add hl,bc			;4287
	inc ix		;4288   ; copiados al bufer
	call copia_8_filas		;428a   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
	pop de			;428d
	inc de			;428e   ; el siguiente byte del bufer
	pop bc			;428f
	djnz pinta_fondo_caracter		;4290
	pop hl			;4292   ; 8 filas de pixeles mas abajo
	ld de,00100h		;4293   ; 8 filas de pixeles abajo
	add hl,de			;4296
	ex de,hl			;4297
	inc ix		;4298   ; dos mas en la tira (la tira es de 34)
	inc ix		;429a   ; la tira tiene 34 caracteres por fila
	dec c			;429c
	jr nz,pinta_fondo_fila		;429d
	ret			;429f
columna_del_mapa:		; La columna DE del nivel: 8 bloques del mapa de 0x4E72 (fila cada 0x200), cada uno 2 caracteres de 0x5E72
	ld hl,(0a033h)		;42a0   ; la columna de pantalla en medias columnas: el desplazamiento / 2 + DE
	srl h		;42a3   ; / 2
	rr l		;42a5
	add hl,de			;42a7
	ld c,l			;42a8   ; C = la columna de caracteres (su bit 0: el caracter izquierdo o derecho del bloque)
	srl h		;42a9   ; / 2: la columna de bloques en L
	rr l		;42ab
	ld de,04e72h		;42ad   ; la columna en la primera fila del mapa (0x4E72)
	add hl,de			;42b0
	ld b,008h		;42b1
bloque_de_columna:		; Los 8 bloques de la columna, de arriba abajo: dos caracteres por bloque en la tira
	ld a,(hl)			;42b3   ; 8 bloques de alto
	call bloque		;42b4   ; los dos caracteres del bloque
	ld (ix+000h),e		;42b7   ; el de arriba
	ld (ix+022h),d		;42ba   ; el de abajo (0x22 mas alla en la tira)
	ld de,00200h		;42bd   ; la fila siguiente del mapa
	add hl,de			;42c0
	ld de,00044h		;42c1   ; dos filas mas en la tira
	add ix,de		;42c4
	djnz bloque_de_columna		;42c6
	ret			;42c8
bloque:		; Los dos caracteres de la columna C del bloque A: 4 bytes en 0x5E72
	push hl			;42c9
	ld l,a			;42ca   ; el bloque A
	ld h,000h		;42cb
bloque_4:		; 4 bytes por bloque: 0x5E72 + 4*A; con la columna impar, el de la derecha
	add hl,hl			;42cd
	add hl,hl			;42ce
	ld de,05e72h		;42cf
	add hl,de			;42d2   ; 0x5E72: los bloques (arriba-izq, arriba-der, abajo-izq, abajo-der)
	bit 0,c		;42d3
	jr z,bloque_dos		;42d5
	inc hl			;42d7
bloque_dos:		; E = el caracter de arriba y D = el de abajo
	ld e,(hl)			;42d8   ; el caracter de arriba
	inc hl			;42d9
	inc hl			;42da
	ld d,(hl)			;42db   ; el de abajo (2 bytes mas alla)
	pop hl			;42dc
	ret			;42dd
llena_tira:		; Llena la tira de caracteres con las 33 columnas que se ven
	ld ix,0a0b6h		;42de   ; 0xA0B6 la tira de caracteres del fondo
	ld de,00000h		;42e2
	ld b,021h		;42e5
L_42E7:
	push bc			;42e7
	push ix		;42e8
	push de			;42ea
	call columna_del_mapa		;42eb   ; columna_del_mapa: La columna DE del nivel: 8 bloques del mapa de 0x4E72 (fila cada 0x200
	pop de			;42ee
	inc de			;42ef
	pop ix		;42f0
	inc ix		;42f2
	pop bc			;42f4
	djnz L_42E7		;42f5
	jp columna_izq		;42f7   ; columna_izq: Mete la columna de la izquierda (0xC500)
entran_objetos:		; Los objetos aparcados (0x97B1, 6 bytes) que entran en la pantalla se crean en una ficha libre
	ld iy,097b1h		;42fa   ; 0x97B1 la lista de objetos aparcados (6 bytes)
L_42FE:
	ld a,(iy+000h)		;42fe
	cp 0ffh		;4301
	ret z			;4303
	bit 5,a		;4304
	jr z,L_4317		;4306
	call aparcado_a_la_vista		;4308   ; aparcado_a_la_vista: Cy si la X del aparcado IY no esta a la vista
	jr nc,L_4352		;430b
	res 5,(iy+000h)		;430d
	set 7,(iy+000h)		;4311
	jr L_4352		;4315
L_4317:
	bit 7,a		;4317   ; aparcado y en espera?
	jr z,L_4352		;4319
	call aparcado_a_la_vista		;431b   ; aparcado_a_la_vista: Cy si la X del aparcado IY no esta a la vista
	jr c,L_4352		;431e
	call ficha_libre		;4320   ; ficha_libre: IX = la primera ficha libre de las 22 de 0xA305 (Cy si no hay), a cero
	jr c,L_4352		;4323
	set 0,(ix+000h)		;4325   ; el objeto creado
	ld a,(iy+002h)		;4329   ; tipo
	ld (ix+00ah),a		;432c
	ld a,(iy+003h)		;432f   ; Y
	ld (ix+00bh),a		;4332
	ld l,(iy+004h)		;4335   ; X
	ld h,(iy+005h)		;4338
	ld (ix+00ch),l		;433b
	ld (ix+00dh),h		;433e
	push iy		;4341
	pop hl			;4343   ; HL = la ficha
	ld (ix+00eh),l		;4344   ; su entrada de aparcados
	ld (ix+00fh),h		;4347
	ld (iy+000h),000h		;434a   ; la entrada se queda esperando
	set 6,(iy+000h)		;434e
L_4352:
	ld bc,00006h		;4352
	add iy,bc		;4355
	jr L_42FE		;4357
aparcado_a_la_vista:		; Cy si la X del aparcado IY no esta a la vista
	ld a,(iy+001h)		;4359
	ld l,(iy+004h)		;435c
	ld h,(iy+005h)		;435f
	jp a_la_vista		;4362   ; a_la_vista: Cy si la X HL esta fuera de la pantalla mas A a cada lado (0xA033, 0x4
pinta_visor:		; El visor del marcador: la ventana del bufer en la posicion de 0x9FF1
	ld bc,(09ff1h)		;4365   ; 0x9FF1 visor: columna
	call direccion_bufer		;4369   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	jp dibuja_barra		;436c   ; dibuja_barra: La barra: si el reloj corre (0x66A0), sus 20 caracteres desde DE; si n

; ----------------------------------------------------------------------
; DATOS bit_de_columna: Los bits de columna (0x80 ... 0x01) de las variantes
;   del mapa: la parte 2 no tiene variantes y no los lee nadie
;   0x436f..0x4377  (8 bytes)
DATA_bit_de_columna:
	defb 080h,040h,020h,010h,008h,004h,002h,001h	; 436f  .@ .....

; ======================================================================
; CODIGO 0x4377..0x4463  (236 bytes)
; ======================================================================


ficha_libre:		; IX = la primera ficha libre de las 22 de 0xA305 (Cy si no hay), a cero y en uso
	ld ix,0a305h		;4377   ; 0xA305 las 22 fichas de los objetos
	ld de,00010h		;437b
	ld b,016h		;437e
L_4380:
	bit 7,(ix+000h)		;4380   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,L_4399		;4384
	push ix		;4386
	pop hl			;4388   ; HL = la ficha
	ld (hl),000h		;4389
	ld d,h			;438b
	ld e,l			;438c
	inc de			;438d
	ld bc,0000fh		;438e
	ldir		;4391
	set 7,(ix+000h)		;4393   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	or a			;4397
	ret			;4398
L_4399:
	add ix,de		;4399
	djnz L_4380		;439b
	scf			;439d
	ret			;439e
medio_byte_izq:		; Corre 32 bytes de una fila medio byte a la izquierda (HL al final de la fila)
	xor a			;439f   ; entra un 0 por el extremo
	rld		;43a0   ; byte 32 de la fila: su mitad alta sale a la izquierda y entra la baja del de la derecha (A empieza a 0)
	dec l			;43a2   ; al byte de al lado
	rld		;43a3   ; un byte mas
	dec l			;43a5   ; al byte de al lado
	rld		;43a6   ; un byte mas
	dec l			;43a8   ; al byte de al lado
	rld		;43a9   ; un byte mas
	dec l			;43ab   ; al byte de al lado (la fila no cruza de pagina)
	rld		;43ac   ; un byte mas
	dec l			;43ae   ; al byte de al lado
	rld		;43af   ; un byte mas
	dec l			;43b1   ; al byte de al lado
	rld		;43b2   ; un byte mas
	dec l			;43b4   ; al byte de al lado
	rld		;43b5   ; un byte mas
	dec l			;43b7   ; al byte de al lado (la fila no cruza de pagina)
	rld		;43b8   ; un byte mas
	dec l			;43ba   ; al byte de al lado
	rld		;43bb   ; un byte mas
	dec l			;43bd   ; al byte de al lado
	rld		;43be   ; un byte mas
	dec l			;43c0   ; al byte de al lado
	rld		;43c1   ; un byte mas
	dec l			;43c3   ; al byte de al lado (la fila no cruza de pagina)
	rld		;43c4   ; un byte mas
	dec l			;43c6   ; al byte de al lado
	rld		;43c7   ; un byte mas
	dec l			;43c9   ; al byte de al lado
	rld		;43ca   ; un byte mas
	dec l			;43cc   ; al byte de al lado
	rld		;43cd   ; un byte mas
	dec l			;43cf   ; al byte de al lado (la fila no cruza de pagina)
	rld		;43d0   ; un byte mas
	dec l			;43d2   ; al byte de al lado
	rld		;43d3   ; un byte mas
	dec l			;43d5   ; al byte de al lado
	rld		;43d6   ; un byte mas
	dec l			;43d8   ; al byte de al lado
	rld		;43d9   ; un byte mas
	dec l			;43db   ; al byte de al lado (la fila no cruza de pagina)
	rld		;43dc   ; un byte mas
	dec l			;43de   ; al byte de al lado
	rld		;43df   ; un byte mas
	dec l			;43e1   ; al byte de al lado
	rld		;43e2   ; un byte mas
	dec l			;43e4   ; al byte de al lado
	rld		;43e5   ; un byte mas
	dec l			;43e7   ; al byte de al lado (la fila no cruza de pagina)
	rld		;43e8   ; un byte mas
	dec l			;43ea   ; al byte de al lado
	rld		;43eb   ; un byte mas
	dec l			;43ed   ; al byte de al lado
	rld		;43ee   ; un byte mas
	dec l			;43f0   ; al byte de al lado
	rld		;43f1   ; un byte mas
	dec l			;43f3   ; al byte de al lado (la fila no cruza de pagina)
	rld		;43f4   ; un byte mas
	dec l			;43f6   ; al byte de al lado
	rld		;43f7   ; un byte mas
	dec l			;43f9   ; al byte de al lado
	rld		;43fa   ; un byte mas
	dec l			;43fc   ; al byte de al lado
	rld		;43fd   ; un byte mas
	dec l			;43ff   ; al byte de al lado (la fila no cruza de pagina)
	ret			;4400
medio_byte_der:		; Corre 32 bytes de una fila medio byte a la derecha (HL al principio)
	xor a			;4401   ; entra un 0 por el extremo
	rrd		;4402   ; byte 1 de la fila: su mitad baja sale a la derecha y entra la alta del de la izquierda (A empieza a 0)
	inc l			;4404   ; al byte de al lado
	rrd		;4405   ; un byte mas
	inc l			;4407   ; al byte de al lado
	rrd		;4408   ; un byte mas
	inc l			;440a   ; al byte de al lado
	rrd		;440b   ; un byte mas
	inc l			;440d   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;440e   ; un byte mas
	inc l			;4410   ; al byte de al lado
	rrd		;4411   ; un byte mas
	inc l			;4413   ; al byte de al lado
	rrd		;4414   ; un byte mas
	inc l			;4416   ; al byte de al lado
	rrd		;4417   ; un byte mas
	inc l			;4419   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;441a   ; un byte mas
	inc l			;441c   ; al byte de al lado
	rrd		;441d   ; un byte mas
	inc l			;441f   ; al byte de al lado
	rrd		;4420   ; un byte mas
	inc l			;4422   ; al byte de al lado
	rrd		;4423   ; un byte mas
	inc l			;4425   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;4426   ; un byte mas
	inc l			;4428   ; al byte de al lado
	rrd		;4429   ; un byte mas
	inc l			;442b   ; al byte de al lado
	rrd		;442c   ; un byte mas
	inc l			;442e   ; al byte de al lado
	rrd		;442f   ; un byte mas
	inc l			;4431   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;4432   ; un byte mas
	inc l			;4434   ; al byte de al lado
	rrd		;4435   ; un byte mas
	inc l			;4437   ; al byte de al lado
	rrd		;4438   ; un byte mas
	inc l			;443a   ; al byte de al lado
	rrd		;443b   ; un byte mas
	inc l			;443d   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;443e   ; un byte mas
	inc l			;4440   ; al byte de al lado
	rrd		;4441   ; un byte mas
	inc l			;4443   ; al byte de al lado
	rrd		;4444   ; un byte mas
	inc l			;4446   ; al byte de al lado
	rrd		;4447   ; un byte mas
	inc l			;4449   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;444a   ; un byte mas
	inc l			;444c   ; al byte de al lado
	rrd		;444d   ; un byte mas
	inc l			;444f   ; al byte de al lado
	rrd		;4450   ; un byte mas
	inc l			;4452   ; al byte de al lado
	rrd		;4453   ; un byte mas
	inc l			;4455   ; al byte de al lado (la fila no cruza de pagina)
	rrd		;4456   ; un byte mas
	inc l			;4458   ; al byte de al lado
	rrd		;4459   ; un byte mas
	inc l			;445b   ; al byte de al lado
	rrd		;445c   ; un byte mas
	inc l			;445e   ; al byte de al lado
	rrd		;445f   ; un byte mas
	inc l			;4461   ; al byte de al lado
	ret			;4462

; ----------------------------------------------------------------------
; DATOS filas_vram: La direccion en la VRAM de cada fila de puntos de la
;   pantalla
;   0x4463..0x4603  (416 bytes)
DATA_filas_vram:
	defw 00200h,00201h,00202h,00203h,00204h,00205h,00206h,00207h	; 4463
	defw 00300h,00301h,00302h,00303h,00304h,00305h,00306h,00307h	; 4473
	defw 00400h,00401h,00402h,00403h,00404h,00405h,00406h,00407h	; 4483
	defw 00500h,00501h,00502h,00503h,00504h,00505h,00506h,00507h	; 4493
	defw 00600h,00601h,00602h,00603h,00604h,00605h,00606h,00607h	; 44a3
	defw 00700h,00701h,00702h,00703h,00704h,00705h,00706h,00707h	; 44b3
	defw 00800h,00801h,00802h,00803h,00804h,00805h,00806h,00807h	; 44c3
	defw 00900h,00901h,00902h,00903h,00904h,00905h,00906h,00907h	; 44d3
	defw 00a00h,00a01h,00a02h,00a03h,00a04h,00a05h,00a06h,00a07h	; 44e3
	defw 00b00h,00b01h,00b02h,00b03h,00b04h,00b05h,00b06h,00b07h	; 44f3
	defw 00c00h,00c01h,00c02h,00c03h,00c04h,00c05h,00c06h,00c07h	; 4503
	defw 00d00h,00d01h,00d02h,00d03h,00d04h,00d05h,00d06h,00d07h	; 4513
	defw 00e00h,00e01h,00e02h,00e03h,00e04h,00e05h,00e06h,00e07h	; 4523
	defw 00f00h,00f01h,00f02h,00f03h,00f04h,00f05h,00f06h,00f07h	; 4533
	defw 01000h,01001h,01002h,01003h,01004h,01005h,01006h,01007h	; 4543
	defw 01100h,01101h,01102h,01103h,01104h,01105h,01106h,01107h	; 4553
	defw 01200h,01201h,01202h,01203h,01204h,01205h,01206h,01207h	; 4563
	defw 01300h,01301h,01302h,01303h,01304h,01305h,01306h,01307h	; 4573
	defw 01400h,01401h,01402h,01403h,01404h,01405h,01406h,01407h	; 4583
	defw 01500h,01501h,01502h,01503h,01504h,01505h,01506h,01507h	; 4593
	defw 01600h,01601h,01602h,01603h,01604h,01605h,01606h,01607h	; 45a3
	defw 01700h,01701h,01702h,01703h,01704h,01705h,01706h,01707h	; 45b3
	defw 01800h,01801h,01802h,01803h,01804h,01805h,01806h,01807h	; 45c3
	defw 01900h,01901h,01902h,01903h,01904h,01905h,01906h,01907h	; 45d3
	defw 01a00h,01a01h,01a02h,01a03h,01a04h,01a05h,01a06h,01a07h	; 45e3
	defw 01b00h,01b01h,01b02h,01b03h,01b04h,01b05h,01b06h,01b07h	; 45f3

; ----------------------------------------------------------------------
; DATOS volteo: Cada byte con sus dos mitades de 4 puntos dadas la vuelta
;   (desde 0x4683, de -128 a +127)
;   0x4603..0x4703  (256 bytes)
DATA_volteo:
	defb 010h,018h,014h,01ch,012h,01ah,016h,01eh,011h,019h,015h,01dh,013h,01bh,017h,01fh	; 4603  ................
	defb 090h,098h,094h,09ch,092h,09ah,096h,09eh,091h,099h,095h,09dh,093h,09bh,097h,09fh	; 4613  ................
	defb 050h,058h,054h,05ch,052h,05ah,056h,05eh,051h,059h,055h,05dh,053h,05bh,057h,05fh	; 4623  PXT\RZV^QYU]S[W_
	defb 0d0h,0d8h,0d4h,0dch,0d2h,0dah,0d6h,0deh,0d1h,0d9h,0d5h,0ddh,0d3h,0dbh,0d7h,0dfh	; 4633  ................
	defb 030h,038h,034h,03ch,032h,03ah,036h,03eh,031h,039h,035h,03dh,033h,03bh,037h,03fh	; 4643  084<2:6>195=3;7?
	defb 0b0h,0b8h,0b4h,0bch,0b2h,0bah,0b6h,0beh,0b1h,0b9h,0b5h,0bdh,0b3h,0bbh,0b7h,0bfh	; 4653  ................
	defb 070h,078h,074h,07ch,072h,07ah,076h,07eh,071h,079h,075h,07dh,073h,07bh,077h,07fh	; 4663  pxt|rzv~qyu}s{w.
	defb 0f0h,0f8h,0f4h,0fch,0f2h,0fah,0f6h,0feh,0f1h,0f9h,0f5h,0fdh,0f3h,0fbh,0f7h,0ffh	; 4673  ................
	defb 000h,008h,004h,00ch,002h,00ah,006h,00eh,001h,009h,005h,00dh,003h,00bh,007h,00fh	; 4683  ................
	defb 080h,088h,084h,08ch,082h,08ah,086h,08eh,081h,089h,085h,08dh,083h,08bh,087h,08fh	; 4693  ................
	defb 040h,048h,044h,04ch,042h,04ah,046h,04eh,041h,049h,045h,04dh,043h,04bh,047h,04fh	; 46a3  @HDLBJFNAIEMCKGO
	defb 0c0h,0c8h,0c4h,0cch,0c2h,0cah,0c6h,0ceh,0c1h,0c9h,0c5h,0cdh,0c3h,0cbh,0c7h,0cfh	; 46b3  ................
	defb 020h,028h,024h,02ch,022h,02ah,026h,02eh,021h,029h,025h,02dh,023h,02bh,027h,02fh	; 46c3   ($,"*&.!)%-#+'/
	defb 0a0h,0a8h,0a4h,0ach,0a2h,0aah,0a6h,0aeh,0a1h,0a9h,0a5h,0adh,0a3h,0abh,0a7h,0afh	; 46d3  ................
	defb 060h,068h,064h,06ch,062h,06ah,066h,06eh,061h,069h,065h,06dh,063h,06bh,067h,06fh	; 46e3  `hdlbjfnaiemckgo
	defb 0e0h,0e8h,0e4h,0ech,0e2h,0eah,0e6h,0eeh,0e1h,0e9h,0e5h,0edh,0e3h,0ebh,0e7h,0efh	; 46f3  ................

; ----------------------------------------------------------------------
; DATOS siluetas: La tabla de 0x4783 (de -128 a +127) que usa el pintado de
;   los dibujos girados
;   0x4703..0x4803  (256 bytes)
DATA_siluetas:
	defb 03fh,03ch,038h,038h,031h,030h,030h,030h,023h,020h,020h,020h,021h,020h,020h,020h	; 4703  ?<881000#   !   
	defb 007h,004h,000h,000h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 4713  ................
	defb 00fh,00ch,008h,008h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 4723  ................
	defb 007h,004h,000h,000h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 4733  ................
	defb 01fh,01ch,018h,018h,011h,010h,010h,010h,003h,000h,000h,000h,001h,000h,000h,000h	; 4743  ................
	defb 007h,004h,000h,000h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 4753  ................
	defb 00fh,00ch,008h,008h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 4763  ................
	defb 007h,004h,000h,000h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 4773  ................
	defb 0ffh,0fch,0f8h,0f8h,0f1h,0f0h,0f0h,0f0h,0e3h,0e0h,0e0h,0e0h,0e1h,0e0h,0e0h,0e0h	; 4783  ................
	defb 0c7h,0c4h,0c0h,0c0h,0c1h,0c0h,0c0h,0c0h,0c3h,0c0h,0c0h,0c0h,0c1h,0c0h,0c0h,0c0h	; 4793  ................
	defb 08fh,08ch,088h,088h,081h,080h,080h,080h,083h,080h,080h,080h,081h,080h,080h,080h	; 47a3  ................
	defb 087h,084h,080h,080h,081h,080h,080h,080h,083h,080h,080h,080h,081h,080h,080h,080h	; 47b3  ................
	defb 01fh,01ch,018h,018h,011h,010h,010h,010h,003h,000h,000h,000h,001h,000h,000h,000h	; 47c3  ................
	defb 007h,004h,000h,000h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 47d3  ................
	defb 00fh,00ch,008h,008h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 47e3  ................
	defb 007h,004h,000h,000h,001h,000h,000h,000h,003h,000h,000h,000h,001h,000h,000h,000h	; 47f3  ................

; ----------------------------------------------------------------------
; DATOS media_col: 0x4803: 0xFF si el dibujo cae en media columna impar (y
;   0x4804 sin uso)
;   0x4803..0x4805  (2 bytes)
DATA_media_col:
	defb 000h,000h	; 4803

; ======================================================================
; CODIGO 0x4805..0x4e72  (1645 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== CHOQUES, MOVIMIENTO Y AZAR =====
; ----------------------------------------------------------------------
multiplica:		; HL = A * DE
	push bc			;4805
	ld hl,00000h		;4806
	ld b,008h		;4809
L_480B:
	rr a		;480b
	jr nc,L_4810		;480d
	add hl,de			;480f
L_4810:
	rl e		;4810
	rl d		;4812
	djnz L_480B		;4814
	pop bc			;4816
	ret			;4817
azar:		; A = numero al azar (0x9FE1, multiplicador lineal)
	push hl			;4818   ; la semilla
	push de			;4819
	ld de,(09fe1h)		;481a   ; 0x9FE1 la semilla del azar
	ld h,e			;481e
	ld l,0fdh		;481f   ; por 0xFD... resta y arrastra
	ld a,d			;4821
	sbc hl,de		;4822
	sbc a,000h		;4824
	sbc hl,de		;4826
	sbc a,000h		;4828
	ld e,a			;482a
	ld d,000h		;482b
	sbc hl,de		;482d   ; sin desbordar
	jr nc,guarda_azar		;482f
	inc hl			;4831
guarda_azar:		; Guarda la semilla nueva y da su byte bajo
	ld (09fe1h),hl		;4832   ; 0x9FE1 la semilla del azar
	ld a,l			;4835
	pop de			;4836
	pop hl			;4837
	ret			;4838
anima:		; Un paso de la animacion: dibujos de C a B-1, uno cada E+1 cuadros (ix+3); Cy al acabar
	inc b			;4839
	ld a,(ix+009h)		;483a   ; ficha +0x09 el dibujo
	cp c			;483d
	jr c,L_4843		;483e
	cp b			;4840
	jr c,paso_anim		;4841
L_4843:
	ld (ix+009h),c		;4843   ; ficha +0x09 el dibujo
	xor a			;4846
	ld (ix+003h),a		;4847   ; ficha +0x03 cuadros del dibujo
	ret			;484a
ajusta_dibujo:		; Ajusta el dibujo con C (mas) o B (menos): SIN LLAMAR (el mismo trozo que la parte 1 deja en 0x47F4)
	ld a,c			;484b
	or a			;484c
	jr z,L_4855		;484d
	ld a,(ix+009h)		;484f   ; ficha +0x09 el dibujo
	add a,c			;4852
	jr L_4859		;4853
L_4855:
	ld a,(ix+009h)		;4855   ; ficha +0x09 el dibujo
	sub b			;4858
L_4859:
	ld (ix+009h),a		;4859   ; ficha +0x09 el dibujo
	ld (ix+003h),000h		;485c   ; ficha +0x03 cuadros del dibujo
	xor a			;4860
	ret			;4861
paso_anim:		; Cuenta los cuadros del dibujo y pasa al siguiente
	ld a,(ix+003h)		;4862   ; ficha +0x03 cuadros del dibujo
	cp e			;4865
	jr nc,L_486D		;4866
	inc (ix+003h)		;4868   ; ficha +0x03 cuadros del dibujo
	xor a			;486b
	ret			;486c
L_486D:
	ld a,(ix+009h)		;486d   ; ficha +0x09 el dibujo
	inc a			;4870
	cp b			;4871
	jr nc,L_487D		;4872
	ld (ix+009h),a		;4874   ; ficha +0x09 el dibujo
	xor a			;4877
	ld (ix+003h),a		;4878   ; ficha +0x03 cuadros del dibujo
	scf			;487b
	ret			;487c
L_487D:
	dec b			;487d
	ld a,b			;487e
	ld (ix+009h),c		;487f   ; ficha +0x09 el dibujo
	ld (ix+003h),000h		;4882   ; ficha +0x03 cuadros del dibujo
	scf			;4886
	ret			;4887
recupera_aparcado:		; Tipo, Y y X de la entrada de aparcados del objeto: SIN LLAMAR
	ld e,(ix+00eh)		;4888   ; ficha +0x0E su entrada de aparcados (baja)
	ld d,(ix+00fh)		;488b   ; ficha +0x0F su entrada de aparcados (alta)
	ld iy,00000h		;488e
	add iy,de		;4892
	ld a,(iy+002h)		;4894
	ld (ix+00ah),a		;4897   ; ficha +0x0A el tipo
	ld a,(iy+003h)		;489a
	ld (ix+00bh),a		;489d   ; ficha +0x0B la Y
	ld a,(iy+004h)		;48a0
	ld (ix+00ch),a		;48a3   ; ficha +0x0C la X (baja)
	ld a,(iy+005h)		;48a6
	ld (ix+00dh),a		;48a9   ; ficha +0x0D la X (alta)
	ret			;48ac
distancia_x:		; HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ld hl,(0a2f1h)		;48ad   ; 0xA2F1 la X del jugador
distancia_x_hl:		; HL = X - la del objeto (Cy si el objeto esta a la derecha)
	ld e,(ix+00ch)		;48b0   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;48b3   ; ficha +0x0D la X (alta)
	or a			;48b6
	sbc hl,de		;48b7
	ret nc			;48b9
	ex de,hl			;48ba
	ld hl,00000h		;48bb
	or a			;48be
	sbc hl,de		;48bf
	ret			;48c1
distancia_y:		; A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ld a,(0a2f0h)		;48c2   ; 0xA2F0 la Y del jugador
	sub (ix+00bh)		;48c5   ; ficha +0x0B la Y
	ret nc			;48c8
	neg		;48c9
	scf			;48cb
	ret			;48cc
hacia_jugador:		; Velocidad hacia el jugador: dx = +-2 y dy segun la distancia en vertical
	ld c,0feh		;48cd
	set 2,(ix+001h)		;48cf   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;48d3   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_48DE		;48d6
	ld c,002h		;48d8
	res 2,(ix+001h)		;48da   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_48DE:
	ld (ix+007h),c		;48de   ; ficha +0x07 dx
	ld (ix+008h),000h		;48e1   ; ficha +0x08 dy
	call distancia_y		;48e5   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ret z			;48e8
	push af			;48e9
	srl a		;48ea
	srl a		;48ec
	srl a		;48ee
	srl a		;48f0
	or 001h		;48f2
	ld c,a			;48f4
	ld (ix+008h),a		;48f5   ; ficha +0x08 dy
	pop af			;48f8
	ret nc			;48f9
	ld a,c			;48fa
	neg		;48fb
	ld (ix+008h),a		;48fd   ; ficha +0x08 dy
	ret			;4900
mueve_choca_y:		; Choques en vertical segun vaya hacia arriba o abajo
	bit 7,(ix+008h)		;4901   ; ficha +0x08 dy
	jr nz,choca_techo		;4905
choca_suelo:		; Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se queda encima
	res 7,(ix+001h)		;4907   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	res 6,(ix+001h)		;490b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 1,(ix+001h)		;490f   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;4913
	call tamano_objeto		;4914   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	bit 7,(ix+008h)		;4917   ; ficha +0x08 dy
	ret nz			;491b
	ld de,00000h		;491c
	call bloques_7358		;491f   ; bloques_7358: Los bloques de la tabla 0x7358 en la columna del objeto
	ret z			;4922
	ld a,040h		;4923   ; 0x40: bloques que son suelo
	ld (09fe0h),a		;4925   ; 0x9FE0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
L_4928:
	ld e,(ix+00ch)		;4928   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;492b   ; ficha +0x0D la X (alta)
	call siguiente_bloque		;492e   ; siguiente_bloque: El siguiente bloque de la lista
	ret nc			;4931
	ld a,(ix+008h)		;4932   ; ficha +0x08 dy
	cp 004h		;4935
	jr nc,L_493B		;4937
	ld a,004h		;4939
L_493B:
	ld e,a			;493b
	ld a,(09fe9h)		;493c   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	add a,(ix+00bh)		;493f   ; ficha +0x0B la Y
	sub (iy+004h)		;4942
	cp e			;4945
	jr z,L_494A		;4946
	jr nc,L_4928		;4948
L_494A:
	set 6,(ix+001h)		;494a   ; pisa: encima del bloque y apunta el bloque en 0x9FEB
	ld de,(09fe9h)		;494e   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	ld a,(iy+004h)		;4952
	sub e			;4955
	ld (ix+00bh),a		;4956   ; ficha +0x0B la Y
	ld (09febh),iy		;4959   ; 0x9FEB el bloque que pisa
	ret			;495d
choca_techo:		; Subiendo: busca bloque encima; si lo hay, se para debajo (bit 7 de +1)
	res 6,(ix+001h)		;495e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	res 7,(ix+001h)		;4962   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 1,(ix+001h)		;4966   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;496a
	bit 7,(ix+008h)		;496b   ; ficha +0x08 dy
	ret z			;496f
	call tamano_objeto		;4970   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld de,00000h		;4973
	call bloques_7358		;4976   ; bloques_7358: Los bloques de la tabla 0x7358 en la columna del objeto
	ret z			;4979
	ld a,080h		;497a
	ld (09fe0h),a		;497c   ; 0x9FE0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
L_497F:
	ld e,(ix+00ch)		;497f   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;4982   ; ficha +0x0D la X (alta)
	call siguiente_bloque		;4985   ; siguiente_bloque: El siguiente bloque de la lista
	ret nc			;4988
	ld a,(ix+008h)		;4989   ; ficha +0x08 dy
	neg		;498c
	cp 004h		;498e
	jr nc,L_4994		;4990
	ld a,004h		;4992
L_4994:
	ld e,a			;4994
	ld a,(iy+005h)		;4995
	sub (ix+00bh)		;4998   ; ficha +0x0B la Y
	cp e			;499b
	jr nc,L_497F		;499c
	set 7,(ix+001h)		;499e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld a,(iy+005h)		;49a2
	inc a			;49a5
	ld (ix+00bh),a		;49a6   ; ficha +0x0B la Y
	ld (09fedh),iy		;49a9   ; 0x9FED el bloque del techo
	ret			;49ad
choca_lados:		; En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1) y lo apunta en 0x9FEF
	res 5,(ix+001h)		;49ae   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	res 4,(ix+001h)		;49b2   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 1,(ix+001h)		;49b6   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret nz			;49ba
	call tamano_objeto		;49bb   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld de,(09feah)		;49be   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld d,000h		;49c2
	bit 2,(ix+001h)		;49c4   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_49CB		;49c8
	ld e,d			;49ca
L_49CB:
	call bloques_7358		;49cb   ; bloques_7358: Los bloques de la tabla 0x7358 en la columna del objeto
	ret z			;49ce
	ld a,(09fe9h)		;49cf   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	dec a			;49d2
	ld (09fe9h),a		;49d3   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	ld e,(ix+00ch)		;49d6   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;49d9   ; ficha +0x0D la X (alta)
	bit 2,(ix+001h)		;49dc   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_4A05		;49e0
	ld a,001h		;49e2
	ld (09feah),a		;49e4   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld a,010h		;49e7
	ld (09fe0h),a		;49e9   ; 0x9FE0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
	call siguiente_bloque		;49ec   ; siguiente_bloque: El siguiente bloque de la lista
	ret nc			;49ef
	ld l,(iy+002h)		;49f0
	ld h,(iy+003h)		;49f3
	ld (ix+00ch),l		;49f6   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;49f9   ; ficha +0x0D la X (alta)
	set 4,(ix+001h)		;49fc   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (09fefh),iy		;4a00   ; 0x9FEF el bloque del choque de lado
	ret			;4a04
L_4A05:
	ld hl,(09feah)		;4a05   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld h,000h		;4a08
	push hl			;4a0a
	dec hl			;4a0b
	add hl,de			;4a0c
	ex de,hl			;4a0d
	ld a,001h		;4a0e
	ld (09feah),a		;4a10   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld a,020h		;4a13
	ld (09fe0h),a		;4a15   ; 0x9FE0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
	call siguiente_bloque		;4a18   ; siguiente_bloque: El siguiente bloque de la lista
	pop de			;4a1b
	ret nc			;4a1c
	ld l,(iy+000h)		;4a1d
	ld h,(iy+001h)		;4a20
	or a			;4a23
	sbc hl,de		;4a24
	ld (ix+00ch),l		;4a26   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;4a29   ; ficha +0x0D la X (alta)
	set 5,(ix+001h)		;4a2c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (09fefh),iy		;4a30   ; 0x9FEF el bloque del choque de lado
	ret			;4a34
recorre_bloques:		; Recorre los bloques de la columna (0x9FDE) buscando uno de la clase 0x9FE0 que se cruce
	ld iy,(09fdeh)		;4a35   ; 0x9FDE la lista de bloques de la columna
	ld c,(iy+000h)		;4a39   ; el bloque: su direccion en la lista
	ld b,(iy+001h)		;4a3c
	ld iy,00000h		;4a3f
	add iy,bc		;4a43
	ld a,(09fe0h)		;4a45   ; 0x9FE0 clase de bloque buscada (0x40 suelo, 0x80 techo, 0x10/0x20 lados)
	and (iy+006h)		;4a48   ; no es de la clase que se busca
	jr nz,L_4A7F		;4a4b
	ld l,(iy+002h)		;4a4d   ; su X derecha
	ld h,(iy+003h)		;4a50
	or a			;4a53
	sbc hl,de		;4a54   ; el objeto esta a su izquierda?
	jr c,L_4A7F		;4a56
	jr z,L_4A7F		;4a58
	push de			;4a5a
	ld hl,(09feah)		;4a5b   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld h,000h		;4a5e
	add hl,de			;4a60
	ex de,hl			;4a61
	ld l,(iy+000h)		;4a62   ; su X izquierda
	ld h,(iy+001h)		;4a65
	sbc hl,de		;4a68   ; el objeto (mas su ancho) esta a su derecha?
	pop de			;4a6a
	jr nc,L_4A7F		;4a6b
	ld b,(iy+004h)		;4a6d   ; su Y de arriba y de abajo
	ld c,(iy+005h)		;4a70
	ld h,(ix+00bh)		;4a73   ; ficha +0x0B la Y
	ld a,(09fe9h)		;4a76   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	add a,h			;4a79   ; la Y del objeto y la de su pie
	ld l,a			;4a7a
	call se_cruzan		;4a7b   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
	ret c			;4a7e   ; se cruzan: este bloque
L_4A7F:
	or a			;4a7f
	ld hl,09fddh		;4a80   ; 0x9FDD bloques que quedan por mirar en la columna
	dec (hl)			;4a83
	ret z			;4a84
siguiente_bloque:		; El siguiente bloque de la lista
	ld hl,(09fdeh)		;4a85   ; 0x9FDE la lista de bloques de la columna
	inc hl			;4a88
	inc hl			;4a89
	ld (09fdeh),hl		;4a8a   ; 0x9FDE la lista de bloques de la columna
	jr recorre_bloques		;4a8d
bloques_7358:		; Los bloques de la tabla 0x7358 en la columna del objeto
	ld bc,07358h		;4a8f
bloques_de_columna:		; La lista de bloques de la columna del objeto + DE en la tabla BC (una cada 128 puntos)
	ld l,(ix+00ch)		;4a92   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;4a95   ; ficha +0x0D la X (alta)
	add hl,de			;4a98
	sla l		;4a99
	rl h		;4a9b
	ld l,h			;4a9d
	ld h,000h		;4a9e
	add hl,hl			;4aa0
	add hl,bc			;4aa1
	ld a,(hl)			;4aa2
	inc hl			;4aa3
	ld h,(hl)			;4aa4
	ld l,a			;4aa5
	ld a,(hl)			;4aa6
	ld (09fddh),a		;4aa7   ; 0x9FDD bloques que quedan por mirar en la columna
	dec hl			;4aaa
	ld (09fdeh),hl		;4aab   ; 0x9FDE la lista de bloques de la columna
	or a			;4aae
	ret			;4aaf
choque_x:		; Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	ld l,(ix+00ch)		;4ab0   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;4ab3   ; ficha +0x0D la X (alta)
	ld e,a			;4ab6
	ld d,000h		;4ab7
	add hl,de			;4ab9
	ld e,(iy+00ch)		;4aba
	ld d,(iy+00dh)		;4abd
	sbc hl,de		;4ac0
	jr c,L_4AD0		;4ac2
	ld l,c			;4ac4
	ld h,000h		;4ac5
	add hl,de			;4ac7
	ld e,(ix+00ch)		;4ac8   ; ficha +0x0C la X (baja)
	ld d,(ix+00dh)		;4acb   ; ficha +0x0D la X (alta)
	sbc hl,de		;4ace
L_4AD0:
	ccf			;4ad0
	ret			;4ad1
choque_y:		; Cy si se cruzan en vertical
	ld h,(ix+00bh)		;4ad2   ; ficha +0x0B la Y
	add a,h			;4ad5
	ld l,a			;4ad6
	ld b,(iy+00bh)		;4ad7
	ld a,c			;4ada
	add a,b			;4adb
	ld c,a			;4adc
	jp se_cruzan		;4add   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
tamano_objeto:		; 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld l,(ix+00ah)		;4ae0   ; ficha +0x0A el tipo
	ld h,000h		;4ae3
	add hl,hl			;4ae5
	ld de,06e6ah		;4ae6   ; 0x6E6A alto y ancho del jugador (0x20 o 0x0E agachado)
	add hl,de			;4ae9
	ld a,(hl)			;4aea
	ld (09fe9h),a		;4aeb   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	inc hl			;4aee
	ld a,(hl)			;4aef
	ld (09feah),a		;4af0   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ret			;4af3
se_cruzan:		; Cy si los tramos (H, L) y (B, C) se cruzan
	ld a,c			;4af4
	cp h			;4af5
	jr c,L_4AFA		;4af6
	ld a,l			;4af8
	cp b			;4af9
L_4AFA:
	ccf			;4afa
	ret			;4afb
ficha_a_cero:		; La ficha IY a cero y en uso
	push iy		;4afc   ; HL = la ficha
	exx			;4afe
	pop hl			;4aff
	ld (hl),000h		;4b00   ; el primer byte a cero
	ld d,h			;4b02   ; 16 bytes a cero
	ld e,l			;4b03
	inc de			;4b04
	ld bc,0000fh		;4b05
	ldir		;4b08   ; y los 15 de detras
	exx			;4b0a   ; vuelve DE, HL y BC
	set 7,(iy+000h)		;4b0b   ; en uso
	ret			;4b0f
crea_desde:		; Crea en la ficha IY un objeto con los 6 bytes de HL (dy, dx, vy, vx, tipo, dibujo) junto al objeto IX
	call ficha_a_cero		;4b10   ; ficha_a_cero: La ficha IY a cero y en uso
	ld a,(hl)			;4b13   ; dy: la Y del objeto + el primer byte
	add a,(ix+00bh)		;4b14   ; ficha +0x0B la Y
	ld (iy+00bh),a		;4b17
	ld e,(ix+00ch)		;4b1a   ; la X + el segundo (con signo)
	ld d,(ix+00dh)		;4b1d   ; ficha +0x0D la X (alta)
	inc hl			;4b20
	ld c,(hl)			;4b21
	call extiende		;4b22   ; extiende: BC = C con signo
	ex de,hl			;4b25
	add hl,bc			;4b26
	ex de,hl			;4b27   ; vy
	ld (iy+00ch),e		;4b28
	ld (iy+00dh),d		;4b2b   ; vx
	inc hl			;4b2e
	ld a,(hl)			;4b2f   ; mira a la izquierda si vx es negativa
	ld (iy+008h),a		;4b30
	inc hl			;4b33
	ld a,(hl)			;4b34
	ld (iy+007h),a		;4b35
	set 2,(iy+001h)		;4b38
	bit 7,a		;4b3c
	jr nz,crea_tipo		;4b3e
	res 2,(iy+001h)		;4b40
crea_tipo:		; El tipo y el dibujo del objeto creado
	inc hl			;4b44
	ld a,(hl)			;4b45   ; tipo
	ld (iy+00ah),a		;4b46
	inc hl			;4b49   ; dibujo
	ld a,(hl)			;4b4a
	ld (iy+009h),a		;4b4b
	ret			;4b4e
suelta_a305:		; ld iy,0xA305 / ld b,0x16 delante de otra rutina: SIN LLAMAR
	ld iy,0a305h		;4b4f   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;4b53
libre_en_b:		; Desde IY, B fichas
	ld de,00010h		;4b55
	or a			;4b58
libre_mira:		; Mira si la ficha esta en uso
	bit 7,(iy+000h)		;4b59
	ret z			;4b5d
	add iy,de		;4b5e
	djnz libre_mira		;4b60
	scf			;4b62   ; ninguna libre
	ret			;4b63
dispara_objeto:		; Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirando hacia el jugador
	call libre_en_b		;4b64   ; libre_en_b: Desde IY, B fichas
	ret c			;4b67
	call crea_desde		;4b68   ; crea_desde: Crea en la ficha IY un objeto con los 6 bytes de HL (dy, dx, vy, vx, t
	set 2,(iy+001h)		;4b6b
	call distancia_x		;4b6f   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_4B78		;4b72
	res 2,(iy+001h)		;4b74
L_4B78:
	or a			;4b78
	ret			;4b79
busca_tipo:		; Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	ld de,00010h		;4b7a
L_4B7D:
	bit 7,(iy+000h)		;4b7d
	jr z,L_4B87		;4b81
	cp (iy+00ah)		;4b83
	ret z			;4b86
L_4B87:
	add iy,de		;4b87
	djnz L_4B7D		;4b89
	scf			;4b8b
	ret			;4b8c
persigue:		; Velocidad hacia el jugador (la 0x4B11 de la parte 1): SIN LLAMAR
	ld (ix+007h),000h		;4b8d   ; ficha +0x07 dx
	call distancia_x		;4b91   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ex af,af'			;4b94
	ld de,0000ah		;4b95
	or a			;4b98
	sbc hl,de		;4b99
	jr c,L_4BB2		;4b9b
	ex af,af'			;4b9d
	jr nc,L_4BAA		;4b9e
	ld (ix+007h),0ffh		;4ba0   ; ficha +0x07 dx
	set 2,(ix+001h)		;4ba4   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr L_4BB2		;4ba8
L_4BAA:
	res 2,(ix+001h)		;4baa   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+007h),001h		;4bae   ; ficha +0x07 dx
L_4BB2:
	ld (ix+008h),000h		;4bb2   ; ficha +0x08 dy
	call distancia_y		;4bb6   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	jr nc,L_4BC0		;4bb9
L_4BBB:
	ld (ix+008h),0feh		;4bbb   ; ficha +0x08 dy
	ret			;4bbf
L_4BC0:
	ld hl,0a2edh		;4bc0   ; 0xA2ED el dy del jugador
	bit 7,(hl)		;4bc3
	ret nz			;4bc5
	sub 02ah		;4bc6
	ret z			;4bc8
	jr c,L_4BBB		;4bc9
	ld (ix+008h),002h		;4bcb   ; ficha +0x08 dy
	ret			;4bcf
visor_ve_jugador:		; Cy si el jugador esta dentro del visor: el visor se queda con su Y (0x9FF5)
	ld h,014h		;4bd0   ; la columna 0x14 de la pantalla
	ld a,(06e6bh)		;4bd2   ; 0x6E6B ancho del jugador
	add a,h			;4bd5   ; + el ancho del jugador
	ld l,a			;4bd6
	ld a,(09ff1h)		;4bd7   ; 0x9FF1 visor: columna
	ld b,a			;4bda
	add a,008h		;4bdb   ; el visor tiene 8 de ancho
	ld c,a			;4bdd
	call se_cruzan		;4bde   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
	ret nc			;4be1   ; no se cruzan en horizontal
	ld a,(0a2f0h)		;4be2   ; 0xA2F0 la Y del jugador
	ld h,a			;4be5
	ld a,(06e6ah)		;4be6   ; 0x6E6A alto y ancho del jugador (0x20 o 0x0E agachado)
	add a,h			;4be9   ; + el alto del jugador
	ld l,a			;4bea
	ld a,(09ff2h)		;4beb   ; 0x9FF2 visor: fila
	ld b,a			;4bee
	add a,014h		;4bef   ; el visor tiene 0x14 de alto
	ld c,a			;4bf1
	call se_cruzan		;4bf2   ; se_cruzan: Cy si los tramos (H, L) y (B, C) se cruzan
	ret nc			;4bf5   ; no se cruzan en vertical
	ld a,(0a2f0h)		;4bf6   ; 0xA2F0 la Y del jugador
	ld (09ff5h),a		;4bf9   ; el visor va a su fila
	scf			;4bfc
	ret			;4bfd
toca_jugador_ficha:		; La 0x4B82 de la parte 1: SIN LLAMAR
	ld a,(0a2f9h)		;4bfe   ; 0xA2F9 la cuenta del visor
	or a			;4c01
	ret z			;4c02
	bit 6,(ix+000h)		;4c03   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4c07
	call tamano_objeto		;4c08   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld c,003h		;4c0b
	ld a,(09feah)		;4c0d   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld iy,0a2f5h		;4c10   ; 0xA2F5 la ficha del visor
	call choque_x		;4c14   ; choque_x: Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	ret nc			;4c17
	ld c,00ah		;4c18
	ld a,(09fe9h)		;4c1a   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	jp choque_y		;4c1d   ; choque_y: Cy si se cruzan en vertical
toca_jugador:		; Cy si el objeto toca al jugador
	or a			;4c20
	bit 6,(ix+000h)		;4c21   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4c25
	push iy		;4c26
	call tamano_objeto		;4c28   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld bc,(06e6bh)		;4c2b   ; 0x6E6B ancho del jugador
	ld a,(09feah)		;4c2f   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	ld iy,0a2e5h		;4c32   ; 0xA2E5 la ficha del jugador
	call choque_x		;4c36   ; choque_x: Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	jr nc,L_4C45		;4c39
	ld bc,(06e6ah)		;4c3b   ; 0x6E6A alto y ancho del jugador (0x20 o 0x0E agachado)
	ld a,(09fe9h)		;4c3f   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	call choque_y		;4c42   ; choque_y: Cy si se cruzan en vertical
L_4C45:
	pop iy		;4c45
	ret			;4c47
le_dan:		; Cy si le da un misil o una bomba (fichas de 0xA465), IY = el tiro
	or a			;4c48
	bit 6,(ix+000h)		;4c49   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;4c4d
	call tamano_objeto		;4c4e   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld iy,0a465h		;4c51
	ld b,006h		;4c55
L_4C57:
	push bc			;4c57
	bit 7,(iy+000h)		;4c58
	jr z,L_4C7D		;4c5c
	ld l,(iy+00ah)		;4c5e
	ld h,000h		;4c61
	add hl,hl			;4c63
	ld de,06e6ah		;4c64   ; 0x6E6A alto y ancho del jugador (0x20 o 0x0E agachado)
	add hl,de			;4c67
	push hl			;4c68
	inc hl			;4c69
	ld c,(hl)			;4c6a
	ld a,(09feah)		;4c6b   ; 0x9FEA ancho del objeto (tabla 0x6E6A)
	call choque_x		;4c6e   ; choque_x: Cy si se cruzan en horizontal el objeto IX y el IY (anchos A y C)
	pop hl			;4c71
	jr nc,L_4C7D		;4c72
	ld c,(hl)			;4c74
	ld a,(09fe9h)		;4c75   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	call choque_y		;4c78   ; choque_y: Cy si se cruzan en vertical
	jr c,L_4C87		;4c7b
L_4C7D:
	ld de,00010h		;4c7d
	add iy,de		;4c80   ; la ficha siguiente (16 bytes)
	pop bc			;4c82
	djnz L_4C57		;4c83
	or a			;4c85
	ret			;4c86
L_4C87:
	pop bc			;4c87
	ret			;4c88
mata_y_muere:		; call y salto (el principio de la 0x4C3F de la parte 1): SIN LLAMAR
	call mata_al_tocar		;4c89   ; mata_al_tocar: Si toca al jugador, lo mata
	jr muere_borrado		;4c8c
mata_al_tocar:		; Si toca al jugador, lo mata
	call toca_jugador		;4c8e   ; toca_jugador: Cy si el objeto toca al jugador
	ret nc			;4c91
	ld a,(09fd8h)		;4c92   ; 0xFF: ya tocado (o el truco)
	cp 0ffh		;4c95
	ret z			;4c97
	ld a,00ah		;4c98
	ld (0a2e9h),a		;4c9a   ; 0xA2E9 la cuenta del jugador
	ld a,001h		;4c9d
	ld (0a2e7h),a		;4c9f   ; 0xA2E7 el estado del jugador
	ld a,0ffh		;4ca2
	ld (09fd8h),a		;4ca4   ; 0x9FD8 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	ld hl,09f7dh		;4ca7
	call efecto		;4caa   ; efecto: Toca el guion HL en el primer canal libre
	scf			;4cad
nada_3:		; ret
	ret			;4cae

; ----------------------------------------------------------------------
; ===== LO QUE HACEN LOS OBJETOS =====
; ----------------------------------------------------------------------
muere_borrado:		; La 0x4C73 de la parte 1: SIN LLAMAR
	call le_dan		;4caf   ; le_dan: Cy si le da un misil o una bomba (fichas de 0xA465), IY = el tiro
	ret nc			;4cb2
	set 2,(ix+000h)		;4cb3   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	set 2,(iy+000h)		;4cb7
	ld e,032h		;4cbb
	jp L_4DC5		;4cbd
le_da_bomba:		; Cy si le da una bomba (tipo 8): la bomba suena y se va
	call le_dan		;4cc0   ; le_dan: Cy si le da un misil o una bomba (fichas de 0xA465), IY = el tiro
	ret nc			;4cc3
	ld a,(iy+00ah)		;4cc4
	cp 008h		;4cc7
	jr nz,L_4CD0		;4cc9
	call sonido_bomba		;4ccb   ; sonido_bomba: El sonido 0x9D8E por el canal 2
	scf			;4cce
	ret			;4ccf
L_4CD0:
	or a			;4cd0
	ret			;4cd1
recarga_reloj:		; Al tocarlo: se borra y la barra se llena entera (cifra 9 y 20 segmentos)
	call toca_jugador		;4cd2   ; toca_jugador: Cy si el objeto toca al jugador
	ret nc			;4cd5
	set 2,(ix+000h)		;4cd6   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld a,009h		;4cda
	ld (09ffah),a		;4cdc   ; 0x9FFA la cifra de la barra (9)
	ld a,014h		;4cdf
	ld (09ff9h),a		;4ce1   ; 0x9FF9 segmentos de la barra (20)
	jp dibuja_cifra_barra		;4ce4   ; dibuja_cifra_barra: La cifra de la barra (0x9FFA) en el marcador, columna 0x2E, fila 0x98
se_borra_si_le_dan:		; Mata al tocar; si le dan, el tiro se borra
	call mata_al_tocar		;4ce7   ; mata_al_tocar: Si toca al jugador, lo mata
	ret c			;4cea
	call le_da_misil		;4ceb   ; le_da_misil: Cy si le da un tiro que no sea del tipo 7
	ret nc			;4cee
	set 2,(iy+000h)		;4cef
	ret			;4cf3
dos_impactos:		; Mata al tocar; al primer impacto 25 puntos y el tiro estalla; al segundo pasa al tipo 4
	call mata_al_tocar		;4cf4   ; mata_al_tocar: Si toca al jugador, lo mata
	ret c			;4cf7
	call le_da_misil		;4cf8   ; le_da_misil: Cy si le da un tiro que no sea del tipo 7
	ret nc			;4cfb
	inc (ix+006h)		;4cfc   ; ficha +0x06 dato del objeto
	ld e,019h		;4cff
	ld a,(ix+006h)		;4d01   ; ficha +0x06 dato del objeto
	cp 002h		;4d04
	jr z,L_4D0F		;4d06
	ld (iy+00ah),004h		;4d08
	jp L_4DC5		;4d0c
L_4D0F:
	ld a,004h		;4d0f
	jp L_4DB5		;4d11
impacto_por_arriba:		; Mata al tocar; si le dan por encima se borra el tiro (50 puntos); si no, el tiro estalla
	call mata_al_tocar		;4d14   ; mata_al_tocar: Si toca al jugador, lo mata
	ret c			;4d17
	call le_da_misil		;4d18   ; le_da_misil: Cy si le da un tiro que no sea del tipo 7
	ret nc			;4d1b
	ld a,(iy+00bh)		;4d1c
	sub (ix+00bh)		;4d1f   ; ficha +0x0B la Y
	jr c,L_4D2D		;4d22
	cp 00ch		;4d24
	jr c,L_4D2D		;4d26
	ld (iy+00ah),004h		;4d28
	ret			;4d2c
L_4D2D:
	set 2,(iy+000h)		;4d2d
	ld (ix+002h),001h		;4d31   ; ficha +0x02 el estado
	ld e,032h		;4d35
	jp L_4DC5		;4d37
interruptor:		; Un interruptor: si le da una bomba, se enciende su entrada de 0x7161 (por su X)
	ld a,(ix+009h)		;4d3a   ; ficha +0x09 el dibujo
	or a			;4d3d
	ret nz			;4d3e
	call le_da_bomba		;4d3f   ; le_da_bomba: Cy si le da una bomba (tipo 8): la bomba suena y se va
	ret nc			;4d42
	ld (iy+00ah),004h		;4d43
	ld iy,07161h		;4d47
busca_interruptor:		; Busca en la tabla 0x7161 la entrada de su X y la pone a 1
	ld l,(ix+00ch)		;4d4b   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;4d4e   ; ficha +0x0D la X (alta)
	or a			;4d51
	ld e,(iy+001h)		;4d52
	ld d,(iy+002h)		;4d55
	sbc hl,de		;4d58
	jr nz,L_4D61		;4d5a
	ld (iy+000h),001h		;4d5c
	ret			;4d60
L_4D61:
	ld de,00003h		;4d61
	add iy,de		;4d64
	jr busca_interruptor		;4d66
le_da_misil:		; Cy si le da un tiro que no sea del tipo 7
	call le_dan		;4d68   ; le_dan: Cy si le da un misil o una bomba (fichas de 0xA465), IY = el tiro
	ret nc			;4d6b
	ld a,(iy+00ah)		;4d6c
	cp 007h		;4d6f
	scf			;4d71
	ret z			;4d72
	or a			;4d73
	ret			;4d74
mata_y_estalla:		; Si toca al jugador lo mata y pasa al tipo 4 (estalla)
	call mata_al_tocar		;4d75   ; mata_al_tocar: Si toca al jugador, lo mata
	ret nc			;4d78
	ld (ix+00ah),004h		;4d79   ; ficha +0x0A el tipo
	ret			;4d7d
enemigo_6:		; Mata al tocar; si le dan, tipo 6 y 25 puntos
	call mata_al_tocar		;4d7e   ; mata_al_tocar: Si toca al jugador, lo mata
	ret c			;4d81
	call le_da_misil		;4d82   ; le_da_misil: Cy si le da un tiro que no sea del tipo 7
	ret nc			;4d85
	ld a,006h		;4d86
	ld e,019h		;4d88
	jp L_4DB5		;4d8a
enemigo_3:		; Mata al tocar (y se borra); si le dan, tipo 3 y 100 puntos
	call mata_al_tocar		;4d8d   ; mata_al_tocar: Si toca al jugador, lo mata
	jr nc,L_4D97		;4d90
	set 2,(ix+000h)		;4d92   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;4d96
L_4D97:
	call le_dan		;4d97   ; le_dan: Cy si le da un misil o una bomba (fichas de 0xA465), IY = el tiro
	ret nc			;4d9a
	ld e,064h		;4d9b
	ld a,003h		;4d9d
	jr L_4DB5		;4d9f
enemigo_6b:		; Mata al tocar (y se borra); si le dan, tipo 6 y 25 puntos
	call mata_al_tocar		;4da1   ; mata_al_tocar: Si toca al jugador, lo mata
	jr nc,L_4DAB		;4da4
	set 2,(ix+000h)		;4da6   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;4daa
L_4DAB:
	call le_da_misil		;4dab   ; le_da_misil: Cy si le da un tiro que no sea del tipo 7
	ret nc			;4dae
	ld a,006h		;4daf
	ld e,019h		;4db1
	jr L_4DB5		;4db3
L_4DB5:
	set 2,(iy+000h)		;4db5
	ld (ix+00ah),a		;4db9   ; ficha +0x0A el tipo
	xor a			;4dbc
	ld (ix+009h),a		;4dbd   ; ficha +0x09 el dibujo
	ld (ix+002h),a		;4dc0   ; ficha +0x02 el estado
	jr L_4DC5		;4dc3
L_4DC5:
	ld d,000h		;4dc5
	ld hl,(09fffh)		;4dc7   ; 0x9FFF los puntos
	add hl,de			;4dca
	ld (09fffh),hl		;4dcb   ; 0x9FFF los puntos
	jp dibuja_puntos		;4dce   ; dibuja_puntos: Los puntos (0x9FFF) en el marcador, en (0x32, 0x98)
suelta_grupo:		; Suelta el grupo A de la tabla 0x0000 (10 bytes: cuantos, separacion, fichas, objeto)
	call entrada_grupo		;4dd1   ; la entrada del grupo
	call grupo_libre		;4dd4   ; si alguna de sus fichas esta en uso, nada
	ret c			;4dd7
	ld de,00004h		;4dd8
	add iy,de		;4ddb
	push iy		;4ddd
	push hl			;4ddf
	pop iy		;4de0   ; la ficha en HL
	pop hl			;4de2
	ld d,a			;4de3
	ld e,000h		;4de4
grupo_uno:		; Cada objeto del grupo, separados por la cuenta (ix+4)
	push bc			;4de6
	push hl			;4de7
	push de			;4de8
	call crea_desde		;4de9   ; creado
	set 5,(iy+000h)		;4dec   ; no se pinta hasta que salga
	set 2,(iy+001h)		;4df0   ; mira hacia el jugador
	call distancia_x		;4df4   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_4DFD		;4df7
	res 2,(iy+001h)		;4df9
L_4DFD:
	pop de			;4dfd   ; su retraso
	ld (iy+004h),e		;4dfe
	ld a,d			;4e01
	add a,e			;4e02
	ld e,a			;4e03
	ld bc,00010h		;4e04   ; la ficha siguiente
	add iy,bc		;4e07
	pop hl			;4e09
	pop bc			;4e0a
	ld a,b			;4e0b
	ld b,000h		;4e0c
	add hl,bc			;4e0e
	ld b,a			;4e0f
	djnz grupo_uno		;4e10
	or a			;4e12
	ret			;4e13
grupo_libre:		; Cy si alguna de las fichas del grupo esta en uso (bit 7 de cuantos: separacion 6)
	ld l,(iy+002h)		;4e14
	ld h,(iy+003h)		;4e17
	ld b,(iy+000h)		;4e1a
	res 7,b		;4e1d
	ld de,00010h		;4e1f
L_4E22:
	bit 7,(hl)		;4e22   ; una ficha del grupo en uso?
	jr nz,L_4E41		;4e24
	add hl,de			;4e26   ; la siguiente
	djnz L_4E22		;4e27
	ld c,000h		;4e29   ; todas libres
	ld b,(iy+000h)		;4e2b
	bit 7,b		;4e2e   ; bit 7 de cuantos: separacion de 6
	jr z,L_4E36		;4e30
	res 7,b		;4e32
	ld c,006h		;4e34
L_4E36:
	ld l,(iy+002h)		;4e36
	ld h,(iy+003h)		;4e39
	ld a,(iy+001h)		;4e3c
	or a			;4e3f
	ret			;4e40
L_4E41:
	scf			;4e41
	ret			;4e42
entrada_grupo:		; IY = la entrada A de la tabla de grupos (0x7272, palabras)
	add a,a			;4e43   ; 2 bytes por grupo
	ld e,a			;4e44
	ld d,000h		;4e45
	ld iy,07272h		;4e47   ; la tabla de grupos de 0x7272
	add iy,de		;4e4b
	ld e,(iy+000h)		;4e4d   ; la palabra del grupo
	ld d,(iy+001h)		;4e50
	ld iy,00000h		;4e53   ; IY = el grupo
	add iy,de		;4e57
	ret			;4e59
espera_y_vuelve:		; Espera (ix+4) cuadros; luego se pinta otra vez y vuelve al estado 1
	ld a,(ix+004h)		;4e5a   ; ficha +0x04 cuenta
	or a			;4e5d
	jr z,L_4E65		;4e5e
	dec a			;4e60
	ld (ix+004h),a		;4e61   ; ficha +0x04 cuenta
	ret			;4e64
L_4E65:
	res 5,(ix+000h)		;4e65   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	set 1,(ix+000h)		;4e69   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld (ix+002h),001h		;4e6d   ; ficha +0x02 el estado
	ret			;4e71

; ----------------------------------------------------------------------
; DATOS mapa: El nivel: 8 filas de 0x200 bloques de 16 x 16 puntos (el bloque,
;   de 0x5E72)
;   0x4e72..0x5e72  (4096 bytes)
DATA_mapa:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,005h,008h,002h,003h,002h,003h,002h,003h,009h,002h,003h,009h,005h,006h,007h,005h,00ah,008h,009h,002h,003h,005h,008h,005h	; 4e72  ................................
	defb 006h,007h,006h,007h,006h,007h,005h,008h,009h,009h,002h,003h,002h,003h,005h,008h,009h,002h,003h,002h,003h,002h,003h,002h,003h,009h,005h,006h,007h,00bh,00ch,008h	; 4e92  ................................
	defb 00dh,00eh,00fh,00bh,00ch,007h,00dh,010h,011h,00bh,00ch,008h,00dh,00eh,00fh,00bh,00ch,007h,00bh,00ch,008h,00dh,001h,00dh,010h,011h,009h,005h,006h,007h,00bh,00ch	; 4eb2  ................................
	defb 007h,00dh,001h,00bh,00ch,008h,00bh,00ch,007h,009h,005h,006h,007h,00dh,00eh,00fh,002h,003h,002h,003h,002h,003h,002h,003h,009h,00dh,010h,011h,00dh,00eh,00fh,00bh	; 4ed2  ................................
	defb 00ch,007h,00dh,001h,00bh,00ch,007h,005h,012h,008h,009h,00dh,00eh,00fh,00dh,00fh,00bh,00ch,008h,00bh,00ch,007h,00dh,00eh,00fh,00dh,001h,00dh,010h,011h,00dh,013h	; 4ef2  ................................
	defb 005h,014h,008h,005h,014h,008h,00dh,010h,011h,009h,015h,016h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h	; 4f12  ................................
	defb 017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,019h,01ah,01bh,017h,018h,017h,018h,019h,004h,01ch,01dh,004h,01ch,004h,01bh,017h,018h,017h,018h,019h	; 4f32  ................................
	defb 01eh,01bh,017h,018h,017h,018h,019h,01eh,01fh,01bh,017h,018h,017h,018h,017h,018h,019h,016h,020h,016h,021h,022h,023h,023h,023h,023h,023h,016h,023h,023h,023h,023h	; 4f52  .................. .!"#####.####
	defb 023h,023h,023h,024h,021h,01bh,017h,018h,017h,018h,017h,018h,017h,018h,019h,025h,01ch,01eh,025h,01ch,025h,026h,026h,026h,026h,026h,01fh,01bh,017h,019h,004h,01ch	; 4f72  ###$!..........%..%.%&&&&&......
	defb 004h,01bh,017h,019h,01bh,017h,019h,016h,004h,021h,021h,004h,01ah,004h,021h,027h,01eh,01bh,018h,019h,028h,029h,027h,028h,01bh,018h,019h,028h,025h,025h,01eh,02ah	; 4f92  .........!!...!'....()'(...(%%.*
	defb 02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,01eh,004h,004h,01bh,017h,018h,017h,018h,019h,016h,01bh,017h,018h,017h	; 4fb2  ******************..............
	defb 018h,019h,004h,02bh,02ch,022h,023h,023h,023h,023h,024h,01bh,018h,019h,004h,004h,02dh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh	; 4fd2  ...+,"####$.....-...............
	defb 02eh,02eh,02fh,004h,005h,00ah,008h,00bh,00ch,007h,00bh,00ch,007h,01ch,00bh,00ch,008h,00dh,00eh,00fh,00dh,001h,00bh,00ch,008h,005h,012h,008h,00bh,00ch,007h,00dh	; 4ff2  ../.............................
	defb 00eh,00fh,00dh,001h,005h,012h,008h,00bh,00ch,007h,00bh,00ch,008h,00bh,00ch,008h,00bh,00ch,007h,005h,008h,005h,012h,008h,00dh,010h,011h,00dh,00eh,00fh,01bh,017h	; 5012  ................................
	defb 018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,019h,004h,01ch,004h,004h,004h,01ch,004h,004h,030h,004h,01ch,004h,004h,004h,01ch,004h,004h,031h,01ah,004h	; 5032  ....................0........1..
	defb 031h,01bh,017h,018h,017h,018h,017h,018h,017h,018h,017h,017h,018h,017h,018h,019h,01bh,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,019h,01dh,032h	; 5052  1..............................2
	defb 033h,004h,034h,035h,004h,004h,036h,037h,038h,004h,034h,035h,034h,035h,034h,035h,004h,034h,035h,004h,004h,039h,03ah,004h,038h,004h,004h,034h,035h,004h,004h,03bh	; 5072  3.45..678.454545.45..9:.8..45..;
	defb 03ch,004h,036h,037h,039h,004h,03ah,004h,038h,004h,034h,035h,034h,035h,004h,004h,03dh,03eh,03dh,03eh,004h,034h,035h,034h,035h,004h,004h,039h,004h,004h,03fh,038h	; 5092  <.679.:.8.4545..=>=>.4545..9..?8
	defb 040h,040h,004h,004h,041h,004h,040h,004h,042h,004h,03fh,038h,040h,040h,004h,004h,043h,038h,004h,044h,004h,040h,038h,040h,004h,042h,004h,004h,036h,037h,004h,041h	; 50b2  @@..A.@.B.?8@@..C8.D.@8@.B..67.A
	defb 038h,040h,004h,004h,044h,004h,004h,043h,004h,004h,038h,036h,037h,040h,040h,004h,034h,035h,034h,035h,034h,035h,034h,035h,004h,040h,004h,042h,040h,040h,004h,004h	; 50d2  8@..D..C..867@@.45454545.@.B@@..
	defb 041h,03ah,040h,004h,004h,043h,004h,004h,004h,038h,004h,040h,040h,004h,045h,004h,004h,044h,03ah,004h,041h,004h,040h,040h,004h,040h,004h,046h,047h,042h,048h,049h	; 50f2  A:@..C...8.@@.E..D:.A.@@.@.FGBHI
	defb 004h,015h,04ah,004h,015h,004h,046h,047h,042h,004h,015h,016h,025h,025h,025h,04bh,025h,025h,025h,025h,025h,01eh,026h,026h,026h,026h,04ch,01ah,026h,026h,026h,026h	; 5112  ..J...FGB...%%%K%%%%%.&&&&L.&&&&
	defb 01eh,031h,04dh,04eh,01ch,04dh,04eh,01ch,04dh,04eh,030h,004h,004h,01ah,004h,004h,04dh,04eh,030h,01bh,017h,018h,017h,018h,017h,018h,019h,01fh,04fh,050h,01fh,004h	; 5132  .1MN.MN.MN0.....MN0.........OP..
	defb 051h,004h,01ch,04dh,04eh,01ch,004h,051h,01fh,004h,028h,04dh,04eh,04dh,04eh,028h,004h,016h,020h,016h,022h,023h,023h,023h,023h,023h,024h,016h,052h,004h,027h,020h	; 5152  Q..MN..Q..(MNMN(.. ."#####$.R.' 
	defb 004h,004h,053h,021h,022h,023h,023h,023h,023h,016h,023h,023h,023h,054h,053h,01bh,017h,018h,017h,018h,019h,055h,055h,055h,055h,055h,01fh,004h,030h,004h,01bh,018h	; 5172  ..S!"####.###TS......UUUUU..0...
	defb 019h,027h,030h,004h,052h,01ah,004h,016h,020h,021h,021h,027h,02bh,02ch,021h,004h,051h,004h,01dh,004h,04fh,050h,004h,04fh,027h,004h,004h,04fh,004h,004h,051h,056h	; 5192  .'0.R... !!'+,!.Q...OP.O'..O..QV
	defb 056h,056h,056h,057h,056h,058h,059h,05ah,056h,057h,056h,056h,056h,056h,056h,057h,056h,058h,051h,004h,004h,004h,028h,029h,027h,028h,004h,016h,004h,028h,029h,004h	; 51b2  VVVWVXYZVWVVVVVWVXQ...()'(...().
	defb 028h,004h,027h,05bh,05ch,004h,004h,020h,052h,004h,021h,004h,030h,027h,004h,004h,05dh,05eh,05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h	; 51d2  (.'[\.. R.!.0'..]^_`_`_`_`_`_`_`
	defb 05fh,060h,061h,004h,004h,004h,004h,038h,043h,004h,004h,041h,004h,030h,004h,03fh,004h,040h,040h,004h,040h,004h,004h,044h,03ah,004h,004h,004h,004h,043h,004h,040h	; 51f2  _`a....8C..A.0.?.@@.@..D:....C.@
	defb 040h,004h,040h,004h,02bh,02ch,038h,004h,041h,004h,004h,044h,03ah,004h,03fh,004h,004h,041h,004h,062h,063h,064h,03ah,004h,040h,004h,042h,040h,040h,004h,004h,04dh	; 5212  @.@.+,8.A..D:.?..A.bcd:.@.B@@..M
	defb 04eh,004h,053h,004h,052h,04dh,04eh,052h,052h,04dh,04eh,01bh,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,017h,018h,019h,031h,02bh,02ch	; 5232  N.S.RMNRRMN..................1+,
	defb 031h,004h,004h,004h,016h,020h,016h,020h,016h,020h,016h,020h,016h,020h,016h,004h,004h,04dh,04eh,04dh,04eh,004h,027h,030h,004h,04dh,04eh,04dh,04eh,004h,01dh,032h	; 5252  1.... . . . . ...MNMN.'0.MNMN..2
	defb 065h,066h,004h,067h,004h,004h,03ah,039h,004h,004h,03dh,03eh,004h,034h,068h,03eh,004h,004h,067h,004h,004h,036h,037h,069h,06ah,004h,004h,03dh,03eh,004h,004h,036h	; 5272  ef.g..:9..=>.4h>..g..67ij..=>..6
	defb 037h,03bh,06bh,03ch,036h,037h,004h,004h,004h,004h,004h,034h,068h,03eh,03dh,06ch,034h,035h,034h,035h,004h,004h,067h,03dh,03eh,004h,004h,036h,037h,004h,004h,004h	; 5292  7;k<67.....4h>=l4545..g=>..67...
	defb 038h,004h,069h,06ah,004h,004h,03ah,004h,004h,038h,004h,004h,004h,004h,03ah,004h,004h,004h,038h,004h,069h,06ah,004h,004h,004h,03ah,004h,004h,004h,039h,004h,004h	; 52b2  8.ij..:..8....:...8.ij...:...9..
	defb 004h,038h,004h,004h,004h,004h,004h,004h,03ah,004h,004h,038h,039h,004h,038h,004h,004h,067h,004h,034h,068h,03eh,03dh,03eh,004h,004h,004h,004h,03ah,004h,038h,004h	; 52d2  .8......:..89.8..g.4h>=>....:.8.
	defb 004h,004h,004h,038h,004h,004h,004h,03ah,004h,004h,004h,004h,004h,004h,004h,03ah,004h,004h,004h,004h,004h,038h,004h,004h,02dh,02eh,02eh,02eh,02eh,02eh,02eh,02eh	; 52f2  ...8...:.......:.....8..-.......
	defb 02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02fh,004h,004h,030h,004h,004h,004h,04bh,004h,051h,055h,055h,055h,055h,04ch,01ah,055h,055h,055h,055h	; 5312  ............/..0...K.QUUUUL.UUUU
	defb 051h,031h,004h,01bh,017h,018h,017h,018h,019h,004h,030h,004h,004h,01ah,004h,06dh,004h,004h,030h,004h,01ah,004h,01dh,004h,02bh,02ch,004h,01fh,04fh,029h,01fh,004h	; 5332  Q1........0....m..0.....+,..O)..
	defb 06eh,004h,030h,004h,004h,030h,004h,06eh,01fh,004h,04fh,06dh,004h,004h,004h,04fh,004h,016h,020h,016h,020h,004h,053h,027h,052h,052h,021h,016h,053h,004h,052h,004h	; 5352  n.0..0.n..Om...O.. . .S'RR!.S.R.
	defb 053h,027h,052h,021h,06fh,023h,023h,023h,023h,016h,053h,004h,052h,004h,027h,020h,004h,06eh,020h,053h,004h,052h,020h,004h,053h,052h,01fh,053h,030h,004h,027h,030h	; 5372  S'R!o####.S.R.' .n S.R .SR.S0.'0
	defb 053h,004h,030h,020h,004h,02bh,02ch,016h,004h,021h,021h,004h,070h,05ch,021h,004h,06eh,027h,01dh,004h,071h,050h,072h,073h,004h,004h,027h,04fh,004h,004h,06eh,056h	; 5392  S.0 .+,..!!.p\!.n'..qPrs..'O..nV
	defb 056h,056h,058h,074h,075h,059h,076h,077h,058h,074h,056h,056h,056h,056h,058h,074h,075h,059h,06eh,004h,004h,027h,04fh,050h,004h,04fh,004h,016h,027h,04fh,050h,004h	; 53b2  VVXtuYvwXtVVVVXtuYn..'OP.O..'OP.
	defb 04fh,04bh,004h,01ah,053h,027h,052h,052h,053h,052h,021h,027h,030h,004h,004h,004h,078h,079h,079h,079h,07ah,079h,07ah,079h,079h,07ah,079h,079h,07ah,079h,079h,07ah	; 53d2  OK..S'RRSR!'0...xyyyzyzyyzyyzyyz
	defb 079h,079h,07bh,004h,004h,004h,004h,004h,004h,03ah,004h,004h,004h,030h,004h,004h,038h,004h,004h,004h,004h,004h,004h,004h,004h,038h,004h,004h,004h,004h,004h,038h	; 53f2  yy{......:...0..8........8.....8
	defb 004h,004h,03ah,004h,05bh,05ch,004h,004h,004h,004h,038h,004h,004h,004h,004h,03ah,004h,004h,004h,004h,030h,004h,004h,038h,004h,004h,004h,03ah,004h,004h,004h,004h	; 5412  ..:.[\....8....:....0..8...:....
	defb 004h,004h,004h,020h,004h,027h,052h,020h,053h,004h,07ch,004h,004h,030h,004h,053h,004h,020h,004h,052h,030h,052h,053h,053h,004h,052h,030h,004h,004h,031h,070h,05ch	; 5432  ... .'R S.|..0.S. .R0RSS.R0..1p\
	defb 031h,004h,004h,02dh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02fh,004h,004h,027h,07dh,004h,07ch,004h,030h,004h,07dh,004h,07ch,004h,027h,01dh,032h	; 5452  1..-.........../..'}.|.0.}.|.'.2
	defb 07eh,07fh,03dh,03eh,004h,004h,03bh,03ch,004h,004h,034h,035h,004h,004h,080h,081h,004h,03dh,03eh,004h,082h,083h,03ch,036h,037h,038h,004h,034h,035h,004h,084h,085h	; 5472  ~.=>..;<..45.....=>...<678.45...
	defb 086h,03ch,038h,004h,03bh,03ch,004h,03ah,004h,004h,081h,004h,080h,03dh,03eh,034h,035h,034h,068h,03eh,004h,03dh,03eh,034h,035h,004h,004h,03bh,03ch,038h,004h,03ah	; 5492  .<8.;<.:.....=>454h>.=>45..;<8.:
	defb 004h,004h,036h,037h,038h,004h,004h,004h,004h,004h,038h,004h,004h,004h,004h,004h,004h,087h,088h,038h,036h,037h,03ah,004h,004h,004h,038h,004h,03bh,03ch,004h,038h	; 54b2  ..678.....8........867:...8.;<.8
	defb 004h,004h,03ah,004h,087h,088h,038h,004h,004h,004h,004h,03bh,03ch,03ah,004h,004h,03dh,03eh,004h,004h,080h,004h,034h,035h,004h,082h,083h,038h,004h,004h,004h,038h	; 54d2  ..:...8....;<:..=>....45...8...8
	defb 004h,004h,004h,004h,004h,087h,088h,004h,004h,004h,03ah,004h,038h,004h,004h,004h,004h,004h,038h,004h,004h,004h,004h,004h,05dh,05eh,05fh,060h,05fh,060h,05fh,060h	; 54f2  ..........:.8.....8.....]^_`_`_`
	defb 05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h,061h,004h,004h,030h,004h,004h,004h,030h,004h,06eh,07dh,004h,07ch,004h,04ch,01ah,004h,07dh,004h,07ch	; 5512  _`_`_`_`_`_`a..0...0.n}.|.L..}.|
	defb 06eh,031h,06dh,07dh,004h,07ch,004h,004h,004h,06dh,030h,004h,004h,02bh,02ch,07dh,004h,07ch,030h,004h,01ah,004h,01dh,004h,05bh,05ch,004h,01fh,028h,050h,01fh,004h	; 5532  n1m}.|...m0..+,}.|0.....[\..(P..
	defb 01eh,004h,030h,004h,004h,030h,004h,01eh,01fh,004h,028h,004h,004h,04bh,004h,04fh,004h,016h,020h,016h,052h,053h,004h,020h,052h,027h,021h,016h,004h,020h,004h,027h	; 5552  ..0..0....(..K.O.. .RS. R'!.. .'
	defb 004h,020h,004h,021h,021h,004h,004h,004h,027h,016h,004h,020h,004h,027h,052h,004h,053h,01eh,052h,053h,020h,052h,004h,027h,027h,053h,01fh,004h,030h,004h,052h,030h	; 5572  . .!!...'.. .'R.S.RS R.''S..0.R0
	defb 004h,020h,030h,004h,027h,070h,05ch,016h,004h,021h,022h,023h,024h,004h,021h,027h,01eh,004h,01dh,004h,089h,050h,08ah,027h,08bh,08ch,08dh,04fh,004h,004h,01eh,056h	; 5592  . 0.'p\..!"#$.!'.....P.'...O...V
	defb 056h,056h,056h,08eh,058h,08eh,08eh,08eh,056h,08eh,056h,056h,056h,056h,056h,08eh,058h,08eh,01eh,004h,004h,004h,071h,050h,072h,073h,004h,016h,004h,071h,050h,072h	; 55b2  VVV.X...V.VVVVV.X.....qPrs...qPr
	defb 073h,030h,004h,01ah,004h,020h,052h,027h,052h,053h,021h,004h,030h,027h,004h,004h,004h,004h,004h,004h,015h,004h,015h,004h,004h,015h,004h,004h,015h,004h,004h,015h	; 55d2  s0... R'RS!.0'..................
	defb 004h,004h,004h,004h,004h,004h,004h,062h,063h,063h,063h,064h,004h,030h,004h,004h,004h,004h,03ah,004h,004h,004h,038h,004h,004h,004h,062h,063h,064h,004h,004h,004h	; 55f2  .......bcccd.0....:...8...bcd...
	defb 004h,038h,004h,004h,01ah,004h,004h,03ah,004h,004h,062h,063h,063h,063h,064h,004h,004h,038h,004h,004h,030h,004h,004h,004h,03ah,004h,038h,004h,004h,004h,004h,004h	; 5612  .8.....:..bcccd..8..0...:.8.....
	defb 004h,004h,052h,004h,053h,052h,052h,004h,053h,020h,004h,004h,027h,030h,004h,004h,020h,004h,020h,004h,030h,004h,027h,053h,020h,004h,030h,004h,004h,031h,004h,004h	; 5632  ..R.SRR.S ..'0.. . .0.'S .0..1..
	defb 031h,004h,004h,05dh,05eh,05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h,061h,004h,004h,04bh,004h,020h,004h,004h,030h,004h,004h,020h,004h,004h,004h,01dh,032h	; 5652  1..]^_`_`_`_`_`a..K. ..0.. ....2
	defb 08fh,004h,067h,004h,004h,004h,039h,038h,082h,090h,03dh,03eh,004h,084h,085h,034h,035h,067h,004h,004h,091h,092h,037h,004h,039h,004h,004h,03dh,03eh,004h,093h,094h	; 5672  ..g...98..=>...45g....7.9..=>...
	defb 069h,06ah,004h,03ah,036h,037h,004h,004h,004h,004h,034h,035h,004h,034h,035h,004h,067h,004h,080h,082h,090h,067h,004h,03dh,03eh,004h,004h,036h,037h,082h,083h,004h	; 5692  ij.:67....45.45.g....g.=>..67...
	defb 004h,038h,004h,039h,004h,004h,004h,004h,038h,004h,069h,06ah,004h,087h,088h,004h,038h,095h,096h,004h,004h,039h,097h,098h,087h,088h,004h,03ah,039h,004h,004h,004h	; 56b2  .8.9....8.ij....8....9.....:9...
	defb 004h,004h,004h,004h,095h,096h,087h,088h,004h,099h,09ah,039h,038h,004h,004h,004h,067h,004h,004h,097h,09bh,09ch,03dh,03eh,004h,091h,092h,004h,004h,03ah,004h,087h	; 56d2  ...........98...g.....=>.....:..
	defb 088h,038h,004h,03ah,004h,095h,096h,004h,004h,09ch,004h,004h,004h,03ah,004h,004h,038h,004h,004h,03ah,004h,004h,004h,004h,078h,079h,079h,079h,079h,079h,07ah,079h	; 56f2  .8.:.........:..8..:....xyyyyyzy
	defb 079h,07ah,079h,079h,07ah,079h,079h,07ah,079h,079h,07ah,079h,07bh,004h,004h,030h,004h,04bh,004h,030h,004h,01eh,004h,020h,004h,02dh,02eh,02eh,02fh,004h,020h,004h	; 5712  yzyyzyyzyyzy{..0.K.0... .-../. .
	defb 01eh,031h,004h,004h,020h,004h,004h,004h,004h,004h,030h,004h,004h,05bh,05ch,004h,020h,004h,030h,004h,01ah,004h,01dh,004h,01ah,004h,06dh,01fh,04fh,050h,01fh,004h	; 5732  .1.. .....0..[\. .0.......m.OP..
	defb 051h,004h,030h,004h,004h,030h,004h,051h,01fh,004h,04fh,09dh,09eh,030h,004h,028h,004h,016h,020h,016h,004h,027h,020h,004h,053h,052h,021h,016h,052h,004h,053h,004h	; 5752  Q.0..0.Q..O..0.(.. ..' .SR!.R.S.
	defb 052h,027h,053h,021h,021h,004h,027h,004h,027h,016h,08bh,08ch,08dh,052h,053h,004h,027h,051h,09dh,09eh,053h,053h,09dh,09eh,09dh,09eh,01fh,027h,030h,020h,004h,030h	; 5772  R'S!!.'.'....RS.'Q..SS.....'0 .0
	defb 052h,004h,030h,004h,09dh,09eh,027h,016h,020h,021h,004h,027h,021h,004h,021h,004h,051h,004h,01dh,027h,004h,09fh,0a0h,004h,0a1h,0a2h,0a3h,028h,004h,004h,051h,0a4h	; 5792  R.0...'. !.'!.!.Q..'.......(..Q.
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,051h,004h,004h,004h,089h,050h,08ah,027h,004h,016h,004h,089h,050h,08ah	; 57b2  ..................Q....P.'....P.
	defb 004h,030h,004h,01ah,052h,004h,020h,052h,004h,027h,021h,027h,030h,004h,004h,004h,004h,004h,02dh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh	; 57d2  .0..R. R.'!'0.....-.............
	defb 02eh,02eh,02eh,02eh,02fh,004h,004h,004h,004h,030h,004h,004h,004h,030h,004h,03ah,004h,004h,004h,087h,088h,004h,004h,004h,004h,038h,004h,030h,004h,004h,03ah,004h	; 57f2  ..../....0...0.:.........8.0..:.
	defb 004h,004h,004h,004h,01ah,004h,03ah,004h,004h,038h,004h,004h,030h,004h,004h,004h,004h,004h,004h,03ah,030h,038h,004h,004h,004h,02bh,02ch,062h,063h,064h,004h,004h	; 5812  ......:..8..0......:08...+,bcd..
	defb 004h,052h,004h,027h,052h,052h,004h,004h,027h,053h,027h,004h,004h,030h,027h,052h,004h,020h,004h,053h,030h,053h,004h,052h,004h,053h,030h,004h,004h,031h,004h,004h	; 5832  .R.'RR..'S'..0'R. .S0S.R.S0..1..
	defb 031h,004h,004h,078h,079h,07ah,079h,07ah,079h,07ah,079h,07ah,079h,07ah,079h,07bh,004h,004h,030h,0a5h,004h,027h,004h,030h,004h,0a5h,004h,027h,004h,004h,01dh,032h	; 5852  1..xyzyzyzyzyzy{..0..'.0...'...2
	defb 0a6h,004h,034h,035h,004h,004h,036h,037h,0a7h,0a8h,034h,035h,004h,0a9h,013h,03dh,03eh,034h,035h,004h,0aah,03bh,03ch,03bh,03ch,0abh,004h,034h,035h,004h,0ach,013h	; 5872  ..45..67..45...=>45..;<;<..45...
	defb 039h,038h,0abh,004h,03bh,03ch,084h,085h,0abh,004h,03dh,03eh,004h,03dh,03eh,03dh,03eh,004h,004h,0a7h,0adh,03eh,004h,034h,035h,004h,004h,03bh,03ch,091h,092h,004h	; 5892  98..;<....=>.=>=>....>.45..;<...
	defb 0abh,004h,03bh,03ch,0aeh,0afh,084h,085h,0b0h,004h,039h,004h,03ah,095h,096h,0b1h,09ah,0b2h,0b3h,03ah,03bh,03ch,0b4h,0b5h,095h,096h,038h,004h,036h,037h,004h,004h	; 58b2  ..;<......9.:......:;<....8.67..
	defb 087h,088h,0b1h,09ah,0b2h,0b3h,095h,096h,038h,0b6h,0b5h,036h,037h,004h,084h,085h,034h,035h,004h,0b4h,0b7h,0b8h,0b9h,035h,004h,0aah,0b1h,09ah,087h,088h,038h,095h	; 58d2  ........8..67...45.....5......8.
	defb 096h,004h,04ah,0b1h,09ah,0b2h,0b3h,087h,088h,0b8h,09ah,084h,085h,004h,038h,0abh,004h,004h,004h,0bah,0bbh,081h,004h,004h,0b1h,09ah,004h,004h,00dh,013h,015h,0b1h	; 58f2  ..J...........8.................
	defb 09ah,015h,004h,0b0h,015h,087h,088h,015h,004h,004h,015h,016h,004h,004h,004h,030h,004h,030h,004h,030h,004h,051h,0a5h,004h,027h,05dh,0bch,060h,061h,0a5h,004h,027h	; 5912  ...............0.0.0.Q..'].`a..'
	defb 051h,031h,004h,0a5h,004h,027h,0bdh,0beh,004h,004h,030h,004h,06dh,01ah,004h,0a5h,004h,027h,030h,004h,02bh,02ch,01dh,004h,01ah,004h,004h,01fh,04fh,029h,01fh,004h	; 5932  Q1...'....0.m....'0.+,......O)..
	defb 06eh,004h,030h,08bh,08dh,030h,004h,06eh,01fh,004h,04fh,0bfh,0c0h,030h,004h,04fh,004h,016h,020h,016h,004h,052h,08bh,08dh,027h,020h,021h,016h,053h,027h,08bh,08ch	; 5952  n.0..0.n..O..0.O.. ..R..' !.S'..
	defb 08dh,004h,052h,021h,021h,004h,004h,0c1h,0c2h,016h,0a1h,0a2h,0a3h,053h,0c1h,0c2h,004h,06eh,0bfh,0c0h,08bh,08dh,0bfh,0c0h,0bfh,0c0h,01fh,004h,030h,004h,053h,030h	; 5972  ..R!!........S...n..........0.S0
	defb 004h,027h,030h,020h,0bfh,0c0h,004h,016h,004h,021h,027h,004h,021h,027h,021h,004h,06eh,004h,0bdh,0beh,0c3h,0c4h,0c4h,0c4h,0c5h,032h,0c6h,0c7h,0c7h,0c7h,0c5h,032h	; 5992  .'0 .....!'.!'!.n........2.....2
	defb 0c6h,0c6h,032h,0c5h,0c5h,032h,0c6h,0c5h,032h,0c6h,0c6h,032h,0c5h,0c5h,032h,0c6h,0c6h,032h,0c5h,0c6h,0c8h,0c1h,0c2h,09fh,0a0h,004h,027h,016h,004h,004h,09fh,0a0h	; 59b2  ..2..2..2..2..2..2........'.....
	defb 027h,030h,004h,01ah,08bh,08ch,08dh,004h,08bh,08dh,021h,08bh,08ch,08dh,004h,004h,004h,004h,05dh,05eh,05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h,05fh,060h	; 59d2  '0........!.......]^_`_`_`_`_`_`
	defb 05fh,060h,05fh,060h,061h,004h,004h,0b0h,004h,030h,004h,038h,004h,030h,0b1h,09ah,004h,09ch,038h,095h,096h,004h,03ah,004h,004h,087h,088h,030h,004h,004h,004h,004h	; 59f2  _`_`a....0.8.0....8...:....0....
	defb 0b1h,09ah,004h,038h,01ah,004h,02bh,02ch,0abh,004h,0aeh,0afh,030h,0aeh,0afh,038h,0abh,004h,087h,088h,030h,0b1h,09ah,038h,004h,05bh,05ch,004h,030h,004h,004h,004h	; 5a12  ...8..+,....0..8....0..8.[\.0...
	defb 0bdh,0beh,0bdh,0beh,0bdh,0beh,0c1h,0c2h,004h,0c1h,0c2h,027h,004h,030h,052h,004h,052h,004h,053h,027h,030h,004h,020h,053h,004h,027h,030h,004h,004h,031h,02bh,02ch	; 5a32  ...........'.0R.R.S'0. S.'0..1+,
	defb 031h,004h,004h,004h,016h,015h,016h,015h,016h,015h,016h,015h,016h,015h,016h,004h,004h,004h,030h,004h,004h,004h,004h,030h,027h,004h,004h,004h,004h,004h,01dh,032h	; 5a52  1.................0....0'......2
	defb 0c9h,0cah,004h,0cbh,0cch,004h,004h,0cdh,0ceh,0cfh,004h,0cbh,0cch,0ceh,004h,0cbh,0cch,004h,0cbh,0cch,0ceh,0cdh,0d0h,0d1h,066h,048h,0d2h,004h,0cbh,0cch,0d3h,0d4h	; 5a72  ........................fH......
	defb 0d1h,066h,048h,0d2h,0cdh,004h,0a9h,013h,048h,0d2h,0cbh,0cch,004h,0cbh,0cch,0cbh,0cch,004h,0cfh,0ceh,0cbh,0cch,0cfh,004h,0cbh,0cch,004h,0cdh,004h,0aah,0cfh,004h	; 5a92  .fH.....H.......................
	defb 048h,0d2h,0d1h,066h,048h,0d5h,093h,094h,0d1h,0d6h,087h,088h,0cfh,0b2h,0b3h,0d7h,0d8h,0d9h,0dah,04ah,087h,088h,0d7h,0d8h,0b2h,0b3h,087h,088h,004h,0cdh,084h,085h	; 5ab2  H..fH..............J............
	defb 0dbh,0dch,0d7h,0ddh,0d9h,0dah,0b2h,0b3h,04ah,0d7h,0d8h,004h,0cdh,004h,0a9h,013h,04ah,0cbh,0cch,0d7h,0d8h,0d7h,0ddh,0cbh,0cch,0ceh,0d7h,0d8h,0dbh,0dch,04ah,0b2h	; 5ad2  ........J.......J.............J.
	defb 0b3h,087h,088h,0d7h,0ddh,0d9h,0dah,0dbh,0dch,0d7h,0d8h,093h,094h,0deh,066h,048h,0d2h,084h,085h,0d1h,0dfh,048h,0e0h,004h,0d7h,0d8h,087h,088h,048h,049h,015h,0d7h	; 5af2  ..............fH.....H......HI..
	defb 0ddh,015h,088h,0d1h,015h,0dbh,0dch,015h,004h,004h,015h,016h,004h,004h,004h,030h,004h,030h,004h,030h,004h,06eh,004h,0e1h,0e2h,0e3h,0e3h,0e3h,0e3h,0e4h,0e5h,004h	; 5b12  ...............0.0.0.n..........
	defb 06eh,031h,0bdh,0beh,0e1h,0e2h,0e3h,0e4h,0e5h,004h,0e6h,004h,004h,01ah,004h,004h,0bdh,0beh,0e6h,004h,05bh,05ch,01dh,004h,01ah,0c1h,0c2h,01fh,04fh,050h,01fh,004h	; 5b32  n1..................[\......OP..
	defb 01eh,004h,0e6h,0a1h,0a3h,0e6h,004h,01eh,01fh,004h,028h,0e7h,0e8h,0bdh,0beh,028h,004h,016h,020h,016h,020h,004h,0a1h,0a3h,052h,004h,021h,016h,027h,053h,0a1h,0a2h	; 5b52  ..........(....(.. . ...R.!.'S..
	defb 0a3h,052h,053h,021h,021h,027h,0c3h,0e9h,0e9h,0e9h,0c5h,032h,0c6h,0eah,0eah,0eah,0c8h,01eh,0e7h,0e8h,0a1h,0a3h,0e7h,0e8h,0e7h,0e8h,01fh,052h,030h,0bdh,0beh,030h	; 5b72  .RS!!'.....2...............R0..0
	defb 0bdh,0beh,030h,004h,0e7h,0e8h,027h,016h,004h,021h,004h,027h,022h,023h,054h,0c3h,0c6h,032h,0c5h,0c4h,0ebh,015h,0ech,0edh,004h,015h,004h,028h,015h,081h,03ah,00dh	; 5b92  ..0...'..!.'"#T..2.........(..:.
	defb 013h,004h,0b0h,009h,00dh,013h,038h,004h,081h,004h,015h,0aeh,0afh,0b0h,038h,081h,03ah,00dh,013h,015h,0eeh,0c6h,0c6h,0c6h,0c6h,0c8h,004h,016h,027h,0c3h,0c7h,0c6h	; 5bb2  ......8.......8.:...........'...
	defb 032h,0c5h,0c8h,01ah,0a1h,0a2h,0a3h,004h,0a1h,0a3h,021h,0a1h,0a2h,0a3h,004h,004h,004h,004h,078h,079h,07ah,079h,07ah,079h,079h,07ah,079h,079h,07ah,079h,079h,07ah	; 5bd2  2.........!.......xyzyzyyzyyzyyz
	defb 079h,079h,07ah,079h,07bh,004h,004h,0d1h,0d6h,0e6h,004h,0deh,066h,0e6h,0d7h,0ddh,004h,0b8h,09ah,0b2h,0b3h,004h,004h,004h,004h,0dbh,0dch,0e6h,004h,004h,004h,04ah	; 5bf2  yyzy{.......f..................J
	defb 0d7h,0d8h,087h,088h,01ah,004h,05bh,05ch,048h,0d2h,048h,0d5h,0e6h,048h,0d5h,04ah,048h,0d2h,0dbh,0dch,0e6h,0d7h,0d8h,0b1h,09ah,01ah,004h,04ah,0e6h,004h,004h,0c3h	; 5c12  ......[\H.H..H.JH..........J....
	defb 0c6h,032h,0c5h,0c6h,032h,0c5h,0c6h,032h,0c5h,0c6h,032h,0c5h,0c8h,030h,004h,052h,004h,027h,004h,053h,030h,052h,004h,027h,053h,004h,030h,0c1h,0c2h,031h,05bh,05ch	; 5c32  .2..2..2..2..0.R.'.S0R.'S.0..1[\
	defb 031h,004h,004h,004h,016h,015h,016h,015h,016h,015h,016h,015h,016h,015h,016h,004h,004h,004h,030h,004h,004h,004h,004h,030h,004h,004h,004h,004h,004h,004h,01dh,032h	; 5c52  1.................0....0.......2
	defb 0efh,0f0h,0efh,0f1h,0f2h,0f0h,0efh,0f0h,0efh,0f1h,0efh,0f1h,0f2h,0f0h,0efh,0f1h,0f2h,0f0h,0f1h,0f2h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0f1h,0f2h,0efh,0f0h	; 5c72  ................................
	defb 0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0f1h,0f2h,0efh,0f1h,0f2h,0f1h,0f2h,0f0h,0f1h,0f0h,0f1h,0f2h,0f1h,0f0h,0f1h,0f2h,0efh,0f0h,0efh,0f0h,0f1h,0f0h	; 5c92  ................................
	defb 0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0f1h,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h	; 5cb2  ................................
	defb 0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f1h,0f2h,0f0h,0efh,0f0h,0efh,0f1h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h	; 5cd2  ................................
	defb 0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h	; 5cf2  ................................
	defb 0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0f3h,0c3h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0c6h,0c6h,0c6h,0c6h,0c7h,0c6h,032h,0c5h,0eah,0eah,0c6h,032h,0c5h,0e9h	; 5d12  ........................2....2..
	defb 0e9h,0e9h,0e9h,0e9h,0e9h,0c6h,032h,0c5h,0e9h,0e9h,0e9h,0c8h,004h,01ah,004h,0c3h,0c6h,0c6h,0c6h,0c6h,0c5h,0c5h,0c5h,0c5h,032h,0c6h,032h,032h,032h,032h,032h,032h	; 5d32  ......2.................2.222222
	defb 0c5h,032h,0c6h,0c6h,0e9h,0e9h,0e9h,0e9h,0eah,0eah,0eah,0eah,0e9h,0c5h,032h,0c6h,0c8h,016h,020h,016h,0c3h,0c4h,0c4h,0c4h,0c4h,0c8h,021h,016h,0c3h,0e9h,0c5h,032h	; 5d52  .2............2... .......!....2
	defb 0c6h,0e9h,0c8h,021h,021h,0c3h,0ebh,015h,0ech,0edh,0ech,0edh,015h,004h,015h,004h,0eeh,0f4h,0f4h,0f4h,0f4h,0eah,0eah,0eah,0eah,0c6h,032h,0c5h,0eah,0c7h,0c6h,032h	; 5d72  ...!!.....................2....2
	defb 0c5h,0c6h,0c6h,0c6h,0c6h,0c6h,0c8h,016h,027h,022h,023h,024h,004h,004h,0c3h,0ebh,015h,0ech,0edh,015h,004h,015h,004h,0ech,0edh,015h,004h,04fh,015h,048h,049h,048h	; 5d92  ........'"#$...............O.HIH
	defb 049h,038h,0d1h,0d6h,048h,049h,0deh,066h,048h,0e0h,015h,048h,0d5h,0d1h,0d6h,048h,049h,048h,049h,015h,004h,004h,0ech,0edh,015h,0eeh,0c8h,016h,0c3h,0ebh,015h,0ech	; 5db2  I8..HI.fH..H...HIHI.............
	defb 0edh,015h,0eeh,0c6h,0c6h,0c6h,0c6h,032h,0c5h,0c5h,0c5h,0c5h,032h,0c6h,0c6h,0c6h,0c8h,0f5h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h	; 5dd2  .......2....2...................
	defb 0efh,0f0h,0efh,0f0h,0efh,0f0h,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0f3h,04ah,0d7h,0d8h,0f5h,0f3h,004h,087h,088h,004h,0f5h,0efh,0f0h,0f3h,004h,0f5h,0efh	; 5df2  ................J...............
	defb 0f0h,0efh,0f0h,0f3h,01ah,04ah,01ah,0f5h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,0efh,0f0h,04ah,0d7h,0d8h,01ah,0f5h,0efh,0f0h,0f3h,0c3h,0ebh	; 5e12  .....J................J.........
	defb 015h,004h,004h,015h,004h,004h,015h,004h,0ech,0edh,004h,015h,0eeh,0c6h,032h,0c5h,0c8h,0c1h,0c2h,0c3h,032h,0c8h,0c1h,0c2h,0c3h,0c6h,032h,0c5h,0c6h,032h,0c5h,0c6h	; 5e32  ..............2.....2.....2..2..
	defb 032h,0c5h,0c6h,032h,0c5h,0c6h,032h,0c5h,0c6h,032h,0c5h,0c6h,032h,0c5h,0c6h,032h,0c5h,032h,0c6h,0c8h,004h,004h,0c3h,032h,0c8h,004h,004h,0c3h,032h,0c6h,032h,0c5h	; 5e52  2..2..2..2..2..2.2.....2....2.2.

; ----------------------------------------------------------------------
; DATOS bloques: Los 246 bloques: 4 caracteres de 0x76AF (arriba izquierda,
;   arriba derecha, abajo izquierda, abajo derecha)
;   0x5e72..0x624a  (984 bytes)
DATA_bloques:
	defb 07ah,0adh,08fh,08fh	; 5e72
	defb 0adh,090h,090h,000h	; 5e76
	defb 074h,078h,000h,044h	; 5e7a
	defb 045h,0b5h,000h,000h	; 5e7e
	defb 000h,000h,000h,000h	; 5e82
	defb 091h,079h,000h,000h	; 5e86
	defb 07ah,07bh,089h,087h	; 5e8a
	defb 07ch,07dh,088h,000h	; 5e8e
	defb 07ch,07dh,000h,000h	; 5e92
	defb 091h,07dh,000h,000h	; 5e96
	defb 07ah,07bh,000h,000h	; 5e9a
	defb 091h,079h,000h,089h	; 5e9e
	defb 07ah,07bh,088h,088h	; 5ea2
	defb 091h,07ah,000h,08fh	; 5ea6
	defb 0adh,0adh,090h,0ach	; 5eaa
	defb 0adh,090h,0ach,000h	; 5eae
	defb 0adh,0adh,0ach,091h	; 5eb2
	defb 07ah,090h,08fh,000h	; 5eb6
	defb 07ah,07bh,0abh,000h	; 5eba
	defb 090h,000h,000h,000h	; 5ebe
	defb 07ah,07bh,08bh,08ch	; 5ec2
	defb 08bh,08ch,08bh,08ch	; 5ec6
	defb 0e2h,0e3h,0e4h,0e5h	; 5eca
	defb 030h,031h,032h,033h	; 5ece
	defb 030h,031h,034h,035h	; 5ed2
	defb 0a9h,000h,0ffh,000h	; 5ed6
	defb 000h,066h,000h,066h	; 5eda
	defb 000h,0fdh,000h,0feh	; 5ede
	defb 0cch,0cdh,0ceh,0cfh	; 5ee2
	defb 000h,037h,000h,037h	; 5ee6
	defb 0eeh,0efh,0f0h,0f1h	; 5eea
	defb 016h,017h,016h,017h	; 5eee
	defb 00bh,009h,0b0h,0aeh	; 5ef2
	defb 0d4h,000h,0d5h,000h	; 5ef6
	defb 0d4h,000h,0d9h,0d7h	; 5efa
	defb 000h,000h,0d6h,0d7h	; 5efe
	defb 000h,000h,0d8h,000h	; 5f02
	defb 015h,015h,000h,000h	; 5f06
	defb 075h,075h,065h,065h	; 5f0a
	defb 046h,000h,000h,000h	; 5f0e
	defb 076h,000h,076h,000h	; 5f12
	defb 000h,076h,000h,076h	; 5f16
	defb 036h,036h,014h,014h	; 5f1a
	defb 0f4h,0f5h,0f7h,0f8h	; 5f1e
	defb 0f6h,000h,0f9h,000h	; 5f22
	defb 000h,03bh,040h,03ch	; 5f26
	defb 038h,038h,03ah,03ah	; 5f2a
	defb 04dh,000h,04eh,04fh	; 5f2e
	defb 067h,068h,069h,06ah	; 5f32
	defb 037h,000h,037h,000h	; 5f36
	defb 08ah,02bh,072h,073h	; 5f3a
	defb 08fh,0ach,08fh,0abh	; 5f3e
	defb 000h,074h,000h,000h	; 5f42
	defb 042h,000h,074h,042h	; 5f46
	defb 000h,089h,000h,000h	; 5f4a
	defb 085h,000h,089h,085h	; 5f4e
	defb 077h,000h,000h,000h	; 5f52
	defb 000h,087h,000h,087h	; 5f56
	defb 02fh,0e6h,0e7h,0a8h	; 5f5a
	defb 000h,000h,000h,086h	; 5f5e
	defb 086h,088h,088h,000h	; 5f62
	defb 000h,000h,000h,043h	; 5f66
	defb 043h,045h,045h,000h	; 5f6a
	defb 087h,000h,0abh,000h	; 5f6e
	defb 000h,0ach,000h,000h	; 5f72
	defb 0abh,087h,000h,0abh	; 5f76
	defb 0ach,000h,000h,000h	; 5f7a
	defb 087h,0abh,0abh,000h	; 5f7e
	defb 0abh,000h,000h,000h	; 5f82
	defb 000h,08fh,000h,0ach	; 5f86
	defb 000h,07ah,08eh,07ah	; 5f8a
	defb 08dh,000h,07ah,08dh	; 5f8e
	defb 000h,08fh,08eh,07ah	; 5f92
	defb 08dh,000h,06eh,08dh	; 5f96
	defb 01dh,01eh,022h,024h	; 5f9a
	defb 0dbh,0d8h,0d9h,0dah	; 5f9e
	defb 066h,000h,066h,000h	; 5fa2
	defb 0feh,032h,000h,000h	; 5fa6
	defb 033h,0ffh,000h,000h	; 5faa
	defb 080h,000h,080h,000h	; 5fae
	defb 000h,080h,000h,080h	; 5fb2
	defb 0f2h,0f3h,0eeh,0efh	; 5fb6
	defb 000h,00ah,00ah,000h	; 5fba
	defb 00dh,000h,000h,00dh	; 5fbe
	defb 0d4h,000h,0dah,000h	; 5fc2
	defb 065h,065h,015h,015h	; 5fc6
	defb 014h,014h,014h,014h	; 5fca
	defb 014h,014h,000h,000h	; 5fce
	defb 014h,000h,014h,014h	; 5fd2
	defb 014h,000h,000h,014h	; 5fd6
	defb 014h,014h,014h,000h	; 5fda
	defb 0fah,0fbh,000h,066h	; 5fde
	defb 0fch,000h,000h,000h	; 5fe2
	defb 03fh,03ah,03fh,03ah	; 5fe6
	defb 03ah,03ah,03ah,03ah	; 5fea
	defb 047h,048h,04ah,04bh	; 5fee
	defb 049h,03ah,04ch,03ah	; 5ff2
	defb 03ah,050h,03ah,050h	; 5ff6
	defb 0b1h,0b1h,000h,0b2h	; 5ffa
	defb 0b1h,0b1h,0b4h,0b4h	; 5ffe
	defb 0b1h,0b1h,0b3h,000h	; 6002
	defb 090h,085h,089h,088h	; 6006
	defb 000h,000h,085h,000h	; 600a
	defb 000h,044h,000h,044h	; 600e
	defb 042h,000h,044h,043h	; 6012
	defb 09ah,09dh,000h,087h	; 6016
	defb 0aah,000h,000h,000h	; 601a
	defb 086h,085h,088h,089h	; 601e
	defb 043h,042h,045h,044h	; 6022
	defb 03bh,04dh,03eh,053h	; 6026
	defb 0f0h,0f1h,0f2h,0f3h	; 602a
	defb 000h,000h,0dbh,0d7h	; 602e
	defb 0fah,0fbh,000h,000h	; 6032
	defb 081h,000h,000h,082h	; 6036
	defb 000h,000h,000h,083h	; 603a
	defb 0a6h,000h,000h,000h	; 603e
	defb 000h,000h,014h,000h	; 6042
	defb 000h,014h,000h,000h	; 6046
	defb 000h,000h,014h,014h	; 604a
	defb 000h,014h,000h,014h	; 604e
	defb 041h,03dh,000h,03eh	; 6052
	defb 03ah,03ah,039h,039h	; 6056
	defb 03ah,03ah,00ch,00eh	; 605a
	defb 051h,052h,053h,000h	; 605e
	defb 000h,000h,046h,000h	; 6062
	defb 000h,000h,000h,046h	; 6066
	defb 08dh,088h,08fh,088h	; 606a
	defb 088h,000h,000h,000h	; 606e
	defb 074h,045h,000h,000h	; 6072
	defb 000h,000h,000h,084h	; 6076
	defb 000h,000h,001h,002h	; 607a
	defb 000h,000h,003h,004h	; 607e
	defb 025h,026h,000h,029h	; 6082
	defb 027h,028h,02ah,000h	; 6086
	defb 000h,087h,000h,089h	; 608a
	defb 092h,093h,096h,097h	; 608e
	defb 094h,095h,098h,099h	; 6092
	defb 000h,080h,000h,081h	; 6096
	defb 000h,080h,000h,0a6h	; 609a
	defb 000h,0b6h,0bah,0bbh	; 609e
	defb 0b7h,0b8h,0bch,0bdh	; 60a2
	defb 0b9h,000h,0beh,0bfh	; 60a6
	defb 014h,014h,000h,014h	; 60aa
	defb 090h,085h,08dh,088h	; 60ae
	defb 000h,000h,004h,000h	; 60b2
	defb 005h,006h,000h,029h	; 60b6
	defb 007h,008h,090h,000h	; 60ba
	defb 000h,091h,000h,000h	; 60be
	defb 08dh,000h,08fh,000h	; 60c2
	defb 000h,09bh,000h,09eh	; 60c6
	defb 09ch,000h,09fh,000h	; 60ca
	defb 01ch,01dh,01fh,020h	; 60ce
	defb 01eh,000h,021h,000h	; 60d2
	defb 000h,000h,000h,01dh	; 60d6
	defb 000h,000h,01eh,000h	; 60da
	defb 01eh,000h,021h,01eh	; 60de
	defb 000h,000h,01dh,01eh	; 60e2
	defb 000h,000h,056h,057h	; 60e6
	defb 000h,000h,058h,000h	; 60ea
	defb 0dch,0ddh,0dfh,0e0h	; 60ee
	defb 0deh,000h,0e1h,000h	; 60f2
	defb 0c0h,0c1h,0c6h,0c7h	; 60f6
	defb 0c2h,0c3h,0c8h,0c9h	; 60fa
	defb 0c4h,0c5h,0cah,0cbh	; 60fe
	defb 014h,014h,06dh,06dh	; 6102
	defb 000h,046h,000h,000h	; 6106
	defb 08fh,0afh,08fh,087h	; 610a
	defb 005h,006h,08eh,090h	; 610e
	defb 008h,000h,000h,000h	; 6112
	defb 000h,029h,08eh,090h	; 6116
	defb 000h,08fh,08eh,090h	; 611a
	defb 000h,000h,000h,0a7h	; 611e
	defb 000h,08eh,08eh,090h	; 6122
	defb 008h,000h,000h,043h	; 6126
	defb 000h,084h,000h,08fh	; 612a
	defb 000h,000h,084h,000h	; 612e
	defb 000h,000h,000h,0afh	; 6132
	defb 000h,000h,01ch,01dh	; 6136
	defb 000h,0a0h,000h,0a2h	; 613a
	defb 0a1h,000h,0a3h,000h	; 613e
	defb 022h,023h,01ch,01dh	; 6142
	defb 024h,000h,01eh,000h	; 6146
	defb 000h,022h,01ch,01dh	; 614a
	defb 024h,024h,01eh,000h	; 614e
	defb 022h,024h,01ch,01dh	; 6152
	defb 000h,074h,01eh,000h	; 6156
	defb 000h,0afh,000h,087h	; 615a
	defb 000h,000h,0afh,000h	; 615e
	defb 03ah,047h,03ah,04ah	; 6162
	defb 0e8h,0e9h,0ebh,0ech	; 6166
	defb 0eah,000h,0edh,000h	; 616a
	defb 059h,05ah,05ch,05dh	; 616e
	defb 05bh,000h,05eh,000h	; 6172
	defb 000h,018h,010h,011h	; 6176
	defb 019h,000h,011h,012h	; 617a
	defb 000h,07eh,07eh,013h	; 617e
	defb 06bh,00fh,06ch,06ch	; 6182
	defb 06ch,06ch,00fh,00fh	; 6186
	defb 00fh,00fh,06ch,06ch	; 618a
	defb 06ch,06ch,06bh,00fh	; 618e
	defb 06fh,000h,071h,06fh	; 6192
	defb 08fh,084h,06eh,06eh	; 6196
	defb 085h,000h,08dh,085h	; 619a
	defb 000h,044h,043h,078h	; 619e
	defb 000h,000h,042h,000h	; 61a2
	defb 000h,087h,086h,087h	; 61a6
	defb 091h,08dh,08eh,090h	; 61aa
	defb 000h,000h,043h,042h	; 61ae
	defb 000h,000h,08eh,08dh	; 61b2
	defb 000h,087h,086h,085h	; 61b6
	defb 0afh,000h,08dh,085h	; 61ba
	defb 091h,08dh,000h,091h	; 61be
	defb 000h,000h,08dh,000h	; 61c2
	defb 08fh,000h,06eh,08dh	; 61c6
	defb 0afh,000h,085h,085h	; 61ca
	defb 01fh,020h,022h,023h	; 61ce
	defb 021h,01eh,024h,024h	; 61d2
	defb 000h,0a4h,000h,0a4h	; 61d6
	defb 0a5h,000h,0a5h,000h	; 61da
	defb 000h,0a2h,000h,0a4h	; 61de
	defb 0a3h,000h,0a5h,000h	; 61e2
	defb 021h,000h,024h,000h	; 61e6
	defb 000h,0afh,086h,085h	; 61ea
	defb 087h,000h,085h,085h	; 61ee
	defb 084h,000h,06eh,08dh	; 61f2
	defb 000h,000h,010h,011h	; 61f6
	defb 010h,011h,011h,011h	; 61fa
	defb 011h,011h,011h,011h	; 61fe
	defb 011h,012h,011h,011h	; 6202
	defb 000h,000h,011h,012h	; 6206
	defb 0d0h,0d1h,0d2h,0d3h	; 620a
	defb 05fh,060h,062h,063h	; 620e
	defb 061h,000h,064h,000h	; 6212
	defb 06bh,00fh,06bh,06ch	; 6216
	defb 06bh,06ch,06bh,00fh	; 621a
	defb 013h,07fh,07fh,000h	; 621e
	defb 01ah,01bh,000h,01ah	; 6222
	defb 000h,000h,01bh,000h	; 6226
	defb 070h,071h,000h,070h	; 622a
	defb 02ch,02ch,054h,054h	; 622e
	defb 02dh,02eh,054h,054h	; 6232
	defb 055h,055h,054h,054h	; 6236
	defb 055h,02ch,054h,054h	; 623a
	defb 02ch,08dh,054h,088h	; 623e
	defb 06bh,06ch,00fh,00fh	; 6242
	defb 08eh,02ch,089h,054h	; 6246

; ----------------------------------------------------------------------
; DATOS decorados: La lista de decorados fijos, vacia: 0xFF
;   0x624a..0x624b  (1 bytes)
DATA_decorados:
	defb 0ffh	; 624a

; ----------------------------------------------------------------------
; DATOS texto_letrero: El letrero de la presentacion: PULSA RETURN PARA
;   COMENZAR, y las teclas (Q ARRIBA, A BOMBAS, O IZQUIERDA, P DERECHA, SPC
;   MISILES, BS COMENZAR, STOP PARADA)
;   0x624b..0x62be  (115 bytes)
DATA_texto_letrero:
	defb 050h,055h,04ch,053h,041h,020h,052h,045h,054h,055h,052h,04eh,020h,050h,041h,052h	; 624b  PULSA RETURN PAR
	defb 041h,020h,043h,04fh,04dh,045h,04eh,05ah,041h,052h,020h,020h,020h,020h,020h,051h	; 625b  A COMENZAR     Q
	defb 020h,041h,052h,052h,049h,042h,041h,020h,020h,041h,020h,042h,04fh,04dh,042h,041h	; 626b   ARRIBA  A BOMBA
	defb 053h,020h,020h,04fh,020h,049h,05ah,051h,055h,049h,045h,052h,044h,041h,020h,020h	; 627b  S  O IZQUIERDA  
	defb 050h,020h,044h,045h,052h,045h,043h,048h,041h,020h,020h,053h,050h,043h,020h,04dh	; 628b  P DERECHA  SPC M
	defb 049h,053h,049h,04ch,045h,053h,020h,020h,042h,053h,020h,043h,04fh,04dh,045h,04eh	; 629b  ISILES  BS COMEN
	defb 05ah,041h,052h,020h,020h,053h,054h,04fh,050h,020h,050h,041h,052h,041h,044h,041h	; 62ab  ZAR  STOP PARADA
	defb 020h,020h,000h	; 62bb

; ----------------------------------------------------------------------
; DATOS mapa_final: La pantalla del final: 16 filas de 30 caracteres (de
;   0x7D3F)
;   0x62be..0x649e  (480 bytes)
DATA_mapa_final:
	defb 066h,066h,066h,060h,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,05ch,061h,066h,066h,066h	; 62be  fff`\\\\\\\\\\\\\\\\\\\\\\afff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 62dc  fff]......................_fff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 62fa  fff]......................_fff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 6318  fff]......................_fff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 6336  fff]......................_fff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 6354  fff]......................_fff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 6372  fff]......................_fff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 6390  fff]......................_fff
	defb 066h,066h,066h,05dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,066h,066h,066h	; 63ae  fff]......................_fff
	defb 067h,065h,064h,063h,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,062h,064h,065h,067h	; 63cc  gedc^^^^^^^^^^^^^^^^^^^^^^bdeg
	defb 068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,068h,006h,068h	; 63ea  hhhhhhhhhhhhhhhhhhhhhhhhhhhh.h
	defb 000h,052h,069h,06bh,06ch,06dh,06eh,06fh,078h,000h,070h,000h,000h,000h,000h,000h,000h,000h,07fh,080h,000h,000h,081h,000h,082h,083h,000h,084h,085h,086h	; 6408  .Riklmnox.p...................
	defb 000h,071h,072h,073h,074h,075h,076h,077h,079h,000h,07ah,07bh,07ch,07dh,000h,000h,000h,07eh,087h,088h,02eh,02fh,030h,031h,032h,033h,000h,035h,036h,037h	; 6426  .qrstuvwy.z{|}...~.../0123.567
	defb 038h,039h,03ah,03bh,039h,03dh,038h,039h,03dh,03eh,03fh,040h,041h,042h,06ah,06ah,044h,045h,046h,047h,048h,049h,047h,048h,049h,047h,048h,049h,047h,048h	; 6444  89:;9=89=>?@ABjjDEFGHIGHIGHIGH
	defb 04bh,04ch,04dh,04bh,04ch,04dh,04bh,04ch,04dh,050h,051h,04dh,053h,054h,055h,056h,057h,058h,059h,05ah,05bh,059h,05ah,05bh,059h,05ah,05bh,059h,05ah,05bh	; 6462  KLMKLMKLMPQMSTUVWXYZ[YZ[YZ[YZ[
	defb 04fh,04eh,04ah,04fh,04eh,04ah,04fh,04eh,04ah,043h,03ch,04ah,034h,08dh,08eh,000h,000h,089h,08ah,08bh,08ch,08ah,08bh,08ch,08ah,08bh,08ch,08ah,08bh,08ch	; 6480  ONJONJONJC<J4.................

; ----------------------------------------------------------------------
; DATOS restos_final: 11 bytes que no lee nadie: 0x1E y 0x10 (el ancho y el
;   alto del mapa del final, que el codigo pone a mano) y nueve mas
;   0x649e..0x64a9  (11 bytes)
DATA_restos_final:
	defb 01eh,010h,066h,066h,066h,060h,05ch,05ch,05ch,05ch,05ch	; 649e  ..fff`\\\\\

; ----------------------------------------------------------------------
; DATOS descriptores: Los 48 tipos de objeto, 7 bytes: marca, manejador de
;   cada cuadro, de arranque y tabla de estados
;   0x64a9..0x65f9  (336 bytes)
DATA_descriptores:
	defb 0ffh	; 64a9
	defw 04caeh,035d8h,065f9h	; 64aa  -> nada_3 aeromoto_teclas DATA_estados
	defw 0aeffh,00f4ch,00138h	; 64b0
	defw 00066h,04c8eh,066d2h	; 64b6  -> 0x0066 mata_al_tocar sube_tres
	defw 065f9h,0aeffh,0464ch	; 64bc  -> DATA_estados 0xaeff 0x464c
	defw 00367h,0ff66h,04c8eh	; 64c2  -> 0x0367 0xff66 mata_al_tocar
	defw 0674bh,06605h,08effh	; 64c8  -> sonido_9f53 0x6605 0x8eff
	defw 04b4ch,00767h,0ff66h	; 64ce
	defw 04caeh,0674bh,06609h	; 64d4  -> nada_3 sonido_9f53 0x6609
	defw 0ae00h,0544ch,0f967h	; 64da
	defw 00065h,04caeh,0678eh	; 64e0  -> 0x0065 nada_3 bomba
	defw 065f9h,07500h,0cc4dh	; 64e6  -> DATA_estados 0x7500 0xcc4d
	defw 0f967h,01065h,04cd2h	; 64ec  -> 0xf967 0x1065 recarga_reloj
	defw 066a8h,065f9h,0ae00h	; 64f2  -> nada_4 DATA_estados 0xae00
	defw 0d74ch,0f967h,00065h	; 64f8
	defw 04d7eh,067fbh,065f9h	; 64fe  -> enemigo_6 cae_y_estalla DATA_estados
	defw 08d0ah,0174dh,00b68h	; 6504
	defw 00a66h,04da1h,06862h	; 650a  -> 0x0a66 enemigo_6b sube_baja_7104
	defw 065f9h,0ae00h,07a4ch	; 6510  -> DATA_estados 0xae00 0x7a4c
	defw 0f968h,00065h,04c8eh	; 6516  -> 0xf968 0x0065 mata_al_tocar
	defw 0689eh,065f9h,0ae10h	; 651c  -> flota_710f DATA_estados 0xae10
	defw 0af4ch,0f968h,01065h	; 6522
	defw 04d8dh,068ddh,0660dh	; 6528  -> enemigo_3 esquiva 0x660d
	defw 0ae14h,0054ch,0f96bh	; 652e
	defw 02865h,04da1h,04e5ah	; 6534  -> 0x2865 enemigo_6b espera_y_vuelve
	defw 06615h,08d04h,0514dh	; 653a
	defw 00f6ah,00466h,04da1h	; 6540  -> 0x0f6a DATA_dibujos_por_tipo enemigo_6b
	defw 06a92h,065f9h,0aeffh	; 6546  -> vuela_hasta_techo DATA_estados 0xaeff
	defw 0b84ch,0f98bh,0ff65h	; 654c
	defw 04caeh,08bd9h,065f9h	; 6552  -> nada_3 vida_pasillo DATA_estados
	defw 0aeffh,0464ch,0f98ch	; 6558
	defw 0ff65h,04caeh,08c54h	; 655e  -> 0xff65 nada_3 guion_presentacion
	defw 065f9h,03a00h,0ea4dh	; 6564  -> DATA_estados 0x3a00 0xea4d
	defw 0f969h,00065h,04c8eh	; 656a  -> 0xf969 0x0065 mata_al_tocar
	defw 06a0dh,065f9h,0ae14h	; 6570  -> puerta DATA_estados 0xae14
	defw 0a64ch,0f96ah,01465h	; 6576
	defw 04da1h,04e5ah,06611h	; 657c  -> enemigo_6b espera_y_vuelve 0x6611
	defw 0ae14h,0d34ch,0f96ah	; 6582
	defw 01465h,04da1h,04e5ah	; 6588  -> 0x1465 enemigo_6b espera_y_vuelve
	defw 06613h,01400h,0584dh	; 658e
	defw 0176bh,00466h,04da1h	; 6594  -> 0x176b DATA_dibujos_por_tipo enemigo_6b
	defw 06bc5h,065f9h,0f40ah	; 659a  -> sube_baja_71be DATA_estados 0xf40a
	defw 0d84ch,0196bh,00a66h	; 65a0
	defw 04da1h,06c52h,065f9h	; 65a6  -> enemigo_6b vuela_y_estalla DATA_estados
	defw 0ae02h,0634ch,0f96ch	; 65ac
	defw 00265h,04d14h,06c7dh	; 65b2  -> 0x0265 impacto_por_arriba cazador
	defw 0661bh,0e704h,0e94ch	; 65b8
	defw 01d6ch,04066h,04da1h	; 65be  -> 0x1d6c 0x4066 enemigo_6b
	defw 06d58h,065f9h,0ae01h	; 65c4  -> anima_7220 DATA_estados 0xae01
	defw 05f4ch,01f6dh,00166h	; 65ca
	defw 04caeh,06d5fh,06623h	; 65d0  -> nada_3 espera_final 0x6623
	defw 0ae00h,0ac4ch,0f96dh	; 65d6
	defw 00065h,04caeh,06dach	; 65dc  -> 0x0065 nada_3 final
	defw 065f9h,0ae00h,0a84ch	; 65e2  -> DATA_estados 0xae00 0xa84c
	defw 0f966h,0ff65h,04caeh	; 65e8  -> 0xf966 0xff65 nada_3
	defw 06e22h,065f9h,0aeffh	; 65ee  -> lluvia DATA_estados 0xaeff
	defw 05d4ch,0f96eh	; 65f4
	defb 065h	; 65f8

; ----------------------------------------------------------------------
; DATOS estados: Las tablas de estados: una palabra por estado
;   0x65f9..0x6627  (46 bytes)
DATA_estados:
	defw 038abh,03950h,0395fh,0396eh,0389ch,06728h,0673ah,06734h	; 65f9
	defw 0672eh,06853h,06913h,06a85h,06ac8h,06af4h,06b26h,06b74h	; 6609
	defw 06c49h,06cd8h,06d47h,06d7ch,06d8ch,06d7ch,06d90h	; 6619

; ----------------------------------------------------------------------
; DATOS sucios: Los rectangulos sucios del cuadro (cuantos y 30 de 4 bytes):
;   variables en medio del programa
;   0x6627..0x66a0  (121 bytes)
DATA_sucios:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6627  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6637  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6647  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6657  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6667  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6677  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6687  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6697  .........

; ======================================================================
; CODIGO 0x66a0..0x6e6a  (1994 bytes)
; ======================================================================


queda_tiempo:		; NZ si queda tiempo en la barra
	ld a,(09ff9h)		;66a0   ; 0x9FF9 segmentos de la barra (20)
	ld bc,(09ffah)		;66a3   ; 0x9FFA la cifra de la barra (9)
	or c			;66a7
nada_4:		; ret
	ret			;66a8
estado_mas:		; Estado + 1 y fuera de secuencia
	inc (ix+002h)		;66a9   ; ficha +0x02 el estado
	res 3,(ix+001h)		;66ac   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret			;66b0
visor_llega:		; El visor llega a su sitio: suelta 0x709C en las fichas de 0xA305, en la fila del visor
	ld iy,0a305h		;66b1   ; 0xA305 las 22 fichas de los objetos
	ld hl,0709ch		;66b5
	ld b,016h		;66b8
	call dispara_objeto		;66ba   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;66bd
	ld hl,(0a033h)		;66be   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld de,00012h		;66c1
	add hl,de			;66c4
	ld (iy+00ch),l		;66c5
	ld (iy+00dh),h		;66c8
	ld a,(09ff2h)		;66cb   ; 0x9FF2 visor: fila
	ld (iy+00bh),a		;66ce
	ret			;66d1
sube_tres:		; Tres pasos de animacion soltando 0x70A2; al tercero, el visor vuelve a su camino
	set 1,(ix+000h)		;66d2   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld e,001h		;66d6
	ld bc,00100h		;66d8
	call anima		;66db   ; anima: Un paso de la animacion: dibujos de C a B-1, uno cada E+1 cuadros (ix+
	ret nc			;66de
	ld a,(ix+004h)		;66df   ; ficha +0x04 cuenta
	cp 003h		;66e2
	jr nz,sube_tres_paso		;66e4
	set 2,(ix+000h)		;66e6   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp inicia_mira		;66ea   ; inicia_mira: La mira: en (0x34, 0), siguiendo el camino de 0x06B5, cada 4 cuadros,
sube_tres_paso:		; Un paso: suelta 0x70A2 y sube con la tabla de 0x7096
	ld iy,0a575h		;66ed
	ld b,005h		;66f1
	ld hl,070a2h		;66f3
	call dispara_objeto		;66f6   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	jr c,L_6724		;66f9
	ld a,(ix+004h)		;66fb   ; ficha +0x04 cuenta
	add a,a			;66fe
	ld e,a			;66ff
	ld d,000h		;6700
	ld iy,07096h		;6702
	add iy,de		;6706
	ld a,(iy+000h)		;6708
	add a,(ix+00bh)		;670b   ; ficha +0x0B la Y
	ld (ix+00bh),a		;670e   ; ficha +0x0B la Y
	ld c,(iy+001h)		;6711
	call extiende		;6714   ; extiende: BC = C con signo
	ld l,(ix+00ch)		;6717   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;671a   ; ficha +0x0D la X (alta)
	add hl,bc			;671d
	ld (ix+00ch),l		;671e   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;6721   ; ficha +0x0D la X (alta)
L_6724:
	inc (ix+004h)		;6724   ; ficha +0x04 cuenta
	ret			;6727
explota_708a:		; Animacion 0x708A y se borra
	ld iy,0708ah		;6728
	jr anima_y_borra		;672c
explota_7093:		; Animacion 0x7093 y se borra
	ld iy,07093h		;672e
	jr anima_y_borra		;6732
explota_7090:		; Animacion 0x7090 y se borra
	ld iy,07090h		;6734
	jr anima_y_borra		;6738
explota_708d:		; Animacion 0x708D y se borra
	ld iy,0708dh		;673a
anima_y_borra:		; Anima con IY y se borra
	call anima_o_sale		;673e   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	set 2,(ix+000h)		;6741   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret			;6745
sonido_9f63:		; El sonido 0x9F63 y estado + 1
	ld hl,09f63h		;6746
	jr L_674E		;6749
sonido_9f53:		; El sonido 0x9F53 y estado + 1
	ld hl,09f53h		;674b
L_674E:
	call efecto		;674e   ; efecto: Toca el guion HL en el primer canal libre
	jp estado_mas		;6751   ; estado_mas: Estado + 1 y fuera de secuencia
misil:		; El misil: corre hacia donde mira (2 mas la velocidad de la aeromoto si van igual) hasta chocar; entonces estalla
	ld de,(0a2ech)		;6754
	ld a,(0a2e6h)		;6758
	xor (ix+001h)		;675b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	bit 2,a		;675e
	jr z,L_6764		;6760
	ld e,000h		;6762
L_6764:
	ld a,e			;6764
	ld c,002h		;6765
	bit 2,(ix+001h)		;6767   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_676F		;676b
	ld c,0feh		;676d
L_676F:
	add a,c			;676f
	ld (ix+007h),a		;6770   ; ficha +0x07 dx
	ld iy,070b4h		;6773
	call anima_lado		;6777   ; anima_lado: Anima con la animacion del lado al que mira
	call mueve		;677a   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;677d   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;6780   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;6783   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;6786
	ret z			;6788
	ld (ix+00ah),006h		;6789   ; ficha +0x0A el tipo
	ret			;678d
bomba:		; La bomba: cae acelerando (dy hasta 4) y al pisar suelo, o salir, estalla (tipo 4) con su sonido
	bit 2,(ix+000h)		;678e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr nz,sonido_bomba		;6792
	ld iy,070c5h		;6794
	call anima_lado		;6798   ; anima_lado: Anima con la animacion del lado al que mira
	dec (ix+004h)		;679b   ; ficha +0x04 cuenta
	jr nz,L_67AF		;679e
	ld (ix+004h),002h		;67a0   ; ficha +0x04 cuenta
	ld a,(ix+008h)		;67a4   ; ficha +0x08 dy
	inc a			;67a7
	cp 005h		;67a8
	jr z,L_67AF		;67aa
	ld (ix+008h),a		;67ac   ; ficha +0x08 dy
L_67AF:
	call mueve		;67af   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call choca_suelo		;67b2   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	bit 6,(ix+001h)		;67b5   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_67C0		;67b9
	bit 6,(ix+000h)		;67bb   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret z			;67bf
L_67C0:
	ld (ix+00ah),004h		;67c0   ; ficha +0x0A el tipo
sonido_bomba:		; El sonido 0x9D8E por el canal 2
	ld a,002h		;67c4
	ld hl,09d8eh		;67c6
	jp prepara_canal		;67c9   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
flota:		; Se mueve por los tramos de 0x70CA
	set 3,(ix+000h)		;67cc   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,070cah		;67d0
	jp mueve_tramos		;67d4   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
lanza_70e3:		; Cada 32 cuadros suelta el objeto 0x70E3
	set 5,(ix+000h)		;67d7   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ld iy,0a305h		;67db   ; 0xA305 las 22 fichas de los objetos
	ld hl,070e3h		;67df
	ld b,016h		;67e2
	ld a,(ix+004h)		;67e4   ; ficha +0x04 cuenta
	or a			;67e7
	jr z,L_67EE		;67e8
	dec (ix+004h)		;67ea   ; ficha +0x04 cuenta
	ret			;67ed
L_67EE:
	call dispara_objeto		;67ee   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;67f1
	set 1,(iy+000h)		;67f2
	ld (ix+004h),020h		;67f6   ; ficha +0x04 cuenta
	ret			;67fa
cae_y_estalla:		; Anima 0x70E9, cae y al pisar suelo pasa al tipo 6
	ld iy,070e9h		;67fb
	call anima_lado		;67ff   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;6802
	ld (ix+008h),004h		;6803   ; ficha +0x08 dy
	call mueve		;6807   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call choca_suelo		;680a   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	bit 6,(ix+001h)		;680d   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ret z			;6811
	ld (ix+00ah),006h		;6812   ; ficha +0x0A el tipo
	ret			;6816
tira_cada_10:		; Mira al jugador y cada 10 cuadros le tira 0x70F8
	set 2,(ix+001h)		;6817   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call distancia_x		;681b   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_6824		;681e
	res 2,(ix+001h)		;6820   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_6824:
	ld iy,070eeh		;6824
	call anima_lado		;6828   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;682b
	ld hl,070f8h		;682c
	bit 2,(ix+001h)		;682f
	jr z,L_6838		;6833
	ld hl,070feh		;6835
L_6838:
	ld iy,0a575h		;6838
	ld b,001h		;683c
	call dispara_objeto		;683e   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6841
	ld (iy+004h),030h		;6842
	set 1,(iy+000h)		;6846
	inc (ix+002h)		;684a
	ld hl,09d74h		;684d
	jp efecto		;6850   ; efecto: Toca el guion HL en el primer canal libre
anima_70f3:		; Anima 0x70F3 y vuelve al estado 0
	ld iy,070f3h		;6853
	call anima_lado		;6857   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;685a
	or a			;685b
	ret z			;685c
	ld (ix+002h),000h		;685d
	ret			;6861
sube_baja_7104:		; Sube y baja (0x7104); al chocar, tipo 6
	ld iy,07104h		;6862
	call sube_baja		;6866   ; sube_baja: Va hacia el jugador (0x48CD) (ix+4) pasos
	jr nc,L_6870		;6869
	ld (ix+00ah),006h		;686b
	ret			;686f
L_6870:
	ld a,(ix+004h)		;6870
	or a			;6873
	ret nz			;6874
	ld (ix+004h),030h		;6875
	ret			;6879
lanza_7109:		; Cada 64 cuadros suelta 0x7109
	set 5,(ix+000h)		;687a
	ld iy,0a305h		;687e   ; 0xA305 las 22 fichas de los objetos
	ld hl,07109h		;6882
	ld b,016h		;6885
	ld a,(ix+004h)		;6887
	or a			;688a
	jr z,L_6891		;688b
	dec (ix+004h)		;688d
	ret			;6890
L_6891:
	call dispara_objeto		;6891   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6894
	set 1,(iy+000h)		;6895
	ld (ix+004h),040h		;6899
	ret			;689d
flota_710f:		; Tramos de 0x710F; al tocar techo, se borra
	ld iy,0710fh		;689e
	call mueve_tramos		;68a2   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	bit 7,(ix+001h)		;68a5
	ret z			;68a9
	set 2,(ix+000h)		;68aa
	ret			;68ae
lanzador_suelo:		; A la altura de la aeromoto: suelta 0x711A dos veces y se borra
	set 5,(ix+000h)		;68af
	ld a,(0a2f0h)		;68b3   ; 0xA2F0 la Y del jugador
	ld (ix+00bh),a		;68b6
	bit 6,(ix+000h)		;68b9
	ret z			;68bd
	ld hl,0711ah		;68be
	ld iy,0a4c5h		;68c1
	ld b,001h		;68c5
	call dispara_objeto		;68c7   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;68ca
	set 1,(iy+000h)		;68cb
	inc (ix+004h)		;68cf
	ld a,(ix+004h)		;68d2
	cp 002h		;68d5
	ret nz			;68d7
	set 2,(ix+000h)		;68d8
	ret			;68dc
esquiva:		; Si un misil va hacia el, se aparta (0x695C); si no, sube y baja y se pega a las paredes
	call misil_cerca		;68dd   ; misil_cerca: Z si ningun misil va hacia el; si no, el mas cercano en 0xA001
	ld e,012h		;68e0
	ld iy,07120h		;68e2
	jp z,aparta		;68e6   ; aparta: Se aparta del misil (arriba o abajo)
	ld a,(ix+004h)		;68e9
	or a			;68ec
	jr nz,L_68F3		;68ed
	ld (ix+004h),010h		;68ef
L_68F3:
	call sube_baja		;68f3   ; sube_baja: Va hacia el jugador (0x48CD) (ix+4) pasos
	ld iy,07120h		;68f6
	bit 5,(ix+001h)		;68fa
	jr z,L_6907		;68fe
	set 2,(ix+001h)		;6900
	jp salta_pared		;6904   ; salta_pared: Salta de la pared hacia la aeromoto
L_6907:
	bit 4,(ix+001h)		;6907
	ret z			;690b
	res 2,(ix+001h)		;690c
	jp salta_pared		;6910   ; salta_pared: Salta de la pared hacia la aeromoto
esquiva_vuelve:		; Tramos de 0x7120 y vuelve al estado 0
	ld iy,07120h		;6913
	call mueve_tramos		;6917   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;691a
	ld (ix+002h),000h		;691b
	ret			;691f
salta_pared:		; Salta de la pared hacia la aeromoto
	push iy		;6920
	ld iy,(09fefh)		;6922   ; 0x9FEF el bloque del choque de lado
	ld a,(iy+004h)		;6926
	cp 002h		;6929
	jr nc,L_6937		;692b
	ld a,(iy+005h)		;692d
	sub (ix+00bh)		;6930
	ld e,004h		;6933
	jr L_6942		;6935
L_6937:
	ld a,(09fe9h)		;6937   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	add a,(ix+00bh)		;693a
	sub (iy+004h)		;693d
	ld e,0fch		;6940
L_6942:
	pop iy		;6942   ; el misil
	ld (iy+008h),e		;6944   ; su dy
	srl a		;6947   ; la distancia / 4 + 1
	srl a		;6949
	add a,001h		;694b
	ld (iy+007h),a		;694d   ; su dx
	inc (ix+002h)		;6950   ; siguiente estado
	ld (ix+004h),000h		;6953
	ld (ix+005h),000h		;6957
	ret			;695b
misil_cerca:		; Z si ningun misil va hacia el; si no, el mas cercano en 0xA001
	ld iy,0a465h		;695c
	ld (0a001h),iy		;6960
	ld b,004h		;6964
	ld de,0ffffh		;6966
L_6969:
	push bc			;6969
	bit 7,(iy+000h)		;696a
	jr z,L_6985		;696e
	call misil_a_su_altura		;6970   ; misil_a_su_altura: Cy si el misil IY no esta a su altura
	jr c,L_6985		;6973
	call misil_viene		;6975   ; misil_viene: Cy si el misil IY no viene hacia el
	jr c,L_6985		;6978
	push hl			;697a
	sbc hl,de		;697b
	pop hl			;697d
	jr nc,L_6985		;697e
	ex de,hl			;6980
	ld (0a001h),iy		;6981
L_6985:
	ld bc,00010h		;6985
	add iy,bc		;6988   ; la ficha siguiente (16 bytes)
	pop bc			;698a
	djnz L_6969		;698b
	bit 7,d		;698d
	ret			;698f
misil_a_su_altura:		; Cy si el misil IY no esta a su altura
	call tamano_objeto		;6990   ; tamano_objeto: 0x9FE9 = alto y 0x9FEA = ancho del tipo del objeto (tabla 0x6E6A)
	ld a,(iy+00bh)		;6993
	add a,005h		;6996
	cp (ix+00bh)		;6998
	ret c			;699b
	ld a,(09fe9h)		;699c   ; 0x9FE9 alto del objeto (tabla 0x6E6A)
	add a,(ix+00bh)		;699f
	cp (iy+00bh)		;69a2
	ret			;69a5
misil_viene:		; Cy si el misil IY no viene hacia el
	ld l,(iy+00ch)		;69a6   ; la X del misil
	ld h,(iy+00dh)		;69a9
	push de			;69ac
	call distancia_x_hl		;69ad   ; a que lado esta
	pop de			;69b0
	jr c,L_69BB		;69b1
	bit 2,(iy+001h)		;69b3   ; mira hacia el?
	scf			;69b7
	ret z			;69b8
	or a			;69b9
	ret			;69ba
L_69BB:
	bit 2,(iy+001h)		;69bb
	scf			;69bf
	ret nz			;69c0
	or a			;69c1
	ret			;69c2
aparta:		; Se aparta del misil (arriba o abajo)
	push de			;69c3
	call anima_lado		;69c4   ; anima_lado: Anima con la animacion del lado al que mira
	pop de			;69c7
	ret nc			;69c8
	ld (ix+007h),000h		;69c9   ; parado en horizontal
	ld iy,(0a001h)		;69cd   ; el misil que viene
	ld a,e			;69d1   ; la mitad de su alto
	srl a		;69d2
	add a,(ix+00bh)		;69d4
	ld (ix+008h),004h		;69d7   ; baja...
	cp (iy+00bh)		;69db   ; ...si el misil viene por encima
	jr nc,L_69E4		;69de
	ld (ix+008h),0fch		;69e0   ; si no, sube
L_69E4:
	call mueve		;69e4   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	jp mueve_choca_y		;69e7   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
dibujo_interruptor:		; El dibujo del interruptor segun su entrada de 0x7161
	ld iy,07161h		;69ea
L_69EE:
	ld l,(ix+00ch)		;69ee   ; la X del objeto
	ld h,(ix+00dh)		;69f1
	or a			;69f4
	ld e,(iy+001h)		;69f5   ; la X de la entrada
	ld d,(iy+002h)		;69f8
	sbc hl,de		;69fb   ; es la suya?
	jr z,L_6A06		;69fd
	ld de,00003h		;69ff   ; la siguiente (3 bytes)
	add iy,de		;6a02
	jr L_69EE		;6a04
L_6A06:
	ld a,(iy+000h)		;6a06
	ld (ix+009h),a		;6a09
	ret			;6a0c
puerta:		; Una puerta: se abre (se borra) cuando estan encendidos todos sus interruptores (tabla 0x7181)
	ld iy,07181h		;6a0d
L_6A11:
	ld l,(ix+00ch)		;6a11   ; la X del objeto
	ld h,(ix+00dh)		;6a14
	ld e,(iy+001h)		;6a17   ; la X de la entrada
	ld d,(iy+002h)		;6a1a
	or a			;6a1d
	sbc hl,de		;6a1e   ; es la suya?
	jr z,L_6A29		;6a20
	ld de,00005h		;6a22   ; la siguiente (5 bytes)
	add iy,de		;6a25
	jr L_6A11		;6a27
L_6A29:
	ld b,(iy+000h)		;6a29
	ld e,(iy+003h)		;6a2c
	ld d,(iy+004h)		;6a2f
	ld iy,00000h		;6a32
	add iy,de		;6a36
L_6A38:
	ld a,(iy+000h)		;6a38   ; un interruptor de la puerta apagado?
	or a			;6a3b
	jr z,L_6A4A		;6a3c   ; ese: la puerta sigue cerrada
	ld de,00003h		;6a3e   ; el siguiente (3 bytes)
	add iy,de		;6a41
	djnz L_6A38		;6a43
	set 2,(ix+000h)		;6a45   ; todos encendidos: la puerta se borra
	ret			;6a49
L_6A4A:
	ld iy,0717ch		;6a4a
	jp anima_lado		;6a4e   ; anima_lado: Anima con la animacion del lado al que mira
torreta:		; Mira a la aeromoto y le tira 0x719A / 0x71A0 con el sonido 0x9F23
	set 2,(ix+001h)		;6a51
	call distancia_x		;6a55   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_6A5E		;6a58
	res 2,(ix+001h)		;6a5a
L_6A5E:
	ld iy,07190h		;6a5e
	call anima_lado		;6a62   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;6a65
	ld hl,0719ah		;6a66
	bit 2,(ix+001h)		;6a69
	jr nz,L_6A72		;6a6d
	ld hl,071a0h		;6a6f
L_6A72:
	ld iy,0a305h		;6a72   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;6a76
	call dispara_objeto		;6a78   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6a7b
	inc (ix+002h)		;6a7c
	ld hl,09f23h		;6a7f
	jp efecto		;6a82   ; efecto: Toca el guion HL en el primer canal libre
torreta_espera:		; Anima 0x7195 y vuelve al estado 0
	ld iy,07195h		;6a85
	call anima_lado		;6a89   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;6a8c
	ld (ix+002h),000h		;6a8d
	ret			;6a91
vuela_hasta_techo:		; Se mueve hasta tocar techo y pasa al tipo 6
	set 1,(ix+000h)		;6a92
	call mueve		;6a96   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;6a99   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	bit 7,(ix+001h)		;6a9c
	ret z			;6aa0
	ld (ix+00ah),006h		;6aa1
	ret			;6aa5
generador_0:		; Suelta el grupo 0 con la aeromoto cerca (dos veces) y se borra
	set 5,(ix+000h)		;6aa6
	call distancia_x		;6aaa   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	or a			;6aad
	ld de,00032h		;6aae
	sbc hl,de		;6ab1
	ret nc			;6ab3
	ld a,000h		;6ab4
	call suelta_grupo		;6ab6   ; suelta_grupo: Suelta el grupo A de la tabla 0x0000 (10 bytes: cuantos, separacion, f
	ret c			;6ab9
	inc (ix+004h)		;6aba
	ld a,(ix+004h)		;6abd
	cp 002h		;6ac0
	ret nz			;6ac2
	set 2,(ix+000h)		;6ac3
	ret			;6ac7
tramos_7245:		; Tramos de 0x7245
	set 1,(ix+001h)		;6ac8
	ld iy,07245h		;6acc
	jp mueve_tramos		;6ad0   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
generador_1:		; Suelta el grupo 1 cuando la aeromoto lo pasa (dos veces)
	set 5,(ix+000h)		;6ad3
	bit 6,(ix+000h)		;6ad7
	ret z			;6adb
	call distancia_x		;6adc   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ret nc			;6adf
	ld a,001h		;6ae0
	call suelta_grupo		;6ae2   ; suelta_grupo: Suelta el grupo A de la tabla 0x0000 (10 bytes: cuantos, separacion, f
	ret c			;6ae5
	inc (ix+004h)		;6ae6
	ld a,(ix+004h)		;6ae9
	cp 002h		;6aec
	ret nz			;6aee
	set 2,(ix+000h)		;6aef
	ret			;6af3
tramos_725c:		; Sonido 0x9F93 y tramos de 0x725C
	ld hl,09f93h		;6af4
	call efecto		;6af7   ; efecto: Toca el guion HL en el primer canal libre
	set 1,(ix+001h)		;6afa
	ld iy,0725ch		;6afe
	jp mueve_tramos		;6b02   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
generador_2:		; Suelta el grupo 2 (dos veces)
	set 5,(ix+000h)		;6b05
	call distancia_x		;6b09   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	ret nc			;6b0c
	bit 6,(ix+000h)		;6b0d
	ret z			;6b11
	ld a,002h		;6b12
	call suelta_grupo		;6b14   ; suelta_grupo: Suelta el grupo A de la tabla 0x0000 (10 bytes: cuantos, separacion, f
	ret c			;6b17
	inc (ix+004h)		;6b18
	ld a,(ix+004h)		;6b1b
	cp 002h		;6b1e
	ret nz			;6b20
	set 2,(ix+000h)		;6b21
	ret			;6b25
patrulla:		; Patrulla arriba y abajo (5 pasos y vuelta); con la aeromoto detras, al tipo 5
	call distancia_x		;6b26   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr nc,L_6B4F		;6b29
	set 1,(ix+001h)		;6b2b
	ld iy,0726dh		;6b2f
	call anima_lado		;6b33   ; anima_lado: Anima con la animacion del lado al que mira
	call c,mueve		;6b36   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	inc (ix+004h)		;6b39
	ld a,(ix+004h)		;6b3c
	cp 005h		;6b3f
	ret nz			;6b41
	ld a,(ix+008h)		;6b42
	neg		;6b45
	ld (ix+008h),a		;6b47
	ld (ix+004h),000h		;6b4a
	ret			;6b4e
L_6B4F:
	ld (ix+00ah),005h		;6b4f
	ld (ix+002h),000h		;6b53
	ret			;6b57
vuela_o_tira:		; Lejos de la aeromoto vuela hacia ella; cerca le tira
	set 2,(ix+001h)		;6b58
	call distancia_x		;6b5c   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_6B65		;6b5f
	res 2,(ix+001h)		;6b61
L_6B65:
	or a			;6b65
	ld de,00019h		;6b66
	sbc hl,de		;6b69
	jr c,tira		;6b6b
	ld iy,071a6h		;6b6d
	jp vuela		;6b71   ; vuela: Vuela (ix+4) pasos con dy/dx de la animacion
tira_tres:		; Tres disparos y estalla (tipo 4)
	ld iy,071adh		;6b74
	call anima_lado		;6b78   ; anima_lado: Anima con la animacion del lado al que mira
	jr nc,tira		;6b7b   ; al acabar la animacion, tira
	or a			;6b7d
	jr z,tira		;6b7e
	inc (ix+006h)		;6b80   ; un disparo mas
	ld a,(ix+006h)		;6b83
	cp 003h		;6b86   ; tres: estalla
	jr z,L_6B8F		;6b88
	ld (ix+002h),000h		;6b8a   ; vuelve al estado 0
	ret			;6b8e
L_6B8F:
	ld (ix+00ah),004h		;6b8f
	ld (ix+002h),000h		;6b93
	ret			;6b97
tira:		; Tira 0x71B2 / 0x71B8 con el sonido 0x9D74
	ld hl,071b2h		;6b98
	bit 2,(ix+001h)		;6b9b
	jr z,L_6BA4		;6b9f
	ld hl,071b8h		;6ba1
L_6BA4:
	ld iy,0a575h		;6ba4
	ld b,001h		;6ba8
	call dispara_objeto		;6baa   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6bad
	set 1,(iy+000h)		;6bae
	set 1,(iy+000h)		;6bb2
	ld a,(iy+007h)		;6bb6
	ld (iy+004h),a		;6bb9
	ld (iy+006h),a		;6bbc
	ld hl,09d74h		;6bbf
	jp efecto		;6bc2   ; efecto: Toca el guion HL en el primer canal libre
sube_baja_71be:		; Sube y baja con 0x71BE
	ld a,(ix+004h)		;6bc5
	or a			;6bc8
	jr nz,L_6BD1		;6bc9
	ld a,(ix+006h)		;6bcb
	ld (ix+004h),a		;6bce
L_6BD1:
	ld iy,071beh		;6bd1
	jp sube_baja		;6bd5   ; sube_baja: Va hacia el jugador (0x48CD) (ix+4) pasos
canon:		; Apunta hacia la aeromoto segun la distancia (tres alturas) y tira desde la tabla 0x71C3
	set 2,(ix+001h)		;6bd8
	call distancia_x		;6bdc   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_6BE5		;6bdf
	res 2,(ix+001h)		;6be1
L_6BE5:
	call distancia_y		;6be5   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	ld c,a			;6be8   ; la distancia en vertical
	ex af,af'			;6be9
	ld a,c			;6bea
	ld e,000h		;6beb   ; 0: a su altura
	cp 019h		;6bed
	jr c,L_6BF8		;6bef
	ex af,af'			;6bf1
	ld e,001h		;6bf2   ; 1: por encima
	jr c,L_6BF8		;6bf4
	ld e,002h		;6bf6   ; 2: por debajo
L_6BF8:
	ld a,e			;6bf8
	ld (ix+005h),a		;6bf9
	bit 0,(ix+006h)		;6bfc
	jr z,L_6C04		;6c00
	add a,006h		;6c02
L_6C04:
	bit 2,(ix+001h)		;6c04
	jr z,L_6C0C		;6c08
	add a,003h		;6c0a
L_6C0C:
	ld (ix+009h),a		;6c0c   ; el dibujo del canon
	ld a,(ix+005h)		;6c0f   ; la altura * 12: su sitio en la tabla de tiros
	add a,a			;6c12
	add a,a			;6c13
	ld e,a			;6c14
	add a,a			;6c15
	add a,e			;6c16
	bit 2,(ix+001h)		;6c17   ; mirando a la izquierda
	jr z,L_6C1F		;6c1b
	add a,006h		;6c1d   ; 6 bytes mas
L_6C1F:
	ld e,a			;6c1f
	ld d,000h		;6c20
	ld hl,071c3h		;6c22
	add hl,de			;6c25
	ld iy,0a575h		;6c26
	ld b,001h		;6c2a
	call dispara_objeto		;6c2c   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6c2f
	set 1,(iy+000h)		;6c30
	ld a,(ix+009h)		;6c34
	add a,00ch		;6c37
	ld (ix+009h),a		;6c39
	inc (ix+002h)		;6c3c
	ld (ix+004h),002h		;6c3f
	ld hl,09f23h		;6c43
	jp efecto		;6c46   ; efecto: Toca el guion HL en el primer canal libre
cuenta_y_cero:		; Cuenta (ix+4) y vuelve al estado 0
	dec (ix+004h)		;6c49
	ret nz			;6c4c
	ld (ix+002h),000h		;6c4d
	ret			;6c51
vuela_y_estalla:		; Se mueve y al chocar pasa al tipo 6
	call mueve		;6c52   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;6c55   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	ld a,(ix+001h)		;6c58
	and 0f0h		;6c5b
	ret z			;6c5d
	ld (ix+00ah),006h		;6c5e
	ret			;6c62
lanza_71ec:		; Anima 0x71E7 y suelta 0x71EC
	set 0,(ix+001h)		;6c63
	ld iy,071e7h		;6c67
	call anima_lado		;6c6b   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;6c6e
	or a			;6c6f
	ret nz			;6c70
	ld hl,071ech		;6c71
	ld iy,0a305h		;6c74   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;6c78
	jp dispara_objeto		;6c7a   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
cazador:		; Esquiva misiles, sube y baja hacia la aeromoto y cada 16 cuadros le tira
	set 2,(ix+001h)		;6c7d
	call distancia_x		;6c81   ; distancia_x: HL = X del objeto - X del jugador (Cy si el jugador esta a la derecha)
	jr c,L_6C8A		;6c84
	res 2,(ix+001h)		;6c86
L_6C8A:
	call misil_cerca		;6c8a   ; misil_cerca: Z si ningun misil va hacia el; si no, el mas cercano en 0xA001
	ld e,00ah		;6c8d
	ld iy,071f2h		;6c8f
	jp z,aparta		;6c93   ; aparta: Se aparta del misil (arriba o abajo)
	ld (ix+007h),000h		;6c96
	call anima_lado		;6c9a   ; anima_lado: Anima con la animacion del lado al que mira
	ld (ix+008h),0fch		;6c9d
	call distancia_y		;6ca1   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	jr c,L_6CAA		;6ca4
	ld (ix+008h),004h		;6ca6
L_6CAA:
	call mueve		;6caa   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;6cad   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	inc (ix+006h)		;6cb0
	ld a,(ix+006h)		;6cb3
	cp 010h		;6cb6
	ret nz			;6cb8
	ld (ix+006h),000h		;6cb9
	ld hl,07204h		;6cbd
	bit 2,(ix+001h)		;6cc0
	jr z,L_6CC9		;6cc4
	ld hl,0720ah		;6cc6
L_6CC9:
	ld iy,0a305h		;6cc9   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;6ccd
	call dispara_objeto		;6ccf   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6cd2
	set 1,(iy+000h)		;6cd3
	ret			;6cd7
vuela_71fd:		; Vuela (0x71FD) y al pisar suelo pasa al tipo 4
	ld iy,071fdh		;6cd8
	call vuela		;6cdc   ; vuela: Vuela (ix+4) pasos con dy/dx de la animacion
	bit 6,(ix+001h)		;6cdf
	ret z			;6ce3
	ld (ix+00ah),004h		;6ce4
	ret			;6ce8
nodriza:		; Mientras quede un tipo 0x28, anima y suelta 0x721A cada 4 cuadros
	ld a,028h		;6ce9
	ld iy,0a305h		;6ceb   ; 0xA305 las 22 fichas de los objetos
	ld b,01eh		;6cef
	call busca_tipo		;6cf1   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	jr nc,L_6CFB		;6cf4
	ld (ix+002h),001h		;6cf6
	ret			;6cfa
L_6CFB:
	ld iy,07210h		;6cfb
	call anima_lado		;6cff   ; anima_lado: Anima con la animacion del lado al que mira
	jr nc,L_6D28		;6d02
	ld a,(ix+005h)		;6d04
	or a			;6d07
	jr nz,L_6D1F		;6d08
	ld (ix+005h),004h		;6d0a
	ld (ix+007h),000h		;6d0e
	ld (ix+008h),0feh		;6d12
	call distancia_y		;6d16   ; distancia_y: A = |Y del jugador - Y del objeto| (Cy si el objeto esta debajo)
	jr c,L_6D1F		;6d19
	ld (ix+008h),002h		;6d1b
L_6D1F:
	dec (ix+005h)		;6d1f
	call mueve		;6d22   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;6d25   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
L_6D28:
	inc (ix+004h)		;6d28   ; cada 4 cuadros
	ld a,(ix+004h)		;6d2b
	cp 004h		;6d2e
	ret nz			;6d30
	ld (ix+004h),000h		;6d31   ; otra vuelta
	ld hl,0721ah		;6d35   ; suelta 0x721A
	ld iy,0a575h		;6d38
	ld b,002h		;6d3c
	call dispara_objeto		;6d3e   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6d41
	set 1,(iy+000h)		;6d42   ; sin chocar
	ret			;6d46
final_estalla:		; Anima 0x7215; al acabar se borra y prepara el final (0x042B)
	ld iy,07215h		;6d47
	call anima_lado		;6d4b   ; anima_lado: Anima con la animacion del lado al que mira
	ret nc			;6d4e
	or a			;6d4f
	ret z			;6d50
	set 2,(ix+000h)		;6d51
	jp L_042B		;6d55
anima_7220:		; Anima 0x7220
	ld iy,07220h		;6d58
	jp anima_lado		;6d5c   ; anima_lado: Anima con la animacion del lado al que mira
espera_final:		; Sin pintar hasta el final (0xA2EF); entonces tramos de 0x7225
	set 5,(ix+000h)		;6d5f   ; no se pinta...
	ld a,(0a2efh)		;6d63   ; ...hasta el final
	or a			;6d66
	ret z			;6d67
	set 1,(ix+001h)		;6d68   ; sin choques
	res 5,(ix+000h)		;6d6c   ; se pinta
	ld iy,07225h		;6d70   ; los tramos del final
	call mueve_tramos		;6d74   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;6d77
	inc (ix+002h)		;6d78   ; siguiente estado
	ret			;6d7b
suelta_7230:		; Suelta 0x7230 y siguiente estado
	ld hl,07230h		;6d7c
	ld iy,0a305h		;6d7f   ; 0xA305 las 22 fichas de los objetos
	ld b,01eh		;6d83
	call dispara_objeto		;6d85   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	inc (ix+002h)		;6d88
	ret			;6d8b
despierta_2b:		; Si no queda el tipo 4, pasa al tipo 0x2B
	ld e,02bh		;6d8c
	jr despierta_e		;6d8e
despierta_2c:		; Si no queda el tipo 4, pasa al tipo 0x2C
	ld e,02ch		;6d90
despierta_e:		; Pasa al tipo E en cuanto no queda ninguno del tipo 4
	push de			;6d92
	ld a,004h		;6d93
	ld iy,0a305h		;6d95   ; 0xA305 las 22 fichas de los objetos
	ld b,01eh		;6d99
	call busca_tipo		;6d9b   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	pop de			;6d9e
	ret nc			;6d9f
	ld (ix+004h),014h		;6da0
	ld (ix+00ah),e		;6da4
	ld (ix+002h),000h		;6da7
	ret			;6dab
final:		; El final del juego: la pantalla del final con la aeromoto, OPERA SOFT y MCMLXXXVIII, hasta pulsar BS
	ld iy,07236h		;6dac
	call anima_o_sale		;6db0   ; anima_o_sale: Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo m
	dec (ix+004h)		;6db3
	ret nz			;6db6   ; todo fuera
	call vacia_objetos		;6db7   ; vacia_objetos: Las fichas de objetos (0xA2D5-0xA5C5) a cero y las dos marcas de fin 0
	call pinta_fondo_final		;6dba   ; el fondo del final
	call funde		;6dbd   ; la zona de juego en negro poco a poco
	ld ix,0a2e5h		;6dc0   ; 0xA2E5 la ficha del jugador
	ld iy,0a2f5h		;6dc4   ; 0xA2F5 la ficha del visor
	ld b,001h		;6dc8
	ld hl,07239h		;6dca   ; la aeromoto del final
	call dispara_objeto		;6dcd   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ld (iy+004h),008h		;6dd0
	ld b,008h		;6dd4
	ld c,00ah		;6dd6
	ld (0a02dh),bc		;6dd8   ; 0xA02D origen de las bandas (fila, columna)
	ld hl,0002ah		;6ddc
	ld (0a02fh),hl		;6ddf   ; 0xA02F ancho de lo que se ve
	ld hl,00040h		;6de2
	ld (0a031h),hl		;6de5   ; 0xA031 alto de lo que se ve
	ld hl,00000h		;6de8
	ld (0a033h),hl		;6deb   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
final_cuadro:		; Un cuadro del final hasta que la aeromoto acaba
	ld b,008h		;6dee
	ld c,00ah		;6df0
	ld d,02ah		;6df2
	ld e,040h		;6df4
	call cuadro_minijuego		;6df6   ; cuadro_minijuego: Borra el rectangulo D, E y hace un cuadro de objetos
	call vuelca_zona		;6df9   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	ld e,008h		;6dfc
	call espera_cuadros		;6dfe   ; espera_cuadros: Espera a que el contador de interrupciones 0xA015 llegue a E, y lo pon
	ld a,(0a2f5h)		;6e01   ; 0xA2F5 la ficha del visor
	or a			;6e04
	jr nz,final_cuadro		;6e05
	ld iy,06fech		;6e07
	call escribe_cadena		;6e0b   ; escribe_cadena: Escribe la cadena IY en el bufer: 0xFF fila columna cambia de sitio, 0
	call vuelca_zona		;6e0e   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
final_espera:		; Espera BS y vuelve a empezar
	call lee_mandos		;6e11   ; lee_mandos: 0x9FD6 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	ld a,(09fd6h)		;6e14   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 7,a		;6e17
	jr z,final_espera		;6e19
	xor a			;6e1b
	ld (09fdah),a		;6e1c   ; 0x9FDA el ultimo punto de control (0 = ninguno)
	jp partida_nueva		;6e1f   ; partida_nueva: Vuelta a empezar: presentacion, partida nueva y bucle de juego (tambie
lluvia:		; Cada 8 cuadros suelta 0x723F en un sitio al azar (40 veces)
	ld a,(ix+005h)		;6e22
	cp 03ah		;6e25
	jr nz,lluvia_cuenta		;6e27
	set 2,(ix+000h)		;6e29
	ret			;6e2d
lluvia_cuenta:		; Cuenta los cuadros de la lluvia
	set 5,(ix+000h)		;6e2e
	dec (ix+004h)		;6e32
	ret nz			;6e35
	ld (ix+004h),008h		;6e36
	inc (ix+005h)		;6e3a
	ld a,(ix+005h)		;6e3d
	cp 032h		;6e40
	ret nc			;6e42
	ld iy,0a305h		;6e43   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;6e47
	ld hl,0723fh		;6e49
	call dispara_objeto		;6e4c   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ret c			;6e4f
	call azar		;6e50   ; azar: A = numero al azar (0x9FE1, multiplicador lineal)
	and 003h		;6e53
	ld (iy+009h),a		;6e55
	set 0,(iy+001h)		;6e58
	ret			;6e5c
cae_fuera:		; Se mueve y al salir de la pantalla se borra
	call mueve		;6e5d   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	bit 6,(ix+000h)		;6e60
	ret z			;6e64
	set 2,(ix+000h)		;6e65
	ret			;6e69

; ----------------------------------------------------------------------
; DATOS tamanos: Alto y ancho de cada tipo de objeto, para los choques
;   0x6e6a..0x6eca  (96 bytes)
DATA_tamanos:
	defb 01dh,008h	; 6e6a
	defb 009h,003h	; 6e6c
	defb 011h,005h	; 6e6e
	defb 015h,006h	; 6e70
	defb 018h,006h	; 6e72
	defb 010h,004h	; 6e74
	defb 008h,003h	; 6e76
	defb 005h,003h	; 6e78
	defb 00bh,002h	; 6e7a
	defb 010h,004h	; 6e7c
	defb 00dh,004h	; 6e7e
	defb 001h,001h	; 6e80
	defb 010h,004h	; 6e82
	defb 014h,00ah	; 6e84
	defb 007h,004h	; 6e86
	defb 001h,001h	; 6e88
	defb 00fh,002h	; 6e8a
	defb 012h,008h	; 6e8c
	defb 012h,008h	; 6e8e
	defb 001h,001h	; 6e90
	defb 011h,006h	; 6e92
	defb 01eh,006h	; 6e94
	defb 008h,002h	; 6e96
	defb 001h,001h	; 6e98
	defb 001h,001h	; 6e9a
	defb 001h,001h	; 6e9c
	defb 001h,001h	; 6e9e
	defb 018h,004h	; 6ea0
	defb 070h,004h	; 6ea2
	defb 001h,001h	; 6ea4
	defb 004h,010h	; 6ea6
	defb 001h,001h	; 6ea8
	defb 00eh,006h	; 6eaa
	defb 03ah,008h	; 6eac
	defb 004h,009h	; 6eae
	defb 019h,006h	; 6eb0
	defb 004h,002h	; 6eb2
	defb 021h,006h	; 6eb4
	defb 01bh,004h	; 6eb6
	defb 020h,00ch	; 6eb8
	defb 012h,003h	; 6eba
	defb 001h,001h	; 6ebc
	defb 001h,001h	; 6ebe
	defb 001h,001h	; 6ec0
	defb 001h,001h	; 6ec2
	defb 001h,001h	; 6ec4
	defb 001h,001h	; 6ec6
	defb 001h,001h	; 6ec8

; ----------------------------------------------------------------------
; DATOS teclas_juego: Las 8 teclas del juego (mascara y fila): BS, STOP,
;   ENTER, espacio, P, O, A, Q
;   0x6eca..0x6edb  (17 bytes)
DATA_teclas_juego:
	defb 008h,020h,007h,010h,007h,080h,007h,001h,008h,020h,004h,010h,004h,040h,002h,040h	; 6eca  . ....... ...@.@
	defb 004h	; 6eda

; ----------------------------------------------------------------------
; DATOS objetos_nivel: Los 68 objetos del nivel: tipo, Y y X de 16 bits; 0xFF
;   acaba
;   0x6edb..0x6fec  (273 bytes)
DATA_objetos_nivel:
	defb 000h,014h,014h,000h	; 6edb
	defb 001h,014h,014h,000h	; 6edf
	defb 015h,04eh,058h,000h	; 6ee3
	defb 00fh,04ah,066h,000h	; 6ee7
	defb 011h,024h,066h,000h	; 6eeb
	defb 00fh,04ah,08ah,000h	; 6eef
	defb 015h,04eh,090h,000h	; 6ef3
	defb 009h,04ah,0bbh,000h	; 6ef7
	defb 01bh,058h,0c4h,000h	; 6efb
	defb 00ah,03bh,0ceh,000h	; 6eff
	defb 015h,04eh,0ech,000h	; 6f03
	defb 00fh,04ah,002h,001h	; 6f07
	defb 011h,01ch,00ch,001h	; 6f0b
	defb 00dh,033h,016h,001h	; 6f0f
	defb 00bh,000h,040h,001h	; 6f13
	defb 00dh,043h,076h,001h	; 6f17
	defb 01bh,058h,0b2h,001h	; 6f1b
	defb 00dh,033h,0b6h,001h	; 6f1f
	defb 00bh,000h,0d6h,001h	; 6f23
	defb 00ah,042h,0f2h,001h	; 6f27
	defb 00bh,000h,01ah,002h	; 6f2b
	defb 01bh,058h,034h,002h	; 6f2f
	defb 00fh,04ah,03eh,002h	; 6f33
	defb 011h,028h,04ch,002h	; 6f37
	defb 015h,04eh,04eh,002h	; 6f3b
	defb 01ch,002h,05ah,002h	; 6f3f
	defb 025h,020h,08dh,002h	; 6f43
	defb 00ah,034h,0eah,002h	; 6f47
	defb 01fh,03ah,0f0h,002h	; 6f4b
	defb 01dh,06ch,030h,003h	; 6f4f
	defb 01bh,058h,072h,003h	; 6f53
	defb 01fh,042h,07ch,003h	; 6f57
	defb 021h,036h,084h,003h	; 6f5b
	defb 013h,03ah,0c8h,003h	; 6f5f
	defb 01fh,02eh,0e4h,003h	; 6f63
	defb 01bh,058h,006h,004h	; 6f67
	defb 026h,028h,00ch,004h	; 6f6b
	defb 013h,026h,076h,004h	; 6f6f
	defb 021h,035h,084h,004h	; 6f73
	defb 00ah,03ch,090h,004h	; 6f77
	defb 01dh,06ch,0aeh,004h	; 6f7b
	defb 023h,017h,0e3h,004h	; 6f7f
	defb 01fh,022h,04eh,005h	; 6f83
	defb 01dh,068h,06ch,005h	; 6f87
	defb 01bh,048h,080h,005h	; 6f8b
	defb 026h,014h,0a0h,005h	; 6f8f
	defb 01ch,000h,0bah,005h	; 6f93
	defb 025h,040h,0e4h,005h	; 6f97
	defb 025h,000h,0ech,005h	; 6f9b
	defb 025h,040h,004h,006h	; 6f9f
	defb 023h,018h,023h,006h	; 6fa3
	defb 00ah,034h,04eh,006h	; 6fa7
	defb 01bh,058h,05ah,006h	; 6fab
	defb 023h,018h,06bh,006h	; 6faf
	defb 023h,018h,0afh,006h	; 6fb3
	defb 01bh,04eh,0dch,006h	; 6fb7
	defb 023h,028h,0efh,006h	; 6fbb
	defb 01bh,058h,03ch,007h	; 6fbf
	defb 021h,036h,070h,007h	; 6fc3
	defb 01ch,001h,084h,007h	; 6fc7
	defb 025h,020h,0a0h,007h	; 6fcb
	defb 027h,040h,0edh,007h	; 6fcf
	defb 028h,00eh,0f7h,007h	; 6fd3
	defb 028h,026h,0f7h,007h	; 6fd7
	defb 028h,03eh,0f7h,007h	; 6fdb
	defb 028h,056h,0f7h,007h	; 6fdf
	defb 029h,07fh,0d1h,007h	; 6fe3
	defb 02ah,07fh,0e5h,007h	; 6fe7
	defb 0ffh	; 6feb

; ----------------------------------------------------------------------
; DATOS texto_final: El texto del final: OPERA SOFT y MCMLXXXVIII (0xFF fila
;   columna delante de cada uno)
;   0x6fec..0x7004  (24 bytes)
DATA_texto_final:
	defb 0ffh,018h,014h,04fh,050h,045h,052h,041h,020h,020h,053h,04fh,046h,054h,0ffh,028h	; 6fec  ...OPERA  SOFT.(
	defb 014h,04dh,043h,04dh,04ch,058h,058h,058h	; 6ffc  .MCMLXXX

; ----------------------------------------------------------------------
; DATOS fin_texto_final: El final del texto del final ('VIII' y el 0): el
;   codigo busca los puntos de control desde aqui, 5 bytes antes del primero
;   0x7004..0x7009  (5 bytes)
DATA_fin_texto_final:
	defb 056h,049h,049h,049h,000h	; 7004

; ----------------------------------------------------------------------
; DATOS puntos_control: Los puntos de control: X del fondo, Y, bandas y numero
;   (5 bytes); 0xFFFF acaba
;   0x7009..0x7029  (32 bytes)
DATA_puntos_control:
	defb 000h,000h,070h,004h,000h,034h,001h,070h,000h,005h,0a0h,002h,070h,000h,00ah,0bch	; 7009  ..p..4.p....p...
	defb 003h,070h,000h,00fh,038h,005h,050h,000h,014h,006h,006h,070h,000h,019h,0ffh,0ffh	; 7019  .p..8.P....p....

; ----------------------------------------------------------------------
; DATOS movimientos: Los movimientos de la aeromoto: direccion pulsada y
;   rutina; 0xFF acaba
;   0x7029..0x703c  (19 bytes)
DATA_movimientos:
	defb 008h,007h,036h,004h,030h,036h,001h,059h,036h,009h,067h,036h,005h,072h,036h,000h	; 7029  ..6.06.Y6.g6.r6.
	defb 0f9h,036h,0ffh	; 7039

; ----------------------------------------------------------------------
; DATOS anim_703c: Animacion o tabla que recorre IY: la usa aeromoto_mueve
;   (Mueve la aeromoto: dibujo del giro (0x703C recta, 0x704B y 0)
;   0x703c..0x7041  (5 bytes)
DATA_anim_703c:
	defb 005h,000h,001h,002h,003h	; 703c

; ----------------------------------------------------------------------
; DATOS anim_7041: Animacion o tabla que recorre IY: la usa aeromoto_frena
;   (Sin teclas: frena y vuelve a la recta (0x7041)); pierde_vida (Pierde una
;   vida (0x9FDB; sin vidas, fin de partida) y reapar)
;   0x7041..0x7046  (5 bytes)
DATA_anim_7041:
	defb 00ah,000h,001h,002h,003h	; 7041

; ----------------------------------------------------------------------
; DATOS anim_7046: Animacion o tabla que recorre IY: la usa girando_der (Gira
;   hacia el otro (0xA00F baja hasta 0))
;   0x7046..0x704b  (5 bytes)
DATA_anim_7046:
	defb 003h,004h,005h,006h,007h	; 7046

; ----------------------------------------------------------------------
; DATOS anim_704b: Animacion o tabla que recorre IY: la usa girando_izq (Gira
;   hacia un lado (0xA00F sube hasta 0))
;   0x704b..0x7050  (5 bytes)
DATA_anim_704b:
	defb 003h,008h,009h,00ah,00bh	; 704b

; ----------------------------------------------------------------------
; DATOS anim_7050: Animacion o tabla que recorre IY: la usa aeromoto_choque
;   (Estado 2: el choque de lado; al acabar la animacion, estado )
;   0x7050..0x7055  (5 bytes)
DATA_anim_7050:
	defb 001h,008h,009h,00ah,00bh	; 7050

; ----------------------------------------------------------------------
; DATOS anim_7055: Animacion o tabla que recorre IY: la usa aeromoto_rebota
;   (Estado 3: un salto de 6 pasos hacia atras (0x7055) y luego e)
;   0x7055..0x7060  (11 bytes)
DATA_anim_7055:
	defb 000h,00ch,00fh,010h,013h,00ch,00fh,010h,013h,004h,002h	; 7055  ...........

; ----------------------------------------------------------------------
; DATOS anim_7060: Animacion o tabla que recorre IY: la usa aeromoto_rota
;   (Estado 4: anima 0x7060, recupera la caja de 0x1D x 8 y pierd)
;   0x7060..0x7065  (5 bytes)
DATA_anim_7060:
	defb 006h,014h,014h,015h,015h	; 7060

; ----------------------------------------------------------------------
; DATOS anim_7065: Animacion o tabla que recorre IY: la usa
;   aeromoto_estrellada (Estado 1 de la aeromoto: anima 0x7065 y pierde una
;   vida)
;   0x7065..0x7068  (3 bytes)
DATA_anim_7065:
	defb 002h,016h,019h	; 7065

; ----------------------------------------------------------------------
; DATOS anim_7068: Animacion o tabla que recorre IY: la usa piloto (El piloto
;   (tipo 1): va sobre la aeromoto, con el dibujo segu)
;   0x7068..0x706b  (3 bytes)
DATA_anim_7068:
	defb 016h,071h,070h	; 7068

; ----------------------------------------------------------------------
; DATOS anim_706b: Animacion o tabla que recorre IY: la usa piloto (El piloto
;   (tipo 1): va sobre la aeromoto, con el dibujo segu)
;   0x706b..0x706e  (3 bytes)
DATA_anim_706b:
	defb 013h,07bh,070h	; 706b

; ----------------------------------------------------------------------
; DATOS anim_706e: Animacion o tabla que recorre IY: la usa piloto (El piloto
;   (tipo 1): va sobre la aeromoto, con el dibujo segu)
;   0x706e..0x7080  (18 bytes)
DATA_anim_706e:
	defb 019h,076h,070h,000h,000h,001h,006h,007h,000h,002h,003h,008h,009h,000h,004h,005h	; 706e  .vp.............
	defb 00ah,00bh	; 707e

; ----------------------------------------------------------------------
; DATOS anim_7080: Animacion o tabla que recorre IY: la usa piloto_tocado (El
;   piloto con la animacion 0x7080)
;   0x7080..0x7085  (5 bytes)
DATA_anim_7080:
	defb 000h,00ch,00fh,010h,013h	; 7080

; ----------------------------------------------------------------------
; DATOS anim_7085: Animacion o tabla que recorre IY: la usa piloto_cae (Estado
;   1 del piloto: cae con la animacion 0x7085 y deja de p); piloto_sale (El
;   piloto (ficha 0xA2F5) sale despedido: animacion 0x7085, l)
;   0x7085..0x708a  (5 bytes)
DATA_anim_7085:
	defb 001h,014h,018h,014h,018h	; 7085

; ----------------------------------------------------------------------
; DATOS anim_708a: Animacion o tabla que recorre IY: la usa explota_708a
;   (Animacion 0x708A y se borra)
;   0x708a..0x708d  (3 bytes)
DATA_anim_708a:
	defb 000h,000h,004h	; 708a

; ----------------------------------------------------------------------
; DATOS anim_708d: Animacion o tabla que recorre IY: la usa explota_708d
;   (Animacion 0x708D y se borra)
;   0x708d..0x7090  (3 bytes)
DATA_anim_708d:
	defb 000h,000h,006h	; 708d

; ----------------------------------------------------------------------
; DATOS anim_7090: Animacion o tabla que recorre IY: la usa explota_7090
;   (Animacion 0x7090 y se borra)
;   0x7090..0x7093  (3 bytes)
DATA_anim_7090:
	defb 000h,000h,004h	; 7090

; ----------------------------------------------------------------------
; DATOS anim_7093: Animacion o tabla que recorre IY: la usa explota_7093
;   (Animacion 0x7093 y se borra)
;   0x7093..0x7096  (3 bytes)
DATA_anim_7093:
	defb 000h,000h,002h	; 7093

; ----------------------------------------------------------------------
; DATOS anim_7096: Animacion o tabla que recorre IY: la usa sube_tres (Tres
;   pasos de animacion soltando 0x70A2; al tercero, el viso)
;   0x7096..0x709c  (6 bytes)
DATA_anim_7096:
	defb 000h,000h,0f4h,005h,00ch,005h	; 7096

; ----------------------------------------------------------------------
; DATOS tabla_709c: Tabla o objeto que se suelta: lo usa estado_mas (Estado +
;   1 y fuera de secuencia)
;   0x709c..0x70a2  (6 bytes)
DATA_tabla_709c:
	defb 000h,000h,000h,000h,002h,000h	; 709c

; ----------------------------------------------------------------------
; DATOS tabla_70a2: Tabla o objeto que se suelta: lo usa sube_tres (Tres pasos
;   de animacion soltando 0x70A2; al tercero, el viso)
;   0x70a2..0x70a8  (6 bytes)
DATA_tabla_70a2:
	defb 003h,002h,000h,000h,006h,000h	; 70a2

; ----------------------------------------------------------------------
; DATOS tabla_70a8: Tabla o objeto que se suelta: lo usa misiles (Al pulsar
;   disparo (no si ya estaba pulsado): un misil (0x70A)
;   0x70a8..0x70ae  (6 bytes)
DATA_tabla_70a8:
	defb 00bh,008h,000h,004h,007h,000h	; 70a8

; ----------------------------------------------------------------------
; DATOS tabla_70ae: Tabla o objeto que se suelta: lo usa misiles (Al pulsar
;   disparo (no si ya estaba pulsado): un misil (0x70A)
;   0x70ae..0x70b4  (6 bytes)
DATA_tabla_70ae:
	defb 00bh,0ffh,000h,0fch,007h,001h	; 70ae

; ----------------------------------------------------------------------
; DATOS anim_70b4: Animacion o tabla que recorre IY: la usa misil (El misil:
;   corre hacia donde mira (2 mas la velocidad de la a)
;   0x70b4..0x70b9  (5 bytes)
DATA_anim_70b4:
	defb 000h,000h,001h,002h,003h	; 70b4

; ----------------------------------------------------------------------
; DATOS tabla_70b9: Tabla o objeto que se suelta: lo usa bombas (Al pulsar A:
;   una bomba (0x70B9 o 0x70BF) en las 2 fichas de )
;   0x70b9..0x70bf  (6 bytes)
DATA_tabla_70b9:
	defb 00eh,006h,000h,000h,008h,000h	; 70b9

; ----------------------------------------------------------------------
; DATOS tabla_70bf: Tabla o objeto que se suelta: lo usa bombas (Al pulsar A:
;   una bomba (0x70B9 o 0x70BF) en las 2 fichas de )
;   0x70bf..0x70c5  (6 bytes)
DATA_tabla_70bf:
	defb 00eh,001h,000h,000h,008h,000h	; 70bf

; ----------------------------------------------------------------------
; DATOS anim_70c5: Animacion o tabla que recorre IY: la usa bomba (La bomba:
;   cae acelerando (dy hasta 4) y al pisar suelo, o sa)
;   0x70c5..0x70ca  (5 bytes)
DATA_anim_70c5:
	defb 000h,000h,001h,002h,003h	; 70c5

; ----------------------------------------------------------------------
; DATOS anim_70ca: Animacion o tabla que recorre IY: la usa flota (Se mueve
;   por los tramos de 0x70CA)
;   0x70ca..0x70e3  (25 bytes)
DATA_anim_70ca:
	defb 000h,000h,003h,000h,003h,000h,000h,00ah,0feh,0ffh,00ah,0feh,001h,00ah,002h,001h	; 70ca  ................
	defb 00ah,002h,0ffh,0ffh,000h,000h,001h,000h,0feh	; 70da  .........

; ----------------------------------------------------------------------
; DATOS tabla_70e3: Tabla o objeto que se suelta: lo usa lanza_70e3 (Cada 32
;   cuadros suelta el objeto 0x70E3)
;   0x70e3..0x70e9  (6 bytes)
DATA_tabla_70e3:
	defb 000h,000h,000h,000h,00ch,000h	; 70e3

; ----------------------------------------------------------------------
; DATOS anim_70e9: Animacion o tabla que recorre IY: la usa cae_y_estalla
;   (Anima 0x70E9, cae y al pisar suelo pasa al tipo 6)
;   0x70e9..0x70ee  (5 bytes)
DATA_anim_70e9:
	defb 000h,000h,003h,000h,003h	; 70e9

; ----------------------------------------------------------------------
; DATOS anim_70ee: Animacion o tabla que recorre IY: la usa tira_cada_10 (Mira
;   al jugador y cada 10 cuadros le tira 0x70F8)
;   0x70ee..0x70f3  (5 bytes)
DATA_anim_70ee:
	defb 000h,000h,002h,004h,006h	; 70ee

; ----------------------------------------------------------------------
; DATOS anim_70f3: Animacion o tabla que recorre IY: la usa anima_70f3 (Anima
;   0x70F3 y vuelve al estado 0)
;   0x70f3..0x70f8  (5 bytes)
DATA_anim_70f3:
	defb 002h,003h,003h,007h,007h	; 70f3

; ----------------------------------------------------------------------
; DATOS tabla_70f8: Tabla o objeto que se suelta: lo usa tira_cada_10 (Mira al
;   jugador y cada 10 cuadros le tira 0x70F8)
;   0x70f8..0x70fe  (6 bytes)
DATA_tabla_70f8:
	defb 006h,00ch,000h,000h,00eh,000h	; 70f8

; ----------------------------------------------------------------------
; DATOS tabla_70fe: Tabla o objeto que se suelta: lo usa tira_cada_10 (Mira al
;   jugador y cada 10 cuadros le tira 0x70F8)
;   0x70fe..0x7104  (6 bytes)
DATA_tabla_70fe:
	defb 006h,0feh,000h,000h,00eh,000h	; 70fe

; ----------------------------------------------------------------------
; DATOS anim_7104: Animacion o tabla que recorre IY: la usa sube_baja_7104
;   (Sube y baja (0x7104); al chocar, tipo 6)
;   0x7104..0x7109  (5 bytes)
DATA_anim_7104:
	defb 000h,000h,001h,002h,003h	; 7104

; ----------------------------------------------------------------------
; DATOS tabla_7109: Tabla o objeto que se suelta: lo usa lanza_7109 (Cada 64
;   cuadros suelta 0x7109)
;   0x7109..0x710f  (6 bytes)
DATA_tabla_7109:
	defb 000h,000h,000h,000h,010h,000h	; 7109

; ----------------------------------------------------------------------
; DATOS anim_710f: Animacion o tabla que recorre IY: la usa flota_710f (Tramos
;   de 0x710F; al tocar techo, se borra)
;   0x710f..0x711a  (11 bytes)
DATA_anim_710f:
	defb 000h,000h,001h,000h,001h,000h,000h,064h,0fch,000h,0ffh	; 710f  .......d...

; ----------------------------------------------------------------------
; DATOS tabla_711a: Tabla o objeto que se suelta: lo usa lanzador_suelo (A la
;   altura de la aeromoto: suelta 0x711A dos veces y se bor)
;   0x711a..0x7120  (6 bytes)
DATA_tabla_711a:
	defb 000h,000h,000h,000h,012h,000h	; 711a

; ----------------------------------------------------------------------
; DATOS anim_7120: Animacion o tabla que recorre IY: la usa esquiva (Si un
;   misil va hacia el, se aparta (0x695C); si no, sube y b); esquiva_vuelve
;   (Tramos de 0x7120 y vuelve al estado 0)
;   0x7120..0x712b  (11 bytes)
DATA_anim_7120:
	defb 000h,000h,003h,004h,007h,000h,002h,001h,004h,002h,0ffh	; 7120  ...........

; ----------------------------------------------------------------------
; DATOS tabla_712b: Tabla o objeto que se suelta: lo usa objetos_presentacion
;   (Los 8 objetos de la presentacion (0x712B, 6 bytes))
;   0x712b..0x715b  (48 bytes)
DATA_tabla_712b:
	defb 0ach,0d6h,006h,003h,019h,000h,000h,0d6h,000h,003h,019h,000h,054h,0d6h,0fah,003h	; 712b  ............T...
	defb 019h,000h,054h,000h,0fah,000h,019h,000h,054h,02ah,0fah,0fdh,019h,000h,000h,02ah	; 713b  ..T.....T*.....*
	defb 000h,0fdh,019h,000h,0ach,02ah,006h,0fdh,019h,000h,0ach,000h,006h,000h,019h,000h	; 714b  .....*..........

; ----------------------------------------------------------------------
; DATOS tabla_715b: Tabla o objeto que se suelta: lo usa crea_715b (Si no
;   queda el tipo 0x1A, crea 0x715B con el guion de 0x8CFC)
;   0x715b..0x7161  (6 bytes)
DATA_tabla_715b:
	defb 0fdh,00eh,000h,000h,01ah,000h	; 715b

; ----------------------------------------------------------------------
; DATOS interruptores: Los 9 interruptores: encendido (0/1) y su X (3 bytes)
;   0x7161..0x717c  (27 bytes)
DATA_interruptores:
	defb 000h,0c4h,000h,000h,0b2h,001h,000h,034h,002h,000h,072h,003h,000h,006h,004h,000h	; 7161  .......4..r.....
	defb 080h,005h,000h,03ch,007h,000h,0dch,006h,000h,05ah,006h	; 7171  ...<.....Z.

; ----------------------------------------------------------------------
; DATOS anim_717c: Animacion o tabla que recorre IY: la usa puerta (Una
;   puerta: se abre (se borra) cuando estan encendidos todos)
;   0x717c..0x7181  (5 bytes)
DATA_anim_717c:
	defb 001h,000h,001h,000h,001h	; 717c

; ----------------------------------------------------------------------
; DATOS puertas: Las puertas: cuantos interruptores, X de la puerta y la lista
;   de sus interruptores (5 bytes)
;   0x7181..0x7190  (15 bytes)
DATA_puertas:
	defb 003h,05ah,002h,061h,071h,003h,0bah,005h,06ah,071h,003h,084h,007h,073h,071h	; 7181  .Z.aq...jq...sq

; ----------------------------------------------------------------------
; DATOS anim_7190: Animacion o tabla que recorre IY: la usa torreta (Mira a la
;   aeromoto y le tira 0x719A / 0x71A0 con el sonido 0)
;   0x7190..0x7195  (5 bytes)
DATA_anim_7190:
	defb 014h,000h,001h,003h,004h	; 7190

; ----------------------------------------------------------------------
; DATOS anim_7195: Animacion o tabla que recorre IY: la usa torreta_espera
;   (Anima 0x7195 y vuelve al estado 0)
;   0x7195..0x719a  (5 bytes)
DATA_anim_7195:
	defb 005h,002h,002h,005h,005h	; 7195

; ----------------------------------------------------------------------
; DATOS tabla_719a: Tabla o objeto que se suelta: lo usa torreta (Mira a la
;   aeromoto y le tira 0x719A / 0x71A0 con el sonido 0)
;   0x719a..0x71a0  (6 bytes)
DATA_tabla_719a:
	defb 008h,000h,0fch,0feh,016h,000h	; 719a

; ----------------------------------------------------------------------
; DATOS tabla_71a0: Tabla o objeto que se suelta: lo usa torreta (Mira a la
;   aeromoto y le tira 0x719A / 0x71A0 con el sonido 0)
;   0x71a0..0x71a6  (6 bytes)
DATA_tabla_71a0:
	defb 008h,006h,0fch,002h,016h,000h	; 71a0

; ----------------------------------------------------------------------
; DATOS anim_71a6: Animacion o tabla que recorre IY: la usa vuela_o_tira
;   (Lejos de la aeromoto vuela hacia ella; cerca le tira)
;   0x71a6..0x71ad  (7 bytes)
DATA_anim_71a6:
	defb 000h,000h,003h,004h,007h,000h,001h	; 71a6

; ----------------------------------------------------------------------
; DATOS anim_71ad: Animacion o tabla que recorre IY: la usa tira_tres (Tres
;   disparos y estalla (tipo 4))
;   0x71ad..0x71b2  (5 bytes)
DATA_anim_71ad:
	defb 000h,008h,00dh,00eh,013h	; 71ad

; ----------------------------------------------------------------------
; DATOS tabla_71b2: Tabla o objeto que se suelta: lo usa tira (Tira 0x71B2 /
;   0x71B8 con el sonido 0x9D74)
;   0x71b2..0x71b8  (6 bytes)
DATA_tabla_71b2:
	defb 00ch,008h,000h,001h,022h,000h	; 71b2

; ----------------------------------------------------------------------
; DATOS tabla_71b8: Tabla o objeto que se suelta: lo usa tira (Tira 0x71B2 /
;   0x71B8 con el sonido 0x9D74)
;   0x71b8..0x71be  (6 bytes)
DATA_tabla_71b8:
	defb 00ch,0fch,000h,032h,022h,000h	; 71b8

; ----------------------------------------------------------------------
; DATOS anim_71be: Animacion o tabla que recorre IY: la usa sube_baja_71be
;   (Sube y baja con 0x71BE)
;   0x71be..0x71c3  (5 bytes)
DATA_anim_71be:
	defb 000h,000h,001h,002h,003h	; 71be

; ----------------------------------------------------------------------
; DATOS tabla_71c3: Tabla o objeto que se suelta: lo usa canon (Apunta hacia
;   la aeromoto segun la distancia (tres alturas) y)
;   0x71c3..0x71e7  (36 bytes)
DATA_tabla_71c3:
	defb 008h,00ah,000h,002h,024h,000h,008h,0fch,000h,0feh,024h,003h,000h,00ah,0fdh,002h	; 71c3  ....$.....$.....
	defb 024h,001h,000h,0fch,0fdh,0feh,024h,004h,00ch,00ah,003h,002h,024h,002h,00ch,0fch	; 71d3  $.....$.....$...
	defb 003h,0feh,024h,005h	; 71e3

; ----------------------------------------------------------------------
; DATOS anim_71e7: Animacion o tabla que recorre IY: la usa lanza_71ec (Anima
;   0x71E7 y suelta 0x71EC)
;   0x71e7..0x71ec  (5 bytes)
DATA_anim_71e7:
	defb 010h,000h,001h,002h,003h	; 71e7

; ----------------------------------------------------------------------
; DATOS tabla_71ec: Tabla o objeto que se suelta: lo usa lanza_71ec (Anima
;   0x71E7 y suelta 0x71EC)
;   0x71ec..0x71f2  (6 bytes)
DATA_tabla_71ec:
	defb 012h,0fch,000h,000h,004h,000h	; 71ec

; ----------------------------------------------------------------------
; DATOS anim_71f2: Animacion o tabla que recorre IY: la usa cazador (Esquiva
;   misiles, sube y baja hacia la aeromoto y cada 16 cua)
;   0x71f2..0x71fd  (11 bytes)
DATA_anim_71f2:
	defb 000h,000h,001h,002h,003h,000h,002h,001h,004h,000h,0ffh	; 71f2  ...........

; ----------------------------------------------------------------------
; DATOS anim_71fd: Animacion o tabla que recorre IY: la usa vuela_71fd (Vuela
;   (0x71FD) y al pisar suelo pasa al tipo 4)
;   0x71fd..0x7204  (7 bytes)
DATA_anim_71fd:
	defb 000h,004h,005h,006h,007h,004h,000h	; 71fd

; ----------------------------------------------------------------------
; DATOS tabla_7204: Tabla o objeto que se suelta: lo usa cazador (Esquiva
;   misiles, sube y baja hacia la aeromoto y cada 16 cua)
;   0x7204..0x720a  (6 bytes)
DATA_tabla_7204:
	defb 012h,006h,000h,003h,024h,000h	; 7204

; ----------------------------------------------------------------------
; DATOS tabla_720a: Tabla o objeto que se suelta: lo usa cazador (Esquiva
;   misiles, sube y baja hacia la aeromoto y cada 16 cua)
;   0x720a..0x7210  (6 bytes)
DATA_tabla_720a:
	defb 012h,0fbh,000h,0fdh,024h,003h	; 720a

; ----------------------------------------------------------------------
; DATOS anim_7210: Animacion o tabla que recorre IY: la usa nodriza (Mientras
;   quede un tipo 0x28, anima y suelta 0x721A cada 4 cu)
;   0x7210..0x7215  (5 bytes)
DATA_anim_7210:
	defb 001h,000h,001h,000h,001h	; 7210

; ----------------------------------------------------------------------
; DATOS anim_7215: Animacion o tabla que recorre IY: la usa final_estalla
;   (Anima 0x7215; al acabar se borra y prepara el final (0x042B))
;   0x7215..0x721a  (5 bytes)
DATA_anim_7215:
	defb 000h,002h,006h,002h,006h	; 7215

; ----------------------------------------------------------------------
; DATOS tabla_721a: Tabla o objeto que se suelta: lo usa nodriza (Mientras
;   quede un tipo 0x28, anima y suelta 0x721A cada 4 cu)
;   0x721a..0x7220  (6 bytes)
DATA_tabla_721a:
	defb 006h,0feh,000h,0feh,024h,003h	; 721a

; ----------------------------------------------------------------------
; DATOS anim_7220: Animacion o tabla que recorre IY: la usa anima_7220 (Anima
;   0x7220)
;   0x7220..0x7225  (5 bytes)
DATA_anim_7220:
	defb 001h,000h,001h,000h,001h	; 7220

; ----------------------------------------------------------------------
; DATOS anim_7225: Animacion o tabla que recorre IY: la usa espera_final (Sin
;   pintar hasta el final (0xA2EF); entonces tramos de 0x722)
;   0x7225..0x7230  (11 bytes)
DATA_anim_7225:
	defb 000h,000h,001h,000h,001h,000h,000h,01eh,0feh,000h,0ffh	; 7225  ...........

; ----------------------------------------------------------------------
; DATOS tabla_7230: Tabla o objeto que se suelta: lo usa suelta_7230 (Suelta
;   0x7230 y siguiente estado)
;   0x7230..0x7236  (6 bytes)
DATA_tabla_7230:
	defb 000h,000h,000h,000h,004h,000h	; 7230

; ----------------------------------------------------------------------
; DATOS anim_7236: Animacion o tabla que recorre IY: la usa final (El final
;   del juego: la pantalla del final con la aeromoto, O)
;   0x7236..0x7239  (3 bytes)
DATA_anim_7236:
	defb 001h,000h,001h	; 7236

; ----------------------------------------------------------------------
; DATOS tabla_7239: Tabla o objeto que se suelta: lo usa final (El final del
;   juego: la pantalla del final con la aeromoto, O)
;   0x7239..0x723f  (6 bytes)
DATA_tabla_7239:
	defb 03fh,00eh,000h,000h,02eh,000h	; 7239

; ----------------------------------------------------------------------
; DATOS tabla_723f: Tabla o objeto que se suelta: lo usa lluvia_cuenta (Cuenta
;   los cuadros de la lluvia)
;   0x723f..0x7245  (6 bytes)
DATA_tabla_723f:
	defb 000h,000h,0ffh,000h,02fh,000h	; 723f

; ----------------------------------------------------------------------
; DATOS anim_7245: Animacion o tabla que recorre IY: la usa tramos_7245
;   (Tramos de 0x7245)
;   0x7245..0x725c  (23 bytes)
DATA_anim_7245:
	defb 000h,000h,001h,002h,003h,000h,000h,00ch,0fch,002h,008h,0fch,0feh,008h,004h,0feh	; 7245  ................
	defb 004h,000h,0feh,00ch,004h,002h,0ffh	; 7255

; ----------------------------------------------------------------------
; DATOS anim_725c: Animacion o tabla que recorre IY: la usa tramos_725c
;   (Sonido 0x9F93 y tramos de 0x725C)
;   0x725c..0x726d  (17 bytes)
DATA_anim_725c:
	defb 000h,000h,003h,004h,007h,000h,000h,008h,002h,002h,00ah,000h,002h,008h,0feh,002h	; 725c  ................
	defb 0ffh	; 726c

; ----------------------------------------------------------------------
; DATOS anim_726d: Animacion o tabla que recorre IY: la usa patrulla (Patrulla
;   arriba y abajo (5 pasos y vuelta); con la aeromoto )
;   0x726d..0x7272  (5 bytes)
DATA_anim_726d:
	defb 000h,000h,003h,004h,007h	; 726d

; ----------------------------------------------------------------------
; DATOS grupos: Los grupos que sueltan los generadores (palabras a cada grupo)
;   0x7272..0x72ba  (72 bytes)
DATA_grupos:
	defb 078h,072h,082h,072h,098h,072h,003h,002h,0c5h,0a4h,000h,000h,000h,000h,01eh,000h	; 7272  xr.r.r..........
	defb 083h,000h,0f5h,0a4h,0ech,000h,000h,000h,020h,000h,000h,0f8h,000h,000h,020h,000h	; 7282  ........ ..... .
	defb 014h,000h,000h,000h,020h,000h,085h,000h,025h,0a5h,000h,000h,000h,0feh,014h,000h	; 7292  .... ...%.......
	defb 0f1h,008h,003h,0feh,014h,000h,00fh,008h,0fdh,0feh,014h,000h,0e2h,010h,006h,0feh	; 72a2  ................
	defb 014h,000h,01eh,010h,0fah,0feh,014h,000h	; 72b2  ........

; ----------------------------------------------------------------------
; DATOS teclas_charly: El truco: C, H, A, R, L, Y (mascara y fila)
;   0x72ba..0x72c7  (13 bytes)
DATA_teclas_charly:
	defb 006h,001h,003h,020h,003h,040h,002h,080h,004h,002h,004h,040h,005h	; 72ba  ... .@.....@.

; ----------------------------------------------------------------------
; DATOS teclas_egos: El truco: E, G, O, S (mascara y fila)
;   0x72c7..0x72d0  (9 bytes)
DATA_teclas_egos:
	defb 004h,004h,003h,010h,003h,010h,004h,001h,005h	; 72c7  .........

; ----------------------------------------------------------------------
; DATOS choque_interruptores: Los bloques de los interruptores de cada tramo
;   de 128 puntos: 16 palabras
;   0x72d0..0x7358  (136 bytes)
DATA_choque_interruptores:
	defb 0f0h,072h,0f7h,072h,0fah,072h,0fbh,072h,0feh,072h,001h,073h,004h,073h,005h,073h	; 72d0  .r.r.r.r.r.s.s.s
	defb 006h,073h,007h,073h,00ah,073h,00dh,073h,012h,073h,017h,073h,018h,073h,019h,073h	; 72e0  .s.s.s.s.s.s.s.s
	defb 003h,01ch,073h,022h,073h,028h,073h,001h,02eh,073h,000h,001h,034h,073h,001h,03ah	; 72f0  ..s"s(s..s..4s.:
	defb 073h,001h,03ah,073h,000h,000h,000h,001h,040h,073h,001h,040h,073h,002h,046h,073h	; 7300  s.:s....@s.@s.Fs
	defb 04ch,073h,002h,046h,073h,04ch,073h,000h,000h,001h,052h,073h,000h,000h,011h,000h	; 7310  Ls.FsLs...Rs....
	defb 000h,072h,028h,000h,04ch,000h,000h,070h,06ch,000h,075h,000h,000h,070h,0a8h,000h	; 7320  .r(.L..pl.u..p..
	defb 0e5h,000h,000h,070h,0c1h,001h,0e0h,001h,000h,070h,061h,002h,0b3h,002h,020h,04fh	; 7330  ...p.....pa... O
	defb 0f7h,004h,04ch,005h,000h,050h,0c0h,005h,00bh,006h,000h,030h,0c8h,005h,013h,006h	; 7340  ..L..P.....0....
	defb 040h,070h,08dh,007h,0bfh,007h,020h,051h	; 7350  @p.... Q

; ----------------------------------------------------------------------
; DATOS columnas_choque: Los bloques de choque de cada tramo de 128 puntos: 16
;   palabras
;   0x7358..0x76af  (855 bytes)
DATA_columnas_choque:
	defb 078h,073h,089h,073h,096h,073h,0a7h,073h,0b6h,073h,0c9h,073h,0d4h,073h,0e5h,073h	; 7358  xs.s.s.s.s.s.s.s
	defb 0f8h,073h,00bh,074h,01eh,074h,029h,074h,038h,074h,04bh,074h,060h,074h,06dh,074h	; 7368  .s.t.t)t8tKt`tmt
	defb 008h,078h,074h,00bh,075h,090h,075h,097h,075h,09eh,075h,0a5h,075h,0c1h,075h,07eh	; 7378  .xt.u.u.u.u.u.u~
	defb 076h,006h,078h,074h,00bh,075h,0a5h,075h,0ach,075h,0b3h,075h,0bah,075h,008h,078h	; 7388  v.xt.u.u.u.u.u.x
	defb 074h,00bh,075h,012h,075h,019h,075h,020h,075h,027h,075h,08ch,076h,093h,076h,007h	; 7398  t.u.u.u u'u.v.v.
	defb 078h,074h,00bh,075h,02eh,075h,035h,075h,03ch,075h,0c8h,075h,09ah,076h,009h,078h	; 73a8  xt.u.u5u<u.u.v.x
	defb 074h,00bh,075h,043h,075h,04ah,075h,051h,075h,0cfh,075h,077h,076h,0a1h,076h,0a8h	; 73b8  t.uCuJuQu.uwv.v.
	defb 076h,005h,078h,074h,00bh,075h,051h,075h,0d6h,075h,077h,076h,008h,078h,074h,07fh	; 73c8  v.xt.uQu.uwv.xt.
	defb 074h,086h,074h,00bh,075h,0ddh,075h,0e4h,075h,0ebh,075h,0f2h,075h,009h,086h,074h	; 73d8  t.t.u.u.u.u.u..t
	defb 08dh,074h,094h,074h,09bh,074h,0a2h,074h,00bh,075h,0f9h,075h,000h,076h,007h,076h	; 73e8  .t.t.t.t.u.u.v.v
	defb 009h,0a2h,074h,0a9h,074h,0b0h,074h,0b7h,074h,0beh,074h,00bh,075h,007h,076h,00eh	; 73f8  ..t.t.t.t.t.u.v.
	defb 076h,015h,076h,009h,0beh,074h,0c5h,074h,0cch,074h,0d3h,074h,0dah,074h,00bh,075h	; 7408  v.v..t.t.t.t.t.u
	defb 01ch,076h,023h,076h,02ah,076h,005h,0dah,074h,0e1h,074h,0e8h,074h,0efh,074h,00bh	; 7418  .v#v*v..t.t.t.t.
	defb 075h,007h,0efh,074h,0f6h,074h,00bh,075h,058h,075h,05fh,075h,066h,075h,031h,076h	; 7428  u..t.t.uXu_ufu1v
	defb 009h,0f6h,074h,00bh,075h,058h,075h,05fh,075h,066h,075h,06dh,075h,074h,075h,038h	; 7438  ..t.uXu_ufumutu8
	defb 076h,03fh,076h,00ah,0f6h,074h,0fdh,074h,00bh,075h,074h,075h,07bh,075h,046h,076h	; 7448  v?v..t.t.utu{uFv
	defb 04dh,076h,054h,076h,05bh,076h,062h,076h,006h,0f6h,074h,0fdh,074h,004h,075h,00bh	; 7458  MvTv[vbv..t.t.u.
	defb 075h,069h,076h,070h,076h,005h,004h,075h,00bh,075h,082h,075h,089h,075h,085h,076h	; 7468  uivpv..u.u.u.u.v
	defb 000h,000h,030h,003h,070h,080h,090h,02fh,003h,03ch,003h,07ch,080h,080h,03ch,003h	; 7478  ..0.p../.<.|..<.
	defb 0c4h,003h,070h,080h,080h,0c4h,003h,0d0h,003h,07ch,080h,080h,0d0h,003h,0e8h,003h	; 7488  ..p......|......
	defb 070h,080h,080h,0e7h,003h,0f0h,003h,07bh,080h,080h,0efh,003h,00ch,004h,070h,080h	; 7498  p......{......p.
	defb 080h,00bh,004h,019h,004h,07ch,080h,080h,017h,004h,01ch,004h,06ah,080h,0a0h,01ch	; 74a8  .....|......j...
	defb 004h,044h,004h,060h,080h,080h,043h,004h,09ah,004h,070h,080h,080h,099h,004h,0c0h	; 74b8  .D.`..C...p.....
	defb 004h,07ch,080h,090h,0bah,004h,0c3h,004h,06eh,080h,080h,0bfh,004h,0d3h,004h,060h	; 74c8  .|......n......`
	defb 06fh,080h,0d2h,004h,054h,005h,050h,080h,080h,053h,005h,064h,005h,060h,080h,090h	; 74d8  o...T.P..S.d.`..
	defb 062h,005h,079h,005h,06dh,080h,0b0h,077h,005h,08ch,005h,060h,080h,080h,08bh,005h	; 74e8  b.y.m..w...`....
	defb 000h,007h,070h,080h,090h,0ffh,006h,034h,007h,060h,080h,080h,033h,007h,000h,008h	; 74f8  ..p....4.`..3...
	defb 070h,080h,090h,000h,000h,000h,008h,000h,006h,040h,001h,001h,00ah,001h,001h,018h	; 7508  p........@......
	defb 040h,019h,001h,022h,001h,001h,018h,040h,031h,001h,03ah,001h,000h,018h,040h,055h	; 7518  @.."...@1.:...@U
	defb 001h,066h,001h,000h,018h,040h,085h,001h,08ah,001h,000h,018h,040h,0b5h,001h,0beh	; 7528  .f...@......@...
	defb 001h,000h,019h,040h,0e5h,001h,0fah,001h,000h,019h,040h,02dh,002h,03eh,002h,000h	; 7538  ...@......@-.>..
	defb 019h,040h,059h,002h,062h,002h,000h,019h,040h,061h,002h,0b4h,002h,000h,021h,040h	; 7548  .@Y.b...@a....!@
	defb 0c2h,005h,00ah,006h,02ah,030h,000h,0cah,005h,012h,006h,040h,046h,000h,0c9h,005h	; 7558  ....*0.....@F...
	defb 012h,006h,06ah,075h,000h,045h,006h,056h,006h,000h,018h,040h,07dh,006h,08eh,006h	; 7568  ..ju.E.V...@}...
	defb 000h,019h,040h,0e1h,006h,0f6h,006h,000h,018h,040h,08dh,007h,0beh,007h,00eh,022h	; 7578  ..@......@....."
	defb 000h,08dh,007h,0beh,007h,04bh,075h,000h,020h,000h,026h,000h,048h,076h,080h,034h	; 7588  .....Ku. .&.Hv.4
	defb 000h,03ch,000h,03fh,053h,000h,034h,000h,038h,000h,04fh,078h,0c0h,078h,000h,080h	; 7598  .<.?S.4.8.Ox.x..
	defb 000h,02fh,075h,080h,098h,000h,09fh,000h,04fh,075h,080h,0cch,000h,0d2h,000h,048h	; 75a8  ./u.....Ou.....H
	defb 077h,080h,0f4h,000h,0fch,000h,048h,078h,080h,050h,000h,057h,000h,038h,079h,080h	; 75b8  w.....Hx.P.W.8y.
	defb 0e4h,001h,0ech,001h,037h,079h,080h,055h,002h,05ah,002h,057h,07bh,080h,0dch,002h	; 75c8  ....7y.U.Z.W{...
	defb 0fch,002h,060h,078h,080h,011h,003h,023h,003h,060h,07ah,080h,034h,003h,03ah,003h	; 75d8  ..`x...#.`z.4.:.
	defb 031h,048h,000h,050h,003h,056h,003h,051h,068h,000h,060h,003h,066h,003h,020h,038h	; 75e8  1H.P.V.Qh.`.f. 8
	defb 000h,08ch,003h,094h,003h,050h,079h,080h,0d8h,003h,0e0h,003h,051h,077h,080h,0f8h	; 75f8  .....Py.....Qw..
	defb 003h,004h,004h,050h,07ch,080h,028h,004h,034h,004h,041h,069h,080h,050h,004h,058h	; 7608  ...P|.(.4.Ai.P.X
	defb 004h,050h,077h,080h,094h,004h,09ah,004h,020h,039h,000h,0b0h,004h,0b6h,004h,010h	; 7618  .Pw..... 9......
	defb 028h,000h,0e0h,004h,0ech,004h,031h,059h,080h,090h,005h,0b8h,005h,051h,07ah,080h	; 7628  (.....1Y.....Qz.
	defb 01bh,006h,030h,006h,030h,040h,000h,067h,006h,074h,006h,031h,040h,000h,090h,006h	; 7638  ..0.0@.g.t.1@...
	defb 096h,006h,010h,028h,000h,098h,006h,09eh,006h,051h,068h,000h,0a7h,006h,0bch,006h	; 7648  ...(.....Qh.....
	defb 030h,041h,000h,0cbh,006h,0d8h,006h,010h,020h,000h,0e4h,006h,0f8h,006h,040h,054h	; 7658  0A...... .....@T
	defb 000h,078h,007h,07eh,007h,010h,028h,000h,078h,007h,07eh,007h,050h,068h,000h,062h	; 7668  .x.~..(.x.~.Ph.b
	defb 002h,0b3h,002h,04ch,079h,080h,000h,000h,003h,000h,001h,07ah,0c0h,0fbh,007h,000h	; 7678  ...Ly......z....
	defb 008h,001h,074h,000h,018h,001h,01fh,001h,050h,077h,080h,078h,001h,07fh,001h,060h	; 7688  ..t.....Pw.x...`
	defb 075h,080h,0b8h,001h,0bfh,001h,050h,078h,080h,02ch,002h,033h,002h,050h,077h,080h	; 7698  u.....Px.,.3.Pw.
	defb 044h,002h,04bh,002h,05fh,078h,080h	; 76a8

; ----------------------------------------------------------------------
; DATOS caracteres: Los caracteres del fondo (8 bytes cada uno); el 0 es el
;   blanco
;   0x76af..0x7d3f  (1680 bytes)
DATA_caracteres:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,01dh,010h,003h,045h	; 76af  ...............E
	defb 000h,038h,05ch,02ah,084h,07bh,0b5h,0d3h,078h,0fch,0bch,05ah,007h,07ch,0d3h,075h	; 76bf  .8\*.{..x..Z.|.u
	defb 000h,000h,000h,030h,078h,008h,0b0h,0eeh,0f6h,028h,001h,00eh,003h,001h,000h,000h	; 76cf  ...0x....(......
	defb 0bch,07fh,0a6h,042h,019h,06fh,0d7h,02eh,0efh,017h,069h,0e3h,0d0h,0fbh,0feh,0f8h	; 76df  ...B.o....i.....
	defb 0bfh,064h,088h,020h,0c0h,080h,000h,000h,003h,0c7h,0f2h,0f8h,0ech,0d4h,0eeh,0feh	; 76ef  .d. ............
	defb 001h,007h,002h,000h,030h,060h,020h,0c0h,0c0h,0e2h,04dh,017h,02bh,03fh,057h,02bh	; 76ff  ....0` ...M.+?W+
	defb 0f7h,0a5h,043h,098h,030h,061h,060h,020h,0c0h,070h,028h,010h,002h,006h,003h,003h	; 770f  ..C.0a` .p(.....
	defb 0f7h,0a9h,041h,0ach,046h,0a3h,003h,003h,055h,000h,0f2h,0e5h,0cbh,097h,000h,0aah	; 771f  ..A.F...U.......
	defb 000h,000h,001h,002h,000h,017h,02fh,000h,000h,0ffh,0dfh,0cfh,000h,0ffh,0ffh,000h	; 772f  ....../.........
	defb 000h,000h,080h,0c0h,000h,0f8h,0fch,000h,059h,0d2h,0c4h,0c9h,093h,027h,040h,09eh	; 773f  ........Y....'@.
	defb 008h,000h,00ch,0fbh,01ch,000h,008h,008h,004h,008h,060h,0f6h,0b0h,060h,000h,000h	; 774f  ..........`..`..
	defb 000h,055h,000h,02bh,000h,055h,000h,02bh,000h,0fah,000h,0f4h,000h,0fah,000h,0f4h	; 775f  .U.+.U.+........
	defb 002h,00dh,017h,02fh,037h,05fh,02bh,055h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh	; 776f  .../7_+U........
	defb 013h,039h,01ch,00eh,007h,003h,001h,000h,088h,0c4h,0eah,070h,038h,090h,0c2h,0c7h	; 777f  .9.........p8...
	defb 00eh,03fh,065h,049h,0cbh,086h,034h,078h,01ch,03eh,031h,04eh,0b3h,060h,0c3h,046h	; 778f  .?eI..4x.>1N.`.F
	defb 000h,0dch,0beh,02eh,097h,0cbh,0a6h,070h,068h,0f3h,06fh,014h,038h,076h,023h,040h	; 779f  .......ph.o.8v#@
	defb 0dch,078h,0a8h,0cch,067h,0e1h,043h,0c6h,062h,030h,0a2h,080h,0a2h,080h,0c0h,060h	; 77af  .x..g.C.b0.....`
	defb 041h,023h,02eh,018h,03ch,064h,0a2h,092h,0f4h,038h,01eh,033h,031h,063h,0a6h,0adh	; 77bf  A#..<d...8.31c..
	defb 060h,0c0h,040h,080h,0e0h,03ch,01eh,033h,000h,007h,03bh,06eh,017h,00ch,000h,001h	; 77cf  `.@..<.3..;n....
	defb 0cdh,0bfh,0eeh,0fbh,016h,048h,0a5h,051h,09ch,0ffh,0efh,0bfh,012h,0c4h,071h,0bfh	; 77df  .....H.Q......q.
	defb 000h,0c0h,0f0h,0fch,03ah,090h,0c0h,080h,0bfh,05ah,02eh,05dh,0bbh,05fh,02bh,055h	; 77ef  ....:....Z.]._+U
	defb 07fh,0ffh,0feh,07fh,0bfh,07fh,0feh,0fch,055h,000h,0c7h,033h,0c9h,0f5h,0f4h,0fah	; 77ff  ........U..3....
	defb 085h,052h,020h,002h,087h,05bh,069h,030h,08ah,055h,020h,000h,08eh,07bh,0d2h,060h	; 780f  .R ..[i0.U ..{.`
	defb 001h,004h,0a8h,010h,003h,08dh,0f6h,068h,019h,026h,01fh,02bh,07dh,06ah,030h,018h	; 781f  .......h.&.+}j0.
	defb 095h,02bh,05fh,06fh,0bfh,05fh,0afh,000h,0ffh,0ffh,0feh,0feh,0fch,0fch,0fch,000h	; 782f  .+_o._..........
	defb 0ffh,068h,025h,09eh,0cfh,066h,0f2h,000h,0fch,036h,0d3h,00fh,077h,083h,07fh,000h	; 783f  .h%..f...6..w...
	defb 0ffh,06ch,03bh,094h,0cbh,064h,033h,000h,0fch,036h,0cfh,037h,00bh,0f7h,00fh,000h	; 784f  .l;..d3..6.7....
	defb 000h,02fh,05fh,000h,03eh,01ch,000h,008h,066h,026h,066h,0a5h,024h,026h,066h,026h	; 785f  ./_.>...f&f.$&f&
	defb 000h,001h,0fch,0ffh,0ffh,0f7h,0f3h,0ffh,077h,0aeh,055h,0aah,054h,0aah,000h,000h	; 786f  ........w.U.T...
	defb 0ffh,0ffh,0ffh,0efh,0e7h,0ffh,0ffh,0ffh,002h,00ch,00bh,037h,017h,06fh,027h,0d3h	; 787f  ...........7.o'.
	defb 05fh,0bfh,0bfh,0afh,067h,07fh,07fh,07fh,07fh,07fh,07fh,06fh,0a7h,0bfh,0bfh,0dfh	; 788f  _...g......o....
	defb 0d5h,026h,069h,012h,031h,008h,00ch,002h,006h,002h,006h,002h,006h,002h,006h,002h	; 789f  .&i.1...........
	defb 000h,001h,000h,001h,003h,001h,003h,001h,003h,001h,003h,003h,000h,001h,001h,000h	; 78af  ................
	defb 000h,080h,080h,0c0h,0e0h,0c0h,0d8h,0feh,001h,001h,002h,007h,007h,00bh,01fh,06fh	; 78bf  ...............o
	defb 07eh,0bfh,05fh,03eh,01eh,05fh,0bfh,07fh,0feh,0fch,098h,0c0h,0e0h,0c0h,0c0h,080h	; 78cf  ~._>._..........
	defb 02ch,05ah,0bfh,05fh,0bfh,05eh,02ch,000h,07ch,031h,0e4h,0c0h,090h,080h,040h,000h	; 78df  ,Z._.^,.|1....@.
	defb 000h,055h,000h,000h,000h,000h,000h,000h,03dh,04ch,027h,00bh,005h,001h,002h,000h	; 78ef  .U......=L'.....
	defb 040h,000h,0a0h,080h,0d0h,0e8h,072h,03ch,000h,000h,000h,000h,000h,000h,0aah,000h	; 78ff  @.....r<........
	defb 002h,000h,005h,001h,013h,027h,08dh,03ch,040h,030h,0d0h,0ach,0c8h,0b6h,094h,0ebh	; 790f  .....'.<@0......
	defb 0eah,0f5h,0f9h,0edh,0e2h,0fch,0fah,0fch,000h,080h,000h,080h,0c0h,080h,0c0h,080h	; 791f  ................
	defb 060h,040h,060h,040h,060h,040h,060h,040h,0fch,0fah,0fch,0eah,0e5h,0f9h,0f5h,0abh	; 792f  `@`@`@`@........
	defb 0c0h,080h,0c0h,0c0h,000h,080h,080h,000h,053h,0a4h,056h,088h,00ch,010h,030h,040h	; 793f  ........S.V...0@
	defb 010h,040h,001h,010h,002h,040h,011h,004h,0ffh,0ffh,0ffh,0ffh,0ffh,07bh,079h,030h	; 794f  .@...@.......{y0
	defb 000h,000h,001h,002h,001h,000h,02ah,040h,000h,05ch,0bfh,07fh,07fh,038h,0d7h,06dh	; 795f  ......*@.\...8.m
	defb 000h,000h,000h,080h,080h,000h,0f8h,054h,021h,040h,020h,011h,00dh,00ah,021h,056h	; 796f  .......T!@ ...!V
	defb 06ch,06ch,0d6h,0abh,07dh,0eeh,0abh,028h,0ach,05ch,0ach,018h,0f0h,0e0h,018h,0dch	; 797f  ll..}..(.\......
	defb 02ah,055h,0a2h,059h,005h,052h,099h,02dh,082h,0abh,0eeh,039h,0c7h,07ch,083h,07dh	; 798f  *U.Y.R.-...9.|.}
	defb 0bch,076h,0ceh,0bah,064h,0deh,0b3h,06dh,09dh,0a3h,087h,044h,023h,004h,062h,0b5h	; 799f  .v..d..m...D#.b.
	defb 0bbh,0bbh,06dh,0d6h,0abh,0d6h,001h,057h,077h,093h,0cbh,046h,084h,040h,0cch,0d6h	; 79af  ..m....Ww..F.@..
	defb 0f2h,041h,028h,01dh,0beh,02eh,054h,008h,0b7h,07bh,05ch,003h,05eh,0aah,054h,028h	; 79bf  .A(...T..{\.^.T(
	defb 09eh,084h,028h,05ch,0beh,0beh,05ch,028h,002h,002h,000h,002h,000h,002h,000h,002h	; 79cf  ..(\..\(........
	defb 018h,000h,05eh,0bfh,05eh,000h,018h,008h,002h,001h,00ah,039h,072h,071h,03ch,00fh	; 79df  ..^.^......9rq<.
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,000h,0c0h,003h,000h,002h,001h,002h,001h,002h,001h	; 79ef  ................
	defb 0f0h,03ch,08eh,0ceh,0dch,0d0h,0c0h,0c0h,055h,000h,0ffh,0efh,0e7h,0ffh,000h,0aah	; 79ff  .<......U.......
	defb 055h,000h,097h,0cbh,0e5h,0f2h,000h,0aah,008h,000h,01ch,03eh,000h,05fh,02fh,000h	; 7a0f  U..........>._/.
	defb 017h,09bh,08dh,047h,0e3h,0e0h,078h,0beh,000h,040h,080h,0d0h,0e0h,0f4h,078h,039h	; 7a1f  ...G..x..@....x9
	defb 0bch,01eh,02fh,007h,00bh,000h,002h,000h,09ah,04bh,023h,093h,0c9h,0e4h,002h,079h	; 7a2f  ../......K#....y
	defb 04bh,057h,02bh,025h,092h,0cch,003h,0a8h,0fah,0fah,0f4h,0f5h,089h,033h,0c0h,02ah	; 7a3f  KW+%.........3.*
	defb 06fh,01bh,003h,007h,003h,002h,001h,001h,004h,008h,060h,0f6h,0b0h,060h,008h,004h	; 7a4f  o.........`..`..
	defb 0beh,000h,05ch,000h,05ch,000h,0beh,000h,014h,06eh,0b6h,0e3h,043h,025h,07eh,028h	; 7a5f  ..\.\....n..C%~(
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bah,0d6h,0fch,0f9h,0e0h,0c1h,012h,00ch	; 7a6f  ................
	defb 0d7h,0abh,07fh,0bfh,057h,08bh,057h,02ah,0eah,0b7h,0dbh,0afh,07eh,0fch,0fbh,0e1h	; 7a7f  ....W.W*....~...
	defb 0aah,055h,0bbh,02fh,01bh,007h,030h,0c0h,0abh,0dch,0f0h,0c0h,080h,000h,000h,000h	; 7a8f  .U./..0.........
	defb 001h,000h,005h,003h,017h,00fh,05eh,01ch,03ch,07ah,0f0h,0e8h,0c0h,020h,000h,080h	; 7a9f  ......^.<z... ..
	defb 02ch,000h,02ch,000h,02ch,000h,02ch,000h,02ch,000h,00ch,020h,004h,018h,001h,006h	; 7aaf  ,.,.,.,.,.. ....
	defb 020h,040h,088h,010h,060h,004h,028h,000h,004h,002h,011h,008h,006h,020h,01ch,000h	; 7abf   @..`.(...... ..
	defb 018h,03ch,05eh,03eh,05fh,0bfh,07eh,0bfh,080h,080h,040h,0e0h,060h,010h,03ch,087h	; 7acf  .<^>_.~...@.`.<.
	defb 001h,001h,002h,000h,004h,008h,000h,061h,045h,0a3h,04ah,006h,08eh,045h,083h,046h	; 7adf  .......aE.J..E.F
	defb 086h,00ch,038h,060h,020h,040h,0c0h,080h,060h,010h,000h,004h,000h,002h,001h,000h	; 7aef  ..8` @..`.......
	defb 055h,000h,0e3h,0cch,092h,0a5h,02bh,057h,060h,0a8h,066h,0a1h,066h,0a8h,060h,0a0h	; 7aff  U.....+W`.f.f.`.
	defb 003h,01bh,063h,083h,063h,01bh,003h,003h,000h,080h,080h,0c0h,0e0h,0e0h,078h,0beh	; 7b0f  ..c.c.........x.
	defb 001h,001h,002h,005h,006h,00bh,015h,06bh,056h,0afh,05fh,02eh,01eh,05fh,0afh,057h	; 7b1f  .......kV._.._.W
	defb 0beh,07ch,0b8h,060h,0c0h,0c0h,0c0h,080h,06bh,015h,00ah,005h,002h,003h,001h,000h	; 7b2f  .|.`....k.......
	defb 000h,004h,009h,000h,003h,005h,007h,00bh,001h,002h,00dh,0b8h,013h,044h,0a5h,04bh	; 7b3f  .............D.K
	defb 080h,0c0h,0f0h,03dh,04ah,022h,095h,053h,000h,060h,040h,000h,0c0h,0a0h,040h,090h	; 7b4f  ...=J".S.`@...@.
	defb 00dh,016h,019h,005h,00ah,005h,004h,001h,0abh,066h,08dh,0d5h,0aah,05fh,02ch,0b2h	; 7b5f  .........f..._,.
	defb 0afh,026h,097h,0abh,0d6h,07bh,06ch,09fh,070h,0f8h,0b0h,0c0h,0d0h,020h,0e0h,040h	; 7b6f  .&...{l.p.... .@
	defb 001h,00ah,055h,0aah,057h,008h,002h,001h,00fh,05fh,0b3h,008h,001h,016h,02ah,055h	; 7b7f  ..U.W...._....*U
	defb 067h,0f0h,05bh,006h,050h,0b8h,07ah,0b9h,057h,0bfh,0ffh,0ffh,032h,084h,001h,080h	; 7b8f  g.[.P.z.W...2...
	defb 004h,031h,059h,0bch,05dh,0bch,07dh,0bch,0f3h,0f7h,0e5h,0c8h,013h,0e7h,06fh,0cfh	; 7b9f  .1Y.].}.......o.
	defb 07bh,0f8h,0b3h,065h,007h,02bh,067h,02bh,0d7h,04eh,096h,0ceh,0eah,0e4h,0e0h,0cch	; 7baf  {..e.+g+.N......
	defb 043h,015h,02ah,01ch,049h,0e7h,09ch,003h,0dch,0bch,078h,0f8h,042h,01fh,0b1h,04ch	; 7bbf  C.*.I.....x.B..L
	defb 035h,05bh,02dh,00ah,001h,023h,057h,02bh,0fch,0f8h,0e0h,098h,0f8h,0d8h,0e4h,0fch	; 7bcf  5[-..#W+........
	defb 02ch,000h,020h,00ch,020h,018h,080h,060h,052h,081h,0e3h,07eh,018h,024h,01eh,02fh	; 7bdf  ,. . ..`R..~.$./
	defb 01ah,00ch,036h,038h,0d5h,0b9h,062h,00ch,080h,030h,068h,074h,0fah,0feh,0fdh,0ffh	; 7bef  ..68..b..0ht....
	defb 0c0h,0f8h,0feh,0ffh,05eh,0a8h,040h,080h,046h,083h,045h,08bh,006h,09eh,06ch,038h	; 7bff  ....^.@.F.E...l8
	defb 0bfh,07eh,0beh,05fh,03fh,05eh,02eh,01ch,0beh,07ch,0b8h,061h,0c3h,0cfh,0dbh,08fh	; 7c0f  .~._?^...|.a....
	defb 0feh,0fch,0fch,0f8h,070h,0c2h,007h,003h,018h,02ch,046h,00eh,043h,087h,006h,08bh	; 7c1f  ....p....,F.C...
	defb 05fh,037h,02bh,016h,00dh,042h,0e0h,0c0h,000h,000h,018h,000h,0bbh,077h,000h,000h	; 7c2f  _7+..B.......w..
	defb 0a5h,05bh,0b5h,06fh,057h,02dh,01ah,005h,055h,0beh,0ddh,0feh,0fah,0f4h,0d8h,060h	; 7c3f  .[.oW-..U......`
	defb 055h,0efh,0f5h,0deh,0fbh,0dfh,0bfh,055h,0afh,05eh,028h,010h,000h,000h,000h,000h	; 7c4f  U......U.^(.....
	defb 000h,003h,008h,000h,020h,000h,042h,084h,051h,089h,033h,00bh,045h,082h,001h,000h	; 7c5f  .... .B.Q.3.E...
	defb 08eh,091h,0cch,0f2h,0e2h,0c1h,080h,080h,000h,080h,070h,008h,004h,004h,0c2h,021h	; 7c6f  ..........p....!
	defb 000h,00ah,02dh,075h,001h,050h,030h,00ch,000h,008h,083h,0c5h,042h,0a1h,076h,053h	; 7c7f  ..-u.P0.....B.vS
	defb 005h,008h,094h,05bh,0ech,037h,099h,07eh,0a0h,090h,029h,0dah,037h,0ebh,099h,07eh	; 7c8f  ...[.7.~..).7..~
	defb 010h,010h,0c1h,0e2h,063h,085h,06eh,0cah,000h,050h,0b4h,0aeh,080h,00ah,00ch,030h	; 7c9f  ....c.n..P.....0
	defb 01ch,00ch,030h,038h,030h,050h,0e8h,065h,029h,011h,041h,063h,03eh,01dh,002h,095h	; 7caf  ..080P.e).Ac>...
	defb 0aeh,0a4h,0bch,05ah,0b8h,015h,0f0h,0eah,06dh,0a5h,03dh,0deh,01bh,0e9h,00fh,0f7h	; 7cbf  ...Z....m.=.....
	defb 094h,088h,082h,0c6h,07ch,0b8h,0c0h,079h,038h,030h,00ch,014h,00ch,00ah,017h,0a5h	; 7ccf  ....|..y80......
	defb 0c0h,030h,070h,020h,000h,078h,0b8h,000h,0cch,007h,000h,05fh,0afh,055h,0aah,000h	; 7cdf  .0p .x....._.U..
	defb 0e0h,0d5h,000h,0ffh,0ffh,0ffh,0abh,000h,007h,0fbh,000h,0ffh,0ffh,0ffh,06fh,000h	; 7cef  ..............o.
	defb 03bh,0fch,000h,0ffh,0ffh,0ffh,0ffh,000h,083h,004h,00eh,004h,000h,00fh,017h,000h	; 7cff  ;...............
	defb 005h,02bh,057h,02fh,010h,003h,017h,02fh,070h,0fch,0feh,0feh,00ch,0e0h,0f8h,0fch	; 7d0f  .+W/.../p.......
	defb 017h,008h,003h,00bh,017h,00bh,004h,000h,0fch,018h,0c0h,0f0h,0f8h,0f8h,030h,000h	; 7d1f  ..............0.
	defb 000h,004h,00bh,017h,00bh,001h,008h,017h,000h,030h,0f8h,0f8h,0f0h,0c0h,018h,0fch	; 7d2f  .........0......

; ----------------------------------------------------------------------
; DATOS caracteres_final: Los caracteres de la pantalla del final (8 bytes)
;   0x7d3f..0x804f  (784 bytes)
DATA_caracteres_final:
	defb 02fh,017h,003h,010h,02fh,057h,02bh,005h,0fch,0f8h,0e0h,00ch,0feh,0feh,0fch,070h	; 7d3f  /.../W+........p
	defb 01ch,03ch,01ch,0adh,019h,083h,067h,0bfh,07fh,0bfh,067h,083h,019h,0adh,01ch,02ch	; 7d4f  .<....g...g....,
	defb 03fh,00fh,0e7h,0f3h,053h,0a7h,005h,02ah,0f8h,0e0h,0cfh,09fh,095h,0cah,040h,0a8h	; 7d5f  ?...S..*......@.
	defb 0f8h,07ch,03eh,0bfh,0bfh,07fh,0a3h,059h,09ah,047h,0beh,07dh,0adh,05ch,02ah,015h	; 7d6f  .|>....Y.G.}.\*.
	defb 059h,0a3h,05fh,0afh,09fh,02eh,05ch,0a8h,01fh,03eh,07ch,0bdh,07dh,0aeh,045h,09ah	; 7d7f  Y._...\..>|.}.E.
	defb 020h,040h,084h,024h,005h,04dh,039h,003h,02ch,081h,089h,0c3h,066h,0bdh,0c3h,0ffh	; 7d8f   @.$.M9.,...f...
	defb 004h,002h,021h,024h,0a0h,0b2h,0dch,0e0h,00bh,017h,02fh,017h,000h,02fh,055h,000h	; 7d9f  ..!$....../../U.
	defb 081h,09dh,000h,03eh,000h,0ffh,0ffh,000h,0f0h,0f8h,0fch,0fch,000h,0feh,0feh,000h	; 7daf  ...>............
	defb 0a2h,065h,0b2h,039h,08eh,023h,011h,032h,0f7h,0f7h,0efh,09dh,071h,0e5h,0cch,0cch	; 7dbf  .e.9.#.2....q...
	defb 011h,032h,0a5h,00eh,0b8h,071h,0a2h,065h,0cch,0cch,0e5h,071h,09dh,0efh,0f7h,0f7h	; 7dcf  .2...q.e...q....
	defb 084h,072h,0e9h,0bdh,068h,01ah,017h,00fh,070h,0e0h,05ch,07ah,02fh,09fh,045h,002h	; 7ddf  .r..h...p.\z/.E.
	defb 000h,000h,046h,02dh,01bh,037h,02fh,05eh,000h,079h,0f2h,0e6h,0cfh,097h,032h,07ch	; 7def  ..F-.7/^.y....2|
	defb 080h,0c0h,0e0h,040h,080h,030h,078h,0f8h,03ch,029h,053h,0a5h,04ch,09fh,02eh,055h	; 7dff  ...@.0x.<)S.L..U
	defb 0b9h,093h,0e7h,0cfh,09dh,02fh,05eh,0afh,0fch,0bch,07eh,0deh,0beh,0eeh,0deh,0feh	; 7e0f  ...../^...~.....
	defb 070h,070h,018h,00ch,007h,006h,006h,007h,00eh,00eh,01ch,038h,0f0h,0f0h,070h,0f0h	; 7e1f  pp.........8..p.
	defb 01ch,078h,070h,030h,010h,070h,018h,00ch,038h,01eh,00eh,00ch,00ch,00eh,018h,030h	; 7e2f  .xp0.p..8......0
	defb 007h,006h,006h,007h,00ch,018h,070h,030h,0f0h,0f0h,070h,0f0h,038h,01eh,00eh,00ch	; 7e3f  ......p0..p.8...
	defb 000h,000h,001h,007h,00ah,016h,02eh,015h,000h,07eh,081h,03ah,077h,06bh,057h,03ch	; 7e4f  .........~.:wkW<
	defb 000h,000h,080h,0e0h,070h,078h,07ch,0bch,02fh,05fh,02fh,09dh,064h,02fh,05fh,02fh	; 7e5f  ....px|./_/.d/_/
	defb 0c3h,07eh,0e7h,0efh,0e7h,0ffh,0dbh,0a5h,0feh,0feh,0feh,06dh,024h,0feh,0feh,0feh	; 7e6f  .~.........m$...
	defb 017h,02ah,016h,00bh,006h,001h,000h,000h,042h,081h,081h,042h,0a5h,0dbh,066h,000h	; 7e7f  .*......B..B..f.
	defb 0fch,07ch,078h,0f0h,0e0h,080h,000h,000h,00fh,01fh,03eh,03eh,07ch,07ch,07ch,000h	; 7e8f  .|x.......>>|||.
	defb 07ch,02ah,01fh,00dh,007h,002h,001h,000h,0fdh,07eh,03ah,09ch,0cch,0a8h,0f0h,000h	; 7e9f  |*.......~:.....
	defb 000h,080h,040h,0a0h,060h,050h,0e0h,000h,002h,004h,001h,006h,00eh,006h,000h,000h	; 7eaf  ..@.`P..........
	defb 0dch,0bah,0c7h,0efh,08bh,054h,0b9h,07fh,000h,080h,040h,080h,040h,080h,000h,000h	; 7ebf  .....T....@.@...
	defb 006h,007h,003h,000h,000h,000h,001h,000h,0bah,074h,0fch,040h,03ch,0c0h,0beh,07dh	; 7ecf  .........t.@<..}
	defb 0beh,07ch,0f8h,0d0h,0a0h,040h,080h,000h,000h,004h,004h,02ch,078h,078h,0b0h,040h	; 7edf  .|...@.....,xx.@
	defb 079h,06bh,0a7h,0ech,0f8h,00eh,031h,0ffh,086h,090h,008h,004h,080h,040h,0c0h,000h	; 7eef  yk....1......@..
	defb 00fh,01fh,030h,037h,06fh,06fh,02fh,06fh,000h,0ffh,0ffh,000h,0ffh,0ffh,0c3h,09dh	; 7eff  ..07oo/o........
	defb 0f1h,0f8h,00ch,0ech,0f6h,0f6h,0f6h,0f6h,08fh,01fh,030h,037h,06fh,06fh,02fh,06fh	; 7f0f  ..........07oo/o
	defb 059h,07bh,0b3h,082h,055h,000h,0ffh,0aah,0f0h,0f8h,00ch,0ech,0f6h,0f6h,0f6h,0f6h	; 7f1f  Y{..U...........
	defb 009h,019h,031h,033h,060h,067h,028h,065h,054h,0b6h,06eh,06dh,0adh,0d2h,057h,09fh	; 7f2f  ..13`g(eT.nm..W.
	defb 0e0h,068h,0cdh,04dh,096h,096h,036h,0b6h,0e7h,0e1h,055h,0aeh,0d5h,08bh,08eh,0fdh	; 7f3f  .h.M..6...U.....
	defb 070h,0b8h,0d0h,065h,020h,041h,038h,0bch,01ch,040h,002h,060h,020h,050h,02fh,00ah	; 7f4f  p..e A8..@.` P/.
	defb 001h,003h,003h,057h,007h,0afh,0ach,099h,0ffh,0ffh,09fh,08fh,083h,018h,0bch,007h	; 7f5f  ...W............
	defb 00fh,09fh,030h,037h,06fh,06fh,06fh,06fh,000h,0ffh,0ffh,000h,0ffh,0ffh,0c3h,0b9h	; 7f6f  ..07oooo........
	defb 0f0h,0f8h,00ch,0ech,0f6h,0f6h,0f4h,0f6h,00fh,01fh,030h,037h,06fh,06fh,06fh,06fh	; 7f7f  ..........07oooo
	defb 0f6h,0f6h,0f6h,0f6h,066h,00eh,0fdh,0b3h,027h,06fh,027h,0ebh,0a5h,0ebh,025h,062h	; 7f8f  ....f...'o'...%b
	defb 02ah,03eh,09dh,0c3h,0ffh,0ffh,0ffh,0ffh,0f6h,0f6h,0f6h,0f6h,0f5h,0f5h,0f4h,0f6h	; 7f9f  *>..............
	defb 07fh,0bfh,057h,0aah,015h,000h,0ffh,0aah,021h,062h,021h,060h,020h,050h,02fh,00ah	; 7faf  ..W.....!b!` P/.
	defb 021h,063h,021h,0a2h,089h,093h,036h,03eh,0a1h,014h,005h,04ch,064h,04dh,00ah,00ch	; 7fbf  !c!...6>...LdM..
	defb 000h,001h,00bh,037h,05eh,0bfh,05dh,0bah,085h,0feh,00dh,0e6h,0c0h,094h,02eh,05eh	; 7fcf  ...7^.]........^
	defb 0b7h,08dh,001h,003h,001h,001h,000h,000h,000h,080h,080h,080h,0c0h,0c0h,018h,0dch	; 7fdf  ................
	defb 006h,007h,007h,003h,000h,000h,000h,000h,010h,0b0h,0c8h,0f8h,0f8h,070h,0c0h,000h	; 7fef  .............p..
	defb 09bh,0d9h,04eh,067h,023h,009h,074h,07ah,06fh,06fh,06fh,06fh,0afh,0afh,02fh,06fh	; 7fff  ..Ng#.tzoooo../o
	defb 054h,07ch,0b9h,0c3h,0ffh,0ffh,0ffh,0ffh,0e4h,0f6h,0e4h,0d7h,0a5h,0d7h,0a4h,046h	; 800f  T|.............F
	defb 000h,000h,000h,000h,0ffh,0ffh,000h,000h,00ch,00ch,00ch,00ch,00ch,00ch,00ch,00ch	; 801f  ................
	defb 000h,000h,0ffh,0ffh,000h,000h,000h,000h,030h,030h,030h,030h,030h,030h,030h,030h	; 802f  ........00000000
	defb 000h,000h,000h,000h,006h,00eh,00ch,000h,000h,000h,000h,000h,060h,070h,030h,000h	; 803f  ............`p0.

; ----------------------------------------------------------------------
; DATOS colores_final: Los colores de los caracteres de la pantalla del final
;   (8 bytes)
;   0x804f..0x84cf  (1152 bytes)
DATA_colores_final:
	defb 000h,030h,070h,060h,000h,000h,000h,000h,000h,00ch,00eh,006h,000h,000h,000h,000h	; 804f  .0p`............
	defb 055h,02ah,055h,02ah,015h,062h,01ch,000h,055h,02ah,014h,061h,01eh,000h,000h,000h	; 805f  U*U*.b..U*.a....
	defb 055h,02bh,055h,02fh,057h,03bh,055h,02bh,014h,061h,01eh,000h,000h,000h,000h,000h	; 806f  U+U/W;U+.a......
	defb 000h,055h,0aah,055h,000h,0beh,096h,000h,074h,0c8h,080h,080h,040h,0c0h,098h,0a8h	; 807f  .U.U....t...@...
	defb 000h,000h,000h,055h,000h,0bbh,0aah,0bbh,078h,0b4h,0ceh,0a0h,041h,030h,012h,023h	; 808f  ...U....x...A0.#
	defb 000h,000h,02ch,0fah,074h,06bh,0f7h,0cbh,000h,000h,000h,000h,000h,000h,040h,080h	; 809f  ..,.tk........@.
	defb 031h,04ch,002h,019h,026h,021h,012h,014h,000h,080h,080h,093h,027h,073h,0bfh,0cch	; 80af  1L..&!......'s..
	defb 000h,080h,000h,060h,01ch,03ah,037h,01ah,0eah,05dh,02eh,015h,08bh,073h,018h,03fh	; 80bf  ...`.:7..]...s.?
	defb 0a0h,0c0h,0e0h,0f0h,060h,008h,0f0h,007h,003h,001h,001h,000h,000h,006h,03fh,0e0h	; 80cf  ....`.........?.
	defb 0b3h,0e8h,003h,057h,0ebh,075h,000h,01ch,080h,000h,080h,0e0h,090h,060h,010h,000h	; 80df  ...W.u.......`..
	defb 006h,00ah,008h,010h,010h,008h,000h,000h,055h,03bh,046h,059h,02eh,015h,00bh,000h	; 80ef  ........U;FY....
	defb 026h,049h,050h,02eh,0d1h,081h,030h,0a4h,0a2h,051h,081h,0c2h,0c0h,080h,000h,000h	; 80ff  &IP...0..Q......
	defb 00dh,007h,002h,018h,034h,04dh,0dbh,0f7h,080h,000h,000h,000h,0c0h,060h,0b0h,0d0h	; 810f  ....4M.......`..
	defb 000h,000h,000h,000h,001h,007h,0f9h,00eh,000h,000h,000h,000h,080h,0e0h,0e0h,0f0h	; 811f  ................
	defb 000h,000h,000h,000h,000h,000h,060h,0fch,000h,000h,007h,00fh,007h,00fh,003h,005h	; 812f  ......`.........
	defb 000h,000h,0a0h,0d0h,0ech,0d2h,0fch,0fah,000h,000h,000h,000h,00ch,07bh,0fch,03dh	; 813f  .............{.=
	defb 000h,000h,001h,003h,003h,003h,004h,00fh,000h,0f8h,0f6h,0ebh,0feh,07dh,0beh,05dh	; 814f  .............}.]
	defb 000h,000h,000h,000h,000h,000h,001h,003h,025h,01bh,006h,03bh,055h,03eh,09bh,055h	; 815f  ........%..;U>.U
	defb 090h,020h,0c0h,0a6h,0d8h,0a0h,060h,078h,005h,00bh,00bh,009h,003h,01dh,036h,000h	; 816f  . ....`x......6.
	defb 0f4h,0eah,0fdh,0feh,0f3h,0fdh,0f7h,0f8h,07dh,03eh,01fh,00bh,015h,01ah,064h,0fch	; 817f  ........}>....d.
	defb 06fh,06fh,06fh,06fh,066h,070h,0bfh,0cdh,0feh,0fdh,0eah,055h,0a8h,000h,0ffh,055h	; 818f  oooofp.....U...U
	defb 084h,046h,084h,006h,004h,00ah,0f4h,050h,001h,002h,001h,003h,001h,006h,00ch,000h	; 819f  .F.....P........
	defb 0ech,0f0h,030h,0a0h,080h,080h,000h,000h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h	; 81af  ..0.............
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 81bf  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 81cf  ................
	defb 090h,090h,090h,090h,090h,090h,0e0h,090h,090h,090h,090h,0e0h,0e0h,0e0h,0e0h,0e0h	; 81df  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,090h,090h,090h,090h,090h,090h,090h,090h	; 81ef  ................
	defb 090h,090h,090h,090h,094h,040h,040h,040h,090h,090h,090h,090h,040h,040h,040h,090h	; 81ff  .....@@@....@@@.
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 820f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 821f  ................
	defb 080h,080h,080h,060h,060h,080h,060h,060h,080h,080h,080h,080h,080h,080h,080h,080h	; 822f  ...``.``........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 823f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,090h,090h,090h,090h,090h,090h,090h,090h	; 824f  ................
	defb 090h,090h,090h,090h,090h,090h,020h,020h,080h,060h,060h,060h,060h,060h,060h,060h	; 825f  ......  .```````
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 826f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 827f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 828f  ................
	defb 080h,080h,060h,060h,060h,060h,060h,060h,080h,080h,080h,080h,080h,080h,080h,080h	; 829f  ..``````........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 82af  ................
	defb 080h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 82bf  .```````````````
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 82cf  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,080h,080h,080h,080h,080h,080h,080h,080h	; 82df  ................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; 82ef                  
	defb 050h,050h,050h,050h,050h,050h,050h,050h,090h,050h,050h,050h,050h,050h,050h,050h	; 82ff  PPPPPPPP.PPPPPPP
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 830f  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 831f  ................
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 832f  ................
	defb 0f0h,0f0h,0f0h,0e0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 833f  ................
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 834f  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 835f  PPPPPPPPPPPPPPPP
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 836f  ................
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 837f  ................
	defb 0f0h,060h,060h,060h,0f0h,080h,080h,0f0h,090h,090h,090h,090h,090h,090h,090h,090h	; 838f  .```............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,090h,090h,090h,090h,090h,090h,090h,090h	; 839f  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 83af  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 83bf  ................
	defb 050h,050h,050h,050h,050h,050h,050h,050h,090h,090h,090h,090h,090h,090h,090h,090h	; 83cf  PPPPPPPP........
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 83df  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 83ef  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 83ff  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 840f  ................
	defb 050h,050h,050h,080h,080h,080h,080h,080h,050h,0f0h,0f0h,0f0h,080h,080h,080h,080h	; 841f  PPP.....P.......
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 842f  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 843f  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 844f  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 845f  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 846f  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h	; 847f  ................
	defb 090h,090h,090h,090h,090h,090h,090h,090h,080h,080h,080h,080h,080h,080h,050h,050h	; 848f  ..............PP
	defb 080h,080h,060h,060h,060h,060h,060h,060h,080h,060h,060h,060h,060h,060h,060h,060h	; 849f  ..``````.```````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,090h,090h,020h,020h,020h,020h,020h,020h	; 84af  ````````..      
	defb 090h,090h,090h,090h,020h,020h,020h,020h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h	; 84bf  ....    ........

; ======================================================================
; CODIGO 0x84cf..0x8c96  (1991 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MOTOR DE OBJETOS =====
; ----------------------------------------------------------------------
objetos:		; El manejador de cada objeto en uso, de 0xA2E5 a la marca 0xFF
	ld ix,0a2e5h		;84cf   ; 0xA2E5 la ficha del jugador
L_84D3:
	ld a,(ix+000h)		;84d3   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	cp 0ffh		;84d6
	ret z			;84d8
	bit 7,a		;84d9
	jr z,L_84EE		;84db
	push ix		;84dd
	call objeto		;84df   ; objeto: Un objeto: los que dependen de estar en pantalla, el manejador de cada
	pop ix		;84e2
	ld hl,09fd9h		;84e4   ; 0x9FD9 = 0xFF (al reaparecer): se corta el cuadro
	bit 7,(hl)		;84e7
	jr z,L_84EE		;84e9
	ld (hl),000h		;84eb
	ret			;84ed
L_84EE:
	ld de,00010h		;84ee
	add ix,de		;84f1   ; la ficha siguiente (16 bytes)
	jr L_84D3		;84f3
objeto:		; Un objeto: los que dependen de estar en pantalla, el manejador de cada cuadro y el de su estado
	call descriptor		;84f5   ; descriptor: IY = el descriptor del tipo del objeto IX
	cp 0ffh		;84f8   ; 0xFF en el descriptor: siempre activo
	jr z,L_8507		;84fa
	or a			;84fc   ; marca distinta de 0: solo cerca de la pantalla
	jp nz,cerca_de_pantalla		;84fd   ; cerca_de_pantalla: Si esta cerca de la pantalla, sigue; si no, se aparca
	bit 6,(ix+000h)		;8500   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jp nz,aparca_objeto		;8504   ; aparca_objeto: Se aparca: si es de los que se aparcan, su entrada de 0x97B1 vuelve a
L_8507:
	inc iy		;8507   ; el descriptor, detras de la marca
	ld a,(ix+00ah)		;8509   ; ficha +0x0A el tipo
	push af			;850c
	call cada_cuadro		;850d   ; el manejador de cada cuadro
	pop af			;8510
	cp (ix+00ah)		;8511   ; si ha cambiado de tipo, nada mas
	ret nz			;8514
	ld a,(ix+002h)		;8515   ; ficha +0x02 el estado
	or a			;8518
	jr nz,L_852D		;8519
	push iy		;851b   ; sin estado: el arranque
	ld l,(iy+002h)		;851d
	ld h,(iy+003h)		;8520
	call salta_hl		;8523   ; salta_hl: jp (hl)
	pop iy		;8526
	ld a,(ix+002h)		;8528   ; ficha +0x02 el estado
	or a			;852b
	ret z			;852c
L_852D:
	dec a			;852d   ; el estado, desde 1
	ld e,(iy+004h)		;852e   ; la tabla de estados del tipo
	ld d,(iy+005h)		;8531
	ld l,a			;8534
	ld h,000h		;8535
	add hl,hl			;8537   ; 2 bytes por estado
	add hl,de			;8538
	ld a,(hl)			;8539   ; la direccion del manejador
	inc hl			;853a
	ld h,(hl)			;853b
	ld l,a			;853c
	jp (hl)			;853d
cada_cuadro:		; El manejador de cada cuadro del tipo (salvo con el bit 5)
	bit 5,(ix+000h)		;853e   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;8542
	push iy		;8543
	ld l,(iy+000h)		;8545
	ld h,(iy+001h)		;8548
	call salta_hl		;854b   ; salta_hl: jp (hl)
	pop iy		;854e
	ret			;8550
salta_hl:		; jp (hl)
	jp (hl)			;8551
cerca_de_pantalla:		; Si esta cerca de la pantalla, sigue; si no, se aparca
	ld l,(ix+00ch)		;8552   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;8555   ; ficha +0x0D la X (alta)
	call a_la_vista		;8558   ; a_la_vista: Cy si la X HL esta fuera de la pantalla mas A a cada lado (0xA033, 0x4
	jr nc,L_8507		;855b
	jp aparca_objeto		;855d   ; aparca_objeto: Se aparca: si es de los que se aparcan, su entrada de 0x97B1 vuelve a
aparca_objeto:		; Se aparca: si es de los que se aparcan, su entrada de 0x97B1 vuelve a tener sus datos y la ficha se borra
	bit 1,(ix+000h)		;8560   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	jr z,L_8571		;8564
	set 2,(ix+000h)		;8566   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	call su_aparcado		;856a   ; su_aparcado: HL = la entrada de aparcados del objeto (Z si no tiene)
	ret z			;856d
	ld (hl),000h		;856e
	ret			;8570
L_8571:
	bit 0,(ix+000h)		;8571   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret z			;8575
	call su_aparcado		;8576   ; su_aparcado: HL = la entrada de aparcados del objeto (Z si no tiene)
	ret z			;8579
	push hl			;857a
	pop iy		;857b   ; la ficha en HL
	ld (iy+000h),080h		;857d
	set 2,(ix+000h)		;8581   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	bit 3,(ix+000h)		;8585   ; ficha +0x00 marcas (7 en uso, 6 por arrancar, 5 sin pintar, 2 borrar)
	ret nz			;8589
	ld a,(ix+00ah)		;858a   ; ficha +0x0A el tipo
	ld (iy+002h),a		;858d
	ld a,(ix+00bh)		;8590   ; ficha +0x0B la Y
	ld (iy+003h),a		;8593
	ld l,(ix+00ch)		;8596   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;8599   ; ficha +0x0D la X (alta)
	ld (iy+004h),l		;859c
	ld (iy+005h),h		;859f
	ret			;85a2
su_aparcado:		; HL = la entrada de aparcados del objeto (Z si no tiene)
	ld l,(ix+00eh)		;85a3   ; ficha +0x0E su entrada de aparcados (baja)
	ld h,(ix+00fh)		;85a6   ; ficha +0x0F su entrada de aparcados (alta)
	ld a,l			;85a9
	or h			;85aa
	ret			;85ab
a_la_vista:		; Cy si la X HL esta fuera de la pantalla mas A a cada lado (0xA033, 0x40 de ancho)
	push hl			;85ac   ; A puntos a cada lado
	ld e,a			;85ad
	ld d,000h		;85ae
	ld hl,(0a033h)		;85b0   ; el borde izquierdo de la pantalla
	or a			;85b3
	sbc hl,de		;85b4
	jr nc,a_la_vista_der		;85b6
	ld hl,00000h		;85b8
a_la_vista_der:		; El margen izquierdo en BC y el derecho (64 de pantalla + A) en DE
	ld c,l			;85bb
	ld b,h			;85bc
	ld hl,(0a033h)		;85bd   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	add hl,de			;85c0
	ld de,00040h		;85c1
	add hl,de			;85c4   ; 64 medias columnas de pantalla
	ex de,hl			;85c5
	pop hl			;85c6
	push hl			;85c7
	sbc hl,bc		;85c8   ; por la izquierda: Cy
	pop hl			;85ca
	ret c			;85cb
	sbc hl,de		;85cc   ; por la derecha
	ccf			;85ce
	ret			;85cf
descriptor:		; IY = el descriptor del tipo del objeto IX
	ld l,(ix+00ah)		;85d0   ; ficha +0x0A el tipo
descriptor_l:		; IY = el descriptor del tipo L (0x64A9 + 7*L), A = su marca
	ld c,l			;85d3   ; L * 7
	ld h,000h		;85d4
	ld b,h			;85d6
	add hl,hl			;85d7
	ld e,l			;85d8
	ld d,h			;85d9
	add hl,hl			;85da
	add hl,de			;85db
	add hl,bc			;85dc
	ld iy,064a9h		;85dd   ; + los descriptores
	ex de,hl			;85e1
	add iy,de		;85e2
	ld a,(iy+000h)		;85e4   ; la marca del tipo
	ret			;85e7
anima_o_sale:		; Anima con IY; si no ha acabado, vuelve; si ha acabado y no es dibujo marcado, sale de quien llama
	ld c,000h		;85e8
	call anima_c		;85ea   ; anima_c: La animacion C del descriptor IY (velocidad, primer y ultimo dibujo)
	jr nc,sale_dos		;85ed
	or a			;85ef
	ret nz			;85f0
sale_dos:		; Sale tambien de quien llama
	pop hl			;85f1
	ret			;85f2
anda:		; La 0x8E91 de la parte 1: SIN LLAMAR
	ld c,000h		;85f3
	call anima_c		;85f5   ; anima_c: La animacion C del descriptor IY (velocidad, primer y ultimo dibujo)
	ret nc			;85f8
	push af			;85f9
	ld a,(iy+003h)		;85fa
	ld (ix+008h),a		;85fd   ; ficha +0x08 dy
	ld a,(iy+004h)		;8600
	ld (ix+007h),a		;8603   ; ficha +0x07 dx
	call mueve		;8606   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	ld a,(ix+007h)		;8609   ; ficha +0x07 dx
	or a			;860c
	call nz,choca_lados		;860d   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	pop af			;8610
	ret			;8611
salto:		; Salto de C pasos: sube con dy de la animacion y baja despues; Cy al pisar suelo
	bit 3,(ix+001h)		;8612   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_8623		;8616
	set 3,(ix+001h)		;8618   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	ld (ix+005h),c		;861c   ; ficha +0x05 cuenta o limite
	ld (ix+004h),000h		;861f   ; ficha +0x04 cuenta
L_8623:
	ld a,(ix+005h)		;8623   ; ficha +0x05 cuenta o limite
	or a			;8626
	jr z,L_8632		;8627
	cp (ix+004h)		;8629   ; ficha +0x04 cuenta
	jr nz,L_8652		;862c
	ld (ix+005h),000h		;862e   ; ficha +0x05 cuenta o limite
L_8632:
	ld c,004h		;8632
	call anima_mira		;8634   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8637
	ld a,(iy+009h)		;8638
	ld (ix+008h),a		;863b   ; ficha +0x08 dy
	ld a,(iy+00ah)		;863e
	call dx_lado		;8641   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call choca_suelo		;8644   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	call choca_lados		;8647   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	bit 6,(ix+001h)		;864a   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_8684		;864e
	or a			;8650
	ret			;8651
L_8652:
	ld c,000h		;8652
	call anima_mira		;8654   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8657
	ld a,(iy+009h)		;8658
	neg		;865b
	ld (ix+008h),a		;865d   ; ficha +0x08 dy
	ld a,(iy+00ah)		;8660
	call dx_lado		;8663   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call choca_techo		;8666   ; choca_techo: Subiendo: busca bloque encima; si lo hay, se para debajo (bit 7 de +1)
	call choca_lados		;8669   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,0a0h		;866c
	bit 2,(ix+001h)		;866e   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_8676		;8672
	ld a,090h		;8674
L_8676:
	and (ix+001h)		;8676   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_867F		;8679
	ld (ix+005h),000h		;867b   ; ficha +0x05 cuenta o limite
L_867F:
	inc (ix+004h)		;867f   ; ficha +0x04 cuenta
	or a			;8682
	ret			;8683
L_8684:
	res 3,(ix+001h)		;8684   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	scf			;8688
	ret			;8689
salto_largo:		; La 0x8F28 de la parte 1: SIN LLAMAR
	bit 6,(ix+001h)		;868a   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_86A8		;868e
	ld c,004h		;8690
	call anima_mira		;8692   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;8695
	ld a,(iy+009h)		;8696
	ld (ix+008h),a		;8699   ; ficha +0x08 dy
	ld (ix+007h),000h		;869c   ; ficha +0x07 dx
	call mueve		;86a0   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call choca_suelo		;86a3   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	or a			;86a6
	ret			;86a7
L_86A8:
	dec (ix+004h)		;86a8   ; ficha +0x04 cuenta
	ld c,000h		;86ab
	call anima_mira		;86ad   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;86b0
	ld (ix+008h),000h		;86b1   ; ficha +0x08 dy
	ld a,(iy+00ah)		;86b5
	call dx_lado		;86b8   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call choca_lados		;86bb   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	call choca_suelo		;86be   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
	ld a,(ix+001h)		;86c1   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 030h		;86c4
	ret z			;86c6
	scf			;86c7
	ret			;86c8
vuela:		; Vuela (ix+4) pasos con dy/dx de la animacion
	ld c,000h		;86c9
	call anima_mira		;86cb   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;86ce
	dec (ix+004h)		;86cf   ; ficha +0x04 cuenta
	jr z,L_86EC		;86d2
	ld a,(iy+005h)		;86d4
	ld (ix+008h),a		;86d7   ; ficha +0x08 dy
	ld a,(iy+006h)		;86da
	call dx_lado		;86dd   ; dx_lado: dx = A (negativo si mira a la izquierda) y mueve
	call mueve_choca_y		;86e0   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;86e3   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;86e6   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;86e9
	ret z			;86eb
L_86EC:
	scf			;86ec
	ret			;86ed
anda_y_gira:		; La 0x8F8F de la parte 1: SIN LLAMAR
	call mueve_tramos		;86ee   ; mueve_tramos: Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ret nc			;86f1
	ld e,020h		;86f2
	bit 2,(ix+001h)		;86f4   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_86FC		;86f8
	ld e,010h		;86fa
L_86FC:
	ld a,(ix+001h)		;86fc   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and e			;86ff
	ret z			;8700
	ld a,(ix+001h)		;8701   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	xor 004h		;8704
	ld (ix+001h),a		;8706   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	scf			;8709
	ret			;870a
sube_baja:		; Va hacia el jugador (0x48CD) (ix+4) pasos
	bit 3,(ix+001h)		;870b   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_8718		;870f
	set 3,(ix+001h)		;8711   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	call hacia_jugador		;8715   ; hacia_jugador: Velocidad hacia el jugador: dx = +-2 y dy segun la distancia en vertic
L_8718:
	ld c,000h		;8718
	call anima_mira		;871a   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;871d
	call mueve		;871e   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;8721   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;8724   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	dec (ix+004h)		;8727   ; ficha +0x04 cuenta
	jr nz,L_8730		;872a
	res 3,(ix+001h)		;872c   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
L_8730:
	ld a,(ix+001h)		;8730   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;8733
	ret z			;8735
	scf			;8736
	ret			;8737
persigue_paso:		; La 0x8FD9 de la parte 1: SIN LLAMAR
	ld c,000h		;8738
	call anima_mira		;873a   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;873d
	call persigue		;873e   ; persigue: Velocidad hacia el jugador (la 0x4B11 de la parte 1): SIN LLAMAR
	call mueve		;8741   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;8744   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;8747   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	ld a,(ix+001h)		;874a   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	and 0f0h		;874d
	ret z			;874f
	scf			;8750
	ret			;8751
anima_lado:		; Anima con la animacion del lado al que mira
	ld c,000h		;8752
	jp anima_mira		;8754   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
mueve_tramos:		; Se mueve por los tramos de la animacion (cuantos, dy, dx), en bucle
	ld c,000h		;8757
	call anima_vy		;8759   ; anima_vy: Anima segun vaya hacia arriba o abajo
	ret nc			;875c
	ld a,(ix+005h)		;875d   ; ficha +0x05 cuenta o limite
	or a			;8760
	jr nz,L_876A		;8761
	ld a,(ix+004h)		;8763   ; ficha +0x04 cuenta
	call tramo		;8766   ; tramo: El tramo A de la animacion: pasos, dy y dx (0xFF: vuelta a empezar)
	ret c			;8769
L_876A:
	dec (ix+005h)		;876a   ; ficha +0x05 cuenta o limite
	call mueve		;876d   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call mueve_choca_y		;8770   ; mueve_choca_y: Choques en vertical segun vaya hacia arriba o abajo
	call choca_lados		;8773   ; choca_lados: En horizontal: si choca con un bloque, se pega a el (bits 4 y 5 de +1)
	or a			;8776
	ret			;8777
cae_lado:		; La 0x9019 de la parte 1: SIN LLAMAR
	ld c,004h		;8778
	call anima_mira		;877a   ; anima_mira: La animacion del lado (C + 2 si mira a la izquierda)
	ret nc			;877d
	ld (ix+007h),000h		;877e   ; ficha +0x07 dx
	ld a,(iy+009h)		;8782
	neg		;8785
	ld (ix+008h),a		;8787   ; ficha +0x08 dy
	call mueve		;878a   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	call choca_techo		;878d   ; choca_techo: Subiendo: busca bloque encima; si lo hay, se para debajo (bit 7 de +1)
	bit 7,(ix+001h)		;8790   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_87BF		;8794
	ld a,(ix+00bh)		;8796   ; ficha +0x0B la Y
	cp (ix+005h)		;8799   ; ficha +0x05 cuenta o limite
	ret nc			;879c
	ld a,(ix+005h)		;879d   ; ficha +0x05 cuenta o limite
	ld (ix+00bh),a		;87a0   ; ficha +0x0B la Y
	ld l,(ix+00ch)		;87a3   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;87a6   ; ficha +0x0D la X (alta)
	ld de,0fffdh		;87a9
	bit 2,(ix+001h)		;87ac   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr nz,L_87B5		;87b0
	ld de,00003h		;87b2
L_87B5:
	add hl,de			;87b5
	ld (ix+00ch),l		;87b6   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;87b9   ; ficha +0x0D la X (alta)
	call choca_suelo		;87bc   ; choca_suelo: Bajando: busca bloque debajo; si lo hay, lo pisa (bit 6 de +1) y se qu
L_87BF:
	ld (ix+005h),000h		;87bf   ; ficha +0x05 cuenta o limite
	scf			;87c3
	ret			;87c4
dx_lado:		; dx = A (negativo si mira a la izquierda) y mueve
	bit 2,(ix+001h)		;87c5   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_87CD		;87c9
	neg		;87cb
L_87CD:
	ld (ix+007h),a		;87cd   ; ficha +0x07 dx
	jp mueve		;87d0   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
tramo:		; El tramo A de la animacion: pasos, dy y dx (0xFF: vuelta a empezar)
	push iy		;87d3
	ld c,a			;87d5
	add a,a			;87d6
	add a,c			;87d7
	add a,007h		;87d8
	ld c,a			;87da
	ld b,000h		;87db
	add iy,bc		;87dd
	ld a,(iy+000h)		;87df
	cp 0ffh		;87e2
	jr z,L_8804		;87e4
	ld (ix+005h),a		;87e6   ; ficha +0x05 cuenta o limite
	ld a,(iy+001h)		;87e9
	ld (ix+008h),a		;87ec   ; ficha +0x08 dy
	ld a,(iy+002h)		;87ef
	bit 2,(ix+001h)		;87f2   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,L_87FA		;87f6
	neg		;87f8
L_87FA:
	ld (ix+007h),a		;87fa   ; ficha +0x07 dx
	inc (ix+004h)		;87fd   ; ficha +0x04 cuenta
	pop iy		;8800
	or a			;8802
	ret			;8803
L_8804:
	pop iy		;8804
	ld (ix+004h),000h		;8806   ; ficha +0x04 cuenta
	scf			;880a
	ret			;880b
anima_vy:		; Anima segun vaya hacia arriba o abajo
	bit 7,(ix+007h)		;880c   ; ficha +0x07 dx
	jr z,anima_c		;8810
	jr L_881A		;8812
anima_mira:		; La animacion del lado (C + 2 si mira a la izquierda)
	bit 2,(ix+001h)		;8814   ; ficha +0x01 marcas (2 mira a la izquierda, 3 secuencia, 6 pisa, 7 techo, 4/5 choque de lado)
	jr z,anima_c		;8818
L_881A:
	inc c			;881a
	inc c			;881b
anima_c:		; La animacion C del descriptor IY (velocidad, primer y ultimo dibujo)
	push iy		;881c
	ld e,(iy+000h)		;881e
	inc iy		;8821
	ld b,000h		;8823
	add iy,bc		;8825
	ld c,(iy+000h)		;8827
	ld b,(iy+001h)		;882a
	call anima		;882d   ; anima: Un paso de la animacion: dibujos de C a B-1, uno cada E+1 cuadros (ix+
	pop iy		;8830
	ret			;8832
mueve:		; Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	ld l,(ix+00ch)		;8833   ; ficha +0x0C la X (baja)
	ld h,(ix+00dh)		;8836   ; ficha +0x0D la X (alta)
	ld (09fe6h),hl		;8839   ; 0x9FE6 la X del objeto antes de moverse
	ld a,(ix+00bh)		;883c   ; ficha +0x0B la Y
	ld (09fe8h),a		;883f   ; 0x9FE8 la Y del objeto antes de moverse
	add a,(ix+008h)		;8842   ; ficha +0x08 dy
	ld (ix+00bh),a		;8845   ; ficha +0x0B la Y
	ld c,(ix+007h)		;8848   ; ficha +0x07 dx
	call extiende		;884b   ; extiende: BC = C con signo
	add hl,bc			;884e
	ld (ix+00ch),l		;884f   ; ficha +0x0C la X (baja)
	ld (ix+00dh),h		;8852   ; ficha +0x0D la X (alta)
	ret			;8855
extiende:		; BC = C con signo
	ld b,000h		;8856
	bit 7,c		;8858
	ret z			;885a
	dec b			;885b
	ret			;885c
a_cifras:		; HL en 5 cifras en 0xA003 (decenas de mil a unidades) y 0xFF detras
	or a			;885d
	ld d,0ffh		;885e
	ld bc,02710h		;8860
cifra_10000:		; Cuenta las decenas de mil
	inc d			;8863   ; una decena de mil mas
	sbc hl,bc		;8864
	jr nc,cifra_10000		;8866
	add hl,bc			;8868   ; se ha pasado: deshace la resta
	or a			;8869
	ld bc,003e8h		;886a   ; ahora los millares (1000)
	ld e,0ffh		;886d
cifra_1000:		; Cuenta los millares
	inc e			;886f   ; un millar mas
	sbc hl,bc		;8870
	jr nc,cifra_1000		;8872
	add hl,bc			;8874   ; deshace la ultima resta
	push de			;8875
	or a			;8876
	ld de,00064h		;8877   ; ahora las centenas (100)
	ld b,0ffh		;887a
cifra_100:		; Cuenta las centenas
	inc b			;887c   ; una centena mas
	sbc hl,de		;887d
	jr nc,cifra_100		;887f
	add hl,de			;8881   ; deshace la ultima resta
	or a			;8882
	ld de,0000ah		;8883   ; ahora las decenas (10)
	ld c,0ffh		;8886
cifra_10:		; Cuenta las decenas; lo que queda son las unidades
	inc c			;8888   ; una decena mas
	sbc hl,de		;8889
	jr nc,cifra_10		;888b
	add hl,de			;888d   ; deshace la ultima resta: las unidades en L
	pop de			;888e
	ld ix,0a003h		;888f   ; las cinco cifras en 0xA003
	ld (ix+000h),d		;8893   ; decenas de mil
	ld (ix+001h),e		;8896   ; millares
	ld (ix+002h),b		;8899   ; centenas
	ld (ix+003h),c		;889c   ; decenas
	ld (ix+004h),l		;889f   ; unidades
	ld (ix+005h),0ffh		;88a2   ; 0xFF: fin
	ret			;88a6
escribe_numero:		; Escribe el numero HL en (C, B)
	push ix		;88a7
	push bc			;88a9
	call a_cifras		;88aa   ; a_cifras: HL en 5 cifras en 0xA003 (decenas de mil a unidades) y 0xFF detras
	pop bc			;88ad
	call escribe_cifras		;88ae   ; escribe_cifras: Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
	pop ix		;88b1
	ret			;88b3
escribe_cifras:		; Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
	ld a,(ix+000h)		;88b4   ; 0xFF: fin
	bit 7,a		;88b7
	ret nz			;88b9   ; a su letra
	add a,030h		;88ba
	push bc			;88bc   ; en la posicion (B, C)
	call escribe_letra		;88bd   ; escribe_letra: Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufe
	pop bc			;88c0
	inc c			;88c1   ; dos medias columnas mas alla
	inc c			;88c2
	inc ix		;88c3
	jr escribe_cifras		;88c5

; ----------------------------------------------------------------------
; ===== LA PRESENTACION: EL LABERINTO =====
; ----------------------------------------------------------------------
presentacion:		; La presentacion: el laberinto en 3D (240 segundos), luego los objetos de la presentacion y su musica
	ld b,018h		;88c7
	ld c,010h		;88c9   ; la zona: 16 x 28 caracteres
	ld (0a02dh),bc		;88cb   ; 0xA02D origen de las bandas (fila, columna)
	ld hl,0001eh		;88cf
	ld (0a02fh),hl		;88d2   ; 0xA02F ancho de lo que se ve
	ld hl,00048h		;88d5
	ld (0a031h),hl		;88d8   ; el laberinto
	call laberinto		;88db   ; laberinto: El laberinto: dibuja la vista, los objetos del pasillo, el texto TIEMP
	ld bc,00000h		;88de
	ld (0a033h),bc		;88e1   ; 0xA033 el desplazamiento del fondo (la X de la pantalla)
	ld (0a035h),bc		;88e5   ; 0xA035 el desplazamiento vertical
	ld (09fd8h),bc		;88e9   ; 0x9FD8 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	call bandas_fondo		;88ed   ; bandas_fondo: Las tres bandas del fondo empiezan en 0x0000, 0x0040 y 0x0080
	call vacia_objetos		;88f0   ; vacia_objetos: Las fichas de objetos (0xA2D5-0xA5C5) a cero y las dos marcas de fin 0
	call borra_bufer		;88f3   ; borra_bufer: La zona de juego entera (0xB000, 128 filas de 32 bytes) a cero
	ld ix,0a2e5h		;88f6   ; 0xA2E5 la ficha del jugador
	ld (ix+00bh),038h		;88fa   ; ficha +0x0B la Y
	ld (ix+00ch),018h		;88fe   ; ficha +0x0C la X (baja)
	call objetos_presentacion		;8902   ; objetos_presentacion: Los 8 objetos de la presentacion (0x712B, 6 bytes)
	ld hl,09ef1h		;8905   ; los 8 objetos del principio
	call musica_hl		;8908   ; la musica
L_890B:
	ld bc,00000h		;890b
	ld d,040h		;890e
	ld e,080h		;8910
	call cuadro_minijuego		;8912   ; cuadro_minijuego: Borra el rectangulo D, E y hace un cuadro de objetos
	call vuelca_zona		;8915   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	ld iy,0a305h		;8918   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;891c
	ld a,019h		;891e
	call busca_tipo		;8920   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	jr nc,L_890B		;8923
	ret			;8925
laberinto:		; El laberinto: dibuja la vista, los objetos del pasillo, el texto TIEMPO 240 y espera
	call pinta_vista		;8926   ; pinta_vista: Pinta la vista del pasillo: 17 x 11 caracteres de 0x8D01 en el bufer
	call letrero_titulo		;8929   ; letrero_titulo: El letrero de la presentacion: el texto de 0x624B, en la fila de 0xBDF
	ld a,0f0h		;892c
	ld (09ff6h),a		;892e   ; 0x9FF6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	call vacia_objetos		;8931   ; vacia_objetos: Las fichas de objetos (0xA2D5-0xA5C5) a cero y las dos marcas de fin 0
	ld iy,08dech		;8934   ; el cursor y su ficha
	ld ix,0a2f5h		;8938   ; 0xA2F5 la ficha del visor
	call crea_objetos_desde		;893c   ; crea_objetos_desde: Crea los objetos de la lista IY a partir de la ficha IX
	call objetos_pasillo		;893f   ; objetos_pasillo: Los 13 objetos del pasillo: sin pintar, cada uno con su dibujo
	call laberinto_inicio		;8942   ; laberinto_inicio: El principio: casilla (5, 0x12), las vidas del laberinto sin coger, la
	ld iy,0908bh		;8945
	call escribe_cadena		;8949   ; escribe_cadena: Escribe la cadena IY en el bufer: 0xFF fila columna cambia de sitio, 0
	call vuelca_zona		;894c   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	call fondo_quieto		;894f   ; fondo_quieto: El fondo no se ha movido en este cuadro (0xA040 = 0)
laberinto_cuadro:		; Un cuadro: teclas, los colores, el movimiento, cada 8 interrupciones; ENTER sale
	ld a,(09fd6h)		;8952   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ld (09fd7h),a		;8955   ; 0x9FD7 teclas del cuadro anterior
	call lee_mandos		;8958   ; lee_mandos: 0x9FD6 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4
	call truco_charly		;895b   ; truco_charly: Con C+H+A+R+L+Y pulsadas a la vez (tabla 0x72BA), morir no quita vidas
	call laberinto_teclas		;895e   ; laberinto_teclas: Disparo coge lo que haya; arriba avanza; derecha e izquierda giran
	ld b,018h		;8961
	ld c,010h		;8963
	ld d,01eh		;8965
	ld e,048h		;8967
	call cuadro_minijuego_2		;8969   ; cuadro_minijuego_2: Borra el rectangulo y hace un cuadro de objetos
	call mueve_letrero		;896c   ; mueve_letrero: Corre el letrero 4 pixeles a la izquierda y mete por la derecha media
	call vuelca_zona		;896f   ; vuelca_zona: La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM:
	ld e,008h		;8972
	call espera_cuadros		;8974   ; espera_cuadros: Espera a que el contador de interrupciones 0xA015 llegue a E, y lo pon
	call tiempo_laberinto		;8977
	ld a,(09ff6h)		;897a   ; 0x9FF6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	or a			;897d
	ret z			;897e
	ld a,(09fd6h)		;897f   ; ENTER
	bit 5,a		;8982
	jr z,laberinto_cuadro		;8984
	ret			;8986
tiempo_laberinto:		; Cada 50 cuadros un segundo menos en el laberinto (240), en dos cifras
	ld a,(09ffbh)		;8987   ; 0x9FFB cuadros hasta el siguiente segmento (50)
	or a			;898a
	ret nz			;898b
	ld a,032h		;898c
	ld (09ffbh),a		;898e   ; 0x9FFB cuadros hasta el siguiente segmento (50)
	ld a,(09ff6h)		;8991   ; 0x9FF6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	dec a			;8994
	ld (09ff6h),a		;8995   ; 0x9FF6 visor: cuenta de 4 cuadros (presentacion: segundos del minijuego)
	ld l,a			;8998
	ld h,000h		;8999
	call a_cifras		;899b   ; a_cifras: HL en 5 cifras en 0xA003 (decenas de mil a unidades) y 0xFF detras
	ld ix,0a005h		;899e   ; 0xA005 las dos ultimas cifras
	ld b,000h		;89a2
	ld c,020h		;89a4
	jp escribe_cifras		;89a6   ; escribe_cifras: Escribe las cifras de IX hasta la marca 0xFF, de dos en dos columnas
pinta_vista:		; Pinta la vista del pasillo: 17 x 11 caracteres de 0x8D01 en el bufer
	ld b,011h		;89a9   ; 17 columnas
	ld c,00bh		;89ab   ; 11 filas
	ld d,010h		;89ad   ; fila 0x10, columna 0x0E del bufer
	ld e,00eh		;89af
	ld ix,08d31h		;89b1   ; el mapa de la vista (0x8D31)
	ld hl,08d01h		;89b5   ; los caracteres de la vista (0x8D01)
pinta_vista_fila:		; Una fila de caracteres
	push bc			;89b8
	push de			;89b9
pinta_vista_car:		; Un caracter (o el blanco de 0x76AF)
	push hl			;89ba
	push de			;89bb
	push bc			;89bc
	ld b,d			;89bd   ; la fila y la columna
	ld c,e			;89be
	ld a,(ix+000h)		;89bf   ; el caracter del mapa de la vista
	or a			;89c2   ; 0: el blanco de 0x76AF
	jr nz,L_89C8		;89c3
	ld hl,076afh		;89c5
L_89C8:
	call letra_en_bufer_8		;89c8   ; letra_en_bufer_8: El caracter A de la tabla BC en el bufer (fila B, columna C)
	pop bc			;89cb   ; la siguiente letra de la vista
	pop de			;89cc
	pop hl			;89cd
	inc ix		;89ce
	inc e			;89d0   ; dos medias columnas mas alla
	inc e			;89d1
	djnz pinta_vista_car		;89d2
	pop de			;89d4
	pop bc			;89d5
	ld a,d			;89d6   ; la fila siguiente: 8 puntos mas abajo
	add a,008h		;89d7
	ld d,a			;89d9
	dec c			;89da   ; hasta las 11 filas
	jr nz,pinta_vista_fila		;89db
	ret			;89dd
pinta_fondo_final:		; La pantalla del final: 30 x 16 caracteres de 0x62BE en el bufer
	ld b,01eh		;89de
	ld c,010h		;89e0
	ld d,000h		;89e2
	ld e,d			;89e4
	ld ix,062beh		;89e5
	ld hl,07d3fh		;89e9
	jp pinta_vista_fila		;89ec   ; pinta_vista_fila: Una fila de caracteres
laberinto_teclas:		; Disparo coge lo que haya; arriba avanza; derecha e izquierda giran
	ld a,(09fd6h)		;89ef   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	bit 4,a		;89f2
	jr nz,coge_vida		;89f4
	bit 0,a		;89f6
	jr nz,avanza		;89f8
	bit 3,a		;89fa
	jr nz,gira_izq		;89fc
	bit 2,a		;89fe
	ret z			;8a00
	ld a,(0a2eah)		;8a01
	inc a			;8a04
	jp gira		;8a05   ; gira: La direccion nueva (0-3): su tabla de 0x8C96, la brujula y la vista
gira_izq:		; Gira a la izquierda (direccion - 1)
	ld a,(0a2eah)		;8a08
	dec a			;8a0b
gira:		; La direccion nueva (0-3): su tabla de 0x8C96, la brujula y la vista
	and 003h		;8a0c
	ld (0a2eah),a		;8a0e
	sla a		;8a11
	ld e,a			;8a13
	ld d,000h		;8a14
	ld ix,08c96h		;8a16
	add ix,de		;8a1a
	ld l,(ix+000h)		;8a1c
	ld h,(ix+001h)		;8a1f
	ld (0a2f3h),hl		;8a22
	call pinta_brujula		;8a25   ; pinta_brujula: La brujula de la direccion (0x8EA1)
	call mira_pasillo		;8a28   ; mira_pasillo: Lo que se ve: 6 x 3 casillas delante (paredes y vidas) en 0xA0B5
	jp profundidad		;8a2b   ; profundidad: Hasta donde llega la vista
avanza:		; Avanza una casilla en la direccion (0x8C9E) si no hay pared
	ld de,(0a2eah)		;8a2e   ; la direccion
	ld d,000h		;8a32
	sla e		;8a34   ; 2 bytes por direccion
	ld ix,08c9eh		;8a36   ; el paso de cada direccion (0x8C9E)
	add ix,de		;8a3a
	ld d,(ix+000h)		;8a3c   ; fila y columna del paso
	ld e,(ix+001h)		;8a3f
	ld a,(0a2f1h)		;8a42   ; 0xA2F1 la X del jugador
	add a,e			;8a45   ; la columna nueva
	ld l,a			;8a46
	ld a,(0a2f0h)		;8a47   ; 0xA2F0 la Y del jugador
	add a,d			;8a4a   ; la fila nueva
	ld h,a			;8a4b
	push hl			;8a4c
	call casilla		;8a4d   ; casilla: A = la casilla (H, L) del laberinto: 1 pared, 0 libre, 0x80 vida
	pop hl			;8a50
	bit 0,a		;8a51   ; pared: no se avanza
	ret nz			;8a53
	ld ix,0a2e5h		;8a54   ; 0xA2E5 la ficha del jugador
	ld (ix+00ch),l		;8a58   ; la casilla nueva
	ld (ix+00bh),h		;8a5b
	call mira_pasillo		;8a5e   ; mira_pasillo: Lo que se ve: 6 x 3 casillas delante (paredes y vidas) en 0xA0B5
	jp profundidad		;8a61   ; profundidad: Hasta donde llega la vista
coge_vida:		; Disparo delante de una casilla con vida (0xA0C5 = 0x80): la gasta y una vida mas
	ld a,(0a0c5h)		;8a64
	cp 080h		;8a67
	ret nz			;8a69
	ld hl,(0a2ddh)		;8a6a
	set 7,(hl)		;8a6d
	xor a			;8a6f
	ld (0a0c5h),a		;8a70
	ld hl,09ffeh		;8a73   ; 0x9FFE las vidas
	inc (hl)			;8a76
	jp dibuja_vidas		;8a77   ; dibuja_vidas: Las vidas (0x9FFE) en el marcador, en dos cifras
objetos_pasillo:		; Los 13 objetos del pasillo: sin pintar, cada uno con su dibujo
	ld ix,0a2f5h		;8a7a   ; 0xA2F5 la ficha del visor
	ld b,00dh		;8a7e
	ld de,00010h		;8a80
	xor a			;8a83
objeto_pasillo:		; Un objeto del pasillo
	set 5,(ix+000h)		;8a84   ; no se pinta
	set 0,(ix+001h)		;8a88   ; no choca
	ld (ix+009h),a		;8a8c   ; su dibujo
	inc a			;8a8f   ; el siguiente dibujo
	add ix,de		;8a90   ; la siguiente ficha
	djnz objeto_pasillo		;8a92
	ret			;8a94
laberinto_inicio:		; El principio: casilla (5, 0x12), las vidas del laberinto sin coger, la brujula y la vista
	ld ix,0a2e5h		;8a95   ; 0xA2E5 la ficha del jugador
	ld (ix+00bh),005h		;8a99
	ld (ix+00ch),012h		;8a9d
	ld (ix+005h),001h		;8aa1
	ld hl,08cb8h		;8aa5
	ld (0a2f3h),hl		;8aa8
	ld b,00ah		;8aab
	ld hl,08cdeh		;8aad
vidas_sin_coger:		; Las 10 casillas con vida (0x8CDE) sin coger
	res 7,(hl)		;8ab0
	inc hl			;8ab2
	inc hl			;8ab3
	djnz vidas_sin_coger		;8ab4
	call brujula_inicio		;8ab6   ; brujula_inicio: La ventana del marcador (VRAM 0x1476) vacia y la brujula de 0x8EA9
	call pinta_brujula		;8ab9   ; pinta_brujula: La brujula de la direccion (0x8EA1)
	call mira_pasillo		;8abc   ; mira_pasillo: Lo que se ve: 6 x 3 casillas delante (paredes y vidas) en 0xA0B5
	jp profundidad		;8abf   ; profundidad: Hasta donde llega la vista
pinta_brujula:		; La brujula de la direccion (0x8EA1)
	ld a,(0a2eah)		;8ac2
	add a,a			;8ac5
	ld e,a			;8ac6
	ld d,000h		;8ac7
	ld iy,08ea1h		;8ac9
	add iy,de		;8acd
	ld l,(iy+000h)		;8acf
	ld h,(iy+001h)		;8ad2
	jp pinta_rosa		;8ad5   ; pinta_rosa: Pinta la rosa de los vientos HL en VRAM 0x157C
mira_pasillo:		; Lo que se ve: 6 x 3 casillas delante (paredes y vidas) en 0xA0B5
	ld iy,0a0b5h		;8ad8
	ld ix,(0a2f3h)		;8adc
	ld a,(0a2f0h)		;8ae0   ; 0xA2F0 la Y del jugador
	add a,(ix+000h)		;8ae3
	ld h,a			;8ae6
	ld a,(0a2f1h)		;8ae7   ; 0xA2F1 la X del jugador
	add a,(ix+001h)		;8aea
	ld l,a			;8aed
	ld c,006h		;8aee
mira_fila:		; Una fila de casillas
	ld b,003h		;8af0
	push hl			;8af2
mira_casilla:		; Una casilla
	push bc			;8af3   ; cada casilla de la fila
	push hl			;8af4
	call casilla		;8af5   ; casilla: A = la casilla (H, L) del laberinto: 1 pared, 0 libre, 0x80 vida
	ld (iy+000h),a		;8af8   ; lo que hay en la casilla
	inc iy		;8afb   ; la siguiente de la lista
	pop hl			;8afd
	pop bc			;8afe
	ld a,(ix+002h)		;8aff   ; el paso hacia el lado (tabla de la direccion, +2 y +3)
	add a,h			;8b02   ; la columna siguiente
	ld h,a			;8b03
	ld a,(ix+003h)		;8b04   ; en la columna
	add a,l			;8b07
	ld l,a			;8b08
	djnz mira_casilla		;8b09   ; 3 casillas de ancho
	pop hl			;8b0b
	ld a,(ix+004h)		;8b0c   ; la fila siguiente, hacia delante (+4 y +5)
	add a,h			;8b0f
	ld h,a			;8b10   ; la fila siguiente
	ld a,(ix+005h)		;8b11
	add a,l			;8b14   ; y su columna
	ld l,a			;8b15
	dec c			;8b16   ; 6 filas de fondo
	jr nz,mira_fila		;8b17
	ret			;8b19
casilla:		; A = la casilla (H, L) del laberinto: 1 pared, 0 libre, 0x80 vida
	call casilla_vida		;8b1a   ; casilla_vida: 0xFF fuera del laberinto; 0x80 si es una de las 10 casillas con vida
	bit 7,a		;8b1d   ; fuera o vida: ya esta
	ret nz			;8b1f
	ld d,000h		;8b20
	ld e,h			;8b22   ; la fila * 4: 32 casillas por fila, 8 por byte
	sla e		;8b23
	sla e		;8b25
	ld a,l			;8b27   ; la columna / 8: el byte
	srl a		;8b28
	srl a		;8b2a
	srl a		;8b2c
	add a,e			;8b2e
	ld e,a			;8b2f
	ld a,l			;8b30
	ld hl,08e21h		;8b31   ; el mapa de paredes del laberinto
	add hl,de			;8b34
	and 007h		;8b35   ; el bit de la columna
	ld de,08cbeh		;8b37   ; la tabla de bits (0x80 ... 0x01)
	add a,e			;8b3a
	ld e,a			;8b3b
	jr nc,bit_pared		;8b3c
	inc d			;8b3e
bit_pared:		; A = 1 si la casilla es pared
	ld a,(de)			;8b3f
	and (hl)			;8b40
	ret z			;8b41
	ld a,001h		;8b42
	ret			;8b44
casilla_vida:		; 0xFF fuera del laberinto; 0x80 si es una de las 10 casillas con vida
	bit 5,h		;8b45
	jr nz,fuera_laberinto		;8b47
	bit 5,l		;8b49
	jr z,busca_vida		;8b4b
fuera_laberinto:		; Fuera
	ld a,0ffh		;8b4d
	ret			;8b4f
busca_vida:		; Busca la casilla en la lista de 0x8CDE
	push ix		;8b50
	ld b,00ah		;8b52
	ld ix,08cdeh		;8b54
L_8B58:
	ld a,(ix+000h)		;8b58   ; esta casilla?
	cp h			;8b5b
	jr nz,L_8B64		;8b5c
	ld a,(ix+001h)		;8b5e   ; fila y columna
	cp l			;8b61
	jr z,es_vida		;8b62
L_8B64:
	inc ix		;8b64   ; la siguiente (2 bytes)
	inc ix		;8b66
	djnz L_8B58		;8b68
	pop ix		;8b6a
	xor a			;8b6c   ; no es de las de vida
	ret			;8b6d
es_vida:		; Es de las de vida: la apunta
	ld (0a2ddh),ix		;8b6e
	pop ix		;8b72
	ld a,080h		;8b74
	ret			;8b76
profundidad:		; Hasta donde llega la vista
	call mide_pasillo		;8b77   ; mide_pasillo: Busca la primera pared delante y fija el rectangulo de la vista (0xA2D
	ret			;8b7a
mide_pasillo:		; Busca la primera pared delante y fija el rectangulo de la vista (0xA2D7-0xA2DB)
	ld b,005h		;8b7b
	ld iy,0a0c2h		;8b7d
	ld ix,08cc6h		;8b81
	ld c,0ffh		;8b85
L_8B87:
	ld a,(iy+000h)		;8b87   ; la primera pared delante?
	cp 001h		;8b8a
	jr z,L_8B9B		;8b8c
	inc ix		;8b8e   ; la siguiente fila hacia delante
	inc ix		;8b90
	ld de,0fffdh		;8b92   ; 3 bytes atras en la lista de lo que se ve
	add iy,de		;8b95
	djnz L_8B87		;8b97
	ld c,000h		;8b99   ; ninguna: hasta el fondo
L_8B9B:
	ld a,006h		;8b9b
	sub b			;8b9d
	sla a		;8b9e
	ld b,a			;8ba0
	ld (0a2dbh),bc		;8ba1
	ld b,(ix+000h)		;8ba5
	ld c,010h		;8ba8
	ld (0a2d7h),bc		;8baa   ; 0xA2D7 rectangulo a borrar: fila y columna
	ld c,(ix+001h)		;8bae
	ld b,01eh		;8bb1
	ld (0a2d9h),bc		;8bb3   ; 0xA2D9 rectangulo a borrar: alto y ancho
	ret			;8bb7
pared_pasillo:		; Un trozo de pared: se pinta si su casilla es pared y esta a la vista
	set 5,(ix+000h)		;8bb8   ; no se pinta...
	ld a,(ix+009h)		;8bbc   ; su sitio en la vista
	ld bc,(0a2dbh)		;8bbf
	cp b			;8bc3   ; mas alla de la primera pared: no se ve
	ret nc			;8bc4
	ld e,a			;8bc5
	ld hl,08cd2h		;8bc6   ; la casilla que le toca (tabla 0x8CD2)
	ld d,000h		;8bc9
	add hl,de			;8bcb
	ld e,(hl)			;8bcc
	ld hl,0a0b5h		;8bcd   ; lo que se ve (0xA0B5)
	add hl,de			;8bd0
	bit 0,(hl)		;8bd1   ; pared?
	ret z			;8bd3
	res 5,(ix+000h)		;8bd4   ; se pinta
	ret			;8bd8
vida_pasillo:		; La vida del pasillo: se pinta en la casilla con vida mas cercana
	set 5,(ix+000h)		;8bd9
	ld b,005h		;8bdd
	ld iy,0a0c5h		;8bdf
L_8BE3:
	ld a,(iy+000h)		;8be3   ; lo que se ve en el centro de la fila
	cp 001h		;8be6   ; una pared tapa lo de detras
	ret z			;8be8
	cp 080h		;8be9   ; una vida?
	jr z,L_8BF5		;8beb
	ld de,0fffdh		;8bed   ; la fila de atras
	add iy,de		;8bf0
	djnz L_8BE3		;8bf2
	ret			;8bf4
L_8BF5:
	ld a,b			;8bf5   ; en que fila esta
	dec a			;8bf6
	cp 004h		;8bf7   ; en la mas cercana...
	jr nz,L_8C07		;8bf9
	ld b,003h		;8bfb   ; ...solo si las de los lados estan libres
	ld hl,0a0c2h		;8bfd
L_8C00:
	bit 0,(hl)		;8c00
	ret z			;8c02
	inc hl			;8c03
	inc hl			;8c04
	djnz L_8C00		;8c05
L_8C07:
	ld (ix+009h),a		;8c07   ; la vida del pasillo, en su sitio
	add a,a			;8c0a   ; 2 bytes por sitio
	ld e,a			;8c0b
	ld d,000h		;8c0c
	ld iy,08cf2h		;8c0e   ; la tabla de sitios (0x8CF2)
	add iy,de		;8c12
	ld a,(iy+000h)		;8c14   ; su Y
	ld (ix+00bh),a		;8c17
	ld a,(iy+001h)		;8c1a   ; su X
	ld (ix+00ch),a		;8c1d
	res 5,(ix+000h)		;8c20   ; se pinta
	ret			;8c24
objetos_presentacion:		; Los 8 objetos de la presentacion (0x712B, 6 bytes)
	ld b,008h		;8c25
	ld hl,0712bh		;8c27
L_8C2A:
	push bc			;8c2a
	push hl			;8c2b
	ld ix,0a2e5h		;8c2c   ; 0xA2E5 la ficha del jugador
	ld iy,0a305h		;8c30   ; 0xA305 las 22 fichas de los objetos
	ld b,01eh		;8c34
	call dispara_objeto		;8c36   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ld (iy+004h),00eh		;8c39
	pop hl			;8c3d
	ld de,00006h		;8c3e
	add hl,de			;8c41
	pop bc			;8c42
	djnz L_8C2A		;8c43
	ret			;8c45
objeto_presentacion:		; Objeto de la presentacion: se mueve (ix+4) cuadros
	ld a,(ix+004h)		;8c46
	or a			;8c49
	jp z,crea_715b		;8c4a   ; crea_715b: Si no queda el tipo 0x1A, crea 0x715B con el guion de 0x8CFC
	call mueve		;8c4d   ; mueve: Mueve el objeto dx, dy (guarda donde estaba en 0x9FE6 y 0x9FE8)
	dec (ix+004h)		;8c50
	ret			;8c53
guion_presentacion:		; Sigue su guion de 0x8CFC: suena (0x9383) y al acabar todo se vacia
	ld l,(ix+00eh)		;8c54
	ld h,(ix+00fh)		;8c57
	ld a,(hl)			;8c5a
	bit 7,a		;8c5b
	jr nz,cuenta_guion		;8c5d
	inc hl			;8c5f
	ld (ix+00eh),l		;8c60
	ld (ix+00fh),h		;8c63
	call nada_5		;8c66   ; nada_5: ret
cuenta_guion:		; Cuenta y al acabar vacia los objetos
	dec (ix+004h)		;8c69
	ret nz			;8c6c
	jp vacia_objetos		;8c6d   ; vacia_objetos: Las fichas de objetos (0xA2D5-0xA5C5) a cero y las dos marcas de fin 0
crea_715b:		; Si no queda el tipo 0x1A, crea 0x715B con el guion de 0x8CFC
	ld iy,0a305h		;8c70   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;8c74
	ld a,01ah		;8c76
	call busca_tipo		;8c78   ; busca_tipo: Busca en B fichas desde IY una en uso del tipo A (Cy si no hay)
	ret nc			;8c7b
	ld iy,0a305h		;8c7c   ; 0xA305 las 22 fichas de los objetos
	ld b,016h		;8c80
	ld hl,0715bh		;8c82
	call dispara_objeto		;8c85   ; dispara_objeto: Crea el objeto HL junto a IX en una ficha libre de las B de IY, mirand
	ld hl,08cfch		;8c88
	ld (iy+00eh),l		;8c8b
	ld (iy+00fh),h		;8c8e
	ld (iy+004h),00ch		;8c91
	ret			;8c95

; ----------------------------------------------------------------------
; DATOS brujulas_dir: Las 4 direcciones del laberinto: la tabla de lo que se
;   ve en cada una
;   0x8c96..0x8c9e  (8 bytes)
DATA_brujulas_dir:
	defb 0a6h,08ch,0b8h,08ch,0ach,08ch,0b2h,08ch	; 8c96  ........

; ----------------------------------------------------------------------
; DATOS pasos_dir: El paso (fila, columna) de cada direccion
;   0x8c9e..0x8cb8  (26 bytes)
DATA_pasos_dir:
	defb 0ffh,000h,000h,0ffh,001h,000h,000h,001h,0fbh,0ffh,000h,001h,001h,000h,005h,001h	; 8c9e  ................
	defb 000h,0ffh,0ffh,000h,0ffh,005h,001h,000h,000h,0ffh	; 8cae  ..........

; ----------------------------------------------------------------------
; DATOS tabla_8cb8: Tabla o objeto que se suelta: lo usa laberinto_inicio (El
;   principio: casilla (5, 0x12), las vidas del laberinto sin)
;   0x8cb8..0x8cbe  (6 bytes)
DATA_tabla_8cb8:
	defb 001h,0fbh,0ffh,000h,000h,001h	; 8cb8

; ----------------------------------------------------------------------
; DATOS tabla_8cbe: Tabla o objeto que se suelta: lo usa casilla (A = la
;   casilla (H, L) del laberinto: 1 pared, 0 libre, 0x80 )
;   0x8cbe..0x8cc6  (8 bytes)
DATA_tabla_8cbe:
	defb 080h,040h,020h,010h,008h,004h,002h,001h	; 8cbe  .@ .....

; ----------------------------------------------------------------------
; DATOS dato_8cc6: Lo usa mide_pasillo (Busca la primera pared delante y fija
;   el rectangulo de la vi)
;   0x8cc6..0x8cd2  (12 bytes)
DATA_dato_8cc6:
	defb 01bh,03ah,01eh,02ah,020h,020h,022h,016h,023h,010h,024h,00ch	; 8cc6  .:.*  ".#.$.

; ----------------------------------------------------------------------
; DATOS tabla_8cd2: Tabla o objeto que se suelta: lo usa pared_pasillo (Un
;   trozo de pared: se pinta si su casilla es pared y esta a )
;   0x8cd2..0x8cde  (12 bytes)
DATA_tabla_8cd2:
	defb 00fh,011h,00ch,00eh,009h,00bh,006h,008h,003h,005h,000h,002h	; 8cd2  ............

; ----------------------------------------------------------------------
; DATOS vidas_laberinto: Las 10 casillas del laberinto con vida (fila,
;   columna; bit 7: cogida)
;   0x8cde..0x8cf2  (20 bytes)
DATA_vidas_laberinto:
	defb 009h,012h,005h,003h,005h,01ch,009h,018h,00dh,004h,011h,016h,017h,00ch,019h,003h	; 8cde  ................
	defb 01ah,014h,01ch,01ah	; 8cee

; ----------------------------------------------------------------------
; DATOS anim_8cf2: Animacion o tabla que recorre IY: la usa vida_pasillo (La
;   vida del pasillo: se pinta en la casilla con vida mas cer)
;   0x8cf2..0x8cfc  (10 bytes)
DATA_anim_8cf2:
	defb 016h,00dh,018h,00ch,020h,00ch,024h,00ch,030h,00ch	; 8cf2  .... .$.0.

; ----------------------------------------------------------------------
; DATOS tabla_8cfc: Tabla o objeto que se suelta: lo usa crea_715b (Si no
;   queda el tipo 0x1A, crea 0x715B con el guion de 0x8CFC)
;   0x8cfc..0x8d01  (5 bytes)
DATA_tabla_8cfc:
	defb 002h,000h,002h,000h,0ffh	; 8cfc

; ----------------------------------------------------------------------
; DATOS caracteres_vista: Los caracteres de la vista del pasillo
;   0x8d01..0x8d31  (48 bytes)
DATA_caracteres_vista:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,07eh,03eh,07eh,03eh,056h,000h,055h	; 8d01  .........~>~>V.U
	defb 055h,000h,07eh,03eh,07eh,03eh,056h,000h,002h,0f8h,0fah,078h,0fah,078h,0aah,000h	; 8d11  U.~>~>V....x.x..
	defb 000h,05fh,01fh,04fh,01fh,04fh,015h,040h,03ch,042h,099h,09dh,00dh,081h,002h,02ch	; 8d21  ._.O.O.@<B.....,

; ----------------------------------------------------------------------
; DATOS mapa_vista: La vista del pasillo: 11 filas de 17 caracteres
;   0x8d31..0x8dec  (187 bytes)
DATA_mapa_vista:
	defb 005h,001h,001h,001h,001h,005h,001h,001h,001h,001h,001h,005h,001h,001h,001h,001h	; 8d31  ................
	defb 005h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d41  ................
	defb 000h,004h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d51  ................
	defb 000h,000h,004h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d61  ................
	defb 000h,000h,000h,005h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d71  ................
	defb 000h,000h,000h,000h,004h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d81  ................
	defb 000h,000h,000h,000h,000h,004h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d91  ................
	defb 000h,000h,000h,000h,000h,000h,004h,005h,000h,000h,000h,000h,000h,000h,000h,000h	; 8da1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,005h,003h,000h,000h,000h,000h,000h,000h,000h	; 8db1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,004h,003h,000h,000h,000h,000h,000h,000h	; 8dc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,005h,002h,002h,002h,002h,005h	; 8dd1  ................
	defb 002h,002h,002h,002h,002h,005h,002h,002h,002h,002h,005h	; 8de1  ...........

; ----------------------------------------------------------------------
; DATOS anim_8dec: Animacion o tabla que recorre IY: la usa laberinto (El
;   laberinto: dibuja la vista, los objetos del pasillo, el t)
;   0x8dec..0x8e21  (53 bytes)
DATA_anim_8dec:
	defb 017h,000h,000h,000h,017h,000h,01bh,000h,017h,003h,000h,000h,017h,003h,018h,000h	; 8dec  ................
	defb 017h,006h,003h,000h,017h,006h,016h,000h,017h,008h,006h,000h,017h,008h,014h,000h	; 8dfc  ................
	defb 017h,00ah,008h,000h,017h,00ah,013h,000h,017h,00bh,00ah,000h,017h,00bh,012h,000h	; 8e0c  ................
	defb 018h,000h,000h,000h,0ffh	; 8e1c

; ----------------------------------------------------------------------
; DATOS mapa_laberinto: El laberinto: 32 x 32 casillas, un bit cada una (1 =
;   pared)
;   0x8e21..0x8ea1  (128 bytes)
DATA_mapa_laberinto:
	defb 0ffh,0ffh,0ffh,0ffh,080h,000h,000h,001h,0beh,0efh,077h,0ddh,08ah,085h,055h,005h	; 8e21  ..........w...U.
	defb 0bbh,0bdh,0ddh,0ddh,0a1h,014h,000h,055h,0bbh,077h,05fh,075h,08ah,041h,044h,051h	; 8e31  .......U.w_u.ADQ
	defb 0bbh,077h,0ddh,0ddh,0a1h,014h,055h,005h,0b7h,075h,0f5h,0ddh,090h,040h,000h,045h	; 8e41  .w....U..u...@.E
	defb 0bdh,0f7h,077h,075h,095h,045h,055h,011h,0b7h,01dh,0ddh,0ddh,0a0h,050h,000h,045h	; 8e51  ..wu.EU......P.E
	defb 0bbh,077h,0ddh,0ddh,089h,001h,055h,015h,0bbh,0d7h,077h,075h,0a1h,014h,000h,041h	; 8e61  .w....U...wu...A
	defb 0bdh,0ddh,077h,07dh,088h,051h,0ddh,011h,0aeh,0ddh,011h,0ddh,0a2h,085h,074h,045h	; 8e71  ..w}.Q........tE
	defb 0bbh,0dch,047h,07dh,0a1h,011h,0ddh,011h,0b7h,075h,011h,075h,094h,047h,07ch,045h	; 8e81  ..G}.....u.u.G|E
	defb 0bdh,074h,045h,0ddh,0b7h,05dh,0f7h,075h,080h,000h,000h,001h,0ffh,0ffh,0ffh,0ffh	; 8e91  .tE..].u........

; ----------------------------------------------------------------------
; DATOS rosas: Las 4 rosas de los vientos de la brujula, una por direccion
;   0x8ea1..0x8ea9  (8 bytes)
DATA_rosas:
	defb 023h,08fh,059h,08fh,035h,08fh,047h,08fh	; 8ea1  #.Y.5.G.

; ----------------------------------------------------------------------
; DATOS tabla_8ea9: Tabla o objeto que se suelta: lo usa brujula_inicio (La
;   ventana del marcador (VRAM 0x1476) vacia y la brujula de )
;   0x8ea9..0x8f6b  (194 bytes)
DATA_tabla_8ea9:
	defb 006h,014h,000h,000h,020h,040h,000h,000h,020h,010h,030h,040h,080h,040h,000h,000h	; 8ea9  .... @.. .0@.@..
	defb 030h,0c0h,000h,080h,000h,0c0h,020h,0c0h,030h,000h,000h,070h,020h,040h,0a0h,000h	; 8eb9  0..... .0..p @..
	defb 000h,020h,000h,000h,040h,000h,020h,000h,000h,000h,000h,040h,000h,000h,000h,000h	; 8ec9  . ..@. ....@....
	defb 000h,000h,030h,000h,000h,000h,010h,0e0h,040h,080h,000h,000h,010h,000h,040h,080h	; 8ed9  ..0.....@.....@.
	defb 000h,000h,010h,0c0h,040h,080h,000h,000h,010h,000h,030h,000h,000h,000h,010h,0e0h	; 8ee9  ....@.....0.....
	defb 000h,000h,000h,000h,000h,000h,020h,020h,000h,000h,040h,040h,000h,070h,010h,0c0h	; 8ef9  ......  ..@@.p..
	defb 0a0h,000h,000h,0c0h,020h,000h,030h,000h,000h,000h,010h,080h,000h,080h,020h,010h	; 8f09  .... .0....... .
	defb 000h,040h,080h,040h,000h,000h,030h,080h,000h,000h,002h,008h,010h,000h,030h,080h	; 8f19  .@.@..0.......0.
	defb 060h,0c0h,010h,000h,000h,000h,010h,000h,010h,000h,010h,000h,002h,008h,000h,080h	; 8f29  `...............
	defb 000h,080h,000h,080h,000h,000h,000h,080h,030h,060h,010h,0c0h,000h,080h,002h,008h	; 8f39  ........0`......
	defb 000h,000h,000h,000h,000h,040h,000h,060h,0e0h,0b0h,000h,060h,000h,040h,000h,000h	; 8f49  .....@.`...`.@..
	defb 002h,008h,000h,000h,000h,000h,020h,000h,060h,000h,0d0h,070h,060h,000h,020h,000h	; 8f59  ...... .`..p`. .
	defb 000h,000h	; 8f69

; ----------------------------------------------------------------------
; DATOS cifras: Las cifras 0-9 de los textos (8 bytes)
;   0x8f6b..0x8fbb  (80 bytes)
DATA_cifras:
	defb 000h,01eh,021h,021h,000h,042h,042h,03ch,000h,008h,008h,008h,000h,010h,010h,010h	; 8f6b  ..!!.BB<........
	defb 000h,01eh,001h,001h,03eh,040h,040h,03ch,000h,01eh,001h,001h,03ch,002h,002h,07ch	; 8f7b  ....>@@<....<..|
	defb 000h,021h,021h,021h,01ch,002h,002h,002h,000h,01eh,020h,020h,01ch,002h,002h,03ch	; 8f8b  .!!!......  ...<
	defb 000h,01eh,020h,020h,01ch,042h,042h,03ch,000h,01ch,022h,022h,000h,004h,004h,004h	; 8f9b  ..  .BB<..""....
	defb 000h,01eh,021h,021h,01ch,042h,042h,03ch,000h,01eh,021h,021h,01ch,002h,002h,03ch	; 8fab  ..!!.BB<..!!...<

; ----------------------------------------------------------------------
; DATOS letras: Las letras A-Z de los textos (8 bytes)
;   0x8fbb..0x908b  (208 bytes)
DATA_letras:
	defb 03ch,07eh,0c6h,044h,0bah,0c6h,0c6h,042h,03ch,07eh,0c6h,044h,0beh,0c6h,0c4h,078h	; 8fbb  <~.D...B<~.D...x
	defb 038h,07ch,0c6h,040h,080h,0c2h,0c4h,078h,038h,07ch,0c6h,046h,086h,0cch,0d8h,070h	; 8fcb  8|.@...x8|.F...p
	defb 03ch,07eh,0c0h,040h,0b0h,0c2h,0c4h,078h,03ch,07eh,0c0h,040h,0b0h,0c0h,0c0h,040h	; 8fdb  <~.@...x<~.@...@
	defb 038h,07ch,0c6h,040h,08ch,0c6h,0c4h,078h,044h,0c6h,0c6h,044h,0bah,0c6h,0c6h,044h	; 8feb  8|.@...xD..D...D
	defb 020h,030h,030h,010h,020h,030h,030h,010h,008h,00ch,00ch,004h,088h,0cch,0cch,078h	; 8ffb   00. 00........x
	defb 046h,0cch,0d8h,078h,08ch,0c6h,0c6h,044h,040h,0c0h,0c0h,040h,080h,0c2h,0c4h,078h	; 900b  F..x...D@..@...x
	defb 044h,0eeh,0feh,054h,082h,0c6h,0c6h,044h,03ch,07eh,0c6h,044h,082h,0c6h,0c6h,044h	; 901b  D..T...D<~.D...D
	defb 03ch,07eh,0c6h,044h,082h,0c6h,0cch,078h,03ch,07eh,0c6h,046h,0bch,0c0h,0c0h,040h	; 902b  <~.D...x<~.F...@
	defb 03ch,07eh,0c6h,046h,082h,0c8h,06eh,004h,03ch,07eh,0c6h,046h,0bch,0d8h,0ceh,044h	; 903b  <~.F..n.<~.F...D
	defb 038h,07ch,0c6h,0c0h,07ch,006h,0cch,078h,07eh,0fch,030h,010h,020h,030h,030h,010h	; 904b  8|..|..x~.0. 00.
	defb 044h,0c6h,0c6h,046h,086h,0c6h,0cch,078h,044h,0c6h,0c6h,046h,08ch,0d8h,0f0h,060h	; 905b  D..F...xD..F...`
	defb 044h,0c6h,0c6h,044h,092h,0feh,0eeh,044h,040h,0c6h,06ch,038h,038h,06ch,0c6h,044h	; 906b  D..D...D@.l88l.D
	defb 044h,0c6h,0c6h,064h,03ah,006h,04ch,038h,07ch,0feh,00ch,008h,020h,062h,0c4h,078h	; 907b  D..d:.L8|... b.x

; ----------------------------------------------------------------------
; DATOS texto_tiempo: 0xFF, fila 0, columna 0x12, 'TIEMPO 240' y 0: el texto
;   del laberinto
;   0x908b..0x9099  (14 bytes)
DATA_texto_tiempo:
	defb 0ffh,000h,012h,054h,049h,045h,04dh,050h,04fh,020h,032h,034h,030h,000h	; 908b  ...TIEMPO 240.

; ======================================================================
; CODIGO 0x9099..0x90ff  (102 bytes)
; ======================================================================


cuadro:		; H.TIMI: sube el contador de cuadros, baja el de 50 cuadros y toca la musica
	ld a,(0a015h)		;9099   ; 0xA015 contador de interrupciones
	inc a			;909c
	ld (0a015h),a		;909d   ; 0xA015 contador de interrupciones
	ld a,(09ffbh)		;90a0   ; 0x9FFB cuadros hasta el siguiente segmento (50)
	or a			;90a3
	jr z,L_90AA		;90a4
	dec a			;90a6
	ld (09ffbh),a		;90a7   ; 0x9FFB cuadros hasta el siguiente segmento (50)
L_90AA:
	call toca		;90aa   ; toca: Un cuadro de los tres canales y lo que dan, al PSG
	rst 38h			;90ad
	rst 38h			;90ae
	rst 38h			;90af
	rst 38h			;90b0
	rst 38h			;90b1
	ret			;90b2

; ----------------------------------------------------------------------
; ===== TEXTOS EN LA ZONA DE JUEGO =====
; ----------------------------------------------------------------------
escribe_cadena:		; Escribe la cadena IY en el bufer: 0xFF fila columna cambia de sitio, 0x20 deja hueco, 0 acaba
	ld a,(iy+000h)		;90b3
	or a			;90b6   ; 0: fin
	ret z			;90b7
	cp 0ffh		;90b8   ; 0xFF: posicion nueva
	jr nz,L_90CE		;90ba
	ld b,(iy+001h)		;90bc
	ld c,(iy+002h)		;90bf
	ld de,00003h		;90c2
	add iy,de		;90c5
	call direccion_bufer		;90c7   ; la direccion en el bufer
	ld (09fe3h),de		;90ca   ; 0x9FE3 donde se escribe la cadena (columna, fila)
L_90CE:
	ld de,(09fe3h)		;90ce   ; 0x9FE3 donde se escribe la cadena (columna, fila)
	ld a,(iy+000h)		;90d2
	cp 020h		;90d5   ; el espacio no se pinta
	call nz,pinta_letra_bufer		;90d7   ; pinta_letra_bufer: La letra A en el bufer, en DE
	ld de,(09fe3h)		;90da   ; 0x9FE3 donde se escribe la cadena (columna, fila)
	inc de			;90de   ; una columna mas
	ld (09fe3h),de		;90df   ; 0x9FE3 donde se escribe la cadena (columna, fila)
	inc iy		;90e3
	jr escribe_cadena		;90e5
letra:		; HL = el dibujo de 8 bytes de la letra A: cifras desde 0x8F6B (de '0'), letras desde 0x8FBB (de 'A')
	ld h,000h		;90e7   ; para las cifras
	cp 041h		;90e9   ; de 'A' en adelante, la tabla de letras
	jr nc,L_90F8		;90eb
	ld bc,08f6bh		;90ed   ; la tabla de cifras: desde '0'
	sub 030h		;90f0
ocho_por:		; HL = BC + 8*L
	ld l,a			;90f2   ; * 8
	add hl,hl			;90f3
	add hl,hl			;90f4
	add hl,hl			;90f5
	add hl,bc			;90f6
	ret			;90f7
L_90F8:
	sub 041h		;90f8   ; las letras, desde 'A'
	ld bc,08fbbh		;90fa
	jr ocho_por		;90fd

; ----------------------------------------------------------------------
; DATOS byte_90ff: Un byte suelto entre dos rutinas (0xF5, como en la parte
;   1): no lo lee nadie
;   0x90ff..0x9100  (1 bytes)
DATA_byte_90ff:
	defb 0f5h	; 90ff

; ======================================================================
; CODIGO 0x9100..0x935e  (606 bytes)
; ======================================================================


letra_en_bufer:		; Pinta la letra de la pila en la zona de juego, en la fila B y columna C
	call direccion_bufer		;9100   ; direccion_bufer: DE = la direccion en el bufer de la fila B y la media columna C (fila
	pop af			;9103
pinta_letra_bufer:		; La letra A en el bufer, en DE
	call letra		;9104   ; letra: HL = el dibujo de 8 bytes de la letra A: cifras desde 0x8F6B (de '0'),
	jp copia_8_filas		;9107   ; copia_8_filas: Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
escribe_letra:		; Pinta la letra A en (B fila, C columna): por debajo de 0x80 en el bufer, si no en la VRAM
	push af			;910a
	ld a,b			;910b
	cp 080h		;910c   ; fila 0x80 en adelante: el marcador, directo a la VRAM
	jr c,letra_en_bufer		;910e
	call direccion_vram		;9110   ; la direccion de VRAM
	pop af			;9113
	call letra		;9114   ; letra: HL = el dibujo de 8 bytes de la letra A: cifras desde 0x8F6B (de '0'),
	call vram_8		;9117   ; vram_8: Escribe 8 bytes de HL en la VRAM, en DE
	ret			;911a
letra_en_bufer_8:		; El caracter A de la tabla BC en el bufer (fila B, columna C)
	push af			;911b   ; la letra
	push hl			;911c
	call direccion_bufer		;911d   ; su sitio en el bufer
	pop bc			;9120
	pop af			;9121
	ld l,a			;9122   ; la letra * 8
	ld h,000h		;9123
	add hl,hl			;9125
	add hl,hl			;9126
	add hl,hl			;9127
	add hl,bc			;9128   ; + la tabla BC
	jr copia_8_filas		;9129   ; copiada al bufer
vram_8:		; Escribe 8 bytes de HL en la VRAM, en DE
	di			;912b
	ld a,e			;912c
	out (099h),a		;912d
	ld a,d			;912f
	and 03fh		;9130
	or 040h		;9132
	out (099h),a		;9134
	ex (sp),hl			;9136   ; tiempo para el VDP
	ex (sp),hl			;9137
	ld b,008h		;9138
vram_8_bucle:		; Los 8 bytes
	ld a,(hl)			;913a
	out (098h),a		;913b   ; al VDP
	inc hl			;913d
	djnz vram_8_bucle		;913e   ; ocho veces
	ei			;9140
	ret			;9141
copia_8_filas:		; Copia 8 bytes de DE al bufer HL, uno por fila (32 bytes por fila)
	ex de,hl			;9142
	ld bc,00020h		;9143
	ld a,(de)			;9146   ; un byte del dibujo
	ld (hl),a			;9147   ; fila 1
	inc de			;9148
	add hl,bc			;9149   ; la fila de abajo
	ld a,(de)			;914a   ; un byte del dibujo
	ld (hl),a			;914b   ; fila 2
	inc de			;914c
	add hl,bc			;914d   ; la fila de abajo
	ld a,(de)			;914e   ; un byte del dibujo
	ld (hl),a			;914f   ; fila 3
	inc de			;9150
	add hl,bc			;9151   ; la fila de abajo
	ld a,(de)			;9152   ; un byte del dibujo
	ld (hl),a			;9153   ; fila 4
	inc de			;9154
	add hl,bc			;9155   ; la fila de abajo
	ld a,(de)			;9156   ; un byte del dibujo
	ld (hl),a			;9157   ; fila 5
	inc de			;9158
	add hl,bc			;9159   ; la fila de abajo
	ld a,(de)			;915a   ; un byte del dibujo
	ld (hl),a			;915b   ; fila 6
	inc de			;915c
	add hl,bc			;915d   ; la fila de abajo
	ld a,(de)			;915e   ; un byte del dibujo
	ld (hl),a			;915f   ; fila 7
	inc de			;9160
	add hl,bc			;9161   ; la fila de abajo
	ld a,(de)			;9162   ; un byte del dibujo
	ld (hl),a			;9163   ; fila 8
	ret			;9164
letra_media:		; La letra HL pintada medio caracter a la derecha: 4 pixeles en el byte DE y 4 en el siguiente
	push iy		;9165   ; IY = el bufer
	push de			;9167
	pop iy		;9168
	ld b,008h		;916a
letra_media_fila:		; Una fila de la letra corrida 4 pixeles
	ld a,(iy+000h)		;916c   ; se queda la mitad izquierda del primer byte
	and 0f0h		;916f   ; se queda la mitad izquierda del primer byte
	ld d,a			;9171
	ld a,(hl)			;9172   ; la fila de la letra con las mitades cambiadas
	rrca			;9173   ; la fila de la letra con las mitades cambiadas
	rrca			;9174
	rrca			;9175
	rrca			;9176
	ld e,a			;9177
	and 00fh		;9178
	or d			;917a
	ld (iy+000h),a		;917b   ; su mitad izquierda va a la derecha del primer byte
	ld a,(iy+001h)		;917e   ; y la derecha del segundo
	and 00fh		;9181   ; se queda la mitad derecha del segundo
	ld d,a			;9183
	ld a,e			;9184
	and 0f0h		;9185
	or d			;9187
	ld (iy+001h),a		;9188   ; su mitad derecha a la izquierda del segundo
	ld de,00020h		;918b   ; la fila siguiente del bufer
	add iy,de		;918e   ; la fila siguiente del bufer
	inc hl			;9190
	djnz letra_media_fila		;9191
	pop iy		;9193
	ret			;9195
pinta_8_girado:		; Pinta 8 filas de DE en el bufer HL con las mitades de cada byte cambiadas: mascara C, color B
	ex de,hl			;9196
	ld a,(hl)			;9197   ; borra lo que tapa
	and c			;9198   ; fila 1: lo de debajo con la mascara
	ld (hl),a			;9199   ; al bufer
	ld a,(de)			;919a   ; el byte del dibujo
	rlca			;919b   ; las dos mitades cambiadas (4 rlca)
	rlca			;919c   ; rota
	rlca			;919d   ; rota
	rlca			;919e   ; rota
	and b			;919f   ; lo que pinta
	or (hl)			;91a0   ; y el dibujo encima
	ld (hl),a			;91a1   ; al bufer
	inc de			;91a2   ; el siguiente byte del dibujo
	ld a,l			;91a3   ; fila siguiente
	add a,020h		;91a4   ; 32 bytes: la fila de abajo
	ld l,a			;91a6   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;91a7   ; lo que hay en el bufer
	and c			;91a8   ; fila 2: lo de debajo con la mascara
	ld (hl),a			;91a9   ; al bufer
	ld a,(de)			;91aa   ; el byte del dibujo
	rlca			;91ab   ; las dos mitades cambiadas (4 rlca)
	rlca			;91ac   ; rota
	rlca			;91ad   ; rota
	rlca			;91ae   ; rota
	and b			;91af   ; lo que pinta
	or (hl)			;91b0   ; y el dibujo encima
	ld (hl),a			;91b1   ; al bufer
	inc de			;91b2   ; el siguiente byte del dibujo
	ld a,020h		;91b3   ; la fila de abajo
	add a,l			;91b5
	ld l,a			;91b6   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;91b7   ; lo que hay en el bufer
	and c			;91b8   ; fila 3: lo de debajo con la mascara
	ld (hl),a			;91b9   ; al bufer
	ld a,(de)			;91ba   ; el byte del dibujo
	rlca			;91bb   ; las dos mitades cambiadas (4 rlca)
	rlca			;91bc   ; rota
	rlca			;91bd   ; rota
	rlca			;91be   ; rota
	and b			;91bf   ; lo que pinta
	or (hl)			;91c0   ; y el dibujo encima
	ld (hl),a			;91c1   ; al bufer
	inc de			;91c2   ; el siguiente byte del dibujo
	ld a,l			;91c3   ; la fila de abajo
	add a,020h		;91c4   ; 32 bytes: la fila de abajo
	ld l,a			;91c6   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;91c7   ; lo que hay en el bufer
	and c			;91c8   ; fila 4: lo de debajo con la mascara
	ld (hl),a			;91c9   ; al bufer
	ld a,(de)			;91ca   ; el byte del dibujo
	rlca			;91cb   ; las dos mitades cambiadas (4 rlca)
	rlca			;91cc   ; rota
	rlca			;91cd   ; rota
	rlca			;91ce   ; rota
	and b			;91cf   ; lo que pinta
	or (hl)			;91d0   ; y el dibujo encima
	ld (hl),a			;91d1   ; al bufer
	inc de			;91d2   ; el siguiente byte del dibujo
	ld a,l			;91d3   ; la fila de abajo
	add a,020h		;91d4   ; 32 bytes: la fila de abajo
	ld l,a			;91d6   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;91d7   ; lo que hay en el bufer
	and c			;91d8   ; fila 5: lo de debajo con la mascara
	ld (hl),a			;91d9   ; al bufer
	ld a,(de)			;91da   ; el byte del dibujo
	rlca			;91db   ; las dos mitades cambiadas (4 rlca)
	rlca			;91dc   ; rota
	rlca			;91dd   ; rota
	rlca			;91de   ; rota
	and b			;91df   ; lo que pinta
	or (hl)			;91e0   ; y el dibujo encima
	ld (hl),a			;91e1   ; al bufer
	inc de			;91e2   ; el siguiente byte del dibujo
	ld a,l			;91e3   ; la fila de abajo
	add a,020h		;91e4   ; 32 bytes: la fila de abajo
	ld l,a			;91e6   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;91e7   ; lo que hay en el bufer
	and c			;91e8   ; fila 6: lo de debajo con la mascara
	ld (hl),a			;91e9   ; al bufer
	ld a,(de)			;91ea   ; el byte del dibujo
	rlca			;91eb   ; las dos mitades cambiadas (4 rlca)
	rlca			;91ec   ; rota
	rlca			;91ed   ; rota
	rlca			;91ee   ; rota
	and b			;91ef   ; lo que pinta
	or (hl)			;91f0   ; y el dibujo encima
	ld (hl),a			;91f1   ; al bufer
	inc de			;91f2   ; el siguiente byte del dibujo
	ld a,l			;91f3   ; la fila de abajo
	add a,020h		;91f4   ; 32 bytes: la fila de abajo
	ld l,a			;91f6   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;91f7   ; lo que hay en el bufer
	and c			;91f8   ; fila 7: lo de debajo con la mascara
	ld (hl),a			;91f9   ; al bufer
	ld a,(de)			;91fa   ; el byte del dibujo
	rlca			;91fb   ; las dos mitades cambiadas (4 rlca)
	rlca			;91fc   ; rota
	rlca			;91fd   ; rota
	rlca			;91fe   ; rota
	and b			;91ff   ; lo que pinta
	or (hl)			;9200   ; y el dibujo encima
	ld (hl),a			;9201   ; al bufer
	inc de			;9202   ; el siguiente byte del dibujo
	ld a,l			;9203   ; la fila de abajo
	add a,020h		;9204   ; 32 bytes: la fila de abajo
	ld l,a			;9206   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9207   ; lo que hay en el bufer
	and c			;9208   ; fila 8: lo de debajo con la mascara
	ld (hl),a			;9209   ; al bufer
	ld a,(de)			;920a   ; el byte del dibujo
	rlca			;920b   ; las dos mitades cambiadas (4 rlca)
	rlca			;920c   ; rota
	rlca			;920d   ; rota
	rlca			;920e   ; rota
	and b			;920f   ; lo que pinta
	or (hl)			;9210   ; y el dibujo encima
	ld (hl),a			;9211   ; al bufer
	ret			;9212
pinta_8:		; Pinta 8 filas de DE en el bufer HL: lo de HL se queda con la mascara C y se le suma el dibujo con B
	ex de,hl			;9213
	ld a,(hl)			;9214   ; borra lo que tapa
	and c			;9215   ; fila 1: lo de debajo con la mascara
	ld (hl),a			;9216   ; al bufer
	ld a,(de)			;9217   ; el byte del dibujo
	and b			;9218   ; lo que pinta
	or (hl)			;9219   ; y el dibujo encima
	ld (hl),a			;921a   ; al bufer
	inc de			;921b   ; el siguiente byte del dibujo
	ld a,l			;921c   ; fila siguiente
	add a,020h		;921d   ; 32 bytes: la fila de abajo
	ld l,a			;921f   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9220   ; lo que hay en el bufer
	and c			;9221   ; fila 2: lo de debajo con la mascara
	ld (hl),a			;9222   ; al bufer
	ld a,(de)			;9223   ; el byte del dibujo
	and b			;9224   ; lo que pinta
	or (hl)			;9225   ; y el dibujo encima
	ld (hl),a			;9226   ; al bufer
	inc de			;9227   ; el siguiente byte del dibujo
	ld a,l			;9228   ; la fila de abajo
	add a,020h		;9229   ; 32 bytes: la fila de abajo
	ld l,a			;922b   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;922c   ; lo que hay en el bufer
	and c			;922d   ; fila 3: lo de debajo con la mascara
	ld (hl),a			;922e   ; al bufer
	ld a,(de)			;922f   ; el byte del dibujo
	and b			;9230   ; lo que pinta
	or (hl)			;9231   ; y el dibujo encima
	ld (hl),a			;9232   ; al bufer
	inc de			;9233   ; el siguiente byte del dibujo
	ld a,l			;9234   ; la fila de abajo
	add a,020h		;9235   ; 32 bytes: la fila de abajo
	ld l,a			;9237   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9238   ; lo que hay en el bufer
	and c			;9239   ; fila 4: lo de debajo con la mascara
	ld (hl),a			;923a   ; al bufer
	ld a,(de)			;923b   ; el byte del dibujo
	and b			;923c   ; lo que pinta
	or (hl)			;923d   ; y el dibujo encima
	ld (hl),a			;923e   ; al bufer
	inc de			;923f   ; el siguiente byte del dibujo
	ld a,l			;9240   ; la fila de abajo
	add a,020h		;9241   ; 32 bytes: la fila de abajo
	ld l,a			;9243   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9244   ; lo que hay en el bufer
	and c			;9245   ; fila 5: lo de debajo con la mascara
	ld (hl),a			;9246   ; al bufer
	ld a,(de)			;9247   ; el byte del dibujo
	and b			;9248   ; lo que pinta
	or (hl)			;9249   ; y el dibujo encima
	ld (hl),a			;924a   ; al bufer
	inc de			;924b   ; el siguiente byte del dibujo
	ld a,l			;924c   ; la fila de abajo
	add a,020h		;924d   ; 32 bytes: la fila de abajo
	ld l,a			;924f   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9250   ; lo que hay en el bufer
	and c			;9251   ; fila 6: lo de debajo con la mascara
	ld (hl),a			;9252   ; al bufer
	ld a,(de)			;9253   ; el byte del dibujo
	and b			;9254   ; lo que pinta
	or (hl)			;9255   ; y el dibujo encima
	ld (hl),a			;9256   ; al bufer
	inc de			;9257   ; el siguiente byte del dibujo
	ld a,l			;9258   ; la fila de abajo
	add a,020h		;9259   ; 32 bytes: la fila de abajo
	ld l,a			;925b   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;925c   ; lo que hay en el bufer
	and c			;925d   ; fila 7: lo de debajo con la mascara
	ld (hl),a			;925e   ; al bufer
	ld a,(de)			;925f   ; el byte del dibujo
	and b			;9260   ; lo que pinta
	or (hl)			;9261   ; y el dibujo encima
	ld (hl),a			;9262   ; al bufer
	inc de			;9263   ; el siguiente byte del dibujo
	ld a,l			;9264   ; la fila de abajo
	add a,020h		;9265   ; 32 bytes: la fila de abajo
	ld l,a			;9267   ; la fila de abajo (32 bytes, sin cruzar pagina)
	ld a,(hl)			;9268   ; lo que hay en el bufer
	and c			;9269   ; fila 8: lo de debajo con la mascara
	ld (hl),a			;926a   ; al bufer
	ld a,(de)			;926b   ; el byte del dibujo
	and b			;926c   ; lo que pinta
	or (hl)			;926d   ; y el dibujo encima
	ld (hl),a			;926e   ; al bufer
	ret			;926f

; ----------------------------------------------------------------------
; ===== LA BIOS, LA VRAM Y LAS TECLAS =====
; ----------------------------------------------------------------------
llama_bios:		; Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la pagina 0 tiene el juego
	ex af,af'			;9270
	push af			;9271
	ex af,af'			;9272
	push iy		;9273
	ld iy,(0fcc0h)		;9275   ; IY alto = la ranura de la BIOS
	call 0001ch		;9279   ; CALSLT: el cargador lo deja en 0xC05B
	pop iy		;927c
	ex af,af'			;927e
	pop af			;927f
	ex af,af'			;9280
	ret			;9281
vuelca_zona:		; La zona de juego, del bufer de 0xB000 a los dibujos 0x0408 de la VRAM: 16 filas de 30 caracteres
	ld hl,0b000h		;9282
	ld de,00408h		;9285   ; desde el caracter 0x81 de cada tercio de la pantalla
	ld b,010h		;9288   ; 16 filas de caracteres de 8 pixeles
	ld c,020h		;928a   ; el bufer tiene 32 bytes por fila de pixeles
vuelca_fila:		; Una fila de 30 caracteres de la zona
	push bc			;928c
	push hl			;928d
	di			;928e
	ld a,e			;928f   ; la direccion de VRAM de la fila
	out (099h),a		;9290
	ld a,d			;9292
	and 03fh		;9293
	or 040h		;9295
	out (099h),a		;9297
	ex (sp),hl			;9299   ; tiempo para el VDP
	ex (sp),hl			;929a
	ld b,01eh		;929b   ; 30 columnas
vuelca_caracter:		; Los 8 bytes de un caracter de la zona de juego
	push bc			;929d
	push hl			;929e
	ld b,008h		;929f   ; sus 8 bytes, cada uno de una fila del bufer
L_92A1:
	ld a,(hl)			;92a1   ; un byte de cada fila del bufer: el caracter, de arriba abajo
	out (098h),a		;92a2
	ld a,l			;92a4
	add a,c			;92a5   ; 32 bytes mas alla
	ld l,a			;92a6
	djnz L_92A1		;92a7
	pop hl			;92a9   ; la siguiente columna del bufer
	pop bc			;92aa
	inc hl			;92ab
	djnz vuelca_caracter		;92ac
	ei			;92ae   ; la fila siguiente: 8 filas mas en el bufer y 256 bytes en la VRAM
	pop hl			;92af
	inc h			;92b0   ; bufer: 8 filas abajo; VRAM: 256 bytes adelante
	inc d			;92b1
	pop bc			;92b2
	djnz vuelca_fila		;92b3
	ret			;92b5
color_zona_inicial:		; La zona de juego en blanco sobre negro (la 0x9B83 de la parte 1): SIN LLAMAR
	ld a,0e0h		;92b6
	jr L_92BD		;92b8
color_zona:		; La zona de juego con el color de 0x95DE (dibujo y fondo)
	ld a,(095deh)		;92ba   ; 0x95DE el color de la zona de juego
L_92BD:
	ld hl,02408h		;92bd   ; la tabla de colores de la zona: 0x2408, 16 filas de 0xF0 bytes
	ld b,010h		;92c0
L_92C2:
	push bc			;92c2
	push hl			;92c3
	push af			;92c4
	ld bc,000f0h		;92c5
	ld ix,00056h		;92c8   ; FILVRM
	call llama_bios		;92cc   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	pop af			;92cf
	pop hl			;92d0
	inc h			;92d1
	pop bc			;92d2
	djnz L_92C2		;92d3
	ret			;92d5
escribe_psg:		; Escribe C en el registro A del PSG
	out (0a0h),a		;92d6   ; el registro
	push af			;92d8
	ld a,c			;92d9   ; el valor
	out (0a1h),a		;92da
	pop af			;92dc
	ret			;92dd
tecla:		; NZ si esta pulsada la tecla E (mascara) de la fila A del teclado
	ld ix,00141h		;92de   ; SNSMAT
	call llama_bios		;92e2   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	xor 0ffh		;92e5   ; pulsada = bit a 1
	and e			;92e7
	ret			;92e8
lee_mandos:		; 0x9FD6 = lo pulsado: bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 disparo, 5 ENTER, 6 STOP, 7 BS
	xor a			;92e9
	ld (09fd6h),a		;92ea   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ld b,003h		;92ed   ; los dos mandos y los cursores (GTSTCK 2, 1 y 0)
L_92EF:
	push bc			;92ef
	ld a,b			;92f0
	dec a			;92f1
	ld ix,000d5h		;92f2   ; IX = GTSTCK de la BIOS
	call llama_bios		;92f6   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	or a			;92f9
	call nz,direccion_a_bits		;92fa   ; la direccion, a bits
	pop bc			;92fd
	ld a,b			;92fe
	dec a			;92ff
	push bc			;9300
	ld ix,000d8h		;9301   ; y el boton (GTTRIG)
	call llama_bios		;9305   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	or a			;9308
	call nz,boton_pulsado		;9309   ; boton_pulsado: El boton del mando: bit 4 (disparo)
	pop bc			;930c
	djnz L_92EF		;930d
	ld hl,06ecah		;930f   ; las teclas de 0x6ECA: BS STOP ENTER espacio P O A Q
	call lee_teclas		;9312   ; lee_teclas: A = las teclas de la tabla HL (cuantas, y por cada una mascara y fila)
	ld bc,(09fd6h)		;9315   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	or c			;9319
	ld (09fd6h),a		;931a   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ld a,007h		;931d   ; TAB (fila 7, bit 3) hace lo mismo que ENTER
	ld e,008h		;931f
	call tecla		;9321   ; tecla: NZ si esta pulsada la tecla E (mascara) de la fila A del teclado
	ld a,(09fd6h)		;9324   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret z			;9327
	set 5,a		;9328
	ld (09fd6h),a		;932a   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret			;932d
lee_teclas:		; A = las teclas de la tabla HL (cuantas, y por cada una mascara y fila): la primera en el bit alto
	ld c,000h		;932e
	ld b,(hl)			;9330
L_9331:
	inc hl			;9331
	ld e,(hl)			;9332
	inc hl			;9333
	ld a,(hl)			;9334
	rlc c		;9335   ; un bit mas
	push bc			;9337
	push hl			;9338
	call tecla		;9339   ; tecla: NZ si esta pulsada la tecla E (mascara) de la fila A del teclado
	pop hl			;933c
	pop bc			;933d
	jr z,L_9342		;933e
	set 0,c		;9340   ; pulsada
L_9342:
	djnz L_9331		;9342
	ld a,c			;9344
	ret			;9345
direccion_a_bits:		; La direccion A de GTSTCK (1-8) a bits, con la tabla de 0x935E
	ld hl,l935dh		;9346
	ld b,a			;9349
L_934A:
	inc hl			;934a
	djnz L_934A		;934b
	ld a,(09fd6h)		;934d   ; se suma a lo pulsado
	or (hl)			;9350
	ld (09fd6h),a		;9351   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	ret			;9354
boton_pulsado:		; El boton del mando: bit 4 (disparo)
	ld a,(09fd6h)		;9355   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	set 4,a		;9358
	ld (09fd6h),a		;935a   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
L_935D:
	ret			;935d

; ----------------------------------------------------------------------
; DATOS bits_direccion: GTSTCK 1-8 a bits: arriba 1, arriba-der 9, der 8,
;   abajo-der 0x0A, abajo 2, abajo-izq 6, izq 4, arriba-izq 5
;   0x935e..0x9366  (8 bytes)
DATA_bits_direccion:
	defb 001h,009h,008h,00ah,002h,006h,004h,005h	; 935e  ........

; ======================================================================
; CODIGO 0x9366..0x95c2  (604 bytes)
; ======================================================================


truco_charly:		; Con C+H+A+R+L+Y pulsadas a la vez (tabla 0x72BA), morir no quita vidas: 0x9FDB = 0
	ld hl,072bah		;9366
	call lee_teclas		;9369   ; las seis teclas
	cp 03fh		;936c   ; las seis a la vez
	ret nz			;936e
	xor a			;936f
	ld (09fdbh),a		;9370   ; 0x9FDB vidas que quita una muerte (1; 0 con el truco CHARLY)
	ret			;9373
truco_egos:		; Con E+G+O+S pulsadas a la vez (tabla 0x72C7), 0x9FD8 = 0xFF: el choque con un enemigo no mata
	ld hl,072c7h		;9374
	call lee_teclas		;9377   ; lee_teclas: A = las teclas de la tabla HL (cuantas, y por cada una mascara y fila)
	cp 00fh		;937a   ; las cuatro a la vez
	ret nz			;937c
	ld a,0ffh		;937d   ; la misma marca que pone el choque (0x4CA2): ya tocado
	ld (09fd8h),a		;937f   ; 0x9FD8 jugador ya tocado (0xFF: el choque no mata; el truco EGOS)
	ret			;9382
nada_5:		; ret
	ret			;9383
colores_zona_sin_uso:		; Rellena con A 0x1C x 0x30 de la tabla de colores desde 0x2648: SIN LLAMAR
	ld hl,02648h		;9384
	ld b,01ch		;9387
	ld c,030h		;9389
	jp rellena_vram		;938b   ; rellena_vram: Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes)
rellena_vram:		; Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes) y C filas
	push bc			;938e
	srl b		;938f
L_9391:
	push bc			;9391
	push af			;9392
	push hl			;9393
	ld de,00008h		;9394
L_9397:
	call vram_1		;9397   ; un byte de cada caracter
	add hl,de			;939a
	djnz L_9397		;939b
	pop hl			;939d
	call siguiente_columna		;939e   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	pop af			;93a1
	pop bc			;93a2
	dec c			;93a3
	jr nz,L_9391		;93a4
	pop bc			;93a6
	ret			;93a7
rellena_bufer:		; Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
	srl b		;93a8
L_93AA:
	push bc			;93aa
	push af			;93ab
	push hl			;93ac
L_93AD:
	ld (hl),a			;93ad   ; la fila
	inc hl			;93ae
	djnz L_93AD		;93af
	pop hl			;93b1   ; fila siguiente
	call bajar_fila		;93b2   ; bajar_fila: HL + 32
	pop af			;93b5
	pop bc			;93b6
	dec c			;93b7
	jr nz,L_93AA		;93b8
	ret			;93ba
vram_1:		; Escribe A en la VRAM, en HL
	di			;93bb   ; la direccion de escritura
	push af			;93bc
	ld a,l			;93bd
	out (099h),a		;93be
	ld a,h			;93c0
	and 03fh		;93c1
	or 040h		;93c3
	out (099h),a		;93c5
	ex (sp),hl			;93c7   ; tiempo para el VDP
	ex (sp),hl			;93c8
	pop af			;93c9
	out (098h),a		;93ca   ; el dato
	ei			;93cc
	ret			;93cd
borra_bufer:		; La zona de juego entera (0xB000, 128 filas de 32 bytes) a cero
	ld hl,0b000h		;93ce
	xor a			;93d1
	ld c,080h		;93d2
	ld b,040h		;93d4
	jr rellena_bufer		;93d6
borra_barra:		; La barra del marcador (VRAM 0x1476, 20 caracteres) a cero
	ld hl,01476h		;93d8
	ld c,014h		;93db
	ld b,008h		;93dd
	xor a			;93df
	jp rellena_vram		;93e0   ; rellena_vram: Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes)
dibuja_barra:		; La barra: si el reloj corre (0x66A0), sus 20 caracteres desde DE; si no, la vacia
	call queda_tiempo		;93e3   ; queda_tiempo: NZ si queda tiempo en la barra
	jr z,barra_vacia		;93e6
	ld hl,01476h		;93e8
	ex de,hl			;93eb
	ld a,014h		;93ec
L_93EE:
	ex af,af'			;93ee   ; cada caracter de la barra
	push hl			;93ef
	push de			;93f0
	ld b,004h		;93f1
	ex de,hl			;93f3
L_93F4:
	ld a,(de)			;93f4   ; 4 bytes
	call vram_1		;93f5   ; vram_1: Escribe A en la VRAM, en HL
	ld a,008h		;93f8
	add a,l			;93fa
	ld l,a			;93fb
	inc de			;93fc
	djnz L_93F4		;93fd
	ex de,hl			;93ff
	pop hl			;9400
	call siguiente_columna		;9401   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	ex de,hl			;9404
	pop hl			;9405
	call bajar_fila		;9406   ; bajar_fila: HL + 32
	ex af,af'			;9409
	dec a			;940a
	jr nz,L_93EE		;940b
	ei			;940d
	ret			;940e
barra_vacia:		; Vacia la barra y sube 0x9FFC
	ld hl,01476h		;940f
	ld a,(09ffch)		;9412   ; 0x9FFC barras vacias
	inc a			;9415
	ld (09ffch),a		;9416   ; 0x9FFC barras vacias
	ld c,014h		;9419
	ld b,008h		;941b
	jp rellena_vram		;941d   ; rellena_vram: Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes)
bajar_fila:		; HL + 32
	ld a,020h		;9420   ; una fila del bufer: 32 bytes
	add a,l			;9422
	ld l,a			;9423
	ret nc			;9424
	inc h			;9425
	ret			;9426
siguiente_columna:		; La direccion de VRAM del caracter de la derecha (8 bytes mas, con la fila dentro)
	inc l			;9427   ; el siguiente byte del caracter
	ld a,l			;9428
	and 007h		;9429
	ret nz			;942b   ; al pasar de 8: el caracter de la derecha
	dec l			;942c
	ld a,l			;942d
	and 0f8h		;942e
	ld l,a			;9430
	inc h			;9431
	ret			;9432
pinta_barra:		; Pinta la barra: los segmentos gastados (20 - 0x9FF9) con 0x9F y los que quedan con 0x60
	ld hl,014b6h		;9433
	ld a,014h		;9436
	ld de,(09ff9h)		;9438   ; segmentos que quedan
	sub e			;943c
	ld c,a			;943d
	ld b,001h		;943e
	jr z,L_9447		;9440
	ld a,09fh		;9442   ; los gastados
	call quita_bits_vram		;9444   ; quita_bits_vram: AND A en un rectangulo de la VRAM: RDVRM, AND, escribe
L_9447:
	ld a,014h		;9447   ; los segmentos gastados
	sub c			;9449
	ret z			;944a
	ld c,a			;944b
	ld a,060h		;944c   ; con 0x60
	jp L_9451		;944e
L_9451:
	push ix		;9451
	push bc			;9453
L_9454:
	push bc			;9454
	push af			;9455
	push hl			;9456
	ld de,00008h		;9457
L_945A:
	ld c,a			;945a
	ld ix,0004ah		;945b   ; IX = RDVRM de la BIOS
	call llama_bios		;945f   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	or c			;9462
	call vram_1		;9463   ; vram_1: Escribe A en la VRAM, en HL
	add hl,de			;9466
	djnz L_945A		;9467
	pop hl			;9469
	call siguiente_columna		;946a   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	pop af			;946d
	pop bc			;946e
	dec c			;946f
	jr nz,L_9454		;9470
	pop bc			;9472
	pop ix		;9473
	ret			;9475
quita_bits_vram:		; AND A en un rectangulo de la VRAM: RDVRM, AND, escribe
	push ix		;9476
	push bc			;9478
L_9479:
	push bc			;9479
	push af			;947a
	push hl			;947b
	ld de,00008h		;947c
L_947F:
	ld c,a			;947f
	ld ix,0004ah		;9480   ; IX = RDVRM de la BIOS
	call llama_bios		;9484   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	and c			;9487
	call vram_1		;9488   ; vram_1: Escribe A en la VRAM, en HL
	add hl,de			;948b
	djnz L_947F		;948c
	pop hl			;948e
	call siguiente_columna		;948f   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	pop af			;9492
	pop bc			;9493
	dec c			;9494
	jr nz,L_9479		;9495
	pop bc			;9497
	pop ix		;9498
	ret			;949a
letrero_titulo:		; El letrero de la presentacion: el texto de 0x624B, en la fila de 0xBDFF
	ld hl,0bdffh		;949b
	ld de,0624bh		;949e
	jr pon_letrero		;94a1
letrero_final:		; La 0x9E04 de la parte 1: SIN LLAMAR
	ld hl,0b0ffh		;94a3
	ld c,018h		;94a6
	ld b,040h		;94a8
	xor a			;94aa
	call rellena_bufer		;94ab   ; rellena_bufer: Rellena con A un rectangulo del bufer HL: B/2 bytes de ancho y C filas
	ld hl,0b1ffh		;94ae
	ld de,06fech		;94b1
pon_letrero:		; Fija la fila (0xA009), el texto (0xA00D) y la posicion (0xA00B = 0)
	ld (0a009h),hl		;94b4   ; 0xA009 letrero: la fila en el bufer
	ld (0a00dh),de		;94b7   ; 0xA00D letrero: el texto
	ld hl,00000h		;94bb
	ld (0a00bh),hl		;94be   ; 0xA00B letrero: la posicion en el texto (medias letras)
	ret			;94c1
mueve_letrero:		; Corre el letrero 4 pixeles a la izquierda y mete por la derecha media letra
	ld b,008h		;94c2   ; 8 filas (se puede saltar desde 0x3B17, que pone 0x00 en 0x94C2)
	ld hl,(0a009h)		;94c4   ; 0xA009 letrero: la fila en el bufer
L_94C7:
	push bc			;94c7
	push hl			;94c8
	call medio_byte_izq		;94c9   ; cada fila, 4 pixeles a la izquierda (0x439F)
	pop hl			;94cc
	ld bc,00020h		;94cd
	add hl,bc			;94d0
	pop bc			;94d1
	djnz L_94C7		;94d2
	ld de,(0a00bh)		;94d4   ; la posicion en el texto, en medias letras
	srl d		;94d8
	rr e		;94da
	push af			;94dc
	ld ix,(0a00dh)		;94dd   ; 0xA00D letrero: el texto
	add ix,de		;94e1
	ld a,(ix+000h)		;94e3
	or a			;94e6
	jr nz,L_94F7		;94e7
	ld de,00000h		;94e9
	ld (0a00bh),de		;94ec   ; el 0 del final: vuelta al principio
	ld ix,(0a00dh)		;94f0   ; 0xA00D letrero: el texto
	ld a,(ix+000h)		;94f4
L_94F7:
	ld hl,076afh		;94f7   ; el espacio es la letra en blanco de 0x76AF
	cp 020h		;94fa
	jr z,L_9501		;94fc
	call letra		;94fe   ; letra: HL = el dibujo de 8 bytes de la letra A: cifras desde 0x8F6B (de '0'),
L_9501:
	pop af			;9501   ; el acarreo dice que mitad de la letra
	ld de,(0a009h)		;9502   ; 0xA009 letrero: la fila en el bufer
	call mete_media_letra		;9506   ; mete_media_letra: Mete en la columna derecha (DE) la mitad derecha de la letra HL (con N
	ld hl,(0a00bh)		;9509   ; 0xA00B letrero: la posicion en el texto (medias letras)
	inc hl			;950c
	ld (0a00bh),hl		;950d   ; 0xA00B letrero: la posicion en el texto (medias letras)
	ret			;9510
mete_media_letra:		; Mete en la columna derecha (DE) la mitad derecha de la letra HL (con NC) o la izquierda (con C)
	jr nc,mete_mitad_izq		;9511   ; Cy: la otra mitad
	ld b,008h		;9513
	ex de,hl			;9515
L_9516:
	push bc			;9516   ; la columna derecha conserva su mitad izquierda
	ld a,(hl)			;9517
	and 0f0h		;9518
	ld (hl),a			;951a
	ld a,(de)			;951b   ; y recibe la mitad derecha de la letra
	and 00fh		;951c
	or (hl)			;951e
	ld (hl),a			;951f
	inc de			;9520   ; fila siguiente
	ld bc,00020h		;9521
	add hl,bc			;9524
	pop bc			;9525
	djnz L_9516		;9526
	ret			;9528
mete_mitad_izq:		; La mitad izquierda de la letra en la columna de la derecha
	ld b,008h		;9529
	ex de,hl			;952b
L_952C:
	push bc			;952c   ; conserva su mitad izquierda
	ld a,(hl)			;952d
	and 0f0h		;952e
	ld (hl),a			;9530
	ld a,(de)			;9531   ; la mitad izquierda de la letra, a la derecha
	rra			;9532
	rra			;9533
	rra			;9534
	rra			;9535
	and 00fh		;9536
	or (hl)			;9538
	ld (hl),a			;9539
	inc de			;953a   ; fila siguiente
	ld bc,00020h		;953b
	add hl,bc			;953e
	pop bc			;953f
	djnz L_952C		;9540
	ret			;9542
desengancha:		; Devuelve a H.TIMI los 5 bytes guardados: SIN LLAMAR
	di			;9543
	ld hl,090adh		;9544
	ld de,0fd9fh		;9547   ; 0xFD9F H.TIMI
	ld bc,00005h		;954a
	ldir		;954d
	ret			;954f

; ----------------------------------------------------------------------
; ===== INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; El jp de 0x0038 viene aqui: guarda todo y llama a la KEYINT de la BIOS (que llama a H.TIMI)
	push ix		;9550   ; los registros normales
	push iy		;9552   ; se guardan todos los registros
	push hl			;9554   ; los registros normales
	push bc			;9555
	push de			;9556
	push af			;9557
	exx			;9558   ; y los alternativos
	push hl			;9559   ; los alternativos tambien
	push bc			;955a   ; los alternativos
	push de			;955b
	ex af,af'			;955c
	push af			;955d
	ld ix,00038h		;955e   ; KEYINT de la BIOS
	call llama_bios		;9562   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	pop af			;9565   ; todo de vuelta
	ex af,af'			;9566   ; todos de vuelta
	pop de			;9567   ; y vuelven en orden inverso
	pop bc			;9568
	pop hl			;9569
	exx			;956a
	pop af			;956b
	pop de			;956c
	pop bc			;956d
	pop hl			;956e
	pop iy		;956f
	pop ix		;9571
	ret			;9573   ; y vuelve al juego (la KEYINT de la BIOS ya ha dejado ei)
teclas_de_color:		; Las teclas 1-9 dan el color de la zona de juego (0x95C2); con el 0 pulsado, el del fondo
	ld ix,095cbh		;9574   ; 9 teclas
	ld b,(ix+000h)		;9578
	inc ix		;957b
tecla_de_color:		; Mira una tecla de la tabla
	push bc			;957d
	push ix		;957e
	ld e,(ix+000h)		;9580   ; la mascara
	ld a,(ix+001h)		;9583   ; la fila
	call tecla		;9586   ; pulsada?
	pop ix		;9589
	inc ix		;958b   ; la tecla siguiente (2 bytes)
	inc ix		;958d
	pop bc			;958f
	jr nz,elige_color		;9590
	djnz tecla_de_color		;9592   ; hasta las 9
	ret			;9594
elige_color:		; El color de la tecla pulsada
	dec b			;9595   ; la tecla pulsada, a su color
	ld c,b			;9596
	ld b,000h		;9597
	ld hl,095c2h		;9599
	add hl,bc			;959c
	ld a,(hl)			;959d
	push af			;959e
	ld e,001h		;959f   ; con el 0 pulsado cambia el fondo
	ld a,000h		;95a1
	call tecla		;95a3   ; el 0
	ld a,(095deh)		;95a6   ; el color actual
	jr nz,color_de_fondo		;95a9
	and 00fh		;95ab   ; se queda el fondo
	ld c,a			;95ad
	pop af			;95ae
pon_color:		; Guarda el color (0x95DE) y lo pinta
	or c			;95af   ; se une
	ld (095deh),a		;95b0   ; 0x95DE el color de la zona de juego
	jp color_zona		;95b3   ; color_zona: La zona de juego con el color de 0x95DE (dibujo y fondo)
color_de_fondo:		; El color va a la mitad baja (fondo)
	and 0f0h		;95b6   ; se queda el dibujo
	ld c,a			;95b8
	pop af			;95b9
	rra			;95ba   ; el color va al fondo
	rra			;95bb
	rra			;95bc
	rra			;95bd
	and 00fh		;95be
	jr pon_color		;95c0

; ----------------------------------------------------------------------
; DATOS colores_teclas: Los colores de las teclas 1-9
;   0x95c2..0x95cb  (9 bytes)
DATA_colores_teclas:
	defb 010h,030h,050h,070h,080h,090h,0b0h,0e0h,0f0h	; 95c2  .0Pp.....

; ----------------------------------------------------------------------
; DATOS teclas_color: 9 teclas: del 9 al 1 (mascara y fila del teclado)
;   0x95cb..0x95de  (19 bytes)
DATA_teclas_color:
	defb 009h,002h,001h,001h,001h,080h,000h,040h,000h,020h,000h,010h,000h,008h,000h,004h	; 95cb  .......@. ......
	defb 000h,002h,000h	; 95db

; ----------------------------------------------------------------------
; DATOS color_zona: El color de la zona de juego
;   0x95de..0x95df  (1 bytes)
DATA_color_zona:
	defb 0b0h	; 95de

; ======================================================================
; CODIGO 0x95df..0x960f  (48 bytes)
; ======================================================================


brujula_inicio:		; La ventana del marcador (VRAM 0x1476) vacia y la brujula de 0x8EA9
	ld hl,01476h		;95df
	ld c,014h		;95e2
	ld b,008h		;95e4
	xor a			;95e6
	call rellena_vram		;95e7   ; rellena_vram: Rellena con A un rectangulo de la VRAM en HL: B columnas (de 8 bytes)
	ld hl,08ea9h		;95ea
	ld de,01476h		;95ed
	ld a,0ffh		;95f0
	ld (04803h),a		;95f2   ; 0x4803 media columna impar (0xFF)
	call pinta_bloque_vram		;95f5   ; pinta_bloque_vram: Pinta en la VRAM DE un bloque HL (columnas, filas) de medios bytes (po
	xor a			;95f8
	ld (04803h),a		;95f9   ; 0x4803 media columna impar (0xFF)
	ret			;95fc
pinta_rosa:		; Pinta la rosa de los vientos HL en VRAM 0x157C
	push hl			;95fd
	ld de,0157ch		;95fe
	ld a,0ffh		;9601
	ld (04803h),a		;9603   ; 0x4803 media columna impar (0xFF)
	call pinta_bloque_vram		;9606   ; pinta_bloque_vram: Pinta en la VRAM DE un bloque HL (columnas, filas) de medios bytes (po
	xor a			;9609
	ld (04803h),a		;960a   ; 0x4803 media columna impar (0xFF)
	pop hl			;960d
	ret			;960e

; ----------------------------------------------------------------------
; DATOS rayas_brujula: Las 12 rayas de la brujula: direccion de VRAM y mascara
;   (3 bytes)
;   0x960f..0x9633  (36 bytes)
DATA_rayas_brujula:
	defw 01749h	; 960f
	defb 006h	; 9611
	defb 051h	; 9612
	defb 017h	; 9613
	defb 060h	; 9614
	defb 051h	; 9615
	defb 017h	; 9616
	defb 006h	; 9617
	defb 059h	; 9618
	defb 017h	; 9619
	defb 060h	; 961a
	defb 05dh	; 961b
	defb 016h	; 961c
	defb 060h	; 961d
	defb 059h	; 961e
	defb 016h	; 961f
	defb 060h	; 9620
	defb 05dh	; 9621
	defb 015h	; 9622
	defb 060h	; 9623
	defb 059h	; 9624
	defb 015h	; 9625
	defb 060h	; 9626
	defb 051h	; 9627
	defb 015h	; 9628
	defb 006h	; 9629
	defb 051h	; 962a
	defb 015h	; 962b
	defb 060h	; 962c
	defb 049h	; 962d
	defb 015h	; 962e
	defb 006h	; 962f
	defb 04dh	; 9630
	defb 015h	; 9631
	defb 006h	; 9632

; ======================================================================
; CODIGO 0x9633..0x9703  (208 bytes)
; ======================================================================


brujula_giro:		; Las rayas de la brujula segun el giro de la aeromoto (0x9FDC, 12 rayas de la tabla 0x960F)
	ld a,c			;9633   ; sin giro
	or a			;9634
	jr z,brujula_cero		;9635
	bit 7,c		;9637   ; hacia un lado o al otro
	jr nz,brujula_atras		;9639
	ld a,(0a2ech)		;963b   ; segun la dy de la aeromoto
	bit 7,a		;963e
	jr nz,brujula_menos		;9640
brujula_mas:		; Una raya mas
	ld c,007h		;9642   ; el color de la raya
	ld hl,09fdch		;9644   ; 0x9FDC: cuantas rayas
	ld a,(hl)			;9647
	cp 00ch		;9648   ; 12 como mucho
	ret z			;964a
	inc (hl)			;964b   ; una mas
	ld e,a			;964c   ; 3 bytes por raya en la tabla de 0x960F
	add a,a			;964d
	add a,e			;964e
	ld e,a			;964f
	ld d,000h		;9650
	ld iy,0960fh		;9652
	add iy,de		;9656
	ld a,c			;9658
	ld l,(iy+000h)		;9659   ; su sitio en la VRAM
	ld h,(iy+001h)		;965c
	ld a,(iy+002h)		;965f   ; y su mascara
	ld c,003h		;9662   ; 3 columnas, 1 fila
	ld b,001h		;9664
	jp L_9451		;9666   ; se pinta
brujula_atras:		; Hacia el otro lado
	ld a,(0a2ech)		;9669
	bit 7,a		;966c
	jr nz,brujula_mas		;966e
brujula_menos:		; Una raya menos
	ld c,077h		;9670   ; el color de borrar
	ld a,(09fdch)		;9672   ; una raya menos
	dec a			;9675
	bit 7,a		;9676   ; ya no quedan
	ret nz			;9678
	ld (09fdch),a		;9679
	ld e,a			;967c   ; 3 bytes por raya
	add a,a			;967d
	add a,e			;967e
	ld e,a			;967f
	ld d,000h		;9680
	ld iy,0960fh		;9682   ; la tabla de las rayas
	add iy,de		;9686
quita_raya:		; Borra la raya IY
	ld a,c			;9688
	ld l,(iy+000h)		;9689
	ld h,(iy+001h)		;968c
	ld a,(iy+002h)		;968f
	cpl			;9692
	ld c,003h		;9693
	ld b,001h		;9695
	jp quita_bits_vram		;9697   ; quita_bits_vram: AND A en un rectangulo de la VRAM: RDVRM, AND, escribe
brujula_cero:		; Las 12 rayas borradas
	ld b,00ch		;969a
	ld c,077h		;969c
	ld iy,0960fh		;969e
	xor a			;96a2
	ld (09fdch),a		;96a3
brujula_cero_una:		; Una raya
	push bc			;96a6
	call quita_raya		;96a7   ; quita_raya: Borra la raya IY
	inc iy		;96aa
	inc iy		;96ac
	inc iy		;96ae
	pop bc			;96b0
	djnz brujula_cero_una		;96b1
	ret			;96b3
pinta_bloque_vram:		; Pinta en la VRAM DE un bloque HL (columnas, filas) de medios bytes (por 0x4803)
	push ix		;96b4   ; columnas
	ld b,(hl)			;96b6
	inc hl			;96b7
	ld c,(hl)			;96b8   ; filas
	inc hl			;96b9
	ex de,hl			;96ba   ; DE = los datos, HL = la VRAM
pinta_bloque_col:		; Una columna del bloque
	push bc			;96bb
	push hl			;96bc
	call pinta_bloque_byte		;96bd   ; pinta_bloque_byte: Un byte: mitad baja o alta segun 0x4803
	pop hl			;96c0
	call siguiente_columna		;96c1   ; siguiente_columna: La direccion de VRAM del caracter de la derecha (8 bytes mas, con la f
	pop bc			;96c4
	dec c			;96c5
	jr nz,pinta_bloque_col		;96c6
	pop ix		;96c8
	ret			;96ca
pinta_bloque_byte:		; Un byte: mitad baja o alta segun 0x4803
	ld a,(04803h)		;96cb   ; 0x4803 media columna impar (0xFF)
	or a			;96ce
	jr nz,L_96E6		;96cf
L_96D1:
	ld ix,0004ah		;96d1   ; IX = RDVRM de la BIOS
	call llama_bios		;96d5   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	and 00fh		;96d8
	ld c,a			;96da
	ld a,(de)			;96db
	and 0f0h		;96dc
	or c			;96de
	call vram_1		;96df   ; vram_1: Escribe A en la VRAM, en HL
	inc de			;96e2
	djnz L_96E6		;96e3
	ret			;96e5
L_96E6:
	ld ix,0004ah		;96e6   ; IX = RDVRM de la BIOS
	call llama_bios		;96ea   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	and 0f0h		;96ed
	ld c,a			;96ef
	ld a,(de)			;96f0
	rlca			;96f1
	rlca			;96f2
	rlca			;96f3
	rlca			;96f4
	and 00fh		;96f5
	or c			;96f7
	call vram_1		;96f8   ; vram_1: Escribe A en la VRAM, en HL
	inc de			;96fb
	ld a,008h		;96fc
	add a,l			;96fe
	ld l,a			;96ff
	djnz L_96D1		;9700
	ret			;9702

; ----------------------------------------------------------------------
; DATOS mascaras_fundido: Las 8 mascaras del fundido a negro del final
;   0x9703..0x970b  (8 bytes)
DATA_mascaras_fundido:
	defb 001h,002h,004h,008h,010h,020h,040h,080h	; 9703  ..... @.

; ======================================================================
; CODIGO 0x970b..0x98b2  (423 bytes)
; ======================================================================


funde:		; Funde a negro la zona de juego en 8 pasos (mascaras de 0x9703)
	ld ix,09703h		;970b
	ld b,008h		;970f
funde_paso:		; Un paso del fundido
	push bc			;9711
	ld hl,00408h		;9712
	ld de,0b000h		;9715
	ld b,008h		;9718
funde_fila:		; Una fila
	push de			;971a
	push hl			;971b
	call funde_bloque		;971c   ; funde_bloque: 16 filas de 30 caracteres con la mascara
	pop hl			;971f
	pop de			;9720
	inc hl			;9721
	ld a,020h		;9722
	add a,e			;9724
	ld e,a			;9725
	djnz funde_fila		;9726
	inc ix		;9728
	pop bc			;972a
	djnz funde_paso		;972b
	call colores_final		;972d   ; colores_final: Los colores de la pantalla del final (0x62BE con 0x804F)
	ret			;9730
funde_bloque:		; 16 filas de 30 caracteres con la mascara
	push bc			;9731
	ld b,010h		;9732
L_9734:
	push bc			;9734
	push hl			;9735
	push de			;9736
	ld b,01eh		;9737
L_9739:
	push bc			;9739   ; un caracter de la fila
	ld a,(de)			;973a   ; lo del bufer que deja pasar la mascara
	and (ix+000h)		;973b
	ld c,a			;973e
	ld a,(ix+000h)		;973f   ; lo de la VRAM que conserva
	xor 0ffh		;9742
	ld b,a			;9744
	push ix		;9745
	ld ix,0004ah		;9747   ; IX = RDVRM de la BIOS
	call llama_bios		;974b   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	pop ix		;974e
	and b			;9750   ; lo de la VRAM con su mascara
	or c			;9751   ; y lo del bufer
	call vram_1		;9752   ; vram_1: Escribe A en la VRAM, en HL
	ld a,008h		;9755   ; el caracter de la derecha: 8 bytes mas
	add a,l			;9757
	ld l,a			;9758
	inc de			;9759   ; el siguiente byte del bufer
	pop bc			;975a
	djnz L_9739		;975b
	pop de			;975d
	pop hl			;975e
	inc d			;975f   ; la fila siguiente: 256 bytes de bufer y de VRAM
	inc h			;9760
	pop bc			;9761
	djnz L_9734		;9762
	pop bc			;9764
	ret			;9765
pinta_mapa_vram:		; Pinta en la VRAM un mapa de caracteres IX con los dibujos HL
	push bc			;9766
	push de			;9767
L_9768:
	push hl			;9768
	push de			;9769
	push bc			;976a
	ld b,d			;976b
	ld c,e			;976c
	ld a,(ix+000h)		;976d
	or a			;9770
	jr z,L_9776		;9771
	call caracter_vram		;9773   ; caracter_vram: Un caracter en la VRAM (dibujo y color)
L_9776:
	pop bc			;9776
	pop de			;9777
	pop hl			;9778
	inc ix		;9779   ; la siguiente del mapa
	inc e			;977b   ; dos medias columnas mas alla
	inc e			;977c
	djnz L_9768		;977d
	pop de			;977f
	pop bc			;9780
	ld a,d			;9781   ; la fila siguiente
	add a,008h		;9782
	ld d,a			;9784
	dec c			;9785   ; hasta acabar las filas
	jr nz,pinta_mapa_vram		;9786
	ret			;9788
caracter_vram:		; Un caracter en la VRAM (dibujo y color)
	push af			;9789
	push hl			;978a
	call direccion_vram		;978b   ; direccion_vram: La direccion de VRAM de la fila B (tabla 0x4463) y la columna C (media
	ld hl,02000h		;978e
	add hl,de			;9791
	ex de,hl			;9792
	pop bc			;9793
	pop af			;9794
	ld l,a			;9795
	ld h,000h		;9796
	add hl,hl			;9798
	add hl,hl			;9799
	add hl,hl			;979a
	add hl,bc			;979b
	jp vram_8		;979c   ; vram_8: Escribe 8 bytes de HL en la VRAM, en DE
colores_final:		; Los colores de la pantalla del final (0x62BE con 0x804F)
	ld b,01eh		;979f
	ld c,010h		;97a1
	ld d,010h		;97a3
	ld e,002h		;97a5
	ld ix,062beh		;97a7
	ld hl,0804fh		;97ab
	jp pinta_mapa_vram		;97ae   ; pinta_mapa_vram: Pinta en la VRAM un mapa de caracteres IX con los dibujos HL
copia_a_vram:		; Copia BC bytes de HL a la VRAM, en DE
	di			;97b1   ; la direccion de escritura
	ld a,e			;97b2
	out (099h),a		;97b3
	ld a,d			;97b5
	and 03fh		;97b6
	or 040h		;97b8
	out (099h),a		;97ba
	ex (sp),hl			;97bc   ; tiempo para el VDP
	ex (sp),hl			;97bd
copia_vram_byte:		; Copia un byte
	ld a,(hl)			;97be
	out (098h),a		;97bf   ; al VDP
	inc hl			;97c1
	dec bc			;97c2   ; uno menos
	ld a,b			;97c3
	or c			;97c4
	jr nz,copia_vram_byte		;97c5
	ei			;97c7   ; las interrupciones otra vez
	ret			;97c8
inicia_video:		; Engancha la interrupcion y pone SCREEN 2
	call engancha		;97c9   ; engancha: H.TIMI -> 0x9099 (guarda el que habia en 0x90AD) y la interrupcion de
	jp pantalla		;97cc   ; pantalla: Borde negro, sprites de 16x16, SCREEN 2, dibujos a cero y colores en b
engancha:		; H.TIMI -> 0x9099 (guarda el que habia en 0x90AD) y la interrupcion de 0x0038 -> 0x9550
	di			;97cf
	ld hl,0fd9fh		;97d0   ; lo que tenga H.TIMI se copia detras del gancho nuevo, para seguir llamandolo
	ld de,090adh		;97d3
	ld bc,00005h		;97d6
	ldir		;97d9
	ld a,0c3h		;97db
	ld hl,09099h		;97dd
	ld (0fd9fh),a		;97e0   ; 0xFD9F H.TIMI
	ld (0fda0h),hl		;97e3   ; 0xFDA0 H.TIMI
	ld hl,09550h		;97e6
	ld (00038h),a		;97e9
	ld (00039h),hl		;97ec
	ei			;97ef
	ret			;97f0
pantalla:		; Borde negro, sprites de 16x16, SCREEN 2, dibujos a cero y colores en blanco sobre negro
	ld a,001h		;97f1   ; BDRCLR = 1
	ld (0f3ebh),a		;97f3   ; 0xF3EB BDRCLR
	ld ix,00062h		;97f6   ; IX = CHGCLR de la BIOS
	call llama_bios		;97fa   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	ld a,(0f3e0h)		;97fd   ; sprites de 16x16 (RG1SAV bit 1)
	or 002h		;9800
	ld (0f3e0h),a		;9802   ; 0xF3E0 RG1SAV
	ld a,002h		;9805   ; CHGMOD 2
	ld ix,0005fh		;9807   ; IX = CHGMOD de la BIOS
	call llama_bios		;980b   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	ld hl,00000h		;980e
	ld bc,01800h		;9811
	ld a,000h		;9814
	ld ix,00056h		;9816   ; IX = FILVRM de la BIOS
	call llama_bios		;981a   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
	ld hl,02000h		;981d
	ld bc,01800h		;9820
	ld a,0e0h		;9823
	ld ix,00056h		;9825   ; IX = FILVRM de la BIOS
	jp llama_bios		;9829   ; llama_bios: Llama a la rutina IX de la BIOS (CALSLT con la ranura de EXPTBL): la p
dibuja_marco:		; El marco de la pantalla: el tercio de abajo (dibujos y colores de 0xA7C6/0xABC6) y el mapa de 0xB888
	di			;982c
	ld de,01400h		;982d   ; 0x400 bytes de dibujos del marcador
	ld hl,0a7c6h		;9830
	ld bc,00400h		;9833
	call copia_a_vram		;9836   ; copia_a_vram: Copia BC bytes de HL a la VRAM, en DE
	ld de,03400h		;9839   ; y sus colores
	ld hl,0abc6h		;983c
	ld bc,00400h		;983f
	call copia_a_vram		;9842   ; copia_a_vram: Copia BC bytes de HL a la VRAM, en DE
	ld hl,00000h		;9845
	ld ix,0b888h		;9848   ; el mapa del marco: 20 filas de 32 caracteres
	ld b,014h		;984c
marco_fila:		; Una fila de 32 caracteres del marco
	push bc			;984e
	ld b,020h		;984f
marco_caracter:		; Un caracter del marco
	push bc			;9851
	push hl			;9852
	ld a,(ix+000h)		;9853
	sub 030h		;9856   ; el caracter menos '0'
	jr c,marco_siguiente		;9858   ; por debajo de '0': nada
	call pon_caracter		;985a   ; pon_caracter: El caracter A del marco en la VRAM HL: sus 8 bytes de dibujo (0xAFC6)
marco_siguiente:		; El siguiente caracter: 8 bytes mas en la VRAM
	pop hl			;985d
	ld bc,00008h		;985e   ; la VRAM del caracter de la derecha
	add hl,bc			;9861
	inc ix		;9862   ; el siguiente del mapa
	pop bc			;9864
	djnz marco_caracter		;9865
	pop bc			;9867
	djnz marco_fila		;9868
	ei			;986a   ; con las interrupciones otra vez
	ret			;986b
pon_caracter:		; El caracter A del marco en la VRAM HL: sus 8 bytes de dibujo (0xAFC6) y de color (0xB426)
	ex de,hl			;986c   ; el caracter por 8
	ld l,a			;986d
	ld h,000h		;986e   ; + los dibujos del marco
	add hl,hl			;9870
	add hl,hl			;9871
	add hl,hl			;9872
	push hl			;9873
	ld bc,0afc6h		;9874
	add hl,bc			;9877
	push de			;9878   ; 8 bytes de dibujo
	ld bc,00008h		;9879
	call copia_a_vram		;987c   ; y la tabla de colores (0x2000 mas alla)
	pop de			;987f
	ld hl,02000h		;9880
	add hl,de			;9883   ; + los colores del marco
	ex de,hl			;9884
	pop hl			;9885
	ld bc,0b426h		;9886   ; 8 bytes de color
	add hl,bc			;9889
	ld bc,00008h		;988a
	call copia_a_vram		;988d   ; copia_a_vram: Copia BC bytes de HL a la VRAM, en DE
	ret			;9890
inicia:		; Variables a cero, interrupcion, pantalla, marco y zona de juego en blanco
	ld hl,0a2d5h		;9891   ; 0xA2D5 la marca de fin de las fichas (0xFF)
	ld de,09fd6h		;9894   ; 0x9FD6 teclas del cuadro (0 arriba, 1 abajo, 2 izq, 3 der, 4 disparo, 5 ENTER, 6 STOP, 7 BS)
	call a_cero		;9897   ; a_cero: Pone a cero de DE a HL
	call inicia_video		;989a   ; inicia_video: Engancha la interrupcion y pone SCREEN 2
	call dibuja_marco		;989d   ; dibuja_marco: El marco de la pantalla: el tercio de abajo (dibujos y colores de 0xA7
	call borra_bufer		;98a0   ; borra_bufer: La zona de juego entera (0xB000, 128 filas de 32 bytes) a cero
	ret			;98a3
a_cero:		; Pone a cero de DE a HL
	or a			;98a4   ; cuantos
	sbc hl,de		;98a5
	ld c,l			;98a7
	ld b,h			;98a8
	dec bc			;98a9   ; desde DE
	push de			;98aa
	pop hl			;98ab   ; el primero a cero
	ld (hl),000h		;98ac
	inc de			;98ae
	ldir		;98af
	ret			;98b1

; ----------------------------------------------------------------------
; DATOS relleno_aparcados: Relleno de 0xFF: la cola de la lista de aparcados,
;   que empieza en 0x97B1 encima del codigo de arranque (que solo se usa una
;   vez)
;   0x98b2..0x9991  (223 bytes)
DATA_relleno_aparcados:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 98b2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 98c2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 98d2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 98e2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 98f2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9902  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9912  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9922  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9932  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9942  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9952  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9962  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9972  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9982  ...............

; ----------------------------------------------------------------------
; DATOS ordenes_musica: Las 15 ordenes del interprete de musica (0x00, 0x02
;   ... 0x1C)
;   0x9991..0x99af  (30 bytes)
DATA_ordenes_musica:
	defw 09bfdh,09c07h,09c18h,09c5fh,09c85h,09c68h,09ca2h,09cadh	; 9991
	defw 09cc0h,09cd3h,09cf5h,09d1ah,09d34h,09d41h,09cdfh	; 99a1

; ----------------------------------------------------------------------
; DATOS env_vacia: La envolvente vacia (0x80)
;   0x99af..0x99b0  (1 bytes)
DATA_env_vacia:
	defb 080h	; 99af

; ======================================================================
; CODIGO 0x99b0..0x9d74  (964 bytes)
; ======================================================================


a_la_pila:		; Mete DE en la pila del canal IX
	ld l,(ix+013h)		;99b0   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;99b3   ; canal +0x14 la pila (alta)
	ld (hl),e			;99b6
	inc hl			;99b7
	ld (hl),d			;99b8
	inc hl			;99b9
	ld (ix+013h),l		;99ba   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;99bd   ; canal +0x14 la pila (alta)
	ret			;99c0
toca_musica:		; Toca una musica: los guiones HL, DE y BC en los canales 0, 1 y 2 (borra los tres y el ruido)
	di			;99c1   ; sin interrupciones mientras se preparan
	push hl			;99c2
	push de			;99c3
	push bc			;99c4
	ld hl,0a049h		;99c5   ; los tres canales a cero
	ld (hl),000h		;99c8   ; los tres canales y el ruido, 0x4C bytes desde 0xA049, a cero
	ld de,0a04ah		;99ca
	ld bc,0004bh		;99cd
	ldir		;99d0
	ld a,038h		;99d2   ; 0x38: los tres tonos encendidos y los ruidos apagados
	ld (0a095h),a		;99d4   ; 0xA095 el mezclador del PSG
	pop bc			;99d7
	pop de			;99d8
	pop hl			;99d9
	ld a,000h		;99da   ; canal 0: el guion HL
	call prepara_canal		;99dc   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	push de			;99df   ; canal 1: el guion DE
	pop hl			;99e0
	ld a,001h		;99e1
	call prepara_canal		;99e3   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	push bc			;99e6   ; canal 2: el guion BC
	pop hl			;99e7
	ld a,002h		;99e8
	call prepara_canal		;99ea   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	ei			;99ed
	ret			;99ee
efecto:		; Toca el guion HL en el primer canal libre
	xor a			;99ef
	call canal_libre		;99f0   ; canal_libre: Z si el canal A (0-2) esta libre (bit 7 a cero)
	jp z,prepara_canal		;99f3   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	inc a			;99f6
	call canal_libre		;99f7   ; canal_libre: Z si el canal A (0-2) esta libre (bit 7 a cero)
	jp z,prepara_canal		;99fa   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	inc a			;99fd
	call canal_libre		;99fe   ; canal_libre: Z si el canal A (0-2) esta libre (bit 7 a cero)
	jp z,prepara_canal		;9a01   ; prepara_canal: Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	ret			;9a04
canal_libre:		; Z si el canal A (0-2) esta libre (bit 7 a cero)
	ld c,a			;9a05
	or a			;9a06
	jr z,L_9A1A		;9a07
	dec a			;9a09
	jr z,L_9A13		;9a0a
	ld a,(0a07bh)		;9a0c   ; 0xA07B canal de musica 2 (PSG A)
	bit 7,a		;9a0f
	ld a,c			;9a11
	ret			;9a12
L_9A13:
	ld a,(0a062h)		;9a13   ; 0xA062 canal de musica 1 (PSG B)
	bit 7,a		;9a16
	ld a,c			;9a18
	ret			;9a19
L_9A1A:
	ld a,(0a049h)		;9a1a   ; 0xA049 canal de musica 0 (PSG C)
	bit 7,a		;9a1d
	ld a,c			;9a1f
	ret			;9a20
prepara_canal:		; Pone el guion HL en el canal A: envolventes vacias, pila, en marcha
	push ix		;9a21
	push de			;9a23
	or a			;9a24
	jr nz,L_9A30		;9a25
	ld ix,0a049h		;9a27   ; el canal 0 (0xA049) y su pila
	ld de,0a097h		;9a2b
	jr L_9A43		;9a2e
L_9A30:
	dec a			;9a30
	jr nz,L_9A3C		;9a31
	ld ix,0a062h		;9a33   ; 0xA062 canal de musica 1 (PSG B)
	ld de,0a0a1h		;9a37
	jr L_9A43		;9a3a
L_9A3C:
	ld ix,0a07bh		;9a3c   ; 0xA07B canal de musica 2 (PSG A)
	ld de,0a0abh		;9a40
L_9A43:
	ld (ix+011h),l		;9a43   ; el guion
	ld (ix+012h),h		;9a46   ; canal +0x12 el guion (alto)
	ld hl,099afh		;9a49   ; las envolventes, la vacia de 0x99AF
	ld (ix+005h),l		;9a4c   ; canal +0x05 envolvente de volumen: tabla
	ld (ix+006h),h		;9a4f   ; canal +0x06 envolvente de volumen: tabla
	ld (ix+00bh),l		;9a52   ; canal +0x0B envolvente de tono: tabla
	ld (ix+00ch),h		;9a55   ; canal +0x0C envolvente de tono: tabla
	ld (ix+013h),e		;9a58   ; canal +0x13 la pila (baja)
	ld (ix+017h),e		;9a5b   ; canal +0x17 el fondo de la pila (bajo)
	ld (ix+014h),d		;9a5e   ; la pila
	ld (ix+018h),d		;9a61   ; canal +0x18 el fondo de la pila (alto)
	xor a			;9a64
	set 7,a		;9a65   ; en marcha
	ld (ix+000h),a		;9a67   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	xor a			;9a6a
	ld (ix+003h),a		;9a6b   ; canal +0x03 duracion que queda (baja)
	ld (ix+004h),a		;9a6e   ; canal +0x04 duracion que queda (alta)
	pop de			;9a71
	pop ix		;9a72
	ret			;9a74
toca:		; Un cuadro de los tres canales y lo que dan, al PSG
	push ix		;9a75
	push iy		;9a77
	ld ix,0a049h		;9a79   ; 0xA049 canal de musica 0 (PSG C)
	ld a,001h		;9a7d
	call canal		;9a7f   ; canal: Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo l
	ld ix,0a062h		;9a82   ; 0xA062 canal de musica 1 (PSG B)
	ld a,002h		;9a86
	call canal		;9a88   ; canal: Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo l
	ld ix,0a07bh		;9a8b   ; 0xA07B canal de musica 2 (PSG A)
	ld a,003h		;9a8f
	call canal		;9a91   ; canal: Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo l
	call al_psg		;9a94   ; al_psg: Volumen y tono de cada canal al PSG (canal 0 -> C, 1 -> B, 2 -> A), el
	pop iy		;9a97
	pop ix		;9a99
	ret			;9a9b
al_psg:		; Volumen y tono de cada canal al PSG (canal 0 -> C, 1 -> B, 2 -> A), el mezclador y el ruido
	ld ix,0a049h		;9a9c   ; 0xA049 canal de musica 0 (PSG C)
	bit 6,(ix+000h)		;9aa0   ; callado: no se toca
	jr nz,L_9ABE		;9aa4   ; volumen (registro 10)
	ld a,00ah		;9aa6
	ld c,(ix+015h)		;9aa8   ; canal +0x15 el volumen
	call escribe_psg		;9aab   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,004h		;9aae   ; tono (registros 4 y 5)
	ld c,(ix+001h)		;9ab0   ; canal +0x01 periodo del tono (bajo)
	call escribe_psg		;9ab3   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,005h		;9ab6
	ld c,(ix+002h)		;9ab8   ; canal +0x02 periodo del tono (alto)
	call escribe_psg		;9abb   ; escribe_psg: Escribe C en el registro A del PSG
L_9ABE:
	ld ix,0a062h		;9abe   ; 0xA062 canal de musica 1 (PSG B)
	bit 6,(ix+000h)		;9ac2   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	jr nz,L_9AE0		;9ac6
	ld a,009h		;9ac8
	ld c,(ix+015h)		;9aca   ; canal +0x15 el volumen
	call escribe_psg		;9acd   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,002h		;9ad0
	ld c,(ix+001h)		;9ad2   ; canal +0x01 periodo del tono (bajo)
	call escribe_psg		;9ad5   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,003h		;9ad8
	ld c,(ix+002h)		;9ada   ; canal +0x02 periodo del tono (alto)
	call escribe_psg		;9add   ; escribe_psg: Escribe C en el registro A del PSG
L_9AE0:
	ld ix,0a07bh		;9ae0   ; 0xA07B canal de musica 2 (PSG A)
	bit 6,(ix+000h)		;9ae4   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	jr nz,L_9B02		;9ae8
	ld a,008h		;9aea
	ld c,(ix+015h)		;9aec   ; canal +0x15 el volumen
	call escribe_psg		;9aef   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,000h		;9af2
	ld c,(ix+001h)		;9af4   ; canal +0x01 periodo del tono (bajo)
	call escribe_psg		;9af7   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,001h		;9afa
	ld c,(ix+002h)		;9afc   ; canal +0x02 periodo del tono (alto)
	call escribe_psg		;9aff   ; escribe_psg: Escribe C en el registro A del PSG
L_9B02:
	ld a,(0a095h)		;9b02   ; el mezclador (registro 7)
	ld c,a			;9b05
	ld a,007h		;9b06
	call escribe_psg		;9b08   ; escribe_psg: Escribe C en el registro A del PSG
	ld a,(0a094h)		;9b0b   ; el ruido (registro 6), solo si ha cambiado (bit 7)
	bit 7,a		;9b0e
	ret z			;9b10
	res 7,a		;9b11
	ld (0a094h),a		;9b13   ; 0xA094 frecuencia del ruido (bit 7: ha cambiado)
	ld c,a			;9b16
	ld a,006h		;9b17
	call escribe_psg		;9b19   ; escribe_psg: Escribe C en el registro A del PSG
	ret			;9b1c
canal:		; Un cuadro del canal IX (A = 1-3): si suena, envolventes; si se acabo la nota, lee el guion
	bit 7,(ix+000h)		;9b1d   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	jr nz,L_9B28		;9b21   ; parado: se calla
	set 6,(ix+000h)		;9b23   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;9b27
L_9B28:
	ld (0a096h),a		;9b28   ; el canal que se esta tocando (para las ordenes de ruido)
	ld c,(ix+003h)		;9b2b   ; lo que queda de nota
	ld b,(ix+004h)		;9b2e   ; canal +0x04 duracion que queda (alta)
	ld a,c			;9b31
	or b			;9b32
	jr z,L_9B43		;9b33
	dec bc			;9b35
	ld (ix+003h),c		;9b36   ; canal +0x03 duracion que queda (baja)
	ld (ix+004h),b		;9b39   ; canal +0x04 duracion que queda (alta)
	call envolvente_volumen		;9b3c   ; envolvente_volumen: El volumen: cada (ix+0A)+1 cuadros suma al volumen el siguiente paso d
	call envolvente_tono		;9b3f   ; envolvente_tono: El tono: cada (ix+10)+1 cuadros suma al periodo el siguiente paso de s
	ret			;9b42
L_9B43:
	bit 0,(ix+000h)		;9b43   ; nota acabada: ordenes hasta la siguiente nota (bit 0)
	jr nz,L_9B4E		;9b47
	call orden		;9b49   ; orden: Lee la orden del guion y salta a ella (tabla de 0x9991)
	jr L_9B43		;9b4c
L_9B4E:
	res 0,(ix+000h)		;9b4e   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;9b52
envolvente_volumen:		; El volumen: cada (ix+0A)+1 cuadros suma al volumen el siguiente paso de su tabla
	bit 1,(ix+000h)		;9b53   ; acabada
	ret nz			;9b57
	ld a,(ix+009h)		;9b58   ; canal +0x09 envolvente de volumen: cuenta
	or a			;9b5b
	jr z,L_9B62		;9b5c
	dec (ix+009h)		;9b5e   ; canal +0x09 envolvente de volumen: cuenta
	ret			;9b61
L_9B62:
	ld a,(ix+00ah)		;9b62   ; canal +0x0A envolvente de volumen: velocidad
	ld (ix+009h),a		;9b65   ; canal +0x09 envolvente de volumen: cuenta
	ld l,(ix+007h)		;9b68   ; canal +0x07 envolvente de volumen: puntero
	ld h,(ix+008h)		;9b6b   ; canal +0x08 envolvente de volumen: puntero
	ld a,080h		;9b6e   ; 0x80 vuelve a empezar la tabla
	cp (hl)			;9b70
	jr nz,L_9B7D		;9b71
	ld l,(ix+005h)		;9b73   ; canal +0x05 envolvente de volumen: tabla
	ld h,(ix+006h)		;9b76   ; canal +0x06 envolvente de volumen: tabla
	cp (hl)			;9b79
	ret z			;9b7a
	jr L_9B87		;9b7b
L_9B7D:
	ld a,081h		;9b7d   ; 0x81 la acaba
	cp (hl)			;9b7f
	jr nz,L_9B87		;9b80
	set 1,(ix+000h)		;9b82   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;9b86
L_9B87:
	ld c,(hl)			;9b87   ; volumen + paso, de 0 a 15
	inc hl			;9b88
	ld (ix+007h),l		;9b89   ; canal +0x07 envolvente de volumen: puntero
	ld (ix+008h),h		;9b8c   ; canal +0x08 envolvente de volumen: puntero
	ld a,(ix+015h)		;9b8f   ; canal +0x15 el volumen
	add a,c			;9b92
	and 00fh		;9b93
	ld (ix+015h),a		;9b95   ; canal +0x15 el volumen
	ret			;9b98
envolvente_tono:		; El tono: cada (ix+10)+1 cuadros suma al periodo el siguiente paso de su tabla (con signo)
	bit 2,(ix+000h)		;9b99   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret nz			;9b9d
	ld a,(ix+00fh)		;9b9e   ; canal +0x0F envolvente de tono: cuenta
	or a			;9ba1
	jr z,L_9BA8		;9ba2
	dec (ix+00fh)		;9ba4   ; canal +0x0F envolvente de tono: cuenta
	ret			;9ba7
L_9BA8:
	ld a,(ix+010h)		;9ba8   ; canal +0x10 envolvente de tono: velocidad
	ld (ix+00fh),a		;9bab   ; canal +0x0F envolvente de tono: cuenta
	ld l,(ix+00dh)		;9bae   ; canal +0x0D envolvente de tono: puntero
	ld h,(ix+00eh)		;9bb1   ; canal +0x0E envolvente de tono: puntero
	ld a,080h		;9bb4
	cp (hl)			;9bb6
	jr nz,L_9BC3		;9bb7
	ld l,(ix+00bh)		;9bb9   ; canal +0x0B envolvente de tono: tabla
	ld h,(ix+00ch)		;9bbc   ; canal +0x0C envolvente de tono: tabla
	cp (hl)			;9bbf
	ret z			;9bc0
	jr L_9BCD		;9bc1
L_9BC3:
	ld a,081h		;9bc3   ; 0x81 la acaba
	cp (hl)			;9bc5
	jr nz,L_9BCD		;9bc6
	set 2,(ix+000h)		;9bc8   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ret			;9bcc
L_9BCD:
	ld c,(hl)			;9bcd   ; periodo + paso
	inc hl			;9bce
	ld (ix+00dh),l		;9bcf   ; canal +0x0D envolvente de tono: puntero
	ld (ix+00eh),h		;9bd2   ; canal +0x0E envolvente de tono: puntero
	ld l,(ix+001h)		;9bd5   ; canal +0x01 periodo del tono (bajo)
	ld h,(ix+002h)		;9bd8   ; canal +0x02 periodo del tono (alto)
	ld b,000h		;9bdb
	bit 7,c		;9bdd
	jr z,L_9BE2		;9bdf
	dec b			;9be1
L_9BE2:
	add hl,bc			;9be2
	ld (ix+001h),l		;9be3   ; canal +0x01 periodo del tono (bajo)
	ld (ix+002h),h		;9be6   ; canal +0x02 periodo del tono (alto)
	ret			;9be9
orden:		; Lee la orden del guion y salta a ella (tabla de 0x9991)
	ld l,(ix+011h)		;9bea   ; canal +0x11 el guion (bajo)
	ld h,(ix+012h)		;9bed   ; canal +0x12 el guion (alto)
	ld e,(hl)			;9bf0
	ld d,000h		;9bf1
	push hl			;9bf3
	ld hl,09991h		;9bf4
	add hl,de			;9bf7
	ld e,(hl)			;9bf8
	inc hl			;9bf9
	ld d,(hl)			;9bfa
	ex de,hl			;9bfb
	jp (hl)			;9bfc
o_fin:		; Orden 0x00: el canal se para
	pop hl			;9bfd
	ld (ix+000h),001h		;9bfe   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ld (ix+015h),000h		;9c02   ; canal +0x15 el volumen
	ret			;9c06
o_llama:		; Orden 0x02: llama al guion de la palabra que sigue (la vuelta a la pila)
	pop hl			;9c07
	inc hl			;9c08
	ld e,(hl)			;9c09
	inc hl			;9c0a
	ld d,(hl)			;9c0b
	inc hl			;9c0c
	ex de,hl			;9c0d
	ld (ix+011h),l		;9c0e   ; canal +0x11 el guion (bajo)
	ld (ix+012h),h		;9c11   ; canal +0x12 el guion (alto)
	call a_la_pila		;9c14   ; a_la_pila: Mete DE en la pila del canal IX
	ret			;9c17
o_nota:		; Orden 0x04: una nota (periodo y duracion): rearranca las dos envolventes y acaba las ordenes del cuadro
	pop hl			;9c18
	ld (ix+000h),081h		;9c19   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	inc hl			;9c1d
	ld e,(hl)			;9c1e   ; el periodo
	inc hl			;9c1f
	ld d,(hl)			;9c20
	ld (ix+001h),e		;9c21   ; canal +0x01 periodo del tono (bajo)
	ld (ix+002h),d		;9c24   ; canal +0x02 periodo del tono (alto)
	inc hl			;9c27
	ld e,(hl)			;9c28   ; la duracion
	inc hl			;9c29
	ld d,(hl)			;9c2a
	dec de			;9c2b
	ld (ix+003h),e		;9c2c   ; canal +0x03 duracion que queda (baja)
	ld (ix+004h),d		;9c2f   ; canal +0x04 duracion que queda (alta)
	ld a,(ix+016h)		;9c32   ; el volumen base
	ld (ix+015h),a		;9c35   ; canal +0x15 el volumen
	ld e,(ix+005h)		;9c38   ; las dos envolventes desde el principio
	ld d,(ix+006h)		;9c3b   ; canal +0x06 envolvente de volumen: tabla
	ld (ix+007h),e		;9c3e   ; canal +0x07 envolvente de volumen: puntero
	ld (ix+008h),d		;9c41   ; canal +0x08 envolvente de volumen: puntero
	ld a,(ix+00ah)		;9c44   ; canal +0x0A envolvente de volumen: velocidad
	ld (ix+009h),a		;9c47   ; canal +0x09 envolvente de volumen: cuenta
	ld e,(ix+00bh)		;9c4a   ; canal +0x0B envolvente de tono: tabla
	ld d,(ix+00ch)		;9c4d   ; canal +0x0C envolvente de tono: tabla
	ld (ix+00dh),e		;9c50   ; canal +0x0D envolvente de tono: puntero
	ld (ix+00eh),d		;9c53   ; canal +0x0E envolvente de tono: puntero
	ld a,(ix+010h)		;9c56   ; canal +0x10 envolvente de tono: velocidad
	ld (ix+00fh),a		;9c59   ; canal +0x0F envolvente de tono: cuenta
	jp sigue_guion		;9c5c   ; sigue_guion: Avanza el guion un byte
o_volumen:		; Orden 0x06: el volumen base
	pop hl			;9c5f
	inc hl			;9c60
	ld a,(hl)			;9c61
	ld (ix+016h),a		;9c62   ; canal +0x16 el volumen base
	jp sigue_guion		;9c65   ; sigue_guion: Avanza el guion un byte
o_ruido_fuera:		; Orden 0x0A: apaga el ruido del canal (bit 3, 4 o 5 del mezclador)
	ld hl,0a095h		;9c68   ; 0xA095 el mezclador del PSG
	ld a,(0a096h)		;9c6b   ; 0xA096 el canal que se esta tocando (1-3)
	cp 003h		;9c6e
	jr nz,L_9C77		;9c70
	set 3,(hl)		;9c72
	jp o_nada		;9c74   ; o_nada: Orden 0x16: nada
L_9C77:
	cp 002h		;9c77
	jr nz,L_9C80		;9c79
	set 4,(hl)		;9c7b
	jp o_nada		;9c7d   ; o_nada: Orden 0x16: nada
L_9C80:
	set 5,(hl)		;9c80
	jp o_nada		;9c82   ; o_nada: Orden 0x16: nada
o_ruido:		; Orden 0x08: enciende el ruido del canal
	ld hl,0a095h		;9c85   ; 0xA095 el mezclador del PSG
	ld a,(0a096h)		;9c88   ; 0xA096 el canal que se esta tocando (1-3)
	cp 003h		;9c8b
	jr nz,L_9C94		;9c8d
	res 3,(hl)		;9c8f
	jp o_nada		;9c91   ; o_nada: Orden 0x16: nada
L_9C94:
	cp 002h		;9c94
	jr nz,L_9C9D		;9c96
	res 4,(hl)		;9c98
	jp o_nada		;9c9a   ; o_nada: Orden 0x16: nada
L_9C9D:
	res 5,(hl)		;9c9d
	jp o_nada		;9c9f   ; o_nada: Orden 0x16: nada
o_frec_ruido:		; Orden 0x0C: la frecuencia del ruido
	pop hl			;9ca2
	inc hl			;9ca3
	ld a,(hl)			;9ca4
	or 080h		;9ca5
	ld (0a094h),a		;9ca7   ; 0xA094 frecuencia del ruido (bit 7: ha cambiado)
	jp sigue_guion		;9caa   ; sigue_guion: Avanza el guion un byte
o_env_volumen:		; Orden 0x0E: la envolvente de volumen (velocidad y tabla)
	pop hl			;9cad
	inc hl			;9cae
	ld a,(hl)			;9caf
	ld (ix+00ah),a		;9cb0   ; canal +0x0A envolvente de volumen: velocidad
	inc hl			;9cb3
	ld e,(hl)			;9cb4
	inc hl			;9cb5
	ld d,(hl)			;9cb6
	ld (ix+005h),e		;9cb7   ; canal +0x05 envolvente de volumen: tabla
	ld (ix+006h),d		;9cba   ; canal +0x06 envolvente de volumen: tabla
	jp sigue_guion		;9cbd   ; sigue_guion: Avanza el guion un byte
o_env_tono:		; Orden 0x10: la envolvente de tono (velocidad y tabla)
	pop hl			;9cc0
	inc hl			;9cc1
	ld a,(hl)			;9cc2
	ld (ix+010h),a		;9cc3   ; canal +0x10 envolvente de tono: velocidad
	inc hl			;9cc6
	ld e,(hl)			;9cc7
	inc hl			;9cc8
	ld d,(hl)			;9cc9
	ld (ix+00bh),e		;9cca   ; canal +0x0B envolvente de tono: tabla
	ld (ix+00ch),d		;9ccd   ; canal +0x0C envolvente de tono: tabla
	jp sigue_guion		;9cd0   ; sigue_guion: Avanza el guion un byte
o_salta:		; Orden 0x12: sigue en el guion de la palabra que sigue
	pop hl			;9cd3
	inc hl			;9cd4
	ld e,(hl)			;9cd5
	inc hl			;9cd6
	ld d,(hl)			;9cd7
	ld (ix+011h),e		;9cd8   ; canal +0x11 el guion (bajo)
	ld (ix+012h),d		;9cdb   ; canal +0x12 el guion (alto)
	ret			;9cde
o_fin_repite_2:		; Orden 0x1C: fin de la repeticion de 0x1A con vuelta
	call cuenta_de_pila		;9cdf   ; cuenta_de_pila: Saca la cuenta B de la pila del canal
	call de_la_pila		;9ce2   ; de_la_pila: Saca DE de la pila del canal
	dec b			;9ce5
	jr z,o_salta		;9ce6
	inc b			;9ce8
	call a_la_pila		;9ce9   ; a_la_pila: Mete DE en la pila del canal IX
	call cuenta_a_pila		;9cec   ; cuenta_a_pila: Mete la cuenta B en la pila del canal
	pop hl			;9cef
	inc hl			;9cf0
	inc hl			;9cf1
	jp sigue_guion		;9cf2   ; sigue_guion: Avanza el guion un byte
o_vuelve:		; Orden 0x14: vuelve del guion llamado; sin nada en la pila, el canal se para
	pop hl			;9cf5
	ld l,(ix+013h)		;9cf6   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;9cf9   ; canal +0x14 la pila (alta)
	ld e,(ix+017h)		;9cfc   ; canal +0x17 el fondo de la pila (bajo)
	ld d,(ix+018h)		;9cff   ; canal +0x18 el fondo de la pila (alto)
	or a			;9d02
	sbc hl,de		;9d03
	jr z,para_canal		;9d05
	call de_la_pila		;9d07   ; de_la_pila: Saca DE de la pila del canal
	ld (ix+011h),e		;9d0a   ; canal +0x11 el guion (bajo)
	ld (ix+012h),d		;9d0d   ; canal +0x12 el guion (alto)
	ret			;9d10
para_canal:		; El canal se para
	ld (ix+000h),001h		;9d11   ; canal +0x00 marcas (7 en marcha, 6 callado, 0 nota leida, 1/2 envolventes acabadas)
	ld (ix+015h),000h		;9d15   ; canal +0x15 el volumen
	ret			;9d19
o_nada:		; Orden 0x16: nada
	pop hl			;9d1a
sigue_guion:		; Avanza el guion un byte
	inc hl			;9d1b
	ld (ix+011h),l		;9d1c   ; canal +0x11 el guion (bajo)
	ld (ix+012h),h		;9d1f   ; canal +0x12 el guion (alto)
	ret			;9d22
de_la_pila:		; Saca DE de la pila del canal
	ld l,(ix+013h)		;9d23   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;9d26   ; canal +0x14 la pila (alta)
	dec hl			;9d29
	ld d,(hl)			;9d2a
	dec hl			;9d2b
	ld e,(hl)			;9d2c
	ld (ix+013h),l		;9d2d   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;9d30   ; canal +0x14 la pila (alta)
	ret			;9d33
o_repite:		; Orden 0x18: repite B veces lo que sigue (mete la direccion y la cuenta)
	pop hl			;9d34
	inc hl			;9d35
	ld b,(hl)			;9d36
	ex de,hl			;9d37
	call a_la_pila		;9d38   ; a_la_pila: Mete DE en la pila del canal IX
	call cuenta_a_pila		;9d3b   ; cuenta_a_pila: Mete la cuenta B en la pila del canal
	ex de,hl			;9d3e
	jr sigue_guion		;9d3f
o_fin_repite:		; Orden 0x1A: fin de la repeticion: otra vuelta mientras quede cuenta
	call cuenta_de_pila		;9d41   ; cuenta_de_pila: Saca la cuenta B de la pila del canal
	call de_la_pila		;9d44   ; de_la_pila: Saca DE de la pila del canal
	dec b			;9d47
	jr z,o_nada		;9d48
	pop hl			;9d4a
	ld l,e			;9d4b
	ld h,d			;9d4c
	push hl			;9d4d
	call a_la_pila		;9d4e   ; a_la_pila: Mete DE en la pila del canal IX
	call cuenta_a_pila		;9d51   ; cuenta_a_pila: Mete la cuenta B en la pila del canal
	jr o_nada		;9d54
cuenta_a_pila:		; Mete la cuenta B en la pila del canal
	ld l,(ix+013h)		;9d56   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;9d59   ; canal +0x14 la pila (alta)
	ld (hl),b			;9d5c
	inc hl			;9d5d
	ld (ix+013h),l		;9d5e   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;9d61   ; canal +0x14 la pila (alta)
	ret			;9d64
cuenta_de_pila:		; Saca la cuenta B de la pila del canal
	ld l,(ix+013h)		;9d65   ; canal +0x13 la pila (baja)
	ld h,(ix+014h)		;9d68   ; canal +0x14 la pila (alta)
	dec hl			;9d6b
	ld b,(hl)			;9d6c
	ld (ix+013h),l		;9d6d   ; canal +0x13 la pila (baja)
	ld (ix+014h),h		;9d70   ; canal +0x14 la pila (alta)
	ret			;9d73

; ----------------------------------------------------------------------
; DATOS guion_9d74: Guion de musica o efecto de 0x9D74 (ordenes del interprete
;   0x9BEA)
;   0x9d74..0x9d8e  (26 bytes)
DATA_guion_9d74:
	defb 00eh,001h,091h,09dh,006h,000h,00ch,000h,008h,004h,000h,000h,014h,000h,00eh,003h	; 9d74  ................
	defb 08fh,09dh,006h,00fh,004h,000h,000h,032h,000h,00ah	; 9d84  .......2..

; ----------------------------------------------------------------------
; DATOS guion_9d8e: Guion de musica o efecto de 0x9D8E (ordenes del interprete
;   0x9BEA)
;   0x9d8e..0x9d8f  (1 bytes)
DATA_guion_9d8e:
	defb 000h	; 9d8e

; ----------------------------------------------------------------------
; DATOS env_9d8f: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9d8f..0x9d91  (2 bytes)
DATA_env_9d8f:
	defb 0ffh,080h	; 9d8f

; ----------------------------------------------------------------------
; DATOS env_9d91: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9d91..0x9d93  (2 bytes)
DATA_env_9d91:
	defb 001h,080h	; 9d91

; ----------------------------------------------------------------------
; DATOS guion_9d93: Guion de musica o efecto de 0x9D8E (ordenes del interprete
;   0x9BEA)
;   0x9d93..0x9daa  (23 bytes)
DATA_guion_9d93:
	defb 006h,006h,00ch,01eh,00eh,001h,0a8h,09dh,008h,004h,000h,000h,00ah,000h,00ah,004h	; 9d93  ................
	defb 000h,000h,00ah,000h,000h,002h,080h	; 9da3

; ----------------------------------------------------------------------
; DATOS guion_9daa: Guion de musica o efecto de 0x9DAA (ordenes del interprete
;   0x9BEA)
;   0x9daa..0x9e00  (86 bytes)
DATA_guion_9daa:
	defb 006h,00fh,00eh,001h,0e5h,09eh,018h,003h,00ch,01eh,008h,004h,000h,000h,014h,000h	; 9daa  ................
	defb 00ch,001h,004h,000h,000h,01eh,000h,00ch,01eh,004h,000h,000h,00ah,000h,00ch,001h	; 9dba  ................
	defb 004h,000h,000h,014h,000h,01ah,00ch,01eh,004h,000h,000h,00ah,000h,004h,000h,000h	; 9dca  ................
	defb 00ah,000h,00ch,001h,004h,000h,000h,01eh,000h,00ch,01eh,004h,000h,000h,005h,000h	; 9dda  ................
	defb 004h,000h,000h,005h,000h,00ch,001h,004h,000h,000h,00ah,000h,00ch,01eh,004h,000h	; 9dea  ................
	defb 000h,00ah,000h,012h,0aah,09dh	; 9dfa

; ----------------------------------------------------------------------
; DATOS guion_9e00: Guion de musica o efecto de 0x9E00 (ordenes del interprete
;   0x9BEA)
;   0x9e00..0x9e59  (89 bytes)
DATA_guion_9e00:
	defb 006h,008h,00eh,001h,0eeh,09eh,004h,050h,000h,005h,000h,004h,059h,000h,005h,000h	; 9e00  .......P....Y...
	defb 004h,06ah,000h,005h,000h,004h,077h,000h,005h,000h,004h,08eh,000h,005h,000h,004h	; 9e10  .j....w.........
	defb 09fh,000h,005h,000h,004h,0b3h,000h,005h,000h,004h,0d5h,000h,005h,000h,004h,0efh	; 9e20  ................
	defb 000h,005h,000h,004h,01ch,001h,005h,000h,004h,03fh,001h,005h,000h,004h,066h,001h	; 9e30  .........?....f.
	defb 005h,000h,004h,0aah,001h,005h,000h,004h,0deh,001h,005h,000h,004h,038h,002h,005h	; 9e40  .............8..
	defb 000h,004h,07eh,002h,005h,000h,012h,000h,09eh	; 9e50  ..~......

; ----------------------------------------------------------------------
; DATOS guion_9e59: Guion de musica o efecto de 0x9E59 (ordenes del interprete
;   0x9BEA)
;   0x9e59..0x9ee5  (140 bytes)
DATA_guion_9e59:
	defb 006h,00dh,010h,001h,0e7h,09eh,018h,002h,004h,08eh,000h,050h,000h,004h,06ah,000h	; 9e59  ...........P..j.
	defb 050h,000h,004h,047h,000h,050h,000h,01ch,0a1h,09eh,004h,04bh,000h,050h,000h,004h	; 9e69  P..G.P.....K.P..
	defb 000h,000h,014h,000h,004h,05fh,000h,00ah,000h,004h,06ah,000h,00ah,000h,004h,05fh	; 9e79  ....._....j...._
	defb 000h,014h,000h,004h,059h,000h,00ah,000h,004h,086h,000h,05ah,000h,004h,08eh,000h	; 9e89  ....Y......Z....
	defb 028h,000h,004h,09fh,000h,028h,000h,01ah,004h,03ch,000h,050h,000h,004h,000h,000h	; 9e99  (....(...<.P....
	defb 014h,000h,004h,035h,000h,00ah,000h,004h,03ch,000h,00ah,000h,004h,043h,000h,00ah	; 9ea9  ...5....<....C..
	defb 000h,004h,03fh,000h,00ah,000h,004h,03ch,000h,00ah,000h,004h,059h,000h,01eh,000h	; 9eb9  ..?....<....Y...
	defb 004h,000h,000h,00ah,000h,004h,059h,000h,00ah,000h,004h,050h,000h,014h,000h,004h	; 9ec9  ......Y....P....
	defb 04bh,000h,00ah,000h,004h,071h,000h,05ah,000h,012h,059h,09eh	; 9ed9  K....q.Z..Y.

; ----------------------------------------------------------------------
; DATOS env_9ee5: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9ee5..0x9ee7  (2 bytes)
DATA_env_9ee5:
	defb 0f2h,081h	; 9ee5

; ----------------------------------------------------------------------
; DATOS env_9ee7: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9ee7..0x9eee  (7 bytes)
DATA_env_9ee7:
	defb 000h,000h,002h,0feh,002h,0feh,080h	; 9ee7

; ----------------------------------------------------------------------
; DATOS env_9eee: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9eee..0x9ef1  (3 bytes)
DATA_env_9eee:
	defb 003h,0fdh,080h	; 9eee

; ----------------------------------------------------------------------
; DATOS guion_9ef1: Guion de musica o efecto de 0x9EF1 (ordenes del interprete
;   0x9BEA)
;   0x9ef1..0x9f15  (36 bytes)
DATA_guion_9ef1:
	defb 006h,000h,00eh,005h,015h,09fh,010h,003h,017h,09fh,00ch,01eh,008h,004h,077h,000h	; 9ef1  ..............w.
	defb 064h,000h,00ah,004h,000h,000h,006h,000h,006h,00dh,00eh,003h,019h,09fh,004h,077h	; 9f01  d..............w
	defb 007h,01eh,000h,000h	; 9f11

; ----------------------------------------------------------------------
; DATOS env_9f15: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f15..0x9f17  (2 bytes)
DATA_env_9f15:
	defb 001h,080h	; 9f15

; ----------------------------------------------------------------------
; DATOS env_9f17: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f17..0x9f19  (2 bytes)
DATA_env_9f17:
	defb 0fbh,080h	; 9f17

; ----------------------------------------------------------------------
; DATOS env_9f19: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f19..0x9f23  (10 bytes)
DATA_env_9f19:
	defb 0fdh,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,081h	; 9f19  ..........

; ----------------------------------------------------------------------
; DATOS guion_9f23: Guion de musica o efecto de 0x9F23 (ordenes del interprete
;   0x9BEA)
;   0x9f23..0x9f37  (20 bytes)
DATA_guion_9f23:
	defb 006h,00fh,00ch,000h,00eh,001h,037h,09fh,010h,003h,039h,09fh,008h,004h,01eh,000h	; 9f23  ......7...9.....
	defb 014h,000h,00ah,000h	; 9f33

; ----------------------------------------------------------------------
; DATOS env_9f37: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f37..0x9f39  (2 bytes)
DATA_env_9f37:
	defb 0ffh,080h	; 9f37

; ----------------------------------------------------------------------
; DATOS env_9f39: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f39..0x9f3b  (2 bytes)
DATA_env_9f39:
	defb 001h,080h	; 9f39

; ----------------------------------------------------------------------
; DATOS guion_9f3b: Guion de musica o efecto de 0x9F3B (ordenes del interprete
;   0x9BEA)
;   0x9f3b..0x9f47  (12 bytes)
DATA_guion_9f3b:
	defb 010h,001h,047h,09fh,006h,00fh,004h,010h,000h,0f4h,001h,000h	; 9f3b  ..G.........

; ----------------------------------------------------------------------
; DATOS env_9f47: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f47..0x9f49  (2 bytes)
DATA_env_9f47:
	defb 001h,080h	; 9f47

; ----------------------------------------------------------------------
; DATOS env_9f49: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f49..0x9f53  (10 bytes)
DATA_env_9f49:
	defb 001h,002h,0feh,0feh,0feh,0feh,0feh,0feh,0fdh,081h	; 9f49  ..........

; ----------------------------------------------------------------------
; DATOS guion_9f53: Guion de musica o efecto de 0x9F53 (ordenes del interprete
;   0x9BEA)
;   0x9f53..0x9f63  (16 bytes)
DATA_guion_9f53:
	defb 006h,00ch,00eh,003h,049h,09fh,00ch,01eh,008h,004h,000h,000h,02dh,000h,00ah,000h	; 9f53  ....I.......-...

; ----------------------------------------------------------------------
; DATOS guion_9f63: Guion de musica o efecto de 0x9F63 (ordenes del interprete
;   0x9BEA)
;   0x9f63..0x9f78  (21 bytes)
DATA_guion_9f63:
	defb 006h,00fh,010h,001h,078h,09fh,004h,024h,000h,00ah,000h,010h,001h,07bh,09fh,004h	; 9f63  ....x..$.....{..
	defb 0efh,000h,00ah,000h,000h	; 9f73

; ----------------------------------------------------------------------
; DATOS env_9f78: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f78..0x9f7b  (3 bytes)
DATA_env_9f78:
	defb 0fah,018h,080h	; 9f78

; ----------------------------------------------------------------------
; DATOS env_9f7b: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f7b..0x9f7d  (2 bytes)
DATA_env_9f7b:
	defb 0d8h,080h	; 9f7b

; ----------------------------------------------------------------------
; DATOS guion_9f7d: Guion de musica o efecto de 0x9F7D (ordenes del interprete
;   0x9BEA)
;   0x9f7d..0x9f8d  (16 bytes)
DATA_guion_9f7d:
	defb 006h,000h,00eh,001h,08dh,09fh,010h,002h,090h,09fh,004h,010h,000h,014h,000h,000h	; 9f7d  ................

; ----------------------------------------------------------------------
; DATOS env_9f8d: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f8d..0x9f90  (3 bytes)
DATA_env_9f8d:
	defb 00fh,0f1h,080h	; 9f8d

; ----------------------------------------------------------------------
; DATOS env_9f90: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f90..0x9f93  (3 bytes)
DATA_env_9f90:
	defb 014h,0f0h,080h	; 9f90

; ----------------------------------------------------------------------
; DATOS guion_9f93: Guion de musica o efecto de 0x9F93 (ordenes del interprete
;   0x9BEA)
;   0x9f93..0x9f9f  (12 bytes)
DATA_guion_9f93:
	defb 006h,00fh,010h,001h,09fh,09fh,004h,014h,000h,005h,000h,000h	; 9f93  ............

; ----------------------------------------------------------------------
; DATOS env_9f9f: Envolvente: pasos con signo; 0x80 vuelve al principio, 0x81
;   acaba
;   0x9f9f..0x9fa1  (2 bytes)
DATA_env_9f9f:
	defb 0ffh,080h	; 9f9f

; ----------------------------------------------------------------------
; DATOS guion_9fa1: Guion de musica o efecto de 0x9F93 (ordenes del interprete
;   0x9BEA)
;   0x9fa1..0x9fd6  (53 bytes)
DATA_guion_9fa1:
	defb 006h,00fh,00ch,01eh,008h,004h,000h,000h,001h,000h,00ch,019h,004h,000h,000h,001h	; 9fa1  ................
	defb 000h,00ch,014h,004h,000h,000h,001h,000h,00ch,00fh,004h,000h,000h,001h,000h,00ch	; 9fb1  ................
	defb 00ah,004h,000h,000h,001h,000h,00ch,005h,004h,000h,000h,001h,000h,00ch,000h,004h	; 9fc1  ................
	defb 000h,000h,001h,000h,000h	; 9fd1

; ----------------------------------------------------------------------
; DATOS ram: Las variables y las fichas de objetos: en la cinta, relleno; el
;   juego lo borra al arrancar
;   0x9fd6..0xa7c6  (2032 bytes)
DATA_ram:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fd6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fe6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ff6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a006  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a016  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a026  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a036  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a046  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a056  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a066  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a076  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a086  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a096  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0b6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0c6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0d6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0e6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0f6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a106  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a116  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a126  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a136  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a146  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a156  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a166  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a176  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a186  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a196  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1b6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1c6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1d6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1e6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1f6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a206  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a216  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a226  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a236  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a246  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a256  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a266  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a276  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a286  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a296  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a2a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a2b6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a2c6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a2d6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a2e6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a2f6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a306  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a316  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a326  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a336  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a346  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a356  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a366  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a376  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a386  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a396  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a3a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a3b6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a3c6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a3d6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a3e6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a3f6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a406  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a416  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a426  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a436  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a446  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a456  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a466  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a476  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a486  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a496  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a4a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a4b6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a4c6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a4d6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a4e6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a4f6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a506  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a516  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a526  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a536  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a546  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a556  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a566  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a576  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a586  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a596  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a5a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a5b6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a5c6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a5d6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a5e6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a5f6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a606  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a616  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a626  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a636  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a646  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a656  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a666  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a676  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a686  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a696  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a6a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a6b6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a6c6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a6d6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a6e6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a6f6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a706  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a716  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a726  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a736  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a746  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a756  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a766  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a776  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a786  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a796  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7b6  ................

; ----------------------------------------------------------------------
; DATOS dibujos_marcador: Los dibujos del tercio de abajo de la pantalla (VRAM
;   0x1400)
;   0xa7c6..0xabc6  (1024 bytes)
DATA_dibujos_marcador:
	defb 002h,005h,008h,010h,003h,009h,03ch,090h	; a7c6  ......<.
	defb 0aah,055h,000h,0bbh,0aah,000h,000h,055h	; a7ce  .U.....U
	defb 0aah,055h,000h,0bbh,0aah,000h,000h,055h	; a7d6  .U.....U
	defb 0aah,055h,000h,0bbh,0aah,000h,000h,051h	; a7de  .U.....Q
	defb 0aah,055h,000h,0bch,0abh,003h,000h,054h	; a7e6  .U.....T
	defb 000h,000h,080h,040h,000h,0c0h,090h,038h	; a7ee  ...@...8
	defb 060h,0f0h,0c8h,084h,006h,002h,000h,000h	; a7f6  `.......
	defb 006h,00fh,013h,021h,060h,040h,000h,000h	; a7fe  ...!`@..
	defb 000h,001h,002h,005h,008h,003h,009h,01ch	; a806  ........
	defb 0aah,055h,000h,03bh,09ah,0c0h,000h,015h	; a80e  .U.;....
	defb 0aah,055h,000h,0bbh,0aah,000h,000h,07fh	; a816  .U......
	defb 0aah,055h,000h,0bch,0a9h,003h,000h,0f8h	; a81e  .U......
	defb 080h,040h,0a0h,010h,008h,0c0h,090h,03ch	; a826  .@.....<
	defb 0ffh,080h,09fh,0a7h,0b9h,0beh,0beh,0beh	; a82e  ........
	defb 0ffh,000h,0ffh,0ffh,0ffh,000h,000h,000h	; a836  ........
	defb 0ffh,000h,0ffh,0ffh,0ffh,000h,000h,000h	; a83e  ........
	defb 0ffh,000h,0ffh,0ffh,0ffh,000h,000h,000h	; a846  ........
	defb 0ffh,000h,0ffh,0ffh,0ffh,000h,000h,000h	; a84e  ........
	defb 0ffh,001h,0f9h,0e5h,09dh,07dh,07dh,07dh	; a856  .....}}}
	defb 000h,000h,001h,002h,004h,008h,002h,00eh	; a85e  ........
	defb 055h,0aah,040h,00dh,02dh,0e0h,080h,00ah	; a866  U.@.-...
	defb 050h,0a0h,001h,003h,007h,00eh,00eh,00ch	; a86e  P.......
	defb 060h,0f0h,0f8h,09ch,00eh,067h,094h,091h	; a876  `....g..
	defb 0aah,055h,000h,03bh,02ah,000h,000h,0ffh	; a87e  .U.;*...
	defb 0aah,055h,000h,0bbh,0aah,000h,018h,0d3h	; a886  .U......
	defb 0aah,055h,000h,0bbh,000h,000h,000h,0ffh	; a88e  .U......
	defb 0aah,055h,000h,0bbh,000h,000h,000h,0ffh	; a896  .U......
	defb 0aah,055h,000h,0bdh,000h,000h,000h,0ffh	; a89e  .U......
	defb 0aah,055h,000h,0ddh,000h,000h,000h,0ffh	; a8a6  .U......
	defb 0aah,055h,000h,0ddh,000h,000h,000h,0ffh	; a8ae  .U......
	defb 0aah,055h,000h,0dch,069h,003h,000h,0c0h	; a8b6  .U..i...
	defb 080h,040h,0a0h,050h,008h,0c0h,090h,03ch	; a8be  .@.P...<
	defb 0c2h,0c5h,00ah,0c5h,08bh,0c5h,00bh,0c7h	; a8c6  ........
	defb 0afh,07fh,0ffh,0ffh,0ffh,0c7h,093h,0cch	; a8ce  ........
	defb 0ffh,0d7h,0ebh,0d7h,0efh,0f7h,0ffh,007h	; a8d6  ........
	defb 0e4h,0f2h,0f3h,0e7h,0e3h,071h,039h,0d3h	; a8de  .....q9.
	defb 0ffh,07fh,03fh,08fh,0a7h,072h,0a6h,0cch	; a8e6  ..?..r..
	defb 000h,000h,0c0h,003h,00bh,019h,03ch,068h	; a8ee  ......<h
	defb 007h,03eh,0feh,0b8h,0c0h,000h,000h,000h	; a8f6  .>......
	defb 0e0h,0fch,07fh,01dh,003h,000h,000h,000h	; a8fe  ........
	defb 000h,001h,002h,0c0h,0d0h,0c8h,03ch,016h	; a906  ......<.
	defb 080h,010h,080h,010h,080h,010h,000h,010h	; a90e  ........
	defb 000h,000h,000h,000h,0d5h,0eah,0fdh,0feh	; a916  ........
	defb 008h,009h,008h,009h,008h,009h,008h,009h	; a91e  ........
	defb 000h,04ch,084h,04ch,080h,04ch,084h,04ch	; a926  .L.L.L.L
	defb 0beh,0beh,0beh,0beh,0beh,0beh,0beh,09eh	; a92e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a936  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a93e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a946  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a94e  ........
	defb 07dh,07dh,07dh,07dh,07dh,07dh,07dh,079h	; a956  }}}}}}}y
	defb 024h,030h,031h,002h,031h,022h,000h,02dh	; a95e  $01.1".-
	defb 015h,0aah,05fh,0a7h,06bh,0adh,00eh,0bfh	; a966  .._.k...
	defb 00eh,00ch,00eh,00ch,00eh,00ch,00eh,000h	; a96e  ........
	defb 095h,091h,095h,091h,095h,091h,095h,091h	; a976  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a97e  ........
	defb 04bh,053h,04bh,053h,04bh,053h,04bh,053h	; a986  KSKSKSKS
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a98e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a996  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a99e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9a6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9ae  ........
	defb 0c5h,0cah,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh	; a9b6  ........
	defb 009h,083h,051h,0a3h,050h,0a3h,0d1h,0a3h	; a9be  ..Q.P...
	defb 08bh,0c7h,00bh,0c7h,08ah,0c5h,00ah,0c5h	; a9c6  ........
	defb 0f7h,0e0h,088h,036h,05ch,038h,093h,0c6h	; a9ce  ...6\8..
	defb 0d7h,007h,080h,07fh,0f1h,01fh,020h,05fh	; a9d6  ...... _
	defb 087h,03fh,07eh,05bh,02ch,090h,003h,0cfh	; a9de  .?~[,...
	defb 0dch,018h,0b8h,038h,078h,0f8h,0f8h,0f8h	; a9e6  ...8x...
	defb 070h,0e0h,0e0h,0a0h,088h,0e4h,0e2h,071h	; a9ee  p......q
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9f6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9fe  ........
	defb 00eh,007h,007h,003h,011h,027h,047h,08eh	; aa06  .....'G.
	defb 00fh,017h,00bh,017h,00bh,015h,00ah,015h	; aa0e  ........
	defb 0fdh,0feh,0ffh,0feh,0ffh,0feh,0ffh,07fh	; aa16  ........
	defb 008h,009h,008h,009h,008h,009h,008h,009h	; aa1e  ........
	defb 080h,04ch,084h,04ch,080h,04ch,084h,04ch	; aa26  .L.L.L.L
	defb 0beh,09eh,0aeh,09eh,0aeh,094h,0aah,094h	; aa2e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa36  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa3e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa46  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa4e  ........
	defb 07dh,079h,075h,079h,075h,029h,055h,029h	; aa56  }yuyu)U)
	defb 05bh,000h,000h,000h,021h,032h,001h,032h	; aa5e  [...!2.2
	defb 06fh,00eh,00ch,008h,060h,0f1h,073h,0bfh	; aa66  o...`.s.
	defb 00eh,00ch,00eh,00ch,00eh,00ch,00eh,00ch	; aa6e  ........
	defb 095h,091h,094h,093h,097h,093h,097h,093h	; aa76  ........
	defb 000h,0ffh,000h,02ah,014h,02eh,016h,02eh	; aa7e  ...*....
	defb 04bh,0d3h,000h,038h,07dh,06dh,06dh,06dh	; aa86  K..8}mmm
	defb 000h,0ffh,000h,0e3h,0f7h,0b6h,0f7h,0e6h	; aa8e  ........
	defb 000h,0ffh,000h,08eh,0dfh,01bh,09fh,01eh	; aa96  ........
	defb 000h,0ffh,000h,038h,07ch,06ch,07ch,07ch	; aa9e  ...8|l||
	defb 000h,0ffh,000h,00ch,012h,010h,009h,005h	; aaa6  ........
	defb 000h,0ffh,000h,063h,094h,094h,017h,028h	; aaae  ...c...(
	defb 0cfh,0cfh,003h,0f9h,043h,04fh,04fh,09fh	; aab6  ....COO.
	defb 0d0h,0e3h,0d1h,0e3h,0d0h,0e3h,0d1h,0a3h	; aabe  ........
	defb 08ah,0c5h,0a2h,071h,020h,01ch,001h,003h	; aac6  ...q ...
	defb 0f0h,07eh,0abh,055h,000h,000h,0bbh,0aah	; aace  .~.U....
	defb 0abh,000h,000h,055h,000h,000h,0bbh,0aah	; aad6  ...U....
	defb 01fh,03fh,0ffh,055h,000h,000h,0bbh,0aah	; aade  .?.U....
	defb 0fch,0fch,0f8h,050h,003h,006h,0b8h,0a8h	; aae6  ...P....
	defb 068h,03ch,01bh,009h,003h,000h,000h,000h	; aaee  h<......
	defb 0c0h,038h,007h,0c0h,0f8h,0feh,01eh,000h	; aaf6  .8......
	defb 003h,01ch,0e0h,003h,01dh,0ffh,078h,000h	; aafe  ......x.
	defb 016h,03ch,0d8h,0c0h,0c0h,000h,000h,000h	; ab06  .<......
	defb 000h,010h,000h,010h,0cah,060h,01dh,015h	; ab0e  .....`..
	defb 000h,000h,000h,000h,0aah,000h,0ddh,055h	; ab16  .......U
	defb 008h,009h,008h,009h,0f8h,000h,0ddh,055h	; ab1e  .......U
	defb 080h,04ch,084h,010h,030h,000h,0c0h,080h	; ab26  .L..0...
	defb 028h,094h,028h,090h,020h,085h,000h,0aah	; ab2e  (.(. ...
	defb 000h,000h,000h,000h,000h,055h,000h,0aah	; ab36  .....U..
	defb 000h,000h,000h,000h,000h,055h,000h,0aah	; ab3e  .....U..
	defb 000h,000h,000h,000h,000h,055h,000h,055h	; ab46  .....U.U
	defb 000h,000h,000h,000h,000h,055h,000h,055h	; ab4e  .....U.U
	defb 014h,029h,014h,009h,004h,051h,000h,055h	; ab56  .)...Q.U
	defb 021h,030h,038h,010h,006h,007h,000h,001h	; ab5e  !08.....
	defb 05fh,0afh,055h,02ah,000h,000h,0ddh,0d5h	; ab66  _.U*....
	defb 00eh,00ch,00eh,005h,003h,001h,0d0h,058h	; ab6e  .......X
	defb 097h,093h,067h,00ah,0fch,068h,000h,001h	; ab76  ..g..h..
	defb 016h,02bh,015h,02ah,000h,000h,0ddh,055h	; ab7e  .+.*...U
	defb 07dh,038h,082h,0c7h,000h,000h,0ddh,055h	; ab86  }8.....U
	defb 087h,083h,028h,0d6h,000h,000h,0ddh,055h	; ab8e  ..(....U
	defb 0dbh,08ah,020h,075h,000h,000h,0ddh,055h	; ab96  .. u...U
	defb 06ch,028h,083h,0c7h,000h,000h,0ddh,055h	; ab9e  l(.....U
	defb 025h,018h,002h,007h,000h,000h,0ddh,055h	; aba6  %......U
	defb 028h,0c8h,002h,0a6h,000h,000h,0ddh,055h	; abae  (......U
	defb 09fh,09eh,035h,02ah,000h,000h,0ddh,055h	; abb6  ..5*...U
	defb 0d0h,0a3h,047h,082h,018h,018h,0c0h,060h	; abbe  ..G....`

; ----------------------------------------------------------------------
; DATOS colores_marcador: Los colores del marcador (VRAM 0x3400)
;   0xabc6..0xafc6  (1024 bytes)
DATA_colores_marcador:
	defb 040h,040h,040h,040h,050h,050h,050h,050h	; abc6  @@@@PPPP
	defb 040h,040h,050h,070h,050h,050h,050h,050h	; abce  @@PpPPPP
	defb 040h,040h,050h,070h,050h,050h,050h,050h	; abd6  @@PpPPPP
	defb 040h,040h,050h,070h,050h,050h,050h,050h	; abde  @@PpPPPP
	defb 040h,040h,050h,070h,050h,050h,050h,050h	; abe6  @@PpPPPP
	defb 050h,050h,040h,040h,050h,050h,050h,050h	; abee  PP@@PPPP
	defb 0f0h,0e0h,0b0h,0a0h,0a0h,0a0h,0f0h,0f0h	; abf6  ........
	defb 0f0h,0e0h,0b0h,0a0h,0a0h,0a0h,0f0h,0f0h	; abfe  ........
	defb 050h,040h,040h,040h,040h,050h,050h,050h	; ac06  P@@@@PPP
	defb 040h,040h,050h,070h,050h,050h,050h,050h	; ac0e  @@PpPPPP
	defb 040h,040h,050h,070h,050h,050h,050h,050h	; ac16  @@PpPPPP
	defb 040h,040h,050h,070h,050h,050h,050h,050h	; ac1e  @@PpPPPP
	defb 040h,040h,040h,040h,040h,070h,050h,050h	; ac26  @@@@@pPP
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ac2e  p.......
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ac36  p.......
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ac3e  p.......
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ac46  p.......
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ac4e  p.......
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ac56  p.......
	defb 020h,020h,0c0h,0c0h,0c0h,0c0h,020h,020h	; ac5e    ....  
	defb 0c0h,0c0h,0c0h,030h,020h,020h,020h,020h	; ac66  ...0    
	defb 0c0h,0c0h,090h,090h,080h,080h,080h,080h	; ac6e  ........
	defb 0a0h,0a0h,090h,090h,080h,080h,080h,080h	; ac76  ........
	defb 0c0h,0c0h,020h,030h,020h,020h,020h,020h	; ac7e  .. 0    
	defb 0c0h,0c0h,020h,030h,020h,020h,020h,020h	; ac86  .. 0    
	defb 0c0h,0c0h,020h,030h,020h,020h,020h,0a0h	; ac8e  .. 0   .
	defb 0c0h,0c0h,0f0h,030h,0f0h,0f0h,0f0h,0a0h	; ac96  ...0....
	defb 0c0h,0c0h,0f0h,030h,0f0h,0f0h,0f0h,0a0h	; ac9e  ...0....
	defb 0c0h,0c0h,0f0h,030h,0f0h,0f0h,0f0h,0a0h	; aca6  ...0....
	defb 0c0h,0c0h,0f0h,030h,0f0h,0f0h,0f0h,0a0h	; acae  ...0....
	defb 0c0h,0c0h,0f0h,030h,020h,020h,0f0h,0a0h	; acb6  ...0  ..
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,030h,020h,020h	; acbe  .....0  
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; acc6  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; acce  PPPPPPPP
	defb 050h,057h,057h,057h,057h,057h,050h,050h	; acd6  PWWWWWPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; acde  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ace6  PPPPPPPP
	defb 0f0h,0f0h,050h,090h,090h,080h,080h,060h	; acee  ..P....`
	defb 0a0h,090h,090h,080h,080h,080h,080h,080h	; acf6  ........
	defb 0a0h,090h,090h,080h,080h,080h,080h,080h	; acfe  ........
	defb 0f0h,050h,050h,090h,090h,080h,080h,080h	; ad06  .PP.....
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ad0e  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ad16  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ad1e  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ad26  PPPPPPPP
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ad2e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad36  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad3e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad46  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad4e  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ad56  ........
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; ad5e          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; ad66          
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; ad6e  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; ad76  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad7e  ........
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; ad86          
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad8e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad96  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ad9e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ada6  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; adae  ........
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; adb6          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; adbe          
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; adc6  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; adce  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; add6  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; adde  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ade6  PPPPPPPP
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; adee  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; adf6  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; adfe  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; ae06  ........
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ae0e  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ae16  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ae1e  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; ae26  PPPPPPPP
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ae2e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ae36  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ae3e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ae46  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; ae4e  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ae56  ........
	defb 0c0h,020h,020h,020h,020h,020h,020h,020h	; ae5e  .       
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; ae66          
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; ae6e  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; ae76  ........
	defb 0f0h,0c0h,0f0h,020h,020h,020h,020h,020h	; ae7e  ...     
	defb 020h,020h,0f0h,0a0h,090h,090h,080h,080h	; ae86    ......
	defb 0f0h,020h,0f0h,0a0h,090h,090h,080h,080h	; ae8e  . ......
	defb 0f0h,020h,0f0h,0a0h,090h,090h,080h,080h	; ae96  . ......
	defb 0f0h,020h,0f0h,0a0h,090h,090h,080h,080h	; ae9e  . ......
	defb 0f0h,020h,0f0h,0a0h,090h,090h,080h,080h	; aea6  . ......
	defb 0f0h,020h,0f0h,0a0h,090h,090h,080h,080h	; aeae  . ......
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; aeb6          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; aebe          
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; aec6  PPPPPPpP
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; aece  PPPPPPpP
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; aed6  PPPPPPpP
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; aede  PPPPPPpP
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; aee6  PPPPPPpP
	defb 080h,060h,060h,060h,060h,080h,080h,080h	; aeee  .````...
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; aef6  ````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; aefe  ````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; af06  ````````
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; af0e  PPPPPPpP
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; af16  PPPPPPpP
	defb 050h,050h,050h,050h,050h,050h,070h,050h	; af1e  PPPPPPpP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; af26  PPPPPPPP
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af2e  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af36  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af3e  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af46  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af4e  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; af56  ........
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; af5e          
	defb 020h,020h,020h,020h,020h,020h,030h,020h	; af66        0 
	defb 060h,060h,060h,060h,060h,060h,030h,020h	; af6e  ``````0 
	defb 060h,060h,060h,060h,060h,060h,030h,020h	; af76  ``````0 
	defb 020h,020h,020h,020h,020h,020h,030h,020h	; af7e        0 
	defb 060h,0d0h,020h,020h,0f0h,0f0h,030h,030h	; af86  `.  ..00
	defb 060h,0d0h,020h,020h,0f0h,0f0h,030h,020h	; af8e  `.  ..0 
	defb 060h,0d0h,020h,020h,0f0h,0f0h,030h,020h	; af96  `.  ..0 
	defb 060h,0d0h,020h,020h,0f0h,0f0h,030h,020h	; af9e  `.  ..0 
	defb 060h,0d0h,020h,020h,0f0h,0f0h,030h,020h	; afa6  `.  ..0 
	defb 060h,0d0h,020h,020h,0f0h,0f0h,030h,020h	; afae  `.  ..0 
	defb 020h,020h,020h,020h,020h,020h,030h,020h	; afb6        0 
	defb 020h,020h,020h,020h,020h,020h,030h,020h	; afbe        0 

; ----------------------------------------------------------------------
; DATOS dibujos_marco: Los dibujos de los caracteres del marco (desde '0', 8
;   bytes)
;   0xafc6..0xb426  (1120 bytes)
DATA_dibujos_marco:
	defb 000h,000h,000h,001h,006h,00bh,00ch,023h	; afc6  .......#
	defb 000h,000h,000h,063h,0d8h,0f4h,07fh,0bfh	; afce  ...c....
	defb 010h,028h,0d4h,003h,01ch,0e6h,0fah,0fch	; afd6  .(......
	defb 001h,002h,00dh,032h,0c7h,03fh,0ffh,0f8h	; afde  ...2.?..
	defb 001h,086h,059h,067h,09fh,0f0h,00fh,0f7h	; afe6  ..Yg....
	defb 008h,094h,06ah,01bh,0fch,01fh,0e3h,0dch	; afee  ..j.....
	defb 000h,000h,004h,09ah,065h,09ch,0ffh,0ffh	; aff6  ....e...
	defb 000h,000h,000h,000h,020h,0d2h,02dh,0f0h	; affe  .... .-.
	defb 000h,000h,000h,000h,000h,000h,091h,06eh	; b006  .......n
	defb 000h,000h,000h,000h,000h,005h,03ah,0c1h	; b00e  ......:.
	defb 000h,000h,001h,014h,0abh,047h,01fh,0fah	; b016  .....G..
	defb 000h,020h,01fh,0ffh,0feh,0ebh,055h,0b9h	; b01e  . ....U.
	defb 000h,000h,0c0h,0fch,0bfh,05fh,0bfh,09fh	; b026  ....._..
	defb 000h,000h,007h,03ah,01dh,0c0h,0a0h,0d0h	; b02e  ...:....
	defb 000h,02dh,076h,0b6h,0a4h,000h,000h,000h	; b036  .-v.....
	defb 09bh,0cdh,0cdh,080h,000h,000h,000h,000h	; b03e  ........
	defb 070h,0b6h,026h,00dh,000h,000h,000h,000h	; b046  p.&.....
	defb 000h,080h,0c0h,030h,06ch,003h,006h,001h	; b04e  ...0l...
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h	; b056  ........
	defb 000h,000h,000h,000h,000h,000h,000h,002h	; b05e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,003h	; b066  ........
	defb 000h,000h,000h,000h,001h,03bh,0fbh,0f7h	; b06e  .....;..
	defb 000h,001h,038h,0feh,0ffh,0e0h,09fh,07eh	; b076  ..8....~
	defb 0cdh,097h,0afh,017h,02bh,095h,04bh,08dh	; b07e  ....+.K.
	defb 0efh,0ffh,0ffh,07dh,0eeh,0dfh,0fbh,01fh	; b086  ...}....
	defb 0f9h,0fch,0ffh,0ffh,0fdh,0fbh,07fh,0beh	; b08e  ........
	defb 0f7h,070h,005h,0bbh,09bh,0ach,01bh,0c7h	; b096  .p......
	defb 0dfh,02bh,085h,0e0h,0f8h,07eh,08fh,0f3h	; b09e  .+...~..
	defb 0fbh,0ffh,0ffh,05fh,0aah,056h,020h,087h	; b0a6  ..._.V .
	defb 037h,0fdh,0efh,057h,0aah,005h,0f0h,0f9h	; b0ae  7..W....
	defb 0ffh,0ffh,0fdh,07dh,0abh,056h,00bh,0c0h	; b0b6  ...}.V..
	defb 091h,0ffh,0feh,06dh,06ah,0d3h,034h,043h	; b0be  ...mj.4C
	defb 03fh,0feh,0d5h,0a8h,007h,03bh,0dfh,07fh	; b0c6  ?....;..
	defb 0edh,0d0h,00fh,0f5h,05fh,0ffh,0ffh,0bfh	; b0ce  ...._...
	defb 003h,0ffh,055h,0ffh,0ffh,0ffh,0ffh,0ffh	; b0d6  ..U.....
	defb 0bfh,07fh,0ffh,0ffh,0ffh,0ffh,0fdh,0eah	; b0de  ........
	defb 0f0h,0e8h,0d2h,0e9h,0b2h,051h,0a2h,0c5h	; b0e6  .....Q..
	defb 000h,000h,0a8h,055h,0aah,057h,0bfh,07fh	; b0ee  ...U.W..
	defb 000h,000h,000h,060h,0ach,0f7h,0ffh,0ffh	; b0f6  ...`....
	defb 000h,000h,000h,000h,000h,080h,070h,0efh	; b0fe  ......p.
	defb 020h,070h,008h,038h,004h,00eh,001h,003h	; b106   p.8....
	defb 000h,000h,000h,000h,000h,00fh,017h,00fh	; b10e  ........
	defb 000h,000h,000h,000h,000h,078h,0f7h,0ffh	; b116  .....x..
	defb 000h,000h,000h,000h,000h,001h,080h,078h	; b11e  .......x
	defb 01bh,031h,020h,080h,0c0h,081h,081h,001h	; b126  .1 .....
	defb 000h,000h,040h,0c0h,040h,000h,080h,080h	; b12e  ..@.@...
	defb 000h,000h,000h,000h,000h,000h,003h,007h	; b136  ........
	defb 000h,000h,000h,000h,000h,078h,032h,087h	; b13e  .....x2.
	defb 000h,000h,000h,000h,000h,000h,001h,001h	; b146  ........
	defb 00fh,01fh,01fh,00fh,06fh,0dfh,0bfh,0feh	; b14e  ....o...
	defb 0f7h,0efh,0eeh,0efh,0f5h,0fah,0fdh,058h	; b156  .......X
	defb 0f0h,00fh,0feh,0ffh,0fch,0bbh,06fh,0d5h	; b15e  ......o.
	defb 016h,030h,0b9h,017h,04fh,085h,0d3h,061h	; b166  .0..O..a
	defb 067h,073h,069h,064h,0bbh,047h,09dh,0f0h	; b16e  gsid.G..
	defb 0bch,0f2h,07fh,0ffh,0ffh,0ffh,075h,0d9h	; b176  ......u.
	defb 0a3h,049h,087h,0cch,0e0h,0e3h,0e7h,0e2h	; b17e  .I......
	defb 0ffh,04fh,0fbh,01fh,0cfh,0a6h,0ddh,0b6h	; b186  .O......
	defb 0dfh,0dfh,0ffh,09fh,06eh,093h,06fh,01bh	; b18e  ....n.o.
	defb 0f9h,0fch,0ffh,0ffh,05fh,0e8h,0feh,0afh	; b196  ...._...
	defb 0f8h,0beh,0ffh,0feh,0fdh,0f6h,069h,0b0h	; b19e  ......i.
	defb 031h,0f8h,030h,08fh,07eh,0e9h,0bfh,057h	; b1a6  1.0.~..W
	defb 0fdh,000h,0ffh,0f7h,049h,0bfh,07eh,0cbh	; b1ae  ....I.~.
	defb 055h,02ah,080h,0feh,07fh,092h,0edh,0ffh	; b1b6  U*......
	defb 07dh,0aah,055h,000h,0f8h,0efh,013h,06ch	; b1be  }.U....l
	defb 055h,0a8h,002h,000h,07eh,08fh,0f0h,0ffh	; b1c6  U...~...
	defb 00bh,057h,0abh,055h,00ah,0e0h,0feh,077h	; b1ce  .W.U...w
	defb 0feh,0f5h,0eah,050h,0a2h,04dh,017h,0cbh	; b1d6  ...P.M..
	defb 0afh,055h,082h,039h,0cch,0e4h,0f2h,0f4h	; b1de  .U.9....
	defb 0feh,0ffh,0ffh,05fh,0aah,005h,0a0h,015h	; b1e6  ..._....
	defb 0c0h,0f7h,0ffh,0fah,0ach,041h,01ah,0a1h	; b1ee  .....A..
	defb 0f0h,078h,0fch,0aah,062h,048h,013h,0f8h	; b1f6  .x..bH..
	defb 007h,001h,0e0h,0c0h,010h,018h,002h,006h	; b1fe  ........
	defb 0ffh,0ffh,0ffh,07fh,0fdh,072h,0bch,057h	; b206  .....r.W
	defb 0fch,094h,0eah,0f7h,0d7h,0afh,01eh,055h	; b20e  .......U
	defb 000h,001h,007h,080h,0f0h,0e4h,0aeh,042h	; b216  .......B
	defb 080h,000h,006h,003h,02ch,0deh,07fh,0bfh	; b21e  ....,...
	defb 000h,000h,000h,080h,0c0h,040h,02ah,041h	; b226  .....@*A
	defb 000h,010h,018h,030h,000h,030h,001h,05ah	; b22e  ...0.0.Z
	defb 001h,000h,000h,000h,000h,010h,0a1h,01fh	; b236  ........
	defb 000h,000h,0c0h,040h,000h,008h,030h,080h	; b23e  ...@..0.
	defb 002h,009h,012h,02bh,009h,05ch,03eh,0ddh	; b246  ...+.\>.
	defb 0f3h,0ffh,0deh,0bdh,0eah,050h,000h,000h	; b24e  .....P..
	defb 0f4h,0e8h,0b0h,040h,000h,000h,000h,000h	; b256  ...@....
	defb 02ah,000h,000h,000h,000h,000h,000h,000h	; b25e  *.......
	defb 083h,035h,073h,015h,002h,001h,000h,000h	; b266  .5s.....
	defb 0a4h,045h,090h,040h,0a0h,0d8h,07fh,007h	; b26e  .E.@....
	defb 037h,00bh,045h,003h,020h,0f0h,0e0h,080h	; b276  7.E. ...
	defb 0c5h,0cah,080h,000h,000h,000h,000h,000h	; b27e  ........
	defb 058h,0a0h,000h,000h,000h,000h,000h,000h	; b286  X.......
	defb 005h,000h,000h,000h,000h,000h,000h,000h	; b28e  ........
	defb 055h,0abh,000h,001h,002h,001h,000h,000h	; b296  U.......
	defb 0c7h,01fh,03fh,07fh,0dfh,0afh,055h,00ah	; b29e  ..?...U.
	defb 00ah,0e0h,0e4h,09fh,07fh,0ffh,055h,0a0h	; b2a6  ......U.
	defb 0ffh,06ah,015h,0c0h,0ffh,0aah,040h,000h	; b2ae  .j....@.
	defb 0dbh,0ach,041h,01fh,0d5h,0a0h,000h,000h	; b2b6  ..A.....
	defb 083h,032h,0f9h,0f3h,055h,006h,00ch,008h	; b2be  .2..U...
	defb 07fh,075h,0d8h,0a3h,0cdh,080h,000h,000h	; b2c6  .u......
	defb 0fah,06ch,01bh,0c7h,073h,002h,001h,000h	; b2ce  .l..s...
	defb 0e5h,053h,039h,02ah,019h,094h,08ch,084h	; b2d6  .S9*....
	defb 0f7h,0e2h,0cch,0ffh,0afh,055h,002h,000h	; b2de  .....U..
	defb 0e0h,0bfh,015h,0e0h,0ffh,07dh,0aah,015h	; b2e6  .....}..
	defb 01fh,0f6h,061h,01dh,0deh,0edh,0d6h,060h	; b2ee  ..a....`
	defb 066h,01ch,0f8h,0f3h,0d8h,060h,000h,000h	; b2f6  f....`..
	defb 010h,060h,0c0h,000h,000h,000h,000h,000h	; b2fe  .`......
	defb 02ah,015h,0c0h,03ch,01bh,003h,000h,000h	; b306  *..<....
	defb 0a8h,002h,006h,010h,0b8h,020h,000h,000h	; b30e  ..... ..
	defb 000h,004h,00eh,004h,001h,003h,001h,000h	; b316  ........
	defb 05fh,0beh,0dch,06fh,01ah,005h,030h,06eh	; b31e  _..o..0n
	defb 07eh,02bh,0c1h,0feh,0ffh,057h,02ah,001h	; b326  ~+...W*.
	defb 001h,0ffh,056h,001h,0fdh,0deh,0adh,056h	; b32e  ..V....V
	defb 0f6h,061h,01fh,0dfh,0edh,0d6h,060h,000h	; b336  .a....`.
	defb 001h,006h,08ch,030h,080h,008h,018h,010h	; b33e  ...0....
	defb 000h,018h,018h,008h,020h,030h,020h,000h	; b346  .... 0 .
	defb 010h,070h,020h,000h,060h,060h,040h,000h	; b34e  .p .``@.
	defb 020h,030h,000h,018h,018h,010h,000h,004h	; b356   0......
	defb 00ch,008h,002h,006h,004h,001h,003h,030h	; b35e  .......0
	defb 069h,0cdh,000h,086h,0c6h,002h,048h,00ch	; b366  i.....H.
	defb 004h,000h,00ch,00ch,004h,010h,018h,008h	; b36e  ........
	defb 000h,018h,018h,008h,000h,030h,030h,020h	; b376  .....00 
	defb 000h,030h,030h,010h,040h,060h,060h,024h	; b37e  .00.@``$
	defb 021h,083h,0c1h,0c4h,086h,034h,038h,000h	; b386  !....48.
	defb 020h,018h,010h,004h,00ch,008h,002h,006h	; b38e   .......
	defb 003h,000h,003h,006h,002h,000h,004h,00ch	; b396  ........
	defb 004h,030h,060h,080h,000h,040h,0c0h,080h	; b39e  .0`..@..
	defb 020h,060h,040h,000h,060h,060h,020h,010h	; b3a6   `@.`` .
	defb 030h,018h,018h,010h,004h,00ch,008h,002h	; b3ae  0.......
	defb 006h,006h,004h,008h,00ch,004h,010h,018h	; b3b6  ........
	defb 008h,020h,030h,030h,010h,040h,060h,060h	; b3be  . 00.@``
	defb 020h,080h,040h,0c0h,080h,000h,040h,040h	; b3c6   .@...@@
	defb 000h,040h,020h,000h,020h,020h,000h,010h	; b3ce  .@ .  ..
	defb 010h,010h,000h,008h,008h,000h,06ah,0b7h	; b3d6  ......j.
	defb 0f7h,0bfh,07fh,05eh,02eh,01ah,007h,000h	; b3de  ...^....
	defb 07bh,0bbh,077h,0ffh,06fh,0efh,07fh,0dfh	; b3e6  {.w.o...
	defb 05fh,0feh,05eh,0feh,0aeh,06ch,034h,074h	; b3ee  _.^..l4t
	defb 034h,078h,038h,058h,038h,018h,039h,01ah	; b3f6  4x8X8.9.
	defb 031h,017h,037h,013h,036h,06eh,03eh,05ch	; b3fe  1.7.6n>\
	defb 0bch,07ch,0ach,05ch,0dch,05ch,02eh,06eh	; b406  .|.\.\.n
	defb 02eh,06ch,0ceh,0eeh,06eh,056h,035h,017h	; b40e  .l..nV5.
	defb 007h,001h,002h,002h,001h,000h,000h,000h	; b416  ........
	defb 000h,030h,030h,010h,040h,060h,040h,000h	; b41e  .00.@`@.

; ----------------------------------------------------------------------
; DATOS colores_marco: Los colores de los caracteres del marco
;   0xb426..0xb886  (1120 bytes)
DATA_colores_marco:
	defb 020h,020h,020h,0b0h,030h,030h,020h,020h	; b426     .00  
	defb 020h,020h,020h,0b0h,030h,030h,020h,020h	; b42e     .00  
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,030h,030h	; b436  ......00
	defb 0b0h,0b0h,0b0h,0b0h,030h,030h,020h,020h	; b43e  ....00  
	defb 0b0h,0b0h,0b0h,030h,030h,020h,020h,020h	; b446  ...00   
	defb 0b0h,0b0h,0b0h,0b0h,030h,030h,020h,020h	; b44e  ....00  
	defb 020h,020h,0b0h,0b0h,0b0h,030h,030h,020h	; b456    ...00 
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,020h	; b45e  ....... 
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; b466  ........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; b46e  ........
	defb 0f0h,0f0h,0b0h,0b0h,0b0h,020h,020h,020h	; b476  .....   
	defb 020h,0b0h,030h,030h,020h,020h,020h,020h	; b47e   .00    
	defb 020h,020h,030h,030h,020h,020h,020h,020h	; b486    00    
	defb 0d0h,0d0h,070h,070h,050h,020h,020h,020h	; b48e  ..ppP   
	defb 050h,070h,050h,050h,050h,050h,050h,050h	; b496  PpPPPPPP
	defb 070h,050h,050h,050h,050h,050h,050h,050h	; b49e  pPPPPPPP
	defb 070h,070h,050h,050h,050h,050h,050h,050h	; b4a6  ppPPPPPP
	defb 050h,070h,050h,070h,050h,070h,050h,050h	; b4ae  PpPpPpPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b4b6  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b4be  PPPPPPPP
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b4c6          
	defb 020h,020h,020h,020h,030h,030h,020h,020h	; b4ce      00  
	defb 020h,020h,030h,030h,020h,020h,020h,020h	; b4d6    00    
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b4de          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b4e6          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b4ee          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b4f6          
	defb 020h,020h,020h,0b0h,020h,020h,020h,020h	; b4fe     .    
	defb 020h,020h,020h,020h,0c0h,0c0h,0c0h,0b0h	; b506      ....
	defb 020h,020h,020h,0c0h,0c0h,0c0h,0b0h,030h	; b50e     ....0
	defb 020h,020h,020h,0c0h,020h,0c0h,0c0h,0b0h	; b516     . ...
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b51e          
	defb 020h,020h,0c0h,0c0h,0b0h,0b0h,030h,030h	; b526    ....00
	defb 020h,0c0h,0b0h,0b0h,030h,030h,020h,020h	; b52e   ...00  
	defb 0b0h,0b0h,030h,030h,020h,020h,020h,0c0h	; b536  ..00   .
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b53e        ..
	defb 020h,020h,020h,020h,020h,0c0h,0c0h,0c0h	; b546       ...
	defb 020h,020h,0c0h,0c0h,0c0h,020h,020h,020h	; b54e    ...   
	defb 020h,020h,020h,030h,030h,020h,020h,020h	; b556     00   
	defb 020h,020h,020h,020h,020h,030h,030h,020h	; b55e       00 
	defb 070h,050h,070h,050h,070h,050h,070h,050h	; b566  pPpPpPpP
	defb 020h,020h,020h,020h,020h,030h,030h,020h	; b56e       00 
	defb 020h,020h,020h,020h,020h,030h,030h,020h	; b576       00 
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,070h,030h,030h	; b57e  .....p00
	defb 070h,050h,050h,070h,050h,050h,050h,050h	; b586  pPPpPPPP
	defb 050h,050h,070h,050h,070h,050h,070h,070h	; b58e  PPpPpPpp
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b596  PPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,070h,070h	; b59e  PPPPPPpp
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b5a6          
	defb 030h,020h,020h,020h,020h,020h,020h,020h	; b5ae  0       
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b5b6        ..
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b5be        ..
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b5c6          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b5ce          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b5d6          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b5de          
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b5e6        ..
	defb 0b0h,030h,020h,020h,020h,020h,0c0h,0c0h	; b5ee  .0    ..
	defb 030h,020h,020h,020h,020h,020h,020h,0c0h	; b5f6  0      .
	defb 0b0h,030h,030h,020h,020h,020h,0c0h,0c0h	; b5fe  .00   ..
	defb 0b0h,030h,020h,0b0h,030h,020h,020h,020h	; b606  .0 .0   
	defb 020h,020h,0b0h,030h,030h,020h,020h,020h	; b60e    .00   
	defb 0c0h,0c0h,0b0h,0b0h,030h,030h,020h,020h	; b616  ....00  
	defb 0c0h,0c0h,0c0h,0f0h,0b0h,030h,030h,020h	; b61e  .....00 
	defb 0c0h,0c0h,020h,020h,0b0h,030h,030h,020h	; b626  ..  .00 
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0b0h,030h,020h	; b62e  ......0 
	defb 020h,020h,020h,0c0h,0c0h,020h,020h,020h	; b636     ..   
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b63e          
	defb 020h,020h,020h,0c0h,0c0h,0c0h,030h,030h	; b646     ...00
	defb 030h,030h,020h,020h,020h,020h,020h,020h	; b64e  00      
	defb 030h,030h,020h,020h,020h,020h,020h,020h	; b656  00      
	defb 020h,020h,070h,050h,070h,050h,070h,050h	; b65e    pPpPpP
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b666        ..
	defb 030h,020h,020h,020h,020h,020h,0c0h,0c0h	; b66e  0     ..
	defb 0f0h,070h,050h,030h,020h,020h,0c0h,0c0h	; b676  .pP0  ..
	defb 050h,020h,030h,030h,030h,030h,020h,020h	; b67e  P 0000  
	defb 020h,020h,020h,030h,030h,020h,020h,020h	; b686     00   
	defb 0d0h,070h,050h,070h,050h,070h,030h,030h	; b68e  .pPpPp00
	defb 050h,0f0h,0f0h,0f0h,0f0h,030h,030h,030h	; b696  P....000
	defb 020h,020h,070h,050h,020h,0e0h,0e0h,020h	; b69e    pP .. 
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b6a6          
	defb 020h,020h,020h,020h,0c0h,0c0h,020h,020h	; b6ae      ..  
	defb 020h,020h,0c0h,0c0h,020h,020h,020h,020h	; b6b6    ..    
	defb 0c0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b6be  ........
	defb 020h,020h,020h,020h,0c0h,0c0h,020h,020h	; b6c6      ..  
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b6ce        ..
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b6d6        ..
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b6de          
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b6e6  ........
	defb 0c0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0c0h	; b6ee  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; b6f6  ........
	defb 020h,020h,020h,020h,0c0h,0c0h,0c0h,0c0h	; b6fe      ....
	defb 0c0h,020h,020h,020h,020h,020h,0c0h,0c0h	; b706  .     ..
	defb 020h,0c0h,0c0h,020h,020h,0c0h,0c0h,020h	; b70e   ..  .. 
	defb 020h,0c0h,0c0h,020h,0c0h,0c0h,020h,020h	; b716   .. ..  
	defb 0c0h,0c0h,0c0h,020h,020h,020h,0e0h,0e0h	; b71e  ...   ..
	defb 020h,020h,020h,0c0h,0c0h,0c0h,020h,020h	; b726     ...  
	defb 020h,020h,020h,020h,020h,0e0h,0e0h,020h	; b72e       .. 
	defb 020h,020h,020h,020h,020h,020h,0e0h,0e0h	; b736        ..
	defb 020h,020h,020h,020h,0c0h,0c0h,0c0h,020h	; b73e      ... 
	defb 020h,020h,020h,030h,030h,020h,0c0h,0c0h	; b746     00 ..
	defb 020h,020h,020h,030h,030h,020h,020h,020h	; b74e     00   
	defb 020h,020h,020h,020h,0c0h,0c0h,020h,020h	; b756      ..  
	defb 0e0h,0e0h,020h,0f0h,0f0h,0f0h,0f0h,0f0h	; b75e  .. .....
	defb 0c0h,0c0h,070h,070h,050h,050h,020h,020h	; b766  ..ppPP  
	defb 0c0h,070h,050h,070h,050h,050h,050h,0f0h	; b76e  .pPpPPP.
	defb 050h,070h,050h,070h,070h,050h,070h,050h	; b776  PpPppPpP
	defb 020h,020h,020h,020h,0c0h,0c0h,070h,050h	; b77e      ..pP
	defb 020h,0c0h,020h,020h,020h,0c0h,0c0h,0c0h	; b786   .   ...
	defb 020h,020h,020h,020h,020h,020h,0c0h,0c0h	; b78e        ..
	defb 020h,020h,030h,020h,020h,0c0h,0c0h,020h	; b796    0  .. 
	defb 0e0h,0e0h,020h,020h,020h,070h,050h,070h	; b79e  ..   pPp
	defb 050h,050h,050h,070h,070h,050h,070h,050h	; b7a6  PPPppPpP
	defb 070h,050h,070h,050h,050h,050h,070h,050h	; b7ae  pPpPPPpP
	defb 070h,050h,050h,050h,050h,070h,050h,070h	; b7b6  pPPPPpPp
	defb 050h,070h,070h,050h,070h,070h,050h,050h	; b7be  PppPppPP
	defb 070h,050h,050h,050h,050h,070h,070h,050h	; b7c6  pPPPPppP
	defb 070h,050h,050h,050h,070h,070h,050h,070h	; b7ce  pPPPppPp
	defb 050h,050h,050h,070h,050h,050h,050h,070h	; b7d6  PPPpPPPp
	defb 050h,050h,050h,070h,070h,050h,050h,070h	; b7de  PPPppPPp
	defb 070h,050h,050h,050h,050h,070h,050h,050h	; b7e6  pPPPPpPP
	defb 070h,050h,070h,070h,050h,070h,070h,050h	; b7ee  pPppPppP
	defb 050h,050h,050h,050h,070h,050h,070h,050h	; b7f6  PPPPpPpP
	defb 070h,050h,050h,070h,050h,070h,050h,070h	; b7fe  pPPpPpPp
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b806  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b80e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b816  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b81e  ........
	defb 070h,050h,070h,050h,070h,050h,070h,050h	; b826  pPpPpPpP
	defb 050h,070h,050h,050h,070h,050h,050h,070h	; b82e  PpPPpPPp
	defb 070h,050h,050h,070h,050h,050h,070h,050h	; b836  pPPpPPpP
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; b83e  PPPPPPPP
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b846          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b84e          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b856          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b85e          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b866          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; b86e          
	defb 020h,020h,0e0h,0e0h,0e0h,020h,020h,020h	; b876    ...   
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; b87e  ........

; ----------------------------------------------------------------------
; DATOS tamano_marco: El ancho y el alto del mapa del marco (el codigo los
;   pone a mano)
;   0xb886..0xb888  (2 bytes)
DATA_tamano_marco:
	defb 020h,014h	; b886

; ----------------------------------------------------------------------
; DATOS mapa_marco: El mapa del marco: 20 filas de 32 caracteres
;   0xb888..0xbb08  (640 bytes)
DATA_mapa_marco:
	defb 000h,000h,000h,000h,030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh,040h,041h,042h,000h,000h,000h,043h,000h,000h,000h,000h,000h	; b888  ....0123456789:;<=>?@AB...C.....
	defb 000h,044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,052h,053h,054h,055h,056h,057h,000h,058h,059h,05ah,05bh,05ch,05dh,000h,05eh,05fh,000h	; b8a8  .DEFGHIJKLMNOPQRSTUVW.XYZ[\].^_.
	defb 060h,061h,062h,063h,064h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,072h,073h,074h,075h,076h,077h,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh	; b8c8  `abcdefghijklmnopqrstuvwxyz{|}~.
	defb 080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh,090h,091h,092h,093h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh	; b8e8  ................................
	defb 0b4h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a0h	; b908  ................................
	defb 0b5h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a1h	; b928  ................................
	defb 0b6h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a2h	; b948  ................................
	defb 0b7h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a3h	; b968  ................................
	defb 0b8h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a4h	; b988  ................................
	defb 0b9h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a5h	; b9a8  ................................
	defb 0bah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a6h	; b9c8  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a7h	; b9e8  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a8h	; ba08  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a9h	; ba28  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0aah	; ba48  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0abh	; ba68  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h	; ba88  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b1h	; baa8  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b2h	; bac8  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b3h	; bae8  ................................

; ----------------------------------------------------------------------
; DATOS relleno_final: Relleno hasta el final del bloque (es el bufer de la
;   zona de juego)
;   0xbb08..0xbfff  (1271 bytes)
DATA_relleno_final:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb08  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb18  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb28  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb38  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb48  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb58  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb68  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb78  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb88  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb98  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bba8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbb8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbc8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbd8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbe8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbf8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc08  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc18  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc28  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc38  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc48  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc58  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc68  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc78  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc88  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc98  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bca8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcb8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcc8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcd8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bce8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcf8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd08  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd18  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd28  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd38  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd48  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd58  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd68  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd78  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd88  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd98  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bda8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdb8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdc8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdd8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bde8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdf8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be08  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be18  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be28  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be38  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be48  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be58  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be68  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be78  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be88  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be98  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bea8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; beb8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bec8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bed8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bee8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bef8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf08  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf18  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf28  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf38  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf48  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf58  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf68  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf78  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf88  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf98  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfa8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfb8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfc8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfd8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfe8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bff8
