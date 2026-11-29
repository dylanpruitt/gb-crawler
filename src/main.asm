INCLUDE "hardware.inc"
INCLUDE "src/charmap.inc"
INCLUDE "src/audio/macros.asm"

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

	call InitEnemySprites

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

	; initialize palettes
	ld a, %10000000
	ld [wBGPIToSet], a
	ld hl, Palettes.dungeonA1
	call SetBGPalette

	ld a, %10001000
	ld [wBGPIToSet], a
	ld hl, Palettes.monochromeUI
	call SetBGPalette

	ld a, %10010000
	ld [wBGPIToSet], a
	ld hl, Palettes.dungeonA1
	call SetBGPalette

	ld a, %10011000
	ld [wBGPIToSet], a
	ld hl, Palettes.dungeonA2
	call SetBGPalette

	ld a, %10100000
	ld [wBGPIToSet], a
	ld hl, Palettes.dungeonA3
	call SetBGPalette

	ld a, %10101000
	ld [wBGPIToSet], a
	ld hl, Palettes.minimapYellow
	call SetBGPalette

	ld a, %10000000
	ld [wOBPIToSet], a
	ld hl, Palettes.dungeonA1
	call SetOBJPalette

	ld a, %10111000
	ld [wOBPIToSet], a
	ld hl, Palettes.minimapYellow
	call SetOBJPalette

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

    ; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a

    call InitAudioEngine
    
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

	ld b, 1
	call LogicalCursorSub
	ld b, 8
	call PhysicalCursorSubY
CheckDown:
	ld a, [wNewKeys]
	and a, PAD_DOWN
	jr z, CheckStart
	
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
	and a, PAD_START + PAD_A
	jr z, TitleScreenLoop
	jp Init
	
Text:
	setcharmap main
	.title1 db "crawler", END_STRING_CHAR
	.newGame db "new game", END_STRING_CHAR
	.loadGame db "load game", END_STRING_CHAR
	.title2 db "by dylan pruitt", END_STRING_CHAR

SECTION "Title State", WRAM0
wSaveExists: db