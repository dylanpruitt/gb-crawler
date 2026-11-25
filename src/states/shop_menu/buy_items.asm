INCLUDE "hardware.inc"

; states
; main
;	-> cursor goes up/down for state options
;	-> need to render brian
;	-> need to play shop theme
;	-> A+exit or B exits, otherwise A press selects that state
;	-> B press on substates goes back here
;	-> shop
;		-> display list of items (cursor selects)
;		-> A selects, can player afford?
;			-> yes: go to pickNum
;			-> no: display message "this ain't a charity!", wait for a press, back to shop state loop
;		-> pickNum
;			-> show UI to select num
;			-> L/R pick -1/+1, UP/DOWN is -5/+5? or maybe down to 1/up to max player could get?
;			-> B goes back to shop state
;	-> talk
;		-> maybe 2 or 3 messages from brian?
;		-> could cycle this in state somewhere, if not it's not that deep, doesn't need to be saved
;	-> exit
;		-> fade out and move player, then return to Main

;	temp layout? think this makes sense:
;	shop_menu.asm (main)
;	shop_items.asm (shop)
; 	pick_num_items.asm (pickNum)
;	talk.asm (talk)
;  exit.asm (exit)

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
	ret z

	ld b, 2
	call LogicalCursorSub

	call WaitUntilVBlank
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
	ret z

	ld b, 1
	call LogicalCursorSub

	call WaitUntilVBlank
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
	ret nz

	ld b, 2
	call LogicalCursorAdd

	call WaitUntilVBlank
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
	ret nz

	ld b, 1
	call LogicalCursorAdd

	call WaitUntilVBlank
	ld b, 72
	call PhysicalCursorAddX
	jr BuyMenuMain

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB

	call ClearBottomUI
	call ClearLeftoverUI

	ld a, [wCursor]
	cp 0
	jr nz, .checkTalk
	; TODO buy state: jp ItemInit ; 0
	.checkTalk
	cp 1
	jp z, HandleTalkState
	jr HandleStateExit

CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jp z, BuyMenuMain
HandleStateExit:
	; TODO add fade out and stuff for when this gets UI stuff gets called from HandleRoom
	call HideCursor
	call ClearBottomUI
	call ClearLeftoverUI

	jp ShopMenuInit