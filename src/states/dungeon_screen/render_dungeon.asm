INCLUDE "src/constants.inc"

SECTION "Render Variables", WRAM0, ALIGN[8]
wShouldRender:: db
wTilesToRender:: ds 11 ; stores tile IDs of tiles to render, see ComputeTilesToRender
wTilemapBuffer:: ds 12 * 13 ; stores buffer for tilemap - this way I can do expensive rendering here outside of VBlank
							; and just copy the buffer to the tilemap during VBlank. I think saving state will make things
							; like transitions easier too.

SECTION "Render Logic", ROM0
; Updates the dungeon screen, rendering dungeon based on what direction the player is looking.
RenderDungeonView::
	call ClearBuffer
	call UpdateWTilemapBuffer

	; TODO hack for testing - makes sure render step starts exactly at $90
	ld a, 2
    ld [wVBlankCount], a
    call WaitForVBlankLoop
	call RenderWTilemapBuffer

	xor a
	ld [wShouldRender], a ; reset wShouldRender to 0
    ret

; Render contents of wTilemapBuffer to the tilemap.
; Moves through a certain set of tiles each row ($03-$0E, $23-$2E,...,$183-$18E)
; Modifies a/bc/de/hl.
RenderWTilemapBuffer:
	ld bc, wTilemapBuffer ; address at start of buffer
	ld hl, $9803 ; address at start of dungeon screen
	ld de, $14 ; store offset constant for next row

	REPT 13 ; TODO nested REPT is expensive for storage (~$0100 bytes of ROM...can I do this better?)
		REPT 12
		ld a, [bc]
		ld [hl+], a
		inc c
		ENDR
	add hl, de
	ENDR
	ret

; Set all tiles in wTilemapBuffer to blank dark gray tiles.
; Modifies a/c/hl.
ClearBuffer:
	ld hl, wTilemapBuffer ; address at start of dungeon screen
	ld a, $0A ; store tile value to update
	ld c, 13 ; number of rows to update

	.loop:
	REPT 12
		ld [hl+], a
	ENDR
	dec c
	jr nz, .loop
	ret

; Modifies e.
; @param 1: tilemap offset to add to player position
MACRO check_tile_w_pos_offset
	ld a, [wPlayerPosition]
    add \1
    ld l, a
    ld a, [hl]
    ld [de], a
    dec e
ENDM

; Modifies e.
; @param 1: tilemap offset to subtract from player position
MACRO check_tile_w_neg_offset
	ld a, [wPlayerPosition]
    sub \1
    ld l, a
    ld a, [hl]
    ld [de], a
    dec e
ENDM


; Checks all tiles needed to render dungeon view and stores their values in wTilesToRender. Indices for wTilesToRender are below:
; 0 1 2 -- 3 tiles out from player
; 3 4 5 -- 2 tiles out from player
; 6 7 8 -- 1 tile out from player
; 9 X A -- left/right of player, 'X' represents player position
ComputeTilesToRender::
	assert LOW(DungeonMap) == 0, "DungeonMap must be aligned for fast access!"
    ld h, HIGH(DungeonMap)
    ld de, wTilesToRender + $0A ; start at end of de (closest to player) and go outwards
    							; i ran into issues with overflow going the other way trying to inc hl
    							; and it caused some wacky stuff to happen with rendering.
    							; probably not needed now that i go to each tile to check directly, but oh well...

    ld a, [wPlayerDirection]
    ; check north view
    cp a, DNORTH
    jr nz, .west

    check_tile_w_pos_offset $01
    check_tile_w_neg_offset $01
    check_tile_w_neg_offset $0F
    check_tile_w_neg_offset $10
    check_tile_w_neg_offset $11
    check_tile_w_neg_offset $1F
    check_tile_w_neg_offset $20
    check_tile_w_neg_offset $21
    check_tile_w_neg_offset $2F
    check_tile_w_neg_offset $30
    check_tile_w_neg_offset $31
    ret

    .west
    cp a, DWEST
    jr nz, .south

    check_tile_w_neg_offset $10
    check_tile_w_pos_offset $10
    check_tile_w_neg_offset $11
    check_tile_w_neg_offset $01
    check_tile_w_pos_offset $0F
    check_tile_w_neg_offset $12
    check_tile_w_neg_offset $02
    check_tile_w_pos_offset $0E
    check_tile_w_neg_offset $13
    check_tile_w_neg_offset $03
    check_tile_w_pos_offset $0D
    ret

    .south
    cp a, DSOUTH
    jr nz, .east

    check_tile_w_neg_offset $01
    check_tile_w_pos_offset $01
    check_tile_w_pos_offset $0F
    check_tile_w_pos_offset $10
    check_tile_w_pos_offset $11
    check_tile_w_pos_offset $1F
    check_tile_w_pos_offset $20
    check_tile_w_pos_offset $21
    check_tile_w_pos_offset $2F
    check_tile_w_pos_offset $30
    check_tile_w_pos_offset $31
    ret

    .east
    check_tile_w_pos_offset $10
    check_tile_w_neg_offset $10
    check_tile_w_pos_offset $11
    check_tile_w_pos_offset $01
    check_tile_w_neg_offset $0F
    check_tile_w_pos_offset $12
    check_tile_w_pos_offset $02
    check_tile_w_neg_offset $0E
    check_tile_w_pos_offset $13
    check_tile_w_pos_offset $03
    check_tile_w_neg_offset $0D
    ret

UpdateWTilemapBuffer:
	; 0 1 2 -- 3 tiles out from player
	; 3 4 5 -- 2 tiles out from player
	; 6 7 8 -- 1 tile out from player
	; 9 X A -- left/right of player, 'X' represents player position
	ld hl, wTilesToRender

    .render1R
	; render tile to right of player, if it's a wall
 	ld a, LOW(wTilesToRender + $0A)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
    jr nc, .render1R1D
    call Render1RWall
	jr .render1D

	.render1R1D
	; render tile to right of player + 1 out, if it's a wall
	ld a, LOW(wTilesToRender + $08)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity ; ...
	jr nc, .render1R2D
	call Render1R1DWall
	jr .render1D

	.render1R2D
	; render tile to right of player + 2 out, if it's a wall
	ld a, LOW(wTilesToRender + $05)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R3D
	call Render1R2DWall
	jr .render1D

	.render1R3D
	; render tile to right of player + 3 out, if it's a wall
	ld a, LOW(wTilesToRender + $02)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1D
	call Render1R3DWall

	.render1D
	; render tile in front of player, if it's a wall
	ld a, LOW(wTilesToRender + $07)
    ld l, a
    ld a, [hl]
    cp TNONE
	jr z, .render1L1DMiddle
	cp TWALL
	jr nz, .checkSpecialTile1D
	call Render1DWall
	jp .render1L
	.checkSpecialTile1D
	cp TDOORKEY
	jr z, .renderDoor1D
	cp TROOM
	jr z, .renderOpenDoor

	.renderDoor1D
	call GetPlayerFacingTile
	ld b, a
	call CheckKeyDoorUnlocked
	ld a, c
	cp 0
	jr nz, .renderOpenDoor
	call Render1DKeyDoorWall
	jp .render1L
	.renderOpenDoor
	call Render1DOpenDoorWall
	jp .render1L

	.render1L1DMiddle
	; render tile to left of player + 1 out, if it's a wall
	ld a, LOW(wTilesToRender + $06)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L2DMiddle
	call Render1L1DWallMiddle
	jr .render2D

	.render1L2DMiddle
	; render tile to left of player + 2 out, if it's a wall
	ld a, LOW(wTilesToRender + $03)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L3DMiddle
	call Render1L2DWallMiddle
	jr .render2D

	.render1L3DMiddle
	; render tile to left of player + 3 out, if it's a wall
	ld a, LOW(wTilesToRender)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render2D
	call Render1L3DWallMiddle

	.render2D
	; render tile 2 tiles in front of player, if it's a wall
	ld a, LOW(wTilesToRender + $04)
    ld l, a
    ld a, [hl]
    cp TNONE
	jr z, .render1L2DRight
	cp TWALL
	jr nz, .checkSpecialTile2D
	call Render2DWall
	jp .render1R1DMiddle
	.checkSpecialTile2D
	cp TDOORKEY
	jr z, .renderDoor2D
	cp TROOM
	jr z, .renderOpenDoor2D

	.renderDoor2D
	call GetPlayerFacingTile2D
	ld b, a
	call CheckKeyDoorUnlocked
	ld a, c
	cp 0
	jr nz, .renderOpenDoor2D
	call Render2DKeyDoorWall
	jp .render1R1DMiddle
	.renderOpenDoor2D
	call Render2DOpenDoorWall
	jp .render1R1DMiddle

	; notation is a little confusing - render right side of wall
	; for a tile to left of player + 2 out, if it's a wall
	; left/middle pieces may be cut off if other walls are in front
	; so the back walls are split into different sections
	.render1L2DRight
	ld a, LOW(wTilesToRender + $03)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L3DRight
	call Render1L2DWallRight
	jr .render3D

	.render1L3DRight
	; render tile to left of player + 3 out, if it's a wall
	ld a, LOW(wTilesToRender)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render3D
	call Render1L3DWallRight

	.render3D
	; render tile 3 tiles in front of player, if it's a wall
	ld a, LOW(wTilesToRender + $01)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R2DLeft
	call Render3DWall

	.render1R2DLeft
	; render tile to right of player + 2 out, if it's a wall
	ld a, LOW(wTilesToRender + $05)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R3DLeft
	call Render1R2DWallLeft
	jr .render1R1DMiddle

	.render1R3DLeft
	; render tile to right of player + 3 out, if it's a wall
	ld a, LOW(wTilesToRender + $02)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R1DMiddle
	call Render1R3DWallLeft

	.render1R1DMiddle
	; render tile to right of player + 1 out, if it's a wall
	ld a, LOW(wTilesToRender + $08)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R2DMiddle
	call Render1R1DWallMiddle
	jr .render1L

	.render1R2DMiddle
	; render tile to right of player + 2 out, if it's a wall
	ld a, LOW(wTilesToRender + $05)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1R3DMiddle
	call Render1R2DWallMiddle
	jr .render1L

	.render1R3DMiddle
	; render tile to right of player + 3 out, if it's a wall
	ld a, LOW(wTilesToRender + $02)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L
	call Render1R3DWallMiddle

	.render1L
	; render tile to left of player, if it's a wall
	ld a, LOW(wTilesToRender + $09)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L1D
	call Render1LWall
	jr .end

	.render1L1D
	; render tile to left of player + 1 out, if it's a wall
	ld a, LOW(wTilesToRender + $06)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L2D
	call Render1L1DWall
	jr .end

	.render1L2D
	; render tile to left of player + 2 out, if it's a wall
	ld a, LOW(wTilesToRender + $03)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nc, .render1L3D
	call Render1L2DWall
	jr .end

	.render1L3D
	; render tile to left of player + 3 out, if it's a wall
	ld a, LOW(wTilesToRender)
    ld l, a
    ld a, [hl]
    add a, a ; Check bit 7 for solidity
	jr nz, .end
	call Render1L3DWall

	.end
	ret

; The functions below render to wTilemapBuffer, NOT directly to the tilemap.

Render1RWall:
	ld b, h
	ld hl, wTilemapBuffer + $17
	ld [hl], $1C
	ld de, $0C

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
	ld hl, wTilemapBuffer + $17
	ld [hl], $11
	ld de, $0C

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
	ld hl, wTilemapBuffer + $2F
	ld [hl], $11
	ld de, $0C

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
	ld hl, wTilemapBuffer + $3B
	ld [hl], $11
	ld de, $0C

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
	ld hl, wTilemapBuffer + $0D ; address at start of dungeon screen
	ld a, $11 ; store tile value to update
	ld c, 9 ; number of rows to update
	ld de, $2 ; store offset constant for next row  
	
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

Render1DKeyDoorWall:
	ld b, h         
	ld hl, wTilemapBuffer + $0D
	ld a, $11 ; store tile value to update
	ld c, 9 ; number of rows to update
	ld de, $2 ; store offset constant for next row  
	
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

	; render door
	ld hl, wTilemapBuffer + $27
	ld a, $52
	REPT 6
		ld [hl+], a
	ENDR

	ld de, $07
	ld hl, wTilemapBuffer + $33
	REPT 7
		ld a, $10
		ld [hl+], a
		ld a, $0C
		ld [hl+], a
		ld [hl+], a
		ld [hl+], a
		ld [hl+], a
		ld a, $20
		ld [hl], a
		add hl, de
	ENDR

	ld hl, wTilemapBuffer + $59
	ld a, $49
	ld [hl+], a 
	inc a
	ld [hl], a       
	ld h, b

	ret

Render1DOpenDoorWall:
	ld b, h         
	ld hl, wTilemapBuffer + $0D
	ld a, $11 ; store tile value to update
	ld c, 9 ; number of rows to update
	ld de, $2 ; store offset constant for next row  
	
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

	; render door
	ld hl, wTilemapBuffer + $27
	ld a, $52
	REPT 6
		ld [hl+], a
	ENDR

	ld de, $07
	ld hl, wTilemapBuffer + $33
	ld a, $53
	REPT 7
		
		ld [hl+], a
		ld [hl+], a
		ld [hl+], a
		ld [hl+], a
		ld [hl+], a
		ld [hl], a
		add hl, de
	ENDR

	ld h, b

	ret

Render1LWall:
	ld b, h
	ld hl, wTilemapBuffer + $0C
	ld [hl], $15
	ld de, $0C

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
	ld hl, wTilemapBuffer + $0C
	ld [hl], $11
	ld de, $0C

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
	ld hl, wTilemapBuffer + $24
	ld [hl], $11
	ld de, $0C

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
	ld hl, wTilemapBuffer + $30
	ld [hl], $11
	ld de, $0C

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
	ld hl, wTilemapBuffer + $19
	ld [hl], $14
	ld de, $0C

	ld a, $0B
	REPT 8
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $17

	ld hl, wTilemapBuffer + $26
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
	ld hl, wTilemapBuffer + $25
	ld de, $0B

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
	ld hl, wTilemapBuffer + $31
	ld de, $0B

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
	ld hl, wTilemapBuffer + $27
	ld a, $11 ; store tile value to update
	ld c, 5 ; number of rows to update
	ld de, $06 ; store offset constant for next row  
	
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

Render2DKeyDoorWall:
	ld b, h         
	ld hl, wTilemapBuffer + $27
	ld a, $11 ; store tile value to update
	ld c, 5 ; number of rows to update
	ld de, $06 ; store offset constant for next row  
	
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

	; render door
	ld hl, wTilemapBuffer + $34
	ld a, $51
	REPT 4
		ld [hl+], a
	ENDR

	ld de, $09
	ld hl, wTilemapBuffer + $40
	REPT 4
		ld a, $0F
		ld [hl+], a
		ld a, $0B
		ld [hl+], a
		ld [hl+], a
		ld a, $1F
		ld [hl], a
		add hl, de
	ENDR

	ld h, b          

	ret

Render2DOpenDoorWall:
	ld b, h         
	ld hl, wTilemapBuffer + $27
	ld a, $11 ; store tile value to update
	ld c, 5 ; number of rows to update
	ld de, $06 ; store offset constant for next row  
	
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

	; render door
	ld hl, wTilemapBuffer + $34
	ld a, $51
	REPT 4
		ld [hl+], a
	ENDR

	ld de, $09
	ld hl, wTilemapBuffer + $40
	ld a, $53
	REPT 4
		ld [hl+], a
		ld [hl+], a
		ld [hl+], a
		ld [hl], a
		add hl, de
	ENDR

	ld h, b          

	ret

Render1R1DWallMiddle:
	ld b, h
	ld hl, wTilemapBuffer + $22
	ld [hl], $1B
	ld de, $0C

	ld a, $0B
	REPT 8
	add hl, de
	ld [hl], a
	ENDR

	ld [hl], $19

	ld hl, wTilemapBuffer + $2D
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
	ld hl, wTilemapBuffer + $2D
	ld de, $0B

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
	ld hl, wTilemapBuffer + $39
	ld de, $0B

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
	ld hl, wTilemapBuffer + $33
	ld [hl], $13
	ld de, $0C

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
	ld hl, wTilemapBuffer + $33
	ld [hl], $11
	ld de, $0C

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
	ld hl, wTilemapBuffer + $34 ; address at start of dungeon screen
	ld a, $11 ; store tile value to update
	ld c, 3 ; number of rows to update
	ld de, $08 ; store offset constant for next row  
	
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
	ld hl, wTilemapBuffer + $38
	ld [hl], $16
	ld de, $0C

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
	ld hl, wTilemapBuffer + $38
	ld [hl], $11
	ld de, $0C

	ld a, $0D
	REPT 3
	add hl, de
	ld [hl], a
	ENDR

	add hl, de
	ld [hl], $12
	ld h, b

	ret