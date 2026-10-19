INCLUDE "hardware.inc"

SECTION "Battle Logic", ROM0

InitBattle::
	call DrawEnemySprite

	ld de, BattleText.intro
	ld hl, $99C1
	call DrawTypewriterText

	xor a
	ld [wCursor], a

	call InitEnemy

	ld a, 8
	ld [wPlayer.hp], a

	call WaitForAPress

	ld de, BattleText.hp
	ld hl, $99C1
	call DrawTypewriterText

	call InitCommandPhase

	ret

GetCommand:
	call ClearBottomUI

	ld a, [rLY]
    cp 144
    jr c, GetCommand

    call UpdateKeys

CheckUp:
    ld a, [wNewKeys]
    and a, PAD_UP
    jr z, CheckDown
Up:
	jr GetCommand

CheckDown:
	ld a, [wNewKeys]
    and a, PAD_DOWN
    jr z, GetCommand
Down:
	jr GetCommand

WaitForAPress:
	ld a, [rLY]
    cp 144
    jr c, WaitForAPress

    call UpdateKeys

    ld a, [wNewKeys]
    and a, PAD_A
    jr z, WaitForAPress

    ret

InitCommandPhase:
	; ui
	ld hl, $99A7
	ld [hl], $01
	ld hl, $99C7
	ld [hl], $04
	ld hl, $99E7
	ld [hl], $04
	ld hl, $9A07
	ld [hl], $04
	ld hl, $9A27
	ld [hl], $05

	ld de, BattleText.uiCmd
	ld hl, $99A8
	call DrawText

	ld de, BattleText.uiAttack
	ld hl, $99C9
	call DrawText

	ld de, BattleText.uiDefend
	ld hl, $99E9
	call DrawText

	ld de, BattleText.uiItem
	ld hl, $9A09
	call DrawText

	; init cursor
	xor a
	ld [wCursor], a
	call DrawCursor
CommandPhase:
	ld a, [rLY]
    cp 144
    jr c, CommandPhase

    call UpdateKeys

CmdCheckUp:
    ld a, [wNewKeys]
    and a, PAD_UP
    jr z, CmdCheckDown
CmdUp:
	ld a, [wCursor]
	cp 0
	jr z, CommandPhase
	dec a
	ld [wCursor], a
	; update cursor object position
	ld hl, STARTOF(OAM) + 64
	ld a, [hl]
	sub 8
	ld [hl], a
	jr CommandPhase

CmdCheckDown:
	ld a, [wNewKeys]
    and a, PAD_DOWN
    jr z, CheckAPress
CmdDown:
	ld a, [wCursor]
	cp 2
	jr z, CommandPhase
	inc a
	ld [wCursor], a
	; update cursor object position
	ld hl, STARTOF(OAM) + 64
	ld a, [hl]
	add 8
	ld [hl], a
	jr CommandPhase

CheckAPress:
	ld a, [wNewKeys]
    and a, PAD_DOWN
    jr z, CommandPhase
HandleAPress:
	ld a, [wCursor]
	cp 2
	jr z, CommandPhase
	inc a
	ld [wCursor], a
	jr CommandPhase

DrawCursor:
	ld hl, STARTOF(OAM) + 64
	ld a, 112 + 16 ; Y
	ld [hli], a
	ld a, 64 + 8 ; X
	ld [hli], a
	ld a, $10 ; tile ID
	ld [hli], a 
	xor a
	ld [hli], a ; attributes

DrawEnemySprite:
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