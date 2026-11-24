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


SECTION "Shop Menu", ROM0
ShopMenuInit::
	xor a
	ld [wRepeatEnabled], a
	ld [wCursor], a

	call ClearBottomUI

	ld hl, $99AA
	ld [hl], $01
	ld hl, $99CA
	ld [hl], $04
	ld hl, $99EA
	ld [hl], $04
	ld hl, $9A0A
	ld [hl], $04
	ld hl, $9A2A
	ld [hl], $05

	ld de, ShopMenuText.shopIntro
	ld hl, $99C1
	call DrawText

	ld de, BattleText.uiCmd
	ld hl, $99AB
	call DrawText

	ld de, ShopMenuText.uiBuy
	ld hl, $99CB
	call DrawText

	ld de, ShopMenuText.uiTalk
	ld hl, $99EB
	call DrawText

	ld de, ShopMenuText.uiExit
	ld hl, $9A0B
	call DrawText

	ld a, 112
	ld [wCursorY], a
	ld a, 80
	ld [wCursorX], a
	call DrawCursor
ShopMenuMain:
   halt
   call UpdateKeys
CheckUp:
   ld a, [wNewKeys]
   and a, PAD_UP
   jr z, CheckDown
HandleUp:
	ld a, [wCursor]
	cp 0
	jr z, ShopMenuMain

	ld b, 1
	call LogicalCursorSub
	ld b, 8
	call PhysicalCursorSubY

	jr ShopMenuMain

CheckDown:
	ld a, [wNewKeys]
   and a, PAD_DOWN
   jr z, CheckA
HandleDown:
	ld a, [wCursor]
	cp 2
	jr z, ShopMenuMain

	ld b, 1
	call LogicalCursorAdd
	ld b, 8
	call PhysicalCursorAddY

	jr ShopMenuMain

MainCheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, MainCheckB

	call ClearBottomUI
	call ClearLeftoverUI

	ld a, [wCursor]
	cp 0
	jr nz, .checkSave
	; TODO buy state: jp ItemInit ; 0
	.checkSave
	cp 1
	; TODO talk state: jp z, SaveMenuInit ; 1
	jr HandleStateExit ; 2

MainCheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jr z, ShopMenuMain
HandleStateExit:
	; TODO add fade out and stuff for when this gets UI stuff gets called from HandleRoom
	call HideCursor
	call ClearBottomUI
	call ClearLeftoverUI

	jp Main

; Removes 'CMD' text + stray menu tile from UI.
ClearLeftoverUI:
	ld a, $02
	ld hl, $99AB
	ld [hli], a
	ld [hli], a
	ld [hli], a

	ld hl, $9A2A
	ld [hl], $06
	ret