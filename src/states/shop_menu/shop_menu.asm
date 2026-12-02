INCLUDE "hardware.inc"

SECTION "Shop Menu", ROM0
ShopMenuInit::
	xor a
	ld [wRepeatEnabled], a
	ld [wCursor], a

	call ClearBottomUI

	ld a, 112
	ld [wCursorY], a
	ld a, 80
	ld [wCursorX], a
	call DrawCursor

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

	call RenderShopDesk

	ld a, %10000000
	ld [wOBPIToSet], a
	ld hl, Palettes.brian
	halt
	call SetOBJPalette

	ld a, HIGH(BrianMetasprite)
	ld [wMetaspriteAddress], a
	ld a, LOW(BrianMetasprite)
	ld [wMetaspriteAddress+1], a
	xor a
	ld [wOAMOffset], a
	ld a, 59
	ld [wYPosition], a
	ld a, 56
	ld [wXPosition], a
	call RenderMetasprite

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

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB

	call ClearBottomUI
	call ClearLeftoverUI

	ld a, [wCursor]
	cp 0
	jr nz, .checkTalk
	jp HandleBuyState
	.checkTalk
	cp 1
	jp z, HandleTalkState
	jr HandleStateExit

CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jr z, ShopMenuMain
HandleStateExit:
	call HideCursor
	call ClearBottomUI
	call ClearLeftoverUI

	xor a
	ld [wOAMOffset], a
	call HideMetasprite

	; cover up tile that would stand out during fade
	ld hl, $990B
	ld [hl], $0A

	call FadeInRoom
	call TurnPlayerAround
	call FadeOutRoom

	call StopPlayingAudio

	ld a, 1
	ld [wRepeatEnabled], a

	jp JpMain