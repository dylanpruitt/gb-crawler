INCLUDE "hardware.inc"

SECTION "Map Screen Logic", ROM0
HandleMinimap::
	call WaitForOneVBlank
	xor a
	ld [rLCDC], a

	ld a, 7
	ld [rWX], a

	call DrawPlayerIcon
	call UpdateUnlockedTiles
	call UpdateVisitedTiles

	ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_ON | LCDC_WIN_9C00
    ld [rLCDC], a

    ; wait until player presses A or B, then close window
    .loop
    halt
    call UpdateKeys

    ld a, [wNewKeys]
    and a, PAD_A | PAD_B
    jr z, .loop

    ld a, 5
	ld [wVBlankCount], a
	call WaitForVBlankLoop

	halt
	call HidePlayerIcon

    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a
    ret