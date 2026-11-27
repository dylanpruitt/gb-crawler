INCLUDE "hardware.inc"

SECTION "Map Screen State", WRAM0
wPlayerIconPosX:: db
wPlayerIconPosY:: db

SECTION "Map Screen Utils", ROM0

; Updates window tilemap to show where player already
; visited rooms.
UpdateVisitedTiles::
	ld bc, wEnteredRooms
	ld d, 10

	.loop
	ld a, [bc]
	inc bc
	; if reached end of list, exit early
	cp 0
	ret z
		
	cp $25
	jr nz, .room2
	ld hl, $9C68
	ld [hl], $0A
	jr .loopEnd

	.room2
	cp $9A
	jr nz, .room3
	ld hl, $9D2C
	ld [hl], $0A
	jr .loopEnd 

	.room3
	cp $A1
	jr nz, .room4
	ld hl, $9D62
	ld [hl], $0A
	jr .loopEnd

	.room4
	cp $DE
	jr nz, .room5
	ld hl, $9DB0
	ld [hl], $0A
	jr .loopEnd

	.room5
	cp $21
	jr nz, .room6
	ld hl, $9C83
	ld [hl], $0A
	jr .loopEnd

	.room6
	cp $E2
	jr nz, .room7
	ld hl, $9DE5
	ld [hl], $0A
	jr .loopEnd

	.room7
	cp $EC
	jr nz, .room8
	ld hl, $9E0E
	ld [hl], $0A
	jr .loopEnd

	.room8
	cp $AC
	jr nz, .room9
	ld hl, $9D8E
	ld [hl], $0A
	jr .loopEnd

	.room9
	cp $1E
	jr nz, .room10
	ld hl, $9C70
	ld [hl], $0A
	jr .loopEnd

	.room10
	cp $AE
	jr nz, .loopEnd
	ld hl, $9D90
	ld [hl], $0A

	.loopEnd
	ld a, d
	dec a
	cp 0
	ret z
	ld d, a
	jr .loop

; Updates window tilemap to show where player already
; unlocked doors.
UpdateUnlockedTiles::
	ld bc, wUnlockedTiles
	ld d, 4
	
	.loop
	ld a, [bc]
	inc bc
	; if reached end of list, exit early
	cp 0
	ret z
		
	cp $97
	jr nz, .door2
	ld hl, $9D49
	ld [hl], $0A
	jr .loopEnd

	.door2
	cp $83
	jr nz, .door3
	ld hl, $9D25
	ld [hl], $0A
	jr .loopEnd 

	.door3
	cp $44
	jr nz, .door4
	ld hl, $9CA6
	ld [hl], $0A
	jr .loopEnd

	.door4
	cp $4A
	jr nz, .loopEnd
	ld hl, $9CAC
	ld [hl], $0A

	.loopEnd
	ld a, d
	dec a
	cp 0
	ret z
	ld d, a
	jr .loop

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