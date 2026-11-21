INCLUDE "src/constants.inc"
INCLUDE "src/utils/metasprite_macros.asm"
INCLUDE "src/utils/palette_macros.asm"

SECTION "Room Logic", ROM0

HandleRoom::
	ld a, [wPlayerPosition]
	cp $E6
	ret nz

	ld a, [wEnteredRooms]
	cp 1
	jp z, .alreadyVisited

	ld a, 1
	ld [wEnteredRooms], a

	ld de, ChestClosedMetasprite
	
	set_obj_palette %10000000, Palettes.monochromeUI
	render_metasprite 0, 72+16, 56+8

	ld a, 20
    ld [wVBlankCount], a
    call WaitForVBlankLoop

    ld de, ChestOpenMetasprite
	render_metasprite 0, 72+16, 56+8

	ld de, DungeonText.chestKey
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	ld a, [wDungeonKeys]
	inc a
	ld [wDungeonKeys], a

	jr .fade

	.alreadyVisited
	ld de, ChestOpenMetasprite

	set_obj_palette %10000000, Palettes.monochromeUI
	render_metasprite 0, 72+16, 56+8

	ld de, DungeonText.emptyChest
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	jr .fade

	.fade
	ld de, ChestOpenMetasprite
	bg_palette_fade_in %10001000
	hide_metasprite 0

	call ComputeTilesToRender
	call RenderDungeonView
	halt
	call ClearBottomUI

	bg_palette_fade_out %10001000, Palettes.dungeonA1
	ret