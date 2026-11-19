INCLUDE "hardware.inc"
INCLUDE "src/charmap.inc"
INCLUDE "src/audio/macros.asm"
INCLUDE "src/utils/cursor_macros.asm"
INCLUDE "src/utils/palette_macros.asm"

SECTION "VBlank Interrupt", ROM0[$0040]
VBlankInterrupt:
    jp VBlankHandler

SECTION "VBlank Handler", ROM0
VBlankHandler:
    push af
    push de
    push hl

    call UpdateAudio

    pop hl
    pop de
    pop af

    reti

SECTION "Header", ROM0[$100]

	jp EntryPoint

	ds $150 - @, 0 ; make room for header

EntryPoint::
	; Do not turn the LCD off outside of VBlank
	.waitVBlank
	ld a, [rLY]
	cp 144
	jp c, .waitVBlank

	; Turn the LCD off
	ld a, 0
	ld [rLCDC], a

	; Initialize tiles/tilemaps
	ld de, GoblinSprite
    ld hl, $8000
    ld bc, GoblinSpriteEnd - GoblinSprite
    call MemCopy

    ld de, CursorSprite
    ld bc, CursorSpriteEnd - CursorSprite
    call MemCopy

    ld de, ChestTiles
    ld bc, ChestTilesEnd - ChestTiles
    call MemCopy

    ld de, Tiles
    ld hl, $9000
    ld bc, TilesEnd - Tiles
    call MemCopy

    ld de, Tilemap
    ld hl, $9800
    ld bc, TilemapEnd - Tilemap
    call MemCopy

    ld de, MapScreenTilemap
    ld hl, $9C00
    ld bc, MapScreenTilemapEnd - MapScreenTilemap
    call MemCopy

    ; clear OAM
    xor a
    ld b, 160
    ld hl, STARTOF(OAM)
    call ClearOAM

    draw_cursor 48, 32

	; check if save file exists
	call CheckSaveData
	ld a, b
	ld [wSaveExists], a

	xor a
	ld [wCursor], a

    ; DrawText waits until VBlank to draw but LY doesn't go up if LCD is off, so it'd hang
    ; DrawTextUnsafe doesn't wait so that's why I use it here
    ld de, Text.title1
	ld hl, $9825
	call DrawTextUnsafe

	ld de, Text.newGame
	ld hl, $98C5
	call DrawTextUnsafe

	ld a, [wSaveExists]
	cp 0
	jp z, .title2
	ld de, Text.loadGame
	ld hl, $98E5
	call DrawTextUnsafe

	.title2
	ld de, Text.title2
	ld hl, $9A22
	call DrawTextUnsafe

	; During the first (blank) frame, initialize display registers
	set_bg_palette %10000000, Palettes.dungeonA1
	set_bg_palette %10001000, Palettes.monochromeUI
	set_obj_palette %10000000, Palettes.monochromeUI

	ld a, 1
	ld [rVBK], a

	ld de, TilemapAttr
    ld hl, $9800
    ld bc, TilemapAttrEnd - TilemapAttr
    call MemCopy

	ld a, 0
	ld [rVBK], a

    ; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a

    init_audio_engine
    
    ld a, IF_VBLANK
    ldh [rIE], a
    xor a
    ldh [rIF], a

    ei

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
	logical_cursor_sub 1
	physical_cursor_sub_y 8
CheckDown:
	ld a, [wNewKeys]
	and a, PAD_DOWN
	jr z, CheckStart
	
	ld a, [wSaveExists]
	ld b, a
	ld a, [wCursor] ; update cursor position
	xor b           ; only if wCursor = 0 / wSaveExists = 1
	cp 1
	jr nz, CheckStart
	logical_cursor_add 1
	physical_cursor_add_y 8
CheckStart:
	ld a, [wNewKeys]
	and a, PAD_START
	jr z, CheckSelect
	jp Init
CheckSelect:
	ld a, [wNewKeys]
	and a, PAD_SELECT
	jr z, TitleScreenLoop

	bg_palette_fade_in %10001000

	ld a, 10
	ld [wVBlankCount], a
	call WaitForVBlankLoop

	bg_palette_fade_out %10001000, Palettes.dungeonA2

	jp TitleScreenLoop
	
Text:
	setcharmap main
	.title1 db "crawler", END_STRING_CHAR
	.newGame db "new game", END_STRING_CHAR
	.loadGame db "load game", END_STRING_CHAR
	.title2 db "by dylan pruitt", END_STRING_CHAR

SECTION "Title State", WRAM0
wSaveExists: db