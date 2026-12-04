# Sonda de openMSX (sin ventana) para cotejar la musica: la cinta en el casete de un Philips VG-8020 (MSX1 europeo,
# 50 Hz), BLOAD"CAS:",R, y desde que el juego llega a 0x0103 se apuntan los registros 0-13 del PSG cada vez que el
# cuadro sale de la musica (0xA058 en la parte 1, 0x90AD en la parte 2: lo que viene detras de `call toca`).
# Opcional: MZ_TECLAS = "cuadro tecla cuadro tecla ..." (teclas del teclado que se pulsan 10 cuadros en esos cuadros).
# Uso: MZ_SALIDA=work/omsx_psg_a.txt MZ_FIN=0xA058 MZ_CUADROS=3000 openmsx -machine Philips_VG_8020 \
#        -cassetteplayer mutanzone_a.tsx -script tools/omsx_psg.tcl
set renderer none
set throttle off
set ::n 0
set ::en_juego 0
set ::out [open [file normalize $::env(MZ_SALIDA)] w]
set ::tope $::env(MZ_CUADROS)
set ::teclas {}
if {[info exists ::env(MZ_TECLAS)]} { set ::teclas $::env(MZ_TECLAS) }
proc empieza {} { set ::en_juego 1 }
proc suelta {t} { keymatrixup [lindex $t 0] [lindex $t 1] }
proc cuadro {} {
    if {!$::en_juego} return
    incr ::n
    foreach {c t} $::teclas {
        if {$c == $::n} {
            keymatrixdown [lindex $t 0] [lindex $t 1]
            after time 0.2 [list suelta $t]
        }
    }
    set l $::n
    for {set r 0} {$r < 14} {incr r} { lappend l [debug read "PSG regs" $r] }
    puts $::out $l
    if {$::n >= $::tope} { close $::out; exit }
}
debug set_bp 0x0103 {} empieza
debug set_bp $::env(MZ_FIN) {} cuadro
after time 3 { type "BLOAD\"CAS:\",R\r" }
