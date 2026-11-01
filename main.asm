INCLUDE "hardware.inc"
INCLUDE "src/charmap.inc"

SECTION "Header", ROM0[$100]

	jp EntryPoint

	ds $150 - @, 0 ; make room for header

EntryPoint::
	; Do not turn the LCD off outside of VBlank
WaitVBlank:
	ld a, [rLY]
	cp 144
	jp c, WaitVBlank

	; Turn the LCD off
	ld a, 0
	ld [rLCDC], a

	; Initialize tiles/tilemaps
	ld de, GoblinSprite
    ld hl, $8000
    ld bc, GoblinSpriteEnd - GoblinSprite
    call MemCopy

    ld de, CursorSprite
    ld hl, $8000 + GoblinSpriteEnd - GoblinSprite
    ld bc, CursorSpriteEnd - CursorSprite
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

    call DrawCursor
    ld hl, STARTOF(OAM) + 64
	ld a, 48 + 16 ; Y
	ld [hli], a
	ld a, 32 + 8 ; X
	ld [hl], a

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

    ; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a

    ; During the first (blank) frame, initialize display registers
    ld a, %11100100
    ld [rBGP], a
    ld a, %11100100
    ld [rOBP0], a

TitleScreenLoop:
    ld a, [rLY]
    cp 144
    jr nc, TitleScreenLoop
WaitVBlank2:
    ld a, [rLY]
    cp 144
    jr c, WaitVBlank2

    call UpdateKeys
CheckUp:
	ld a, [wNewKeys]
	and a, PAD_UP
	jr z, CheckDown
	
	ld a, [wCursor] ; update logical cursor position
	cp 1
	jr nz, CheckDown
	dec a
	ld [wCursor], a

	ld hl, STARTOF(OAM) + 64 ; update physical cursor position
	ld a, [hl]
	sub 8
	ld [hl], a
CheckDown:
	ld a, [wNewKeys]
	and a, PAD_DOWN
	jr z, CheckStart
	
	ld a, [wSaveExists]
	ld b, a
	ld a, [wCursor] ; update logical cursor position
	xor b           ; only if wCursor = 0 / wSaveExists = 1
	cp 1
	jr nz, CheckStart
	ld a, [wCursor]
	inc a
	ld [wCursor], a

	ld hl, STARTOF(OAM) + 64 ; update physical cursor position
	ld a, [hl]
	add 8
	ld [hl], a
CheckStart:
	ld a, [wNewKeys]
	and a, PAD_START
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