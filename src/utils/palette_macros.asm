INCLUDE "hardware.inc"

; @param 1: BGPI value to set
; @param 2: address of palette to read
MACRO set_palette
    ld a, \1
    ld [rBGPI], a
    ld hl, \2

    REPT 8
        ld a, [hli]
        ld [rBGPD], a
    ENDR
ENDM