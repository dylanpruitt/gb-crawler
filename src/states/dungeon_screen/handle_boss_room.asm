INCLUDE "hardware.inc"

SECTION "Boss Room Logic", ROM0
InitBossRoomPrompt::
	xor a
	ld [wCursor], a

	ld a, 128
	ld [wCursorY], a
	ld a, 32
	ld [wCursorX], a
	call DrawCursor

	ld de, DungeonText.bossIntro
	ld hl, $99C1
	call DrawText

	ld de, PauseMenuText.yes
	ld hl, $9A05
	call DrawText

	ld de, PauseMenuText.no
	ld hl, $9A0C
	call DrawText

BossRoomPromptMain:
	halt
	call UpdateKeys
CheckLeft:
	ld a, [wNewKeys]
	and a, PAD_LEFT
	jr z, CheckRight
HandleLeft:
	ld a, [wCursor]
	cp 0
	jr z, BossRoomPromptMain

	ld b, 1
	call LogicalCursorSub
	ld b, 56
	call PhysicalCursorSubX

	jr BossRoomPromptMain

CheckRight:
	ld a, [wNewKeys]
	and a, PAD_RIGHT
	jr z, CheckA
HandleRight:
	ld a, [wCursor]
	cp 1
	jr z, BossRoomPromptMain

	ld b, 1
	call LogicalCursorAdd
	ld b, 56
	call PhysicalCursorAddX

	jr BossRoomPromptMain

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB

	; wCursor handles yes (0)/no (1) prompts in this UI state
	; if user says no to a prompt, treat it like pressing B to cancel
	ld a, [wCursor]
	cp 0
	jr nz, HandleCancel

	; user pressed A + selected 'yes' - setup boss fight
	ld a, 3
	ld [wEnemyID], a
	ld a, 1
	ld [wFightingBoss], a
	call HideCursor
	jp InitBattle

CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jr z, BossRoomPromptMain
HandleCancel:
	call HideCursor
	call FadeInRoom
	call TurnPlayerAround	
	call FadeOutRoom
	jp Main