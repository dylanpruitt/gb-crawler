INCLUDE "hardware.inc"
INCLUDE "src/constants.inc"

SECTION "Battle Logic", ROM0


; battle flow
	; command phase loop
		; listen for up/down -> move cursor
		; listen for A -> select
			; attack
			; defend
			; items
	; attack
		; set skill ptr to attack
		; go to battle phase
	; defend
		; set skill ptr to defend
		; go to battle phase
	; items (TODO)
		; check len items
			; if no items -> display "you have no items!", listen for A, then go to draw command UI
			; else display up to 4 items
				; listen for up/down/left/right -> move cursor
				; listen for A -> select item (validate it exists) as skill ptr, go to battle phase
				; listen for B -> go to draw command UI + set cursor to 2
	; battle phase
		; hide cursor
		; fire skill ptr function for player
			; if attack, attack enemy + print damage
				; should missing be a thing? like a 1/16 chance?
			; if defend, set defending
			; if items, do that logic (herbs heal, etc.)
		; pick skill ptr function for enemy
		; fire skill ptr function for enemy
		; if player hp <= 0 (need to cap low at 0 for damage in attacks) go to game over phase
		; if enemy hp <= 0 go to win phase
		; else go to draw command UI
	; game over phase
		; display game over message
		; go back to title screen (can do EntryPoint for now I guess?)
	; win phase - ignore level up check if level 5

InitBattle::
	call DrawEnemySprite

	xor a
	ld [wCursor], a

	call InitEnemy

	ld de, BattleText.intro
	ld hl, $99C1
	call DrawTypewriterText

	call WaitForAPress

InitCommandPhase: ; TODO update with better name - this is actually just setting UI for the cmd menu...
	xor a
	ld [wRepeatEnabled], a

    call ClearBottomUI
	ld de, BattleText.hp
	ld hl, $99C1
	call DrawText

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

	xor a
	ld [wDefending], a
	; init cursor
	ld [wCursor], a
	call DrawCursor
CommandPhase:
	ld a, [rLY]
    cp 144
    jr nc, CommandPhase
CmdWaitForVBlank:
	ld a, [rLY]
    cp 144
    jr c, CmdWaitForVBlank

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
    and a, PAD_A
    jr z, CommandPhase
HandleAPress:
	ld a, [wCursor]
	cp 0
	jp z, PlayerAttack
	cp 1
	jp z, PlayerDefend
	cp 2
	jr z, PickingItem
	jr CommandPhase

PickingItem:
	jp CheckPlayerInventory
	.checkedItems
	ld a, b
	cp 1
	jr nz, .noItems

	; init cursor + loop for item menu
	xor a
	ld [wCursor], a

	ld hl, STARTOF(OAM) + 64
    ld a, 112 + 16 ; Y
	ld [hli], a
	ld a, 8 + 8 ; X
	ld [hli], a

	call DrawItemPicker
	jr .loop

	.noItems
	call HideCursor
	call ClearBottomUI
	ld de, BattleText.uiNoItems
	ld hl, $99C1
	call DrawTypewriterText

	.loop
	call WaitForOneVBlank
	call UpdateKeys
HandlePickingItemCursor:
    ld a, [wNewKeys]
    and a, PAD_UP
    jr z, .down

    ld a, [wCursor]
    and %00000010
    jr z, .down

    ld a, [wCursor]           ; change logical cursor position
    sub 2
    ld [wCursor], a

    call WaitUntilVBlank
    ld hl, STARTOF(OAM) + 64  ; change physical cursor position in tilemap
    ld a, [hl]
    sub 8
    ld [hl], a
    jp PickingItem.loop

    .down
    ld a, [wNewKeys]
    and a, PAD_DOWN
    jr z, .left
	
	ld a, [wCursor]
    and %00000010
    jr nz, .left

    ld a, [wCursor]           ; change logical cursor position
    add 2
    ld [wCursor], a

    call WaitUntilVBlank
    ld hl, STARTOF(OAM) + 64  ; change physical cursor position in tilemap
    ld a, [hl]
    add 8
    ld [hl], a
    jp PickingItem.loop

    .left
    ld a, [wNewKeys]
    and a, PAD_LEFT
    jr z, .right
	
	ld a, [wCursor]
    and %00000001
    jr z, .right

    ld a, [wCursor]           ; change logical cursor position
    dec a
    ld [wCursor], a

    call WaitUntilVBlank
    ld hl, STARTOF(OAM) + 65  ; change physical cursor position in tilemap
    ld a, [hl]
    sub 64
    ld [hl], a
    jp PickingItem.loop

    .right
    ld a, [wNewKeys]
    and a, PAD_RIGHT
    jr z, HandleItemPickerBPress
	
	ld a, [wCursor]
    and %00000001
    jr nz, HandleItemPickerBPress

    ld a, [wCursor]           ; change logical cursor position
    dec a
    ld [wCursor], a

    call WaitUntilVBlank
    ld hl, STARTOF(OAM) + 65  ; change physical cursor position in tilemap
    ld a, [hl]
    add 64
    ld [hl], a
    jp PickingItem.loop
HandleItemPickerBPress: ; player can press B to cancel/return to main command menu
	ld a, [wNewKeys]
    and a, PAD_B
    jp nz, InitCommandPhase
HandleItemPickerAPress:
	ld a, [wNewKeys]
    and a, PAD_A
    jp nz, PlayerAttack
	jp InitCommandPhase

; sets b to 1 if player has items, sets b to 0 otherwise
CheckPlayerInventory:
	ld b, 1
	ld hl, wInventory
	REPT 4
		ld a, [hli]
		cp INONE
		jp nz, PickingItem.checkedItems
		inc hl
	ENDR
	dec b
	jp PickingItem.checkedItems

DrawItemPicker:
	call ClearBottomUI
	ld a, [wInventory]
	cp INONE
	jr z, .item2

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item1
	ld hl, $99C2
	call DrawText
	.item2
	ld a, [wInventory+2]
	cp INONE
	jr z, .item3

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item2
	ld hl, $99CA
	call DrawText
	.item3
	ld a, [wInventory+4]
	cp INONE
	jr z, .item4

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item3
	ld hl, $99E2
	call DrawText
	.item4
	ld a, [wInventory+6]
	cp INONE
	ret z

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item4
	ld hl, $99EA
	call DrawText
	ret

PlayerAttack:
	call HideCursor

	ld a, [wPlayer.atk]
	ld b, a
	ld a, [wEnemy.hp]
	call LowBoundSub ; subtract player attack from enemy HP
	ld [wEnemy.hp], a
	ld a, b
	ld [wDamage], a

	ld de, BattleText.enemyDamage
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI
	jr CheckEnemyDied

PlayerDefend:
	call HideCursor

	ld a, 1
	ld [wDefending], a

	ld de, BattleText.defending
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI
	jr EnemyAttack

CheckEnemyDied:
	ld a, [wEnemy.hp]
	cp 0
	jp nz, EnemyAttack

	call FlashOutEnemy

	ld a, 1
	ld [wRepeatEnabled], a

	ld de, BattleText.won
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ld de, BattleText.rewards
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ld a, [wPlayer.xp]   ; add xp
	ld hl, wEnemy.xp
	add [hl]
	daa
	ld [wPlayer.xp], a
	ld a, [wPlayer.gold] ; add gold
	inc hl
	add [hl]
	daa
	ld [wPlayer.gold], a
	; level up logic
	ld a, [wPlayer.level]
	ld b, a
	ld hl, XPToNext
	ld a, l
	add b
	ld l, a
	ld a, [hl]
	ld b, a
	ld a, [wPlayer.xp]
	cp b
	call nc, PromotePlayer

	ld a, 10
	ld [wStepsUntilBattle], a
	
	jp Main

EnemyAttack:
	ld de, BattleText.enemyAttacks
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	; enemy attacks
	ld a, [wEnemy.atk]
	ld b, a
	ld a, [wDefending]
	cp 1
	jr nz, .attack
	srl b

	.attack
	ld a, [wPlayer.hp]
	call LowBoundSub ; subtract player attack from enemy HP
	ld [wPlayer.hp], a
	ld a, b
	ld [wDamage], a

	ld de, BattleText.playerDamage
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

CheckPlayerDied:
	ld a, [wPlayer.hp]
	cp 0
	jp nz, InitCommandPhase

	ld de, BattleText.gameOver
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	jp EntryPoint ; TODO replace with title screen

PromotePlayer:
	ld de, BattleText.levelUp
	ld hl, $99C1
	call DrawTypewriterText

	ld a, [wPlayer.maxHP]
	add $07
	daa
	ld [wPlayer.hp], a
	ld a, [wPlayer.atk]
	inc a
	ld [wPlayer.atk], a
	ld a, [wPlayer.level]
	inc a
	ld [wPlayer.level], a

	call WaitForAPress
	call ClearBottomUI
	ret

DrawCursor::
	ld hl, STARTOF(OAM) + 64
	ld a, 112 + 16 ; Y
	ld [hli], a
	ld a, 64 + 8 ; X
	ld [hli], a
	ld a, $10 ; tile ID
	ld [hli], a 
	xor a
	ld [hli], a ; attributes
	ret

HideCursor::
	ld hl, STARTOF(OAM) + 64
	xor a
	ld [hli], a
	ld [hl], a
	ret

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

FlashOutEnemy:
	ld a, %11111100
    ld [rOBP0], a

    ld a, 4
    ld [wVBlankCount], a
    call WaitForVBlankLoop

    ld a, %11100100
    ld [rOBP0], a

    ld a, 4
    ld [wVBlankCount], a
    call WaitForVBlankLoop

    ld a, %01000000
    ld [rOBP0], a

    ld a, 4
    ld [wVBlankCount], a
    call WaitForVBlankLoop

    ld a, %00000000
    ld [rOBP0], a

    ld hl, STARTOF(OAM)
	REPT 16
		xor a
		ld [hli], a
		ld [hl], a
		ld a, l
		add 3
		ld l, a
	ENDR

    ld a, %11100100
    ld [rOBP0], a

    ret