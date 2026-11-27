INCLUDE "src/constants.inc"

SECTION "Dungeon Utils", ROM0

; @param b: key door position
; @return c: 0 if locked, 1 if unlocked
CheckKeyDoorUnlocked::
	ld hl, wUnlockedTiles
	ld c, 0
	REPT 4
		ld a, [hli]
		cp b
		jr z, .found
	ENDR
	ret
	.found
	inc c
	ret

; Adds position at b to wUnlockedTiles.
; @param b: key door position
UnlockDoor::
	ld hl, wUnlockedTiles

	.next
	ld a, [hl]
	cp 0
	jr nz, .skip

	ld a, b
	ld [hl], a
	ret

	.skip
	inc hl
	jr .next


; @return a: position of tile player is facing
GetPlayerFacingTile::
	ld a, [wPlayerPosition]
	ld b, a
	ld a, [wPlayerDirection]

	cp a, DNORTH
	jr nz, .west
	ld a, b
	sub a, $10
	ret

	.west
	cp a, DWEST
	jr nz, .south
	ld a, b
	dec a
	ret

	.south
	cp a, DSOUTH
	jr nz, .east
	ld a, b
	add a, $10
	ret

	.east
	ld a, b
	inc a
	ret

; @return a: position of tile player is facing, but two tiles out
GetPlayerFacingTile2D::
	ld a, [wPlayerPosition]
	ld b, a
	ld a, [wPlayerDirection]

	cp a, DNORTH
	jr nz, .west
	ld a, b
	sub a, $20
	ret

	.west
	cp a, DWEST
	jr nz, .south
	ld a, b
	sub a, $02
	ret

	.south
	cp a, DSOUTH
	jr nz, .east
	ld a, b
	add a, $20
	ret

	.east
	ld a, b
	add a, $02
	ret

DrawStatusUI::
	ld de, DungeonText.hp
	ld hl, $99C1
	call DrawText

	ld de, DungeonText.numKeys
	ld hl, $99CB
	call DrawText

	ld de, BattleText.xp
	ld hl, $99E1
	call DrawText

	ld de, BattleText.gold
	ld hl, $9A01
	call DrawText

	ret

InitEnteredRooms::
	ld hl, wEnteredRooms
	xor a
	ld c, 10

	.loop
	ld [hli], a
	dec c
	cp c
	jr nz, .loop

	ret

InitUnlockedTiles::
	ld hl, wUnlockedTiles
	xor a
	ld c, 4

	.loop
	ld [hli], a
	dec c
	cp c
	jr nz, .loop

	ret