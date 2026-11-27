INCLUDE "hardware.inc"

SECTION "Map Screen State", WRAM0
wPlayerIconPosX:: db
wPlayerIconPosY:: db

SECTION "Map Screen Utils", ROM0

; @param wPlayerDirection
DrawPlayerIcon::
	; sets c to $7C if wPlayerDirection=0, $7D if wPlayerDirection=1, etc.
	; c is used as tile ID to draw
	ld a, [wPlayerDirection]
	ld c, $7C
	add c
	ld c, a

	call GetPlayerIconPosition

	ld hl, STARTOF(OAM) + 156
	ld a, [wPlayerIconPosY]
	ld [hli], a
	ld a, [wPlayerIconPosX]
	ld [hli], a
	ld a, c
	ld [hli], a 
	ld a, 7 ; sets obj palette to minimapYellow
	ld [hli], a
	ret

HidePlayerIcon::
	ld hl, STARTOF(OAM) + 156
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

; @return wPlayerIconPosX
; @return wPlayerIconPosY
GetPlayerIconPosition:
	ld a, [wPlayerPosition]
	and %00001111 ; x pos

	ld b, a
	ld a, 24 ; offset to put first tile on map
	ld [wPlayerIconPosX], a
	.loopX
	ld a, [wPlayerIconPosX]
	add 8
	ld [wPlayerIconPosX], a
	dec b
	ld a, b
	cp 0
	jr nz, .loopX

	ld a, [wPlayerPosition]
	and %11110000 ; y pos
	swap a

	ld b, a
	ld a, 24 ; offset to put first tile on map
	ld [wPlayerIconPosY], a
	.loopY
	ld a, [wPlayerIconPosY]
	add 8
	ld [wPlayerIconPosY], a
	dec b
	ld a, b
	cp 0
	jr nz, .loopY
	ret