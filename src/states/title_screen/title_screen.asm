INCLUDE "hardware.inc"
INCLUDE "src/charmap.inc"

SECTION "Title Screen Logic", ROM0
TitleScreenInit::
	; fade out UI/dungeon palettes
	ld de, Palettes.UI
	ld hl, wPaletteTargetRGB888
	call GetTargetPaletteRGBValues
	ld de, Palettes.dungeonA1
	call GetTargetPaletteRGBValues
	ld a, 8
    ld [wNumColorsToFade], a
    ld a, %10000000
	ld [wBGPIToSet], a
	call BGPaletteFadeOut

    ld a, 48
    ld [wCursorY], a
    ld a, 32
    ld [wCursorX], a
    call DrawCursor

	; check if save file exists
	call CheckSaveData
	ld a, b
	ld [wSaveExists], a

	xor a
	ld [wCursor], a

    ld de, Text.title1
	ld hl, $9825
	call DrawText

	ld de, Text.newGame
	ld hl, $98C5
	call DrawText

	ld a, [wSaveExists]
	cp 0
	jp z, .title2
	ld de, Text.loadGame
	ld hl, $98E5
	call DrawText

	.title2
	ld de, Text.title2
	ld hl, $9A22
	call DrawText
TitleScreenLoop:
    halt
    call UpdateKeys
CheckUp:
	ld a, [wNewKeys]
	and a, PAD_UP
	jr z, CheckDown
	
	ld a, [wCursor]
	cp 1
	jr nz, CheckDown

	ld b, 1
	call LogicalCursorSub
	ld b, 8
	call PhysicalCursorSubY
CheckDown:
	ld a, [wNewKeys]
	and a, PAD_DOWN
	jr z, CheckStartingGame
	
	ld a, [wSaveExists]
	ld b, a
	ld a, [wCursor] ; update cursor position
	xor b           ; only if wCursor = 0 / wSaveExists = 1
	cp 1
	jr nz, CheckStartingGame

	ld b, 1
	call LogicalCursorAdd
	ld b, 8
	call PhysicalCursorAddY
CheckStartingGame:
	ld a, [wNewKeys]
	and a, PAD_START | PAD_A
	jr z, TitleScreenLoop
	jp Init

Text:
	setcharmap main
	.title1 db "crawler", END_STRING_CHAR
	.newGame db "new game", END_STRING_CHAR
	.loadGame db "load game", END_STRING_CHAR
	.title2 db "by dylan pruitt", END_STRING_CHAR

SECTION "Title Screen State", WRAM0
wSaveExists: db