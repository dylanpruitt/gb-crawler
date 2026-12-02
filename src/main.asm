INCLUDE "hardware.inc"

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

	; clear OAM
	xor a
	ld b, 160
	ld hl, STARTOF(OAM)
	call ClearOAM

	call InitEnemySprites
	call InitializeMiscSprites
	call InitShopSprite
	call InitializeTilemaps
	call InitializePalettes
	call InitializeTilemapAttributes

	; Turn the LCD on
	ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
	ld [rLCDC], a

	call InitAudioEngine
	
	ld a, IF_VBLANK
	ldh [rIE], a
	xor a
	ldh [rIF], a

	ei

	jp TitleScreenInit

InitializeMiscSprites:
	ld de, CursorSprite
	ld bc, CursorSpriteEnd - CursorSprite
	call MemCopy

	ld de, ChestTiles
	ld bc, ChestTilesEnd - ChestTiles
	call MemCopy

	ld de, PlayerIcon
	ld hl, $87C0
	ld bc, PlayerIconEnd - PlayerIcon
	call MemCopy

	ld de, Tiles
	ld hl, $9000
	ld bc, TilesEnd - Tiles
	call MemCopy

	ret

InitializeTilemaps:
	ld de, Tilemap
	ld hl, $9800
	ld bc, TilemapEnd - Tilemap
	call MemCopy

	ld de, MapScreenTilemap
	ld hl, $9C00
	ld bc, MapScreenTilemapEnd - MapScreenTilemap
	call MemCopy

	ret

InitializePalettes:
	ld a, %10000000
	ld [wBGPIToSet], a
	ld de, Palettes.allWhite
	call SetBGPalette

	ld a, %10001000
	ld [wBGPIToSet], a
	ld de, Palettes.allWhite
	call SetBGPalette

	ld a, %10010000
	ld [wBGPIToSet], a
	ld de, Palettes.dungeonA1
	call SetBGPalette

	ld a, %10011000
	ld [wBGPIToSet], a
	ld de, Palettes.dungeonA2
	call SetBGPalette

	ld a, %10100000
	ld [wBGPIToSet], a
	ld de, Palettes.dungeonA3
	call SetBGPalette

	ld a, %10101000
	ld [wBGPIToSet], a
	ld de, Palettes.minimapYellow
	call SetBGPalette

	ld a, %10000000
	ld [wOBPIToSet], a
	ld hl, Palettes.dungeonA1
	call SetOBJPalette

	ld a, %10111000
	ld [wOBPIToSet], a
	ld hl, Palettes.minimapYellow
	call SetOBJPalette

	ret

InitializeTilemapAttributes:
	ld a, 1
	ld [rVBK], a

	ld de, TilemapAttr
	ld hl, $9800
	ld bc, TilemapAttrEnd - TilemapAttr
	call MemCopy

	ld de, MapScreenTilemapAttr
	ld hl, $9C00
	ld bc, MapScreenTilemapAttrEnd - MapScreenTilemapAttr
	call MemCopy

	ld a, 0
	ld [rVBK], a

	ret