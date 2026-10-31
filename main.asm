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

    ; initialize game state
    ld a, $93
    ld [wPlayerPosition], a

    ld a, 10
	ld [wStepsUntilBattle], a

    ld a, 3
    ld [wTextSpeed], a

    xor a
    ld [wPlayerDirection], a
    ld [wShouldRender], a
    ld [wRepeatCtr], a
    ld [wGameState], a
    ld [wPlayer.xp], a
    ld [wPlayer.gold], a

    inc a
    ld [wPlayer.level], a
    ld [wPlayer.atk], a

    ld a, 8
	ld [wPlayer.hp], a
	ld [wPlayer.maxHP], a

	call InitInventory

    call ComputeTilesToRender
    call RenderDungeonView

    ; Turn the LCD on
    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a

    ; During the first (blank) frame, initialize display registers
    ld a, %11100100
    ld [rBGP], a
    ld a, %11100100
    ld [rOBP0], a

Main::
	ld a, [wShouldRender]
    or a
	call nz, ComputeTilesToRender

	.wait
    ld a, [rLY]
    cp 144
    jr nc, .wait
WaitVBlank2:
    ld a, [rLY]
    cp 144
    jr c, WaitVBlank2

    ld a, [wShouldRender]
    or a
    call nz, RenderDungeonView

    ; Check the current keys every frame and move left or right.
    call UpdateKeys

CheckUp:
    ld a, [wNewKeys]
    and a, PAD_UP
    jr z, CheckLeft
Up:
	ld a, $01
	ld [wShouldRender], a

	; store offset player position in a
	ld a, [wPlayerPosition]
	ld b, a ; b is used multiple times in this function to temporarily hold the value of a
	ld a, [wPlayerDirection]

	cp a, DNORTH
	jr nz, .west
	ld a, b
	sub a, $10
	jr .collision

	.west
	cp a, DWEST
	jr nz, .south
	ld a, b
	dec a
	jr .collision

	.south
	cp a, DSOUTH
	jr nz, .east
	ld a, b
	add a, $10
	jr .collision

	.east
	ld a, b
	inc a

	.collision
	ld hl, DungeonMap
	; check collision
	ld h, HIGH(DungeonMap)
	ld l, a
	ld b, a ; temporarily store offset position to check collision
	ld a, [hl]
	add a, a
	jr c, Main

	ld a, [wStepsUntilBattle]
	cp 0
	jp z, InitBattle

	dec a
	ld [wStepsUntilBattle], a

	; retrieve offset position and update
	ld a, b
	ld [wPlayerPosition], a

CheckLeft:
    ld a, [wNewKeys]
    and a, PAD_LEFT
    jr z, CheckRight
Left:
	ld a, $01
	ld [wShouldRender], a
	ld a, [wPlayerDirection]

	inc a
	res 2, a ; directions are $00-$03, this loops back to $00 from $03
	ld [wPlayerDirection], a

    jp Main

; Then check the right button.
CheckRight:
    ld a, [wNewKeys]
    and a, PAD_RIGHT
    jp z, CheckB
Right:
	ld a, $01
	ld [wShouldRender], a
	ld a, [wPlayerDirection]

	dec a ; directions are $00-$03, corrects underflow so $00 loops back to $03
	cp a, $FF
	jp nz, .updateDirection
	ld a, $03

	.updateDirection
	ld [wPlayerDirection], a

    jp Main
CheckB:
    ld a, [wNewKeys]
    and a, PAD_B
    jp z, CheckSelect
HandleBPress:
	call ClearBottomUI
	ld de, BattleText.hp
	ld hl, $99C1
	call DrawText

	ld de, BattleText.xp
	ld hl, $99E1
	call DrawText

	ld de, BattleText.gold
	ld hl, $9A01
	call DrawText

    jp Main
CheckSelect:
	ld a, [wNewKeys]
	and a, PAD_SELECT
	jp z, Main
HandleMinimap:
	call WaitForOneVBlank
	xor a
	ld [rLCDC], a

	ld a, 7
	ld [rWX], a

	ld hl, $9C22
	ld a, [wPlayerPosition]
	and %00001111 ; x pos
	add l
	ld l, a

	ld a, [wPlayerPosition]
	and %11110000 ; y pos
	swap a

	ld de, $20 ; row offset to add for Y position
	.loop
	cp 0
	jp z, .endLoop
	add hl, de
	dec a
	jp .loop
	.endLoop

	ld b, $4B
	ld a, [wPlayerDirection]
	add b
	ld [hl], a ; display player w/ direction they're facing

	ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_ON | LCDC_WIN_9C00
    ld [rLCDC], a

    call WaitForAPress
    ld a, 5
	ld [wVBlankCount], a
	call WaitForVBlankLoop

	.wait
    ld a, [rLY]
    cp 144
    jr nc, .wait
    ld a, LCDC_ON | LCDC_BG_ON | LCDC_OBJ_ON | LCDC_WIN_OFF | LCDC_WIN_9C00
    ld [rLCDC], a

    jp Main
	
Text:
	setcharmap main
	.test db "goblin draws near!", 255


Tiles: INCBIN "assets/tileset.2bpp"
TilesEnd:

CursorSprite: INCBIN "assets/cursor.2bpp"
CursorSpriteEnd:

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

SECTION "Globals", WRAM0
wGameState: db