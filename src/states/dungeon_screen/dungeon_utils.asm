SECTION "Dungeon Utils", ROM0

; @param b: key door position
; @return c: 0 if locked, 1 if unlocked
CheckKeyDoorUnlocked::
	ld hl, wUnlockedTiles
	ld c, 0
	REPT 3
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