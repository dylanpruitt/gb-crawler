INCLUDE "hardware.inc"

SECTION "Battle Logic", ROM0

InitBattle::
	call DrawEnemySprite

	ld de, $99C1
	ld hl, BattleText.intro
	call DrawTypewriterText
	ret

DrawEnemySprite::
	ld hl, STARTOF(OAM)
	ld a, 72 + 16 ; Y
	ld [hli], a
	ld a, 56 + 8 ; X
	ld [hli], a
	xor a
	ld [hli], a ; tile ID
	ld [hli], a ; attributes
	ld a, 72 + 16 ; Y
	ld [hli], a
	ld a, 64 + 8 ; X
	ld [hli], a
	ld a, 1
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 72 + 16 ; Y
	ld [hli], a
	ld a, 72 + 8 ; X
	ld [hli], a
	ld a, 2
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 72 + 16 ; Y
	ld [hli], a
	ld a, 80 + 8 ; X
	ld [hli], a
	ld a, 3
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 80 + 16 ; Y
	ld [hli], a
	ld a, 56 + 8 ; X
	ld [hli], a
	ld a, 4
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 80 + 16 ; Y
	ld [hli], a
	ld a, 64 + 8 ; X
	ld [hli], a
	ld a, 5
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 80 + 16 ; Y
	ld [hli], a
	ld a, 72 + 8 ; X
	ld [hli], a
	ld a, 6
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 80 + 16 ; Y
	ld [hli], a
	ld a, 80 + 8 ; X
	ld [hli], a
	ld a, 7
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 88 + 16 ; Y
	ld [hli], a
	ld a, 56 + 8 ; X
	ld [hli], a
	ld a, 8
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 88 + 16 ; Y
	ld [hli], a
	ld a, 64 + 8 ; X
	ld [hli], a
	ld a, 9
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 88 + 16 ; Y
	ld [hli], a
	ld a, 72 + 8 ; X
	ld [hli], a
	ld a, 10
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 88 + 16 ; Y
	ld [hli], a
	ld a, 80 + 8 ; X
	ld [hli], a
	ld a, 11
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 96 + 16 ; Y
	ld [hli], a
	ld a, 56 + 8 ; X
	ld [hli], a
	ld a, 12
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 96 + 16 ; Y
	ld [hli], a
	ld a, 64 + 8 ; X
	ld [hli], a
	ld a, 13
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 96 + 16 ; Y
	ld [hli], a
	ld a, 72 + 8 ; X
	ld [hli], a
	ld a, 14
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes
	ld a, 96 + 16 ; Y
	ld [hli], a
	ld a, 80 + 8 ; X
	ld [hli], a
	ld a, 15
	ld [hli], a ; tile ID
	xor a
	ld [hli], a ; attributes

	ld a, %00000000
    ld [rOBP0], a

    ld a, 4
    ld [wVBlankCount], a
    call WaitForVBlankLoop

    ld a, %00000100
    ld [rOBP0], a

    ld a, 4
    ld [wVBlankCount], a
    call WaitForVBlankLoop

    ld a, %00100100
    ld [rOBP0], a

    ld a, 4
    ld [wVBlankCount], a
    call WaitForVBlankLoop

    ld a, %11100100
    ld [rOBP0], a

	ret