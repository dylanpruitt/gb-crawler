INCLUDE "hardware.inc"
INCLUDE "src/constants.asm"
INCLUDE "src/utils.asm"

SECTION "Header", ROM0[$100]

	jp EntryPoint

	ds $150 - @, 0 ; make room for header

EntryPoint:
	; Do not turn the LCD off outside of VBlank
WaitVBlank:
	ld a, [rLY]
	cp 144
	jp c, WaitVBlank

	; Turn the LCD off
	ld a, 0
	ld [rLCDC], a

    ld de, Tiles
    ld hl, $9000
    ld bc, TilesEnd - Tiles
    call MemCopy

    ld de, Tilemap
    ld hl, $9800
    ld bc, TilemapEnd - Tilemap
    call MemCopy

    ; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON
    ld [rLCDC], a

    ; During the first (blank) frame, initialize display registers
    ld a, %11100100
    ld [rBGP], a

Done:
	jr Done


Tiles: INCBIN "assets/tileset.2bpp"
TilesEnd:

Tilemap:
	DB $00, $00, $08, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $15, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $1C, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $14, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $0B, $14, $0A, $0A, $0A, $0A, $0A, $0A, $11, $11, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $0B, $1F, $11, $11, $11, $11, $11, $16, $0F, $0B, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $0B, $1F, $1D, $09, $09, $09, $09, $0E, $0F, $0B, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $0B, $1F, $1D, $09, $09, $09, $09, $0E, $0F, $0B, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $0B, $1F, $1D, $09, $09, $09, $09, $0E, $0F, $0B, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $0B, $1F, $12, $12, $12, $12, $12, $13, $0F, $0B, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $0B, $17, $0A, $0A, $0A, $0A, $0A, $0A, $12, $12, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $20, $17, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $10, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $18, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $1A, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $00, $00, $08, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $0A, $04, $00, $00, $00, $00, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $01, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $03, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $04, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $08, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $04, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $08, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $04, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $08, 0,0,0,0,0,0,0,0,0,0,0,0
	DB $05, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $06, $07, 0,0,0,0,0,0,0,0,0,0,0,0
TilemapEnd:

DungeonMap:
	DB TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TNONE, TNONE, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TWALL, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TWALL, TWALL, TNONE, TNONE, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TNONE, TWALL, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TNONE, TWALL, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TNONE, TNONE, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TWALL, TNONE, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TWALL, TNONE, TNONE, TNONE, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TNONE, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
DungeonMapEnd:

SECTION "Globals", WRAM0
wGameState: db
wPlayerPosition: db
wPlayerDirection: db
