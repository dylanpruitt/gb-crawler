INCLUDE "hardware.inc"
INCLUDE "src/charmap.inc"

SECTION "Win Screen", ROM0

InitWinScreen::
	halt
	call HideCursor

	; Turn the LCD off
	ld a, 0
	ld [rLCDC], a

	ld de, $0C
    ld hl, $9800
    ld c, 18
	.clearTilemap
	ld a, $00
	REPT 20
		ld [hli], a
	ENDR
	add hl, de
	dec c
	ld a, c
	cp 0
	jr nz, .clearTilemap

	ld a, 1
	ld [rVBK], a

	ld de, $14
    ld hl, $9803
    ld c, 13
	.clearTilemapAttrs
	ld a, $00
	REPT 12
		ld [hli], a
	ENDR
	add hl, de
	dec c
	ld a, c
	cp 0
	jr nz, .clearTilemapAttrs

	ld a, 0
	ld [rVBK], a

	; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a

    ld de, Palettes.UI
	ld hl, wPaletteTargetRGB888
	call GetTargetPaletteRGBValues
	ld a, %10000000
	ld [wBGPIToSet], a
	ld a, 4
    ld [wNumColorsToFade], a
	call BGPaletteFadeOut

    ; TODO for testing, probably don't need to reinitialize in finished game
    ld a, 3
    ld [wTextSpeed], a

    ld de, Text.line1
	ld hl, $9821
	call DrawTypewriterText

	ld de, Text.line2
	ld hl, $9841
	call DrawTypewriterText

	ld de, Text.line3
	ld hl, $9861
	call DrawTypewriterText

	ld de, Text.line4
	ld hl, $99E1
	call DrawText

	ld de, Text.line5
	ld hl, $9A02
	call DrawText

WinScreenLoop:
    halt
    call UpdateKeys
CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, WinScreenLoop

	ld a, %10000000
	ld [wBGPIToSet], a
	ld a, 8
	ld [wNumColorsToFade], a
	call BGPaletteFadeIn

	jp EntryPoint
	
Text:
	setcharmap main
	.line1 db "congrats! you beat", END_STRING_CHAR
	.line2 db "the demo. i hope", END_STRING_CHAR
	.line3 db "you enjoyed it.", END_STRING_CHAR
	.line4 db "press a to return", END_STRING_CHAR
	.line5 db "to title screen", END_STRING_CHAR