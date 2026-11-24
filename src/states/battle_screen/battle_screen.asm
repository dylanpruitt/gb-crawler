INCLUDE "hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/audio/macros.asm"
INCLUDE "src/utils/palette_macros.asm"

SECTION "Battle Screen", ROM0

InitBattle::
	xor a
	ld [wCursor], a
	ld [wAIState], a

	call InitEnemy

	call WaitUntilVBlank

	; shift metasprite position based on enemy ID
	ld a, [wEnemyID]
	cp 3 ; check if enemy is Rex
	jr nz, .saber
	ld a, 56 + 16
	ld [wYPosition], a
	ld a, 48 + 8
	ld [wXPosition], a
	jr .renderMetasprite

	.saber
	cp 2 ; check if enemy is Saber
	jr nz, .other
	ld a, 66 + 16
	ld [wYPosition], a
	ld a, 56 + 8
	ld [wXPosition], a
	jr .renderMetasprite

	.other
	ld a, 72 + 16
	ld [wYPosition], a
	ld a, 56 + 8
	ld [wXPosition], a

	.renderMetasprite
	ld h, HIGH(wEnemy.metasprite)
	ld l, LOW(wEnemy.metasprite)
	call LoadMetaspriteAddressFromHL

	xor a
	ld [wOAMOffset], a
	
	call RenderMetasprite

	set_obj_palette %10000000, Palettes.allBlack
	obj_palette_fade_out %10000000, Palettes.enemyGoblin

	ld de, BattleText.intro
	ld hl, $99C1
	call DrawTypewriterText

	call WaitForAPress

	ld a, [wEnemyID]
	cp 3 ; play boss theme if enemy is Rex
	jr nz, .battle1
	play_song SongBattle2
	jr InitCommandPhase
	.battle1
	play_song SongBattle1

InitCommandPhase:: ; TODO update with better name - this is actually just setting UI for the cmd menu...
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
	ld [wFleeing], a
	; init cursor
	ld [wCursor], a

	ld a, 112
	ld [wCursorY], a
	ld a, 64
	ld [wCursorX], a
	call DrawCursor
CommandPhase:
	halt
    call UpdateKeys

CmdCheckUp:
    ld a, [wNewKeys]
    and a, PAD_UP
    jr z, CmdCheckDown
CmdUp:
	ld a, [wCursor]
	cp 0
	jr z, CommandPhase

	ld b, 1
	call LogicalCursorSub
	ld b, 8
	call PhysicalCursorSubY

	jr CommandPhase

CmdCheckDown:
	ld a, [wNewKeys]
    and a, PAD_DOWN
    jr z, CheckAPress
CmdDown:
	ld a, [wCursor]
	cp 2
	jr z, CommandPhase

	ld b, 1
	call LogicalCursorAdd
	ld b, 8
	call PhysicalCursorAddY

	jr CommandPhase

CheckAPress:
	ld a, [wNewKeys]
    and a, PAD_A
    jr z, CommandPhase
HandleAPress:
	ld a, [wCursor]
	cp 0
	jp nz, .1
	call PlayerAttack
	jp CheckEnemyDied
	.1
	cp 1
	jp nz, .2
	call PlayerDefend
	jp CheckEnemyDied
	.2
	cp 2
	jr z, PickingItem
	jr CommandPhase

PickingItem::
	jp CheckPlayerInventory
	.checkedItems::
	ld a, b
	cp 1
	jr nz, .noItems

	; init cursor + loop for item menu
	xor a
	ld [wCursor], a

	ld a, 112
	ld [wCursorY], a
	ld a, 8
	ld [wCursorX], a
	call DrawCursor

	call DrawItemPicker
	jr .loop

	.noItems
	call ClearBottomUI
	call HideCursor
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

    ld b, 2
    call LogicalCursorSub

    call WaitUntilVBlank
    ld b, 8
    call PhysicalCursorSubY
    jp PickingItem.loop

    .down
    ld a, [wNewKeys]
    and a, PAD_DOWN
    jr z, .left
	
	ld a, [wCursor]
    and %00000010
    jr nz, .left

    ld b, 2
    call LogicalCursorAdd

    call WaitUntilVBlank
    ld b, 8
    call PhysicalCursorAddY
    jp PickingItem.loop

    .left
    ld a, [wNewKeys]
    and a, PAD_LEFT
    jr z, .right
	
	ld a, [wCursor]
    and %00000001
    jr z, .right

    ld b, 1
    call LogicalCursorSub

    call WaitUntilVBlank
    ld b, 64
    call PhysicalCursorSubX
    jp PickingItem.loop

    .right
    ld a, [wNewKeys]
    and a, PAD_RIGHT
    jr z, HandleItemPickerBPress
	
	ld a, [wCursor]
    and %00000001
    jr nz, HandleItemPickerBPress

    ld b, 1
    call LogicalCursorAdd

    call WaitUntilVBlank
    ld b, 64
    call PhysicalCursorAddX
    jp PickingItem.loop
HandleItemPickerBPress: ; player can press B to cancel/return to main command menu
	ld a, [wNewKeys]
    and a, PAD_B
    jp nz, InitCommandPhase
HandleItemPickerAPress:
	ld a, [wNewKeys]
    and a, PAD_A
    jp z, PickingItem.loop

    ; set hl to wInventory item index based off wCursor
    ; a added to itself so offset will go to the right index
    ; ex. wCursor=1 -> add 2 to get item index of next item
    ld hl, wInventory
    ld a, [wCursor]
    add a
    add l
    ld l, a

    ld a, [hl]
    cp INONE
    jp z, PickingItem.loop

   	push hl
    call HideCursor
    pop hl

    call ClearBottomUI
    call UseItemBattle

    ld a, [wFleeing]
    cp 1
    jp z, EscapeBattle
	jp CheckEnemyDied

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