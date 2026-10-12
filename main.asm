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

    ld a, $93
    ld [wPlayerPosition], a

    call ClearBackground

    ; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON
    ld [rLCDC], a

    ; During the first (blank) frame, initialize display registers
    ld a, %11100100
    ld [rBGP], a

Done:
	jr Done

; Set all tiles in dungeon screen to blank dark gray tiles.
; Moves through a certain set of tiles each row ($03-$0E, $23-$2E,...,$183,$18E)
ClearBackground:
	ld hl, $9803 ; address at start of dungeon screen

	.resetA
	ld a, 0
	.row
	ld [hl], $0A
	inc hl
	inc a
	cp 12 ; keep setting tiles until hitting end of row
	jr nz, .row

	; add $14 to hl to set it to start of next row
	ld a, $14
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	; once program hits $99A3 it's gone past the tiles it needs to update
	; otherwise, go back to .row and render another row
	ld a, $A3
	cp l
	jr nz, .resetA
	ld a, $99
	cp h
	jr nz, .resetA

	ret

; Render dungeon facing north from wPlayerPosition.
RenderNorthView:

	.render1R
	; render tile to right of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $01)
	ld l, a
	adc HIGH(DungeonMap + $01)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R1D
	call Render1RWall
	jr .render1D

	.render1R1D
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	ld hl, DungeonMap - $0E
	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld hl, $9800 + wPlayerPosition - $1E
	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 2 out, if it's a wall
	ld hl, $9800 + wPlayerPosition - $2E
	ld a, [hl]
	cp a, TWALL
	jr nz, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld hl, $9800 + wPlayerPosition - $10
	ld a, [hl]
	cp a, TWALL
	; TODO replace with more complex middle stuff
	jp nz, .render1L
	call Render1DWall
	jp .render1L

	.render1L
	; render tile to left of player, if it's a wall
	ld hl, $9800 + wPlayerPosition - $01
	ld a, [hl]
	cp a, TWALL
	jp nz, .render1L1D
	call Render1LWall
	jp .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld hl, $9800 + wPlayerPosition - $11
	ld a, [hl]
	cp a, TWALL
	jp nz, .render1L2D
	call Render1L1DWall
	jp .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld hl, $9800 + wPlayerPosition - $21
	ld a, [hl]
	cp a, TWALL
	jp nz, .render1L3D
	call Render1L2DWall
	jp .end

	.render1L3D
	; render tile to left of player + 2 out, if it's a wall
	ld hl, $9800 + wPlayerPosition - $31
	ld a, [hl]
	cp a, TWALL
	jp nz, .end
	call Render1L3DWall

	.end
	ret

Render1RWall:
	ld hl, $9823
	ld [hl], $01
	ld hl, $9843
	ld [hl], $01
	ld hl, $9863
	ld [hl], $01
	ld hl, $9883
	ld [hl], $01
	ret
Render1R1DWall:
	ret
Render1R2DWall:
	ret
Render1R3DWall:
	ret
Render1DWall:
	ret
Render1LWall:
	ld hl, $9823
	ld [hl], $15
	ld hl, $9843
	ld [hl], $20
	ld hl, $9863
	ld [hl], $20
	ld hl, $9883
	ld [hl], $20
	ret
Render1L1DWall:
	ret
Render1L2DWall:
	ret
Render1L3DWall:
	ret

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
