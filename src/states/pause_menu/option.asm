INCLUDE "hardware.inc"

SECTION "Option Submenu", ROM0
OptionInit::
	xor a
	ld [wRepeatEnabled], a

	ld a, [wTextSpeed]
	ld [wCursor], a

	; clean up tiles from main pause menu
	ld a, $02
	ld hl, $99AB
	ld [hli], a
	ld [hli], a
	ld [hli], a

	ld hl, $9A2A
	ld [hl], $06

	ld de, PauseMenuText.uiOption
	ld hl, $99A1
	call DrawText

	ld de, PauseMenuText.textSpeed
	ld hl, $99C1
	call DrawText

	ld de, PauseMenuText.textSpeed2
	ld hl, $99E3
	call DrawText
	
	ld a, 120
	ld [wCursorY], a
	ld a, 48
	ld [wCursorX], a
	call DrawCursor
OptionMain:
   halt
   call UpdateKeys
CheckLeft:
    ld a, [wNewKeys]
    and a, PAD_LEFT
    jr z, CheckRight
HandleLeft:
	ld a, [wCursor]
	cp 1
	jr z, OptionMain

	ld b, 1
	call LogicalCursorSub
	ld b, 16
	call PhysicalCursorSubX

	jr ShowTextSpeedExample

CheckRight:
	ld a, [wNewKeys]
    and a, PAD_RIGHT
    jr z, CheckA
HandleRight:
	ld a, [wCursor]
	cp 5
	jr z, OptionMain

	ld b, 1
	call LogicalCursorAdd
	ld b, 16
	call PhysicalCursorAddX

	jr ShowTextSpeedExample

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB

	ld a, [wCursor]
	ld [wTextSpeed], a

	call ClearBottomRow

	ld de, PauseMenuText.savedTextSpeed
	ld hl, $9A01
	call DrawText

	jr OptionMain
CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jr z, OptionMain

	call HideCursor
	call ClearBottomUI
	jp Main

; Temporarily changes wTextSpeed to show player what that'd look like in typewriter text
ShowTextSpeedExample:
	call ClearBottomRow

	ld a, [wTextSpeed]
	push af
	ld a, [wCursor]
	ld [wTextSpeed], a

	ld de, PauseMenuText.testMessage
	ld hl, $9A01
	call DrawTypewriterText

	pop af
	ld [wTextSpeed], a
	
	jp OptionMain

ClearBottomRow:
	ld hl, $9A01
	ld c, 18

	.loop
	xor a
	ld [hli], a
	dec c
	ld a, c
	cp 0
	jr nz, .loop

	ret