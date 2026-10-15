INCLUDE "src/constants.inc"

SECTION "Render Variables", WRAM0
wShouldRender:: db

SECTION "Render Logic", ROM0
; Updates the dungeon screen, rendering dungeon based on what direction the player is looking.
RenderDungeonView::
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
	xor a
	ld [wShouldRender], a ; reset wShouldRender to 0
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

PrecomputeSolidTiles:
	assert LOW(DungeonMap) == 0, "DungeonMap must be aligned for fast access!"
    ld h, HIGH(DungeonMap)
    ld b, 0

    ld a, [wPlayerPosition]
    sub a, $31
    ld l, a
    ld a, [hl]
    xor b
    nop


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
	jr nc, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $10
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $20
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L2DRight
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
	jr nc, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $30
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
    dec a
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L3D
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
	assert LOW(DungeonMap) == 0, "DungeonMap must be aligned for fast access!"
    ld h, HIGH(DungeonMap)

    .render1R
	; render tile to right of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $10
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1D
	call Render1RWall
	jr .render1D

	.render1R1D
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $12
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $13
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
    dec a
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0E
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0D
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $02
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2DRight
	call Render2DWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, [wPlayerPosition]
    add a, $0E
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0D
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $03
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $12
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $13
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $12
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $13
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
    add a, $10
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0E
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0D
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .end
	call Render1L3DWall

	.end
	ret

; Render dungeon facing south from wPlayerPosition.
RenderSouthView:
	assert LOW(DungeonMap) == 0, "DungeonMap must be aligned for fast access!"
    ld h, HIGH(DungeonMap)

	.render1R
	; render tile to right of player, if it's a wall
	ld a, [wPlayerPosition]
    dec a
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1D
	call Render1RWall
	jr .render1D

	.render1R1D
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
	add a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
	add a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
    add a, $10
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    add a, $20
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2DRight
	call Render2DWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, [wPlayerPosition]
    add a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    add a, $30
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $1F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $2F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
    inc a
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $21
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $31
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .end
	call Render1L3DWall

	.end
	ret

; Render dungeon facing east from wPlayerPosition.
RenderEastView:
	assert LOW(DungeonMap) == 0, "DungeonMap must be aligned for fast access!"
    ld h, HIGH(DungeonMap)

	.render1R
	; render tile to right of player, if it's a wall
	ld a, [wPlayerPosition]
    add a, $10
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1D
	call Render1RWall
	jr .render1D

	.render1R1D
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $12
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $13
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, [wPlayerPosition]
    inc a
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L1DMiddle
	call Render1DWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0E
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0D
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    add a, $02
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2DRight
	call Render2DWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, [wPlayerPosition]
    sub a, $0E
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0D
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, [wPlayerPosition]
    add a, $03
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $12
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $13
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $11
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $12
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    add a, $13
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $10
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0F
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0E
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, [wPlayerPosition]
    sub a, $0D
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .end
	call Render1L3DWall

	.end
	ret

Render1RWall:
	ld b, h
	ld hl, $982E
	ld [hl], $1C
	ld de, $20

	ld a, $10
	REPT 10
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $1A
	ld h, b

	ret

Render1R1DWall:
	ld b, h
	ld hl, $982E
	ld [hl], $11
	ld de, $20

	ld a, $10
	REPT 10
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $12
	ld h, b

	ret

Render1R2DWall:
	ld b, h
	ld hl, $986E
	ld [hl], $11
	ld de, $20

	ld a, $0B
	REPT 6
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $12
	ld h, b

	ret

Render1R3DWall:
	ld b, h
	ld hl, $988E
	ld [hl], $11
	ld de, $20

	ld a, $09
	REPT 4
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $12
	ld h, b

	ret

Render1DWall:
	ld b, h         
	ld hl, $9824 ; address at start of dungeon screen
	ld a, $11 ; store tile value to update
	ld c, 9 ; number of rows to update
	ld de, $16 ; store offset constant for next row  
	
	; render top border
	REPT 10
	ld [hl+], a        
	ENDR

	; render wall
	add hl, de         
	ld a, $0C         
	
	.loop
	REPT 10
	ld [hl+], a        
	ENDR

	add hl, de         
	dec c	        
	jr nz, .loop

	; render bottom border
	ld a, $12         		

	REPT 10
	ld [hl+], a        
	ENDR
	ld h, b          

	ret

Render1LWall:
	ld b, h
	ld hl, $9823
	ld [hl], $15
	ld de, $20

	ld a, $20
	REPT 10
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $18
	ld h, b

	ret

Render1L1DWall:
	ld b, h
	ld hl, $9823
	ld [hl], $11
	ld de, $20

	ld a, $20
	REPT 10
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $12
	ld h, b

	ret

Render1L2DWall:
	ld b, h
	ld hl, $9863
	ld [hl], $11
	ld de, $20

	ld a, $0B
	REPT 6
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $12
	ld h, b

	ret

Render1L3DWall:
	ld b, h
	ld hl, $9883
	ld [hl], $11
	ld de, $20

	ld a, $09
	REPT 4
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $12
	ld h, b

	ret

Render1L1DWallMiddle:
	ld b, h
	ld hl, $9844
	ld [hl], $14
	ld de, $20

	ld a, $0B
	REPT 8
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $17

	ld hl, $9865
	ld [hl], $14

	ld a, $1F
	REPT 6
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $17
	ld h, b

	ret

Render1L2DWallMiddle:
	ld b, h
	ld hl, $9864
	ld de, $1F

	; top border
	ld a, $11
	ld [hli], a
	ld [hl], a

	; render wall
	ld a, $0B
	REPT 5
	add hl, de
	ld [hli], a
	ld [hl], a
	ENDR

	; bottom border
	add hl, de
	ld a, $12
	ld [hli], a
	ld [hl], a
    ld h, b

	ret

Render1L3DWallMiddle:
	ld b, h
	ld hl, $9884
	ld de, $1F

	; top border
	ld a, $11
	ld [hli], a
	ld [hl], a

	; render wall
	ld a, $09
	REPT 3
	add hl, de
	ld [hli], a
	ld [hl], a
	ENDR

	; bottom border
	add hl, de
	ld a, $12
	ld [hli], a
	ld [hl], a
	ld h, b

	ret

Render2DWall:
	ld b, h         
	ld hl, $9866 ; address at start of dungeon screen
	ld a, $11 ; store tile value to update
	ld c, 5 ; number of rows to update
	ld de, $1A ; store offset constant for next row  
	
	; render top border
	REPT 6
	ld [hl+], a        
	ENDR

	; render wall
	add hl, de         
	ld a, $0B         
	
	.loop
	REPT 6
	ld [hl+], a        
	ENDR

	add hl, de         
	dec c	        
	jr nz, .loop

	; render bottom border
	ld a, $12         		

	REPT 6
	ld [hl+], a        
	ENDR
	ld h, b          

	ret

Render1R1DWallMiddle:
	ld b, h
	ld hl, $984D
	ld [hl], $1B
	ld de, $20

	ld a, $0B
	REPT 8
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $19

	ld hl, $986C
	ld [hl], $1B

	ld a, $0F
	REPT 6
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $19
	ld h, b

	ret

Render1R2DWallMiddle:
	ld b, h
	ld hl, $986C
	ld de, $1F

	; top border
	ld a, $11
	ld [hli], a
	ld [hl], a

	; render wall
	ld a, $0B
	REPT 5
	add hl, de
	ld [hli], a
	ld [hl], a
	ENDR

	; bottom border
	add hl, de
	ld a, $12
	ld [hli], a
	ld [hl], a
	ld h, b

	ret

Render1R3DWallMiddle:
	ld b, h
	ld hl, $988C
	ld de, $1F

	; top border
	ld a, $11
	ld [hli], a
	ld [hl], a

	; render wall
	ld a, $09
	REPT 3
	add hl, de
	ld [hli], a
	ld [hl], a
	ENDR

	; bottom border
	add hl, de
	ld a, $12
	ld [hli], a
	ld [hl], a
    ld h, b

	ret

Render1L2DWallRight:
	ld b, h
	ld hl, $9886
	ld [hl], $13
	ld de, $20

	ld a, $1E
	REPT 3
	add hl, de
	ld [hl], a
	ENDR

	add hl, de
	ld [hl], $16
	ld h, b

	ret

Render1L3DWallRight:
	ld b, h
	ld hl, $9886
	ld [hl], $11
	ld de, $20

	ld a, $1D
	REPT 3
	add hl, de
	ld [hl], a
	ENDR

	add hl, de
	ld [hl], $12
	ld h, b

	ret

Render3DWall:
	ld b, h         
	ld hl, $9887 ; address at start of dungeon screen
	ld a, $11 ; store tile value to update
	ld c, 3 ; number of rows to update
	ld de, $1C ; store offset constant for next row  
	
	; render top border
	REPT 4
	ld [hl+], a        
	ENDR

	; render wall
	add hl, de         
	ld a, $09         
	
	.loop
	REPT 4
	ld [hl+], a        
	ENDR

	add hl, de         
	dec c	        
	jr nz, .loop


	; render bottom border
	ld a, $12         		

	REPT 4
	ld [hl+], a        
	ENDR
	ld h, b          

	ret

Render1R2DWallLeft:
	ld b, h
	ld hl, $988B
	ld [hl], $16
	ld de, $20

	ld a, $0E
	REPT 3
	add hl, de
	ld [hl], a
	ENDR

	add hl, de
	ld [hl], $13
	ld h, b

	ret

Render1R3DWallLeft:
	ld b, h
	ld hl, $988B
	ld [hl], $11
	ld de, $20

	ld a, $0D
	REPT 3
	add hl, de
	ld [hl], a
	ENDR

	add hl, de
	ld [hl], $12
	ld h, b

	ret