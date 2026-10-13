INCLUDE "hardware.inc"
INCLUDE "src/constants.asm"
INCLUDE "src/input.asm"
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

    ld a, DNORTH
    ld [wPlayerDirection], a

    ld a, 30
    ld [wFrameCounter], a

    call RenderDungeonView

    ; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON
    ld [rLCDC], a

    ; During the first (blank) frame, initialize display registers
    ld a, %11100100
    ld [rBGP], a

Main:
    ld a, [rLY]
    cp 144
    jr nc, Main
WaitVBlank2:
    ld a, [rLY]
    cp 144
    jr c, WaitVBlank2

    call RenderDungeonView
    ; Check the current keys every frame and move left or right.
    call UpdateKeys

    ; First, check if the left button is pressed.
CheckLeft:
    ld a, [wCurKeys]
    and a, PAD_LEFT
    jr z, CheckRight
Left:
	ld a, [wPlayerDirection]

    ; facing north -> face west
    cp a, DNORTH
    jr nz, .west
    ld a, DWEST
    ld [wPlayerDirection], a
    jr .end

    .west
    ; facing west -> face south
    cp a, DWEST
    jr nz, .south
    ld a, DSOUTH
    ld [wPlayerDirection], a
    jr .end

    .south
    ; facing south -> face east
    cp a, DSOUTH
    jr nz, .east
    ld a, DEAST
    ld [wPlayerDirection], a
    jr .end

    .east
    ; facing east -> face north
    cp a, DEAST
    jr nz, .end
    ld a, DNORTH
    ld [wPlayerDirection], a
	
	.end
    jp Main

; Then check the right button.
CheckRight:
    ld a, [wCurKeys]
    and a, PAD_RIGHT
    jp z, Main
Right:
	ld a, [wPlayerDirection]

    ; facing north -> face east
    cp a, DNORTH
    jr nz, .west
    ld a, DEAST
    ld [wPlayerDirection], a
    jr .end

    .west
    ; facing east -> face south
    cp a, DEAST
    jr nz, .south
    ld a, DSOUTH
    ld [wPlayerDirection], a
    jr .end

    .south
    ; facing south -> face west
    cp a, DSOUTH
    jr nz, .east
    ld a, DWEST
    ld [wPlayerDirection], a
    jr .end

    .east
    ; facing west -> face north
    cp a, DWEST
    jr nz, .end
    ld a, DNORTH
    ld [wPlayerDirection], a

    .end
    jp Main

; Updates the dungeon screen, rendering dungeon based on what direction the player is looking.
RenderDungeonView:

	call ClearBackground

	ld a, [wPlayerDirection]
	cp DNORTH
	jr nz, .west
	call RenderNorthView
	jr .end

	.west
	cp DWEST
	jr nz, .south
	call RenderWestView
	jr .end
	
	.south
	cp DSOUTH
	jr nz, .east
	call RenderSouthView
	jr .end

	.east
	cp DEAST
	jr nz, .end
	call RenderEastView

	.end
    ret

; Set all tiles in dungeon screen to blank dark gray tiles.
; Moves through a certain set of tiles each row ($03-$0E, $23-$2E,...,$183-$18E)
; Modifies a/c/de/hl.
ClearBackground:
	ld hl, $9803 ; address at start of dungeon screen
	ld a, $0A ; store tile value to update
	ld c, 13 ; number of rows to update
	ld de, $14 ; store offset constant for next row

	.loop:
	REPT 12
	ld [hl+], a
	ENDR

	add hl, de
	dec c
	jr nz, .loop
	ret

; Render dungeon facing north from wPlayerPosition.
RenderNorthView:
	assert LOW(DungeonMap) == 0, "DungeonMap must be aligned for fast access!"
    ld h, HIGH(wDungeonMap)

    .render1R
	; render tile to right of player, if it's a wall
 	ld a, [wPlayerPosition]
    inc a
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1D
    call Render1RWall
	jr .render1D

	.render1R1D
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $10
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $20
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L2DRight
	call Render2DWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, [wPlayerPosition]
    sub a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $30
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
    dec a
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .end
	call Render1L3DWall

	.end
	ret

; Render dungeon facing west from wPlayerPosition.
RenderWestView:

	.render1R
	; render tile to right of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $10)
	ld l, a
	adc HIGH(DungeonMap - $10)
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
	add LOW(DungeonMap - $11)
	ld l, a
	adc HIGH(DungeonMap - $11)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $12)
	ld l, a
	adc HIGH(DungeonMap - $12)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $13)
	ld l, a
	adc HIGH(DungeonMap - $13)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $01)
	ld l, a
	adc HIGH(DungeonMap - $01)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0F)
	ld l, a
	adc HIGH(DungeonMap + $0F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0E)
	ld l, a
	adc HIGH(DungeonMap + $0E)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0D)
	ld l, a
	adc HIGH(DungeonMap + $0D)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $02)
	ld l, a
	adc HIGH(DungeonMap - $02)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL

	jr nz, .render1L2DRight
	call Render2DWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0E)
	ld l, a
	adc HIGH(DungeonMap + $0E)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0D)
	ld l, a
	adc HIGH(DungeonMap + $0D)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $03)
	ld l, a
	adc HIGH(DungeonMap - $03)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $12)
	ld l, a
	adc HIGH(DungeonMap - $12)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $13)
	ld l, a
	adc HIGH(DungeonMap - $13)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $11)
	ld l, a
	adc HIGH(DungeonMap - $11)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $12)
	ld l, a
	adc HIGH(DungeonMap - $12)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $13)
	ld l, a
	adc HIGH(DungeonMap - $13)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $10)
	ld l, a
	adc HIGH(DungeonMap + $10)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0F)
	ld l, a
	adc HIGH(DungeonMap + $0F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0E)
	ld l, a
	adc HIGH(DungeonMap + $0E)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0D)
	ld l, a
	adc HIGH(DungeonMap + $0D)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .end
	call Render1L3DWall

	.end
	ret

; Render dungeon facing south from wPlayerPosition.
RenderSouthView:

	.render1R
	; render tile to right of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $01)
	ld l, a
	adc HIGH(DungeonMap - $01)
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
	add LOW(DungeonMap + $0F)
	ld l, a
	adc HIGH(DungeonMap + $0F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $1F)
	ld l, a
	adc HIGH(DungeonMap + $1F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $2F)
	ld l, a
	adc HIGH(DungeonMap + $2F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $10)
	ld l, a
	adc HIGH(DungeonMap + $10)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $11)
	ld l, a
	adc HIGH(DungeonMap + $11)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $21)
	ld l, a
	adc HIGH(DungeonMap + $21)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $31)
	ld l, a
	adc HIGH(DungeonMap + $31)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $20)
	ld l, a
	adc HIGH(DungeonMap + $20)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL

	jr nz, .render1L2DRight
	call Render2DWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $21)
	ld l, a
	adc HIGH(DungeonMap + $21)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $31)
	ld l, a
	adc HIGH(DungeonMap + $31)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $30)
	ld l, a
	adc HIGH(DungeonMap + $30)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $1F)
	ld l, a
	adc HIGH(DungeonMap + $1F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $2F)
	ld l, a
	adc HIGH(DungeonMap + $2F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $0F)
	ld l, a
	adc HIGH(DungeonMap + $0F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $1F)
	ld l, a
	adc HIGH(DungeonMap + $1F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $2F)
	ld l, a
	adc HIGH(DungeonMap + $2F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $01)
	ld l, a
	adc HIGH(DungeonMap + $01)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $11)
	ld l, a
	adc HIGH(DungeonMap + $11)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $21)
	ld l, a
	adc HIGH(DungeonMap + $21)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $31)
	ld l, a
	adc HIGH(DungeonMap + $31)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .end
	call Render1L3DWall

	.end
	ret

; Render dungeon facing east from wPlayerPosition.
RenderEastView:

	.render1R
	; render tile to right of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $10)
	ld l, a
	adc HIGH(DungeonMap + $10)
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
	add LOW(DungeonMap + $11)
	ld l, a
	adc HIGH(DungeonMap + $11)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $12)
	ld l, a
	adc HIGH(DungeonMap + $12)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $13)
	ld l, a
	adc HIGH(DungeonMap + $13)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $01)
	ld l, a
	adc HIGH(DungeonMap + $01)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0F)
	ld l, a
	adc HIGH(DungeonMap - $0F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0E)
	ld l, a
	adc HIGH(DungeonMap - $0E)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0D)
	ld l, a
	adc HIGH(DungeonMap - $0D)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $02)
	ld l, a
	adc HIGH(DungeonMap + $02)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL

	jr nz, .render1L2DRight
	call Render2DWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0E)
	ld l, a
	adc HIGH(DungeonMap - $0E)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0D)
	ld l, a
	adc HIGH(DungeonMap - $0D)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $03)
	ld l, a
	adc HIGH(DungeonMap + $03)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $12)
	ld l, a
	adc HIGH(DungeonMap + $12)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $13)
	ld l, a
	adc HIGH(DungeonMap + $13)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $11)
	ld l, a
	adc HIGH(DungeonMap + $11)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $12)
	ld l, a
	adc HIGH(DungeonMap + $12)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap + $13)
	ld l, a
	adc HIGH(DungeonMap + $13)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $10)
	ld l, a
	adc HIGH(DungeonMap - $10)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0F)
	ld l, a
	adc HIGH(DungeonMap - $0F)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0E)
	ld l, a
	adc HIGH(DungeonMap - $0E)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add LOW(DungeonMap - $0D)
	ld l, a
	adc HIGH(DungeonMap - $0D)
	sub l
	ld h, a

	ld a, [hl]
	cp a, TWALL
	jr nz, .end
	call Render1L3DWall

	.end
	ret


Render1RWall:
	ld hl, $982E
	ld [hl], $1C
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $10

	ld a, $6E
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $1A

	ret

Render1R1DWall:
	ld hl, $982E
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $10

	ld a, $6E
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $12

	ret

Render1R2DWall:
	ld hl, $986E
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0B

	ld a, $2E
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $12

	ret

Render1R3DWall:
	ld hl, $988E
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $09

	ld a, $EE
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $990E
	ld [hl], $12

	ret

Render1DWall:
	ld hl, $9824

	ld a, 0
	.topBorder
	ld [hl], $11
	inc hl
	inc a
	cp 10 ; keep setting tiles until hitting end of row
	jr nz, .topBorder

	; add $16 to hl to set it to start of next row
	ld a, $16
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	.row ; need to set a to 0 at the start of each row
	ld a, 0
	.col
	ld [hl], $0C
	inc hl
	inc a
	cp 10 ; keep setting tiles until hitting end of row
	jr nz, .col

	; add $16 to hl to set it to start of next row
	ld a, $16
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	; once program hits $9964 it's gone past the tiles it needs to update
	; otherwise, go back to .row and render another row
	ld a, $64
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld a, 0
	.bottomBorder
	ld [hl], $12
	inc hl
	inc a
	cp 10 ; keep setting tiles until hitting end of row
	jr nz, .bottomBorder

	ret

Render1LWall:
	ld hl, $9823
	ld [hl], $15
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $20

	ld a, $63
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $18

	ret

Render1L1DWall:
	ld hl, $9823
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $20

	ld a, $63
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $12

	ret

Render1L2DWall:
	ld hl, $9863
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0B

	ld a, $23
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $12

	ret

Render1L3DWall:
	ld hl, $9883
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $09

	ld a, $E3
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $9903
	ld [hl], $12

	ret

Render1L1DWallMiddle:
	ld hl, $9844
	ld [hl], $14
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0B

	ld a, $44
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $17

	ld hl, $9865
	ld [hl], $14
	.row2
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $1F

	ld a, $25
	cp l
	jr nz, .row2
	ld a, $99
	cp h
	jr nz, .row2

	ld [hl], $17

	ret

Render1L2DWallMiddle:
	ld hl, $9864
	ld [hl], $11
	inc hl
	ld [hl], $11
	.row
	; add $1F to hl to set it to next row
	ld a, $1F
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0B
	inc hl
	ld [hl], $0B

	ld a, $05
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld hl, $9924
	ld [hl], $12
	inc hl
	ld [hl], $12

	ret

Render1L3DWallMiddle:
	ld hl, $9884
	ld [hl], $11
	inc hl
	ld [hl], $11
	.row
	; add $1F to hl to set it to next row
	ld a, $1F
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $09
	inc hl
	ld [hl], $09

	ld a, $E5
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $9904
	ld [hl], $12
	inc hl
	ld [hl], $12

	ret

Render2DWall:
	ld hl, $9866

	ld a, 0
	.topBorder
	ld [hl], $11
	inc hl
	inc a
	cp 6 ; keep setting tiles until hitting end of row
	jr nz, .topBorder

	; add $1A to hl to set it to start of next row
	ld a, $1A
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	.row ; need to set a to 0 at the start of each row
	ld a, 0
	.col
	ld [hl], $0B
	inc hl
	inc a
	cp 6 ; keep setting tiles until hitting end of row
	jr nz, .col

	; add $1A to hl to set it to start of next row
	ld a, $1A
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	; once program hits $9926 it's gone past the tiles it needs to update
	; otherwise, go back to .row and render another row
	ld a, $26
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld a, 0
	.bottomBorder
	ld [hl], $12
	inc hl
	inc a
	cp 6 ; keep setting tiles until hitting end of row
	jr nz, .bottomBorder

	ret

Render1R1DWallMiddle:
	ld hl, $984D
	ld [hl], $1B
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0B

	ld a, $4D
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld [hl], $19

	ld hl, $986C
	ld [hl], $1B
	.row2
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0F

	ld a, $2C
	cp l
	jr nz, .row2
	ld a, $99
	cp h
	jr nz, .row2

	ld [hl], $19

	ret

Render1R2DWallMiddle:
	ld hl, $986C
	ld [hl], $11
	inc hl
	ld [hl], $11
	.row
	; add $1F to hl to set it to next row
	ld a, $1F
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0B
	inc hl
	ld [hl], $0B

	ld a, $0D
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld hl, $992C
	ld [hl], $12
	inc hl
	ld [hl], $12

	ret

Render1R3DWallMiddle:
	ld hl, $988C
	ld [hl], $11
	inc hl
	ld [hl], $11
	.row
	; add $1F to hl to set it to next row
	ld a, $1F
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $09
	inc hl
	ld [hl], $09

	ld a, $ED
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $990C
	ld [hl], $12
	inc hl
	ld [hl], $12

	ret

Render1L2DWallRight:
	ld hl, $9886
	ld [hl], $13
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $1E

	ld a, $E6
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $9906
	ld [hl], $16

	ret

Render1L3DWallRight:
	ld hl, $9886
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $1D

	ld a, $E6
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $9906
	ld [hl], $12

	ret

Render3DWall:
	ld hl, $9887

	ld a, 0
	.topBorder
	ld [hl], $11
	inc hl
	inc a
	cp 4 ; keep setting tiles until hitting end of row
	jr nz, .topBorder

	; add $1C to hl to set it to start of next row
	ld a, $1C
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	.row ; need to set a to 0 at the start of each row
	ld a, 0
	.col
	ld [hl], $09
	inc hl
	inc a
	cp 4 ; keep setting tiles until hitting end of row
	jr nz, .col

	; add $1C to hl to set it to start of next row
	ld a, $1C
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	; once program hits $9907 it's gone past the tiles it needs to update
	; otherwise, go back to .row and render another row
	ld a, $07
	cp l
	jr nz, .row
	ld a, $99
	cp h
	jr nz, .row

	ld a, 0
	.bottomBorder
	ld [hl], $12
	inc hl
	inc a
	cp 4 ; keep setting tiles until hitting end of row
	jr nz, .bottomBorder

	ret

Render1R2DWallLeft:
	ld hl, $988B
	ld [hl], $16
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0E

	ld a, $EB
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $990B
	ld [hl], $13

	ret

Render1R3DWallLeft:
	ld hl, $988B
	ld [hl], $11
	.row
	; add $20 to hl to set it to next row
	ld a, $20
	add l
	ld l, a
	adc h
	sub l
	ld h, a

	ld [hl], $0D

	ld a, $EB
	cp l
	jr nz, .row
	ld a, $98
	cp h
	jr nz, .row

	ld hl, $990B
	ld [hl], $12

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
	DB TWALL, TNONE, TWALL, TWALL, TWALL, TNONE, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TNONE, TNONE, TWALL, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TWALL, TNONE, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TNONE, TNONE, TWALL, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TNONE, TNONE, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TWALL, TNONE, TNONE, TNONE, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TWALL, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TNONE, TNONE, TNONE, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
	DB TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL, TWALL,
DungeonMapEnd:

DungeonMap: align 8
pushc
newcharmap Dungeon
charmap " ", TNONE
charmap "#", TWALL
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "#   ############"
    db "### ############"
    db "##  ############"
    db "#      #########"
    db "# #  ###########"
    db "# # ############"
    db "#   ############"
    db "################"
.end: popc

SECTION "Globals", WRAM0
wGameState: db
wPlayerPosition: db
wPlayerDirection: db
wFrameCounter: db