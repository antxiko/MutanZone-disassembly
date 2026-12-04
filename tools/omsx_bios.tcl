# Sonda de openMSX (sin ventana): cuantos ciclos cuesta cada llamada a la BIOS tal como la hace el juego (por CALSLT:
# de la entrada de MZ_LLAMA a su ret, con IX = la rutina), en la demo de la parte 1 o en la partida. Apunta en
# MZ_SALIDA una linea por llamada: "rutina ciclos". Para con MZ_LLAMADAS llamadas.
# Uso: MZ_SALIDA=work/omsx_bios.txt MZ_LLAMA=0x9B3D MZ_VUELVE=0x9B49 MZ_TECLA="7 0x20" MZ_TITULO=0x91FE MZ_TIMI=0xA044 \
#        MZ_LLAMADAS=20000 openmsx -machine Philips_VG_8020 -cassetteplayer mutanzone_a.tsx -script tools/omsx_bios.tcl
set renderer none
set throttle off
set ::out [open [file normalize $::env(MZ_SALIDA)] w]
set ::tecla $::env(MZ_TECLA)
set ::en_titulo 0
set ::en_juego 0
set ::n 0
set ::llamadas 0
set ::ini 0
set ::ix 0
proc titulo {} { if {!$::en_titulo} { set ::en_titulo 1; set ::n 0 } }
proc juego {} { set ::en_juego 1 }
proc timi {} {
    if {$::en_titulo} {
        incr ::n
        if {$::n == 20} { keymatrixdown [lindex $::tecla 0] [lindex $::tecla 1] }
        if {$::n == 26} { keymatrixup [lindex $::tecla 0] [lindex $::tecla 1] }
    }
}
proc entra {} {
    if {!$::en_juego} return
    set ::ini [machine_info time]
    set ::ix [reg IX]
}
proc sale {} {
    if {!$::en_juego || $::ini == 0} return
    set c [expr {round(([machine_info time] - $::ini) * 3579545)}]
    puts $::out [format "0x%04X %d" $::ix $c]
    set ::ini 0
    incr ::llamadas
    if {$::llamadas >= $::env(MZ_LLAMADAS)} { close $::out; exit }
}
debug set_bp 0x013D {} juego
debug set_bp $::env(MZ_TITULO) {} titulo
debug set_bp $::env(MZ_TIMI) {} timi
debug set_bp $::env(MZ_LLAMA) {} entra
debug set_bp $::env(MZ_VUELVE) {} sale
after time 3 { type "BLOAD\"CAS:\",R\r" }
