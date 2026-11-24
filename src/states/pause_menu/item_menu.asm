INCLUDE "hardware.inc"
INCLUDE "src/constants.inc"

SECTION "Item Submenu", ROM0
ItemInit::
	call CheckPlayerInventory
	ld a, b

	cp 1
	jr z, .hasItems
	; return to pause menu if player has no items
	call ClearBottomUI
	call HideCursor

	ld de, BattleText.uiNoItems
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	jp PauseMenuInit

	.hasItems
	xor a
	ld [wCursor], a

	ld a, 112
	ld [wCursorY], a
	ld a, 8
	ld [wCursorX], a
	call DrawCursor

	call DrawItemPicker
ItemMain:
   halt
   call UpdateKeys
CheckUp:
	ld a, [wNewKeys]
   and a, PAD_UP
   jr z, CheckLeft
HandleUp:
	ld a, [wCursor]
	and %00000010
	ret z

	ld b, 2
	call LogicalCursorSub

	call WaitUntilVBlank
	ld b, 8
	call PhysicalCursorSubY
	jr ItemMain

CheckLeft:
   ld a, [wNewKeys]
   and a, PAD_LEFT
   jr z, CheckDown
HandleLeft:
	ld a, [wCursor]
	and %00000001
	ret z

	ld b, 1
	call LogicalCursorSub

	call WaitUntilVBlank
	ld b, 64
	call PhysicalCursorSubX
	jr ItemMain

CheckDown:
   ld a, [wNewKeys]
   and a, PAD_DOWN
   jr z, CheckRight
HandleDown:
	ld a, [wCursor]
	and %00000010
	ret nz

	ld b, 2
	call LogicalCursorAdd

	call WaitUntilVBlank
	ld b, 8
	call PhysicalCursorAddY
	jr ItemMain

CheckRight:
	ld a, [wNewKeys]
   and a, PAD_RIGHT
   jr z, CheckA
HandleRight:
	ld a, [wCursor]
	and %00000001
	ret nz

	ld b, 1
	call LogicalCursorAdd

	call WaitUntilVBlank
	ld b, 64
	call PhysicalCursorAddX
	jr ItemMain

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB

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
   jp z, ItemMain

   push hl
   call HideCursor
   pop hl

   call ClearBottomUI
   call UseItemDungeon
   ; goes to ItemInit to reinitialize UI for item state
	jp ItemInit
CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jp z, ItemMain

	call HideCursor
	call ClearBottomUI
	jp PauseMenuInit
