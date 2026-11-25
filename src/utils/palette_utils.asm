INCLUDE "hardware.inc"

SECTION "Palette Util State", WRAM0
wBGPIToSet:: db
wOBPIToSet:: db

SECTION "Palette Utils", ROM0

; @param wBGPIToSet: BGPI value to set
BGPaletteFadeIn::
    halt

    ld a, [wBGPIToSet]
    ld [rBGPI], a

    REPT 4
        ; TODO: $FF7F could be replaced with wFadeTo value?
        ld a, $7F
        ld [rBGPD], a
        ld a, $FF
        ld [rBGPD], a

        ld a, 4
        ld [wVBlankCount], a
        call WaitForVBlankLoop
    ENDR

    ret

; @param wBGPIToSet: BGPI value to set
; @param hl: address of palette to read
BGPaletteFadeOut::
    halt

    ld a, [wBGPIToSet]
    ld [rBGPI], a

    REPT 4
        ld a, [hli]
        ld [rBGPD], a
        ld a, [hli]
        ld [rBGPD], a

        ld a, 4
        ld [wVBlankCount], a
        call WaitForVBlankLoop
    ENDR

    ret

; @param wBGPIToSet: BGPI value to set
; @param hl: address of palette to read
SetBGPalette::
    ld a, [wBGPIToSet]
    ld [rBGPI], a

    REPT 8
        ld a, [hli]
        ld [rBGPD], a
    ENDR

    ret

; @param wOBPIToSet: OBPI value to set
; @param hl: address of palette to read
SetOBJPalette::
    ld a, [wOBPIToSet]
    ld [rOBPI], a

    REPT 8
        ld a, [hli]
        ld [rOBPD], a
    ENDR

    ret

; @param wOBPIToSet: OBPI value to set
OBJPaletteFadeIn::
    halt

    ld a, [wOBPIToSet]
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

    ret

; @param wOBPIToSet: OBPI value to set
; @param hl: address of palette to read
OBJPaletteFadeOut::
    halt

    ld a, [wOBPIToSet]
    ld [rOBPI], a

    REPT 4
        ld a, [hli]
        ld [rOBPD], a
        ld a, [hli]
        ld [rOBPD], a

        ld a, 4
        ld [wVBlankCount], a
        call WaitForVBlankLoop
    ENDR

    ret