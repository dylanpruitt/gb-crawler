INCLUDE "hardware.inc"

SECTION "Palette Util State", WRAM0
wBGPIToSet:: db
wOBPIToSet:: db
; tracks number of colors to fade in/out; only intended to have multiples of 4 (4=1 palette, 8=2 palettes being faded, etc.)
wNumColorsToFade:: db
; stores color in separate 8-bit values (r/g/b - three bytes for each color)
; to make it easier to work with than packed 5-bit values
wPaletteRGB888Buffer: ds 24
; stores color in packed 2-byte native color values
wPaletteRGB555Buffer: ds 16
; stores color in separate 8-bit values (r/g/b - three bytes for each color)
; for palette to fade to when fading out
wPaletteTargetRGB888:: ds 24
; stores how many colors are left to check when populating wPaletteTargetRGB888
; because all registers are used there 
wColorsLeft: db

SECTION "Palette Utils", ROM0

; @param wBGPIToSet: BGPI value to set
; @param de: address of palette to read
SetBGPalette::
    ld a, [wBGPIToSet]
    ld [rBGPI], a

    REPT 8
        ld a, [de]
        inc de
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

; @param wBGPIToSet: BGPI value to set
; @param wNumColorsToFade: number of colors to fade in
BGPaletteFadeIn::
    call GetPalette8BitRGBValues

    ld c, 16 ; number of fade steps - because every palette includes black (0/0/0), it will always be 16 (max to get to white)

    .loop
    push bc
    call IncRGB888Colors
    call PushRGB888ToRGB555Buffer
    call PushRGB555BufferToCRAM
    pop bc
    halt
    dec c
    ld a, c
    cp 0
    jr nz, .loop

    ret

; @param wBGPIToSet: BGPI value to set
; @param wNumColorsToFade: number of colors to fade in
; @param wPaletteTargetRGB888: buffer with target palette values
BGPaletteFadeOut::
    call GetPalette8BitRGBValues
    
    ld c, 16 ; number of fade steps - because every palette includes black (0/0/0), it will always be 16 (max to get from white to black)

    .loop
    push bc
    call DecRGB888Colors
    call PushRGB888ToRGB555Buffer
    call PushRGB555BufferToCRAM
    pop bc
    halt
    dec c
    ld a, c
    cp 0
    jr nz, .loop

    ret

; Increments colors in wPaletteRGB888Buffer, clamping RGB values at 31 (max for 5-bit color).
; @param wPaletteRGB888Buffer: 8-bit RGB palette color values
; @param wNumColorsToFade: number of colors to fade in
IncRGB888Colors:
    ld hl, wPaletteRGB888Buffer
    ld a, [wNumColorsToFade]
    ; in this case c is # of bytes to go through - each color has 3 bytes so this sets c to 3*wNumColorsToFade.
    ld b, a
    add b
    add b
    ld c, a

    .loop
    ld a, [hl]
    add 2
    ; clamp max value to 31
    cp 32
    jr c, .next
    ld a, 31

    .next
    ld [hli], a
    dec c
    ld a, c
    cp 0
    jr nz, .loop
    ret

; Decrement colors in wPaletteRGB888Buffer, clamping RGB values based on wPaletteTargetRGB888.
; @param wPaletteTargetRGB888: 8-bit RGB palette color values to fade to - used for clamping
; @param wPaletteRGB888Buffer: 8-bit RGB palette color values
; @param wNumColorsToFade: number of colors to fade in
DecRGB888Colors:
    ld de, wPaletteTargetRGB888
    ld hl, wPaletteRGB888Buffer
    ld a, [wNumColorsToFade]
    ; in this case c is # of bytes to go through - each color has 3 bytes so this sets c to 3*wNumColorsToFade.
    ld b, a
    add b
    add b
    ld c, a

    .loop
    ; temporarily store target color value
    ld a, [de]
    ld b, a

    ld a, [hl]
    cp 2
    jr nc, .safeSub
    ; clamp a to 0 if <2 to prevent underflow
    xor a
    jr .clamp2
    .safeSub
    sub 2
    .clamp2
    cp b
    jr nc, .next
    ; if a < target, set a to target value
    ld a, [de]

    .next
    ld [hli], a
    inc de
    dec c
    ld a, c
    cp 0
    jr nz, .loop
    ret

; Converts updated values in wPaletteRGB888Buffer to RGB555, then pushes them to wPaletteRGB555Buffer.
; @param wPaletteRGB888Buffer: 8-bit RGB palette color values
; @param wNumColorsToFade: number of colors to fade in
; @return wPaletteRGB555Buffer: values from wPaletteRGB888Buffer converted to native packed format
PushRGB888ToRGB555Buffer:
    ld de, wPaletteRGB888Buffer
    ld hl, wPaletteRGB555Buffer
    ld a, [wNumColorsToFade]
    ld c, a

    .loop
    ; get red value
    ld a, [de]
    inc de
    ; get first half of green value
    ld b, a
    ld a, [de]
    and %00000111
    swap a
    sla a
    ; combine red + green values and push packed byte
    add b
    ld [hli], a

    ; get second half of green value
    ld a, [de]
    inc de
    and %00011000
    srl a
    srl a
    srl a
    ld b, a
    ; get blue value
    ld a, [de]
    inc de
    sla a
    sla a
    ; combine green + blue values and push packed byte
    add b
    ld [hli], a

    dec c
    ld a, c
    cp 0
    jr nz, .loop
    ret

; Pushes data in wPaletteRGB555Buffer to CRAM.
; @param wPaletteRGB555Buffer: updated palette colors in native packed format
; @param wBGPIToSet: BGPI value to set
; @param wNumColorsToFade: number of colors to update
PushRGB555BufferToCRAM:
    ld hl, wPaletteRGB555Buffer
    ld a, [wNumColorsToFade]
    ld c, a

    halt

    ; TODO make rBGPI offset configurable? Maybe with existing vars?
    ld a, [wBGPIToSet]
    ld [rBGPI], a

    .loop
    ld a, [hli]
    ld [rBGPD], a
    ld a, [hli]
    ld [rBGPD], a

    dec c
    ld a, c
    cp 0
    jr nz, .loop

    ret

; Fills wPaletteRGB888Buffer with palette data, converted to RGB888 format.
; @param wBGPIToSet: BGPI value to set
; @param wNumColorsToFade: num colors to fade
; @return wPaletteRGB888Buffer: RGB colors from palette converted to 8-bit values
GetPalette8BitRGBValues:
    halt

    ld a, [wBGPIToSet]
    ld [rBGPI], a
    ld c, a
    ld a, [wNumColorsToFade]
    ld d, a

    ld hl, wPaletteRGB888Buffer

    .loop
    ; get red value
    ld a, [rBGPD]
    and %00011111
    ld [hli], a

    ; get green value
    ld a, [rBGPD]
    and %11100000
    rlca
    rlca
    rlca
    ld b, a

    inc c
    ld a, c
    ld [rBGPI], a

    ld a, [rBGPD]
    and %00000011
    sla a
    sla a
    sla a
    add b
    ld [hli], a

    ; get blue value
    ld a, [rBGPD]
    and %01111100
    srl a
    srl a
    ld [hli], a

    dec d
    ld a, d
    cp 0
    ret z

    inc c
    ld a, c
    ld [rBGPI], a
    jr .loop

; Fills wPaletteRGB888Buffer with palette data, converted to RGB888 format.
; @param de: address of target palette
; @param hl: address in wPaletteTargetRGB888 to update (hl is used instead of wPaletteTargetRGB888 so you could start adding at different index)
; @return wPaletteTargetRGB888: RGB colors from target palette converted to 8-bit values
GetTargetPaletteRGBValues::
    ; in above function d is used as counter but it's needed here to store target palette in de
    ld a, 4
    ld [wColorsLeft], a

    .loop
    ; get red value
    ld a, [de]
    and %00011111
    ld [hli], a

    ; get green value
    ld a, [de]
    and %11100000
    rlca
    rlca
    rlca
    ld b, a

    inc de

    ld a, [de]
    and %00000011
    sla a
    sla a
    sla a
    add b
    ld [hli], a

    ; get blue value
    ld a, [de]
    and %01111100
    srl a
    srl a
    ld [hli], a

    ld a, [wColorsLeft]
    dec a
    cp 0
    ret z

    ld [wColorsLeft], a
    inc de
    jr .loop