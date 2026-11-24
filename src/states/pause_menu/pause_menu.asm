INCLUDE "hardware.inc"

SECTION "Pause Menu", ROM0
PauseMenuInit::
	xor a
	ld [wRepeatEnabled], a
	ld [wCursor], a

	call DrawStatusUI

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

	ld de, BattleText.uiCmd
	ld hl, $99AB
	call DrawText

	ld de, BattleText.uiItem
	ld hl, $99CB
	call DrawText

	ld de, PauseMenuText.uiSave
	ld hl, $99EB
	call DrawText

	ld de, PauseMenuText.uiOption
	ld hl, $9A0B
	call DrawText

	ld a, 112
	ld [wCursorY], a
	ld a, 80
	ld [wCursorX], a
	call DrawCursor
PauseMenuMain:
   halt
   call UpdateKeys
MainCheckUp:
    ld a, [wNewKeys]
    and a, PAD_UP
    jr z, MainCheckDown
MainHandleUp:
	ld a, [wCursor]
	cp 0
	jr z, PauseMenuMain

	ld b, 1
	call LogicalCursorSub
	ld b, 8
	call PhysicalCursorSubY

	jr PauseMenuMain

MainCheckDown:
	ld a, [wNewKeys]
    and a, PAD_DOWN
    jr z, MainCheckA
MainHandleDown:
	ld a, [wCursor]
	cp 2
	jr z, PauseMenuMain

	ld b, 1
	call LogicalCursorAdd
	ld b, 8
	call PhysicalCursorAddY

	jr PauseMenuMain

MainCheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, MainCheckB

	call ClearBottomUI
	call ClearLeftoverUI

	ld a, [wCursor]
	cp 0
	jr nz, .checkSave
	jp ItemInit
	.checkSave
	cp 1
	jp z, SaveMenuInit
	jp OptionInit

MainCheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jr z, PauseMenuMain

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