INCLUDE "hardware.inc"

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
    ld h, HIGH(DungeonMap)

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
	ld b, h                                   ; 1c/1b
	ld hl, $982E                              ; 3c/3b
	ld [hl], $1C                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $10                                 ; 2c/2b
	REPT 10
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 40c/20b total from rept

	ld [hl], $1A                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 56 cycles
	ret

Render1R1DWall:
	ld b, h                                   ; 1c/1b
	ld hl, $982E                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $10                                 ; 2c/2b
	REPT 10
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 40c/20b total from rept

	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 56 cycles
	ret

Render1R2DWall:
	ld b, h                                   ; 1c/1b
	ld hl, $986E                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $0B                                 ; 2c/2b
	REPT 6
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 24c/12b total from rept

	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 40 cycles
	ret

Render1R3DWall:
	ld b, h                                   ; 1c/1b
	ld hl, $988E                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $09                                 ; 2c/2b
	REPT 4
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 16c/8b total from rept

	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 32 cycles
	ret

Render1DWall:
	ld b, h                                            ; 1c/1b
	ld hl, $9824 ; address at start of dungeon screen  ; 3c/3b
	ld a, $11 ; store tile value to update             ; 2c/2b
	ld c, 9 ; number of rows to update                 ; 2c/2b
	ld de, $16 ; store offset constant for next row    ; 3c/3b
	
	; render top border
	REPT 10
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 20c/10b

	; render wall
	add hl, de                                         ; 2c/1b
	ld a, $0C                                          ; 2c/2b
	
	.loop
	REPT 10
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 20c/10b

	add hl, de                                         ; 2c/1b
	dec c	                                           ; 1c/1b
	jr nz, .loop                                       ; 2(+1 if taken)c/2b
													   ; total 230c

	; render bottom border
	ld a, $12                                          ; 2c/2b		

	REPT 10
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 20c/10b
	ld h, b                                            ; 1c/1b 
                                                       ; 264 cycles
	ret

Render1LWall:
	ld b, h                                   ; 1c/1b
	ld hl, $9823                              ; 3c/3b
	ld [hl], $15                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $20                                 ; 2c/2b
	REPT 10
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 40c/20b total from rept

	ld [hl], $18                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 56 cycles
	ret

Render1L1DWall:
	ld b, h                                   ; 1c/1b
	ld hl, $9823                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $20                                 ; 2c/2b
	REPT 10
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 40c/20b total from rept

	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 56 cycles
	ret

Render1L2DWall:
	ld b, h                                   ; 1c/1b
	ld hl, $9863                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $0B                                 ; 2c/2b
	REPT 6
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 24c/12b total from rept

	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 40 cycles
	ret

Render1L3DWall:
	ld b, h                                   ; 1c/1b
	ld hl, $9883                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $09                                 ; 2c/2b
	REPT 4
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 16c/8b total from rept

	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 32 cycles
	ret

Render1L1DWallMiddle:
	ld b, h                                   ; 1c/1b
	ld hl, $9844                              ; 3c/3b
	ld [hl], $14                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $0B                                 ; 2c/2b
	REPT 8
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 32c/16b total from rept

	ld [hl], $17                              ; 3c/2b

	ld hl, $9865                              ; 3c/3b
	ld [hl], $14                              ; 3c/2b

	ld a, $1F                                 ; 2c/2b
	REPT 6
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 24c/12b total from rept

	ld [hl], $17                              ; 3c/2b
	ld h, b                                   ; 1c/1b
                                              ; 83 cycles
	ret

Render1L2DWallMiddle:
	ld b, h                                   ; 1c/1b
	ld hl, $9864                              ; 3c/3b
	ld de, $1F                                ; 3c/3b

	; top border
	ld a, $11                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b

	; render wall
	ld a, $0B                                 ; 2c/2b
	REPT 5
	add hl, de                                ; 2c/1b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 30c/15b total from rept

	; bottom border
	add hl, de                                ; 2c/1b
	ld a, $12                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
    ld h, b                                   ; 1c/1b
                                              ; 54 cycles
	ret

Render1L3DWallMiddle:
	ld b, h                                   ; 1c/1b
	ld hl, $9884                              ; 3c/3b
	ld de, $1F                                ; 3c/3b

	; top border
	ld a, $11                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b

	; render wall
	ld a, $09                                 ; 2c/2b
	REPT 3
	add hl, de                                ; 2c/1b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 18c/9b total from rept

	; bottom border
	add hl, de                                ; 2c/1b
	ld a, $12                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
                                              ; 41 cycles
	ret

Render2DWall:
	ld b, h                                            ; 1c/1b
	ld hl, $9866 ; address at start of dungeon screen  ; 3c/3b
	ld a, $11 ; store tile value to update             ; 2c/2b
	ld c, 6 ; number of rows to update                 ; 2c/2b
	ld de, $1A ; store offset constant for next row    ; 3c/3b
	
	; render top border
	REPT 6
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 12c/10b

	; render wall
	add hl, de                                         ; 2c/1b
	ld a, $0B                                          ; 2c/2b
	
	.loop
	REPT 6
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 12c/10b

	add hl, de                                         ; 2c/1b
	dec c	                                           ; 1c/1b
	jr nz, .loop                                       ; 2(+1 if taken)c/2b
													   ; total 130c

	; render bottom border
	ld a, $12                                          ; 2c/2b		

	REPT 6
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 12c/10b
	ld h, b                                            ; 1c/1b 
                                                       ; 145 cycles
	ret

Render1R1DWallMiddle:
	ld b, h                                   ; 1c/1b
	ld hl, $984D                              ; 3c/3b
	ld [hl], $1B                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $0B                                 ; 2c/2b
	REPT 8
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 32c/16b total from rept

	ld [hl], $19                              ; 3c/2b

	ld hl, $986C                              ; 3c/3b
	ld [hl], $1B                              ; 3c/2b

	ld a, $0F                                 ; 2c/2b
	REPT 6
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 24c/12b total from rept

	ld [hl], $19                              ; 3c/2b
	ld h, b                                   ; 1c/1b
                                              ; 83 cycles
	ret

Render1R2DWallMiddle:
	ld b, h                                   ; 1c/1b
	ld hl, $986C                              ; 3c/3b
	ld de, $1F                                ; 3c/3b

	; top border
	ld a, $11                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b

	; render wall
	ld a, $0B                                 ; 2c/2b
	REPT 5
	add hl, de                                ; 2c/1b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 30c/15b total from rept

	; bottom border
	add hl, de                                ; 2c/1b
	ld a, $12                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ld h, b                                   ; 1c/1b
                                              ; 54 cycles
	ret

Render1R3DWallMiddle:
	ld b, h                                   ; 1c/1b
	ld hl, $988C                              ; 3c/3b
	ld de, $1F                                ; 3c/3b

	; top border
	ld a, $11                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b

	; render wall
	ld a, $09                                 ; 2c/2b
	REPT 3
	add hl, de                                ; 2c/1b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 18c/9b total from rept

	; bottom border
	add hl, de                                ; 2c/1b
	ld a, $12                                 ; 2c/2b
	ld [hli], a                               ; 2c/1b
	ld [hl], a                                ; 2c/1b
    ld h, b                                   ; 1c/1b
                                              ; 54 cycles
	ret

Render1L2DWallRight:
	ld b, h                                   ; 1c/1b
	ld hl, $9886                              ; 3c/3b
	ld [hl], $13                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $1E                                 ; 2c/2b
	REPT 3
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 12c/6b total from rept

	add hl, de                                ; 2c/1b
	ld [hl], $16                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 30 cycles
	ret

Render1L3DWallRight:
	ld b, h                                   ; 1c/1b
	ld hl, $9886                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $1D                                 ; 2c/2b
	REPT 3
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 12c/6b total from rept

	add hl, de                                ; 2c/1b
	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 30 cycles
	ret

Render3DWall:
	ld b, h                                            ; 1c/1b
	ld hl, $9887 ; address at start of dungeon screen  ; 3c/3b
	ld a, $11 ; store tile value to update             ; 2c/2b
	ld c, 4 ; number of rows to update                 ; 2c/2b
	ld de, $1C ; store offset constant for next row    ; 3c/3b
	
	; render top border
	REPT 4
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 8c/4b

	; render wall
	add hl, de                                         ; 2c/1b
	ld a, $09                                          ; 2c/2b
	
	.loop
	REPT 4
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 8c/4b

	add hl, de                                         ; 2c/1b
	dec c	                                           ; 1c/1b
	jr nz, .loop                                       ; 2(+1 if taken)c/2b
													   ; total 64c

	; render bottom border
	ld a, $12                                          ; 2c/2b		

	REPT 4
	ld [hl+], a                                        ; 2c/1b
	ENDR                                               ; total 8c/4b
	ld h, b                                            ; 1c/1b 
                                                       ; 75 cycles
	ret

Render1R2DWallLeft:
	ld b, h                                   ; 1c/1b
	ld hl, $988B                              ; 3c/3b
	ld [hl], $16                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $0E                                 ; 2c/2b
	REPT 3
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 12c/6b total from rept

	add hl, de                                ; 2c/1b
	ld [hl], $13                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 30 cycles
	ret

Render1R3DWallLeft:
	ld b, h                                   ; 1c/1b
	ld hl, $988B                              ; 3c/3b
	ld [hl], $11                              ; 3c/2b
	ld de, $20                                ; 3c/3b

	ld a, $0D                                 ; 2c/2b
	REPT 3
	add hl, de                                ; 2c/1b
	ld [hl], a                                ; 2c/1b
	ENDR                                      ; 12c/6b total from rept

	add hl, de                                ; 2c/1b
	ld [hl], $12                              ; 3c/2b
	ld h, b                                   ; 1c/1b
	                                          ; 30 cycles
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

SECTION "Dungeon", ROM0, ALIGN[8]
DungeonMap:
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