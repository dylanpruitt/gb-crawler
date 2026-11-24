INCLUDE "hardware.inc"

SECTION "Save Submenu State", WRAM0
wSaveMenuState:: db

SECTION "Save Submenu", ROM0
SaveMenuInit::
	xor a
	ld [wRepeatEnabled], a
	ld [wSaveMenuState], a
	ld [wCursor], a

	ld de, PauseMenuText.uiSave
	ld hl, $99A1
	call DrawText

	ld de, PauseMenuText.saveGame
	ld hl, $99C1
	call DrawText

	ld de, PauseMenuText.yes
	ld hl, $99E5
	call DrawText

	ld de, PauseMenuText.no
	ld hl, $99EC
	call DrawText
	
	ld a, 120
	ld [wCursorY], a
	ld a, 32
	ld [wCursorX], a
	call DrawCursor
SaveMenuMain:
   halt
   call UpdateKeys
CheckLeft:
    ld a, [wNewKeys]
    and a, PAD_LEFT
    jr z, CheckRight
HandleLeft:
	ld a, [wCursor]
	cp 0
	jr z, SaveMenuMain

	ld b, 1
	call LogicalCursorSub
	ld b, 56
	call PhysicalCursorSubX

	jr SaveMenuMain

CheckRight:
	ld a, [wNewKeys]
    and a, PAD_RIGHT
    jr z, CheckA
HandleRight:
	ld a, [wCursor]
	cp 1
	jr z, SaveMenuMain

	ld b, 1
	call LogicalCursorAdd
	ld b, 56
	call PhysicalCursorAddX

	jr SaveMenuMain

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB

	; wCursor handles yes (0)/no (1) prompts in this UI state
	; if user says no to a prompt, treat it like pressing B to cancel
	ld a, [wCursor]
	cp 0
	jr nz, HandleCancel

	; wSaveMenuState=0 - player presses A to try saving game
	; wSaveMenuState=1 - player presses A to confirm save overwrite
	ld a, [wSaveMenuState]
	cp 0
	jr z, CheckSave
	jr SaveGame

	jr SaveMenuMain
CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jr z, SaveMenuMain
HandleCancel:
	; if prompted to overwrite save file (wSaveMenuState = 1)
	; return to main save menu state, otherwise exit to pause menu
	ld a, [wSaveMenuState]
	cp 0
	jp nz, SaveMenuInit

	call HideCursor
	call ClearBottomUI
	jp PauseMenuInit

CheckSave:
	call CheckSaveData
	ld a, b
	cp 0
	jr z, SaveGame

	call ClearBottomUI
	call HideCursor

	ld de, PauseMenuText.confirmOverwrite
	ld hl, $99C1
	call DrawTypewriterText

	ld de, PauseMenuText.yes
	ld hl, $9A05
	call DrawText

	ld de, PauseMenuText.no
	ld hl, $9A0C
	call DrawText

	ld a, 128
	ld [wCursorY], a
	ld a, 32
	ld [wCursorX], a
	call DrawCursor

	ld a, $01
	ld [wSaveMenuState], a

	jp SaveMenuMain

SaveGame:
	call SetSaveData

	call ClearBottomUI
	call HideCursor

	ld de, PauseMenuText.savedGame
	ld hl, $99C1
	call DrawText
	call WaitForAPress

	jp PauseMenuInit