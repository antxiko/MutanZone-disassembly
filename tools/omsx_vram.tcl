# Sonda de openMSX (sin ventana) para cotejar las imagenes: la cinta en un Philips VG-8020, BLOAD"CAS:",R; en la
# presentacion (MZ_TITULO: 0x91FE en la parte 1, 0x8952 en la 2) se pulsa MZ_TECLA (fila mascara) 6 cuadros, una vez,
# 20 cuadros despues de entrar; cuando el bucle de juego (0x013D) arranca,
# ahi se cuentan sus vueltas y en las de MZ_VUELTAS se vuelca la VRAM entera (16 KB) y los 8 registros del VDP a
# MZ_SALIDA_<vuelta>.bin. Lo mismo hace tools/coteja_vram.py en nuestro emulador.
# Uso: MZ_SALIDA=work/omsx_vram MZ_TECLA="7 0x20" MZ_TITULO=0x91FE MZ_TIMI=0xA044 MZ_VUELTAS="300 600" openmsx -machine Philips_VG_8020 \
#        -cassetteplayer mutanzone_a.tsx -script tools/omsx_vram.tcl
set renderer none
set throttle off
set ::en_juego 0
set ::vueltas 0
set ::pidas $::env(MZ_VUELTAS)
set ::ultima [lindex $::pidas end]
set ::tecla $::env(MZ_TECLA)
set ::n 0
set ::en_titulo 0
proc empieza {} { set ::en_juego 1 }
proc titulo {} { if {!$::en_titulo} { set ::en_titulo 1; set ::n 0 } }
# la tecla, una vez: 6 cuadros, 20 cuadros despues de entrar en el bucle de la presentacion (0x91FE / 0x8952)
# (los cuadros se cuentan con un breakpoint en H.TIMI, MZ_TIMI: con `set renderer none` no hay `after frame`)
set ::interrupciones 0
proc pulsa_una {} {
    incr ::interrupciones
    if {$::en_titulo} {
        incr ::n
        if {$::n == 20} { keymatrixdown [lindex $::tecla 0] [lindex $::tecla 1] }
        if {$::n == 26} { keymatrixup [lindex $::tecla 0] [lindex $::tecla 1] }
    }
}
proc vuelta {} {
    incr ::vueltas
    if {[lsearch $::pidas $::vueltas] >= 0} {
        set f [open [file normalize "$::env(MZ_SALIDA)_$::vueltas.bin"] wb]
        fconfigure $f -translation binary
        puts -nonewline $f [debug read_block VRAM 0 0x4000]
        for {set r 0} {$r < 8} {incr r} { puts -nonewline $f [binary format c [vdpreg $r]] }
        puts -nonewline $f [binary format i $::interrupciones]
        close $f
        if {$::vueltas >= $::ultima} { exit }
    }
}
debug set_bp 0x0103 {} empieza
debug set_bp 0x013D {} vuelta
debug set_bp $::env(MZ_TITULO) {} titulo
debug set_bp $::env(MZ_TIMI) {} pulsa_una
after time 3 { type "BLOAD\"CAS:\",R\r" }
