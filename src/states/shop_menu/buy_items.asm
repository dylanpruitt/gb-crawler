INCLUDE "hardware.inc"

SECTION "Buy Screen Logic", ROM0
HandleBuyState::
	xor a
	ld [wCursor], a

	call ClearBottomUI

	ld de, ShopMenuText.uiBuy
	ld hl, $99A1
	call DrawText

	ld de, ShopMenuText.item1
	ld hl, $99C2
	call DrawText

	ld de, ShopMenuText.item2
	ld hl, $99CB
	call DrawText

	ld de, ShopMenuText.item3
	ld hl, $99E2
	call DrawText

	ld de, ShopMenuText.item4
	ld hl, $99EB
	call DrawText

	ld de, BattleText.gold
	ld hl, $9A0C
	call DrawText

	ld a, 112
	ld [wCursorY], a
	ld a, 8
	ld [wCursorX], a
	call DrawCursor
BuyMenuMain:
   halt
   call UpdateKeys
CheckUp:
	ld a, [wNewKeys]
   and a, PAD_UP
   jr z, CheckLeft
HandleUp:
	ld a, [wCursor]
	and %00000010
	jr z, BuyMenuMain

	ld b, 2
	call LogicalCursorSub

	halt
	ld b, 8
	call PhysicalCursorSubY
	jr BuyMenuMain

CheckLeft:
   ld a, [wNewKeys]
   and a, PAD_LEFT
   jr z, CheckDown
HandleLeft:
	ld a, [wCursor]
	and %00000001
	jr z, BuyMenuMain

	ld b, 1
	call LogicalCursorSub

	halt
	ld b, 72
	call PhysicalCursorSubX
	jr BuyMenuMain

CheckDown:
   ld a, [wNewKeys]
   and a, PAD_DOWN
   jr z, CheckRight
HandleDown:
	ld a, [wCursor]
	and %00000010
	jr nz, BuyMenuMain

	ld b, 2
	call LogicalCursorAdd

	halt
	ld b, 8
	call PhysicalCursorAddY
	jr BuyMenuMain

CheckRight:
	ld a, [wNewKeys]
   and a, PAD_RIGHT
   jr z, CheckA
HandleRight:
	ld a, [wCursor]
	and %00000001
	jr nz, BuyMenuMain

	ld b, 1
	call LogicalCursorAdd

	halt
	ld b, 72
	call PhysicalCursorAddX
	jr BuyMenuMain

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB

	jr CheckIfPlayerCanAffordItem

CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jp z, BuyMenuMain
	jp ShopMenuInit

CheckIfPlayerCanAffordItem:
	ld a, [wCursor]
	cp 0
	jr nz, .other
	; b is item price - 3 gold if player picked herb, 5 for everything else
	ld b, 3
	jr .next

	.other
	ld b, 5

	.next
	ld a, [wPlayer.gold]
	cp b
	jp nc, HandlePickNumItems

	; if player can't afford item, print a message and return to HandleBuyState
	ld a, [wTalkState]
	and %00000001

	cp 0
	jr nz, .1
	ld de, ShopMenuText.broke1
	jr .print

	.1
	ld de, ShopMenuText.broke2

	.print
	; update wTalkState
	ld a, [wTalkState]
	inc a
	ld [wTalkState], a

	call ClearBottomUI
	call HideCursor

	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	jp HandleBuyState