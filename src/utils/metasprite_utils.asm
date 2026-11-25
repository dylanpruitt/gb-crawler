INCLUDE "hardware.inc"
INCLUDE "src/constants.inc"

SECTION "Metasprite State", WRAM0
wMetaspriteAddress:: dw
wOAMOffset:: db
wYPosition:: db
wXPosition:: db

SECTION "Metasprite Utils", ROM0

; @param wMetaspriteAddress: metasprite address
; @param wOAMOffset: offset in OAM to draw to
; @param wYPosition: Y position to draw to
; @param wXPosition: X position to draw to
RenderMetasprite::
	; TODO OAM offset w/ hl + a instead of de
	ld d, 0
	ld a, [wOAMOffset]
	ld e, a
	
	ld hl, STARTOF(OAM)
	add hl, de
	; store metasprite address in de
	ld a, [wMetaspriteAddress]
	ld d, a
	ld a, [wMetaspriteAddress+1]
	ld e, a

	.sprite
	; stop rendering once function reads END_METASPRITE character
	ld a, [de]
	cp END_METASPRITE
	ret z

	; store Y position in b so I can check rLY with a
	ld b, a
	; if outside of VBlank, wait until it's safe to edit OAM
	ld a, [rLY]
	cp 144
	jp nc, .ok
	halt
	.ok

	; set sprite Y position
	ld a, [wYPosition]
	add b
	ld [hli], a
	inc de

	; set sprite X position
	ld a, [de]
	ld b, a
	ld a, [wXPosition]
	add b
	ld [hli], a
	inc de

	; set tile index
	ld a, [de]
	ld [hli], a
	inc de

	; set tile attributes
	ld a, [de]
	ld [hli], a
	inc de

	jr .sprite

; @param wMetaspriteAddress: metasprite address
; @param wOAMOffset: offset in OAM to modify
HideMetasprite::
	; TODO OAM offset w/ hl + a instead of de
	ld d, 0
	ld a, [wOAMOffset]
	ld e, a
	
	ld hl, STARTOF(OAM)
	add hl, de
	; store metasprite address in de
	ld a, [wMetaspriteAddress]
	ld d, a
	ld a, [wMetaspriteAddress+1]
	ld e, a

	.sprite
	; stop rendering once function reads END_METASPRITE character
	ld a, [de]
	cp END_METASPRITE
	ret z

	; if outside of VBlank, wait until it's safe to edit OAM
	ld a, [rLY]
	cp 144
	jp nc, .ok
	halt
	.ok

	xor a   
	ld [hli], a ; set sprite Y position
	ld [hli], a ; set sprite X position
	inc de      ; puts de/hl at start of next metasprite/sprite address in OAM
	inc de
	inc de
	inc de
	inc hl
	inc hl

	jr .sprite

; Gets wMetaspriteAddress from 2-byte address HL points to.
; @param hl: stores address of metasprite to point to
LoadMetaspriteAddressFromHL::
	ld a, [hli]
	ld [wMetaspriteAddress], a
	ld a, [hl]
	ld [wMetaspriteAddress+1], a
	ret