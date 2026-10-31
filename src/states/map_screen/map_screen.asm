INCLUDE "hardware.inc"

SECTION "Map Screen Vars", WRAM0
wLastPlayerPtr:: dw

SECTION "Map Screen Logic", ROM0
HandleMinimap::
	call WaitForOneVBlank
	xor a
	ld [rLCDC], a

	ld a, 7
	ld [rWX], a

	ld a, [wLastPlayerPtr] ; if wLastPlayerPtr isn't 0 (player moved somewhere after checking map)
	cp 0                   ; clear the tile it points to so the player isn't rendered in multiple places
	jr z, .renderPlayer
	ld h, a
	ld a, [wLastPlayerPtr+1]
	ld l, a
	ld [hl], $0

	.renderPlayer
	ld hl, $9C22
	ld a, [wPlayerPosition]
	and %00001111 ; x pos
	add l
	ld l, a

	ld a, [wPlayerPosition]
	and %11110000 ; y pos
	swap a

	ld de, $20 ; row offset to add for Y position
	.loop
	cp 0
	jr z, .endLoop
	add hl, de
	dec a
	jr .loop
	.endLoop

	ld b, $4B
	ld a, [wPlayerDirection]
	add b
	ld [hl], a ; display player w/ direction they're facing

	ld a, h ; update wLastPlayerPtr - I use 'h' first because that part of the pointer should never be 0 if the map was updated before
	ld [wLastPlayerPtr], a
	ld a, l
	ld [wLastPlayerPtr+1], a

	ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_ON | LCDC_WIN_9C00
    ld [rLCDC], a

    call WaitForAPress
    ld a, 5
	ld [wVBlankCount], a
	call WaitForVBlankLoop

	.wait
    ld a, [rLY]
    cp 144
    jr nc, .wait

    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a
    ret