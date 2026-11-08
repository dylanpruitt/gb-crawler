INCLUDE "hardware.inc"

; @param 1: BGPI value to set
MACRO bg_palette_fade_in
    call WaitUntilVBlank

    ld a, \1
    ld [rBGPI], a
    
    REPT 4
        ld a, $7F
        ld [rBGPD], a
        ld a, $FF
        ld [rBGPD], a

        ld a, 4
        ld [wVBlankCount], a
        call WaitForVBlankLoop
    ENDR
ENDM

; @param 1: BGPI value to set
; @param 2: address of palette to read
MACRO bg_palette_fade_out
    call WaitUntilVBlank

    ld a, \1
    ld [rBGPI], a
    ld hl, \2

    REPT 4
        ld a, [hli]
        ld [rBGPD], a
        ld a, [hli]
        ld [rBGPD], a

        ld a, 4
        ld [wVBlankCount], a
        call WaitForVBlankLoop
    ENDR
ENDM

; @param 1: BGPI value to set
; @param 2: address of palette to read
MACRO set_bg_palette
    ld a, \1
    ld [rBGPI], a
    ld hl, \2

    REPT 8
        ld a, [hli]
        ld [rBGPD], a
    ENDR
ENDM

; @param 1: BGPI value to set
; @param 2: address of palette to read
MACRO set_obj_palette
    ld a, \1
    ld [rOBPI], a
    ld hl, \2

    REPT 8
        ld a, [hli]
        ld [rOBPD], a
    ENDR
ENDM

; @param 1: OBPI value to set
MACRO obj_palette_fade_in
    call WaitUntilVBlank

    ld a, \1
    ld [rOBPI], a
    
    REPT 4
        ld a, $7F
        ld [rOBPD], a
        ld a, $FF
        ld [rOBPD], a

        ld a, 4
        ld [wVBlankCount], a
        call WaitForVBlankLoop
    ENDR
ENDM

; @param 1: OBPI value to set
; @param 2: address of palette to read
MACRO obj_palette_fade_out
    call WaitUntilVBlank

    ld a, \1
    ld [rOBPI], a
    ld hl, \2

    REPT 4
        ld a, [hli]
        ld [rOBPD], a
        ld a, [hli]
        ld [rOBPD], a

        ld a, 4
        ld [wVBlankCount], a
        call WaitForVBlankLoop
    ENDR
ENDM