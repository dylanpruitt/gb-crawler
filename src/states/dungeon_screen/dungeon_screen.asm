INCLUDE "hardware.inc"
INCLUDE "src/charmap.inc"
INCLUDE "src/utils/cursor_macros.asm"

SECTION "Dungeon State Logic", ROM0

Init::
	ld a, [rLY]
	cp 144
	jp c, Init

	hide_cursor
	; clear bottom border of UI
	ld a, $06
	ld hl, $9A22

	REPT 15
		ld [hli], a
	ENDR

	; wCursor = 1 if loading game, 0 otherwise
	ld a, [wCursor]
	cp 0
	jr z, .initGameState
    call LoadSaveData
    jr .initUnsavedState

    .initGameState
    ld a, $93
    ld [wPlayerPosition], a

    ld a, 0
	ld [wStepsUntilBattle], a

    xor a
    ld [wDungeonKeys], a
    ld [wPlayerDirection], a
    ld [wShouldRender], a
    ld [wRepeatCtr], a
    ld [wPlayer.xp], a
    ld [wPlayer.gold], a
    ld [wLastPlayerPtr], a

    ld hl, wUnlockedTiles
    ld [hli], a
    ld [hli], a
    ld [hli], a

    inc a
    ld [wPlayer.level], a
    ld [wPlayer.atk], a

    ld a, 8
    ld [wDungeonKeys], a
	ld [wPlayer.hp], a
	ld [wPlayer.maxHP], a

	call InitInventory

	.initUnsavedState
	ld a, 3
    ld [wTextSpeed], a

    xor a
    ld [wShouldRender], a

    inc a
    ld [wRepeatEnabled], a

    call ComputeTilesToRender

    ; waiting 2 VBlanks before render step is a hack
    ; was starting render step at LY=$95 before and ending at LY=$02
    ; so this makes sure it starts at the beginning of VBlank phase
    ; to prevent it overshooting VBlank
    ld a, 2
    ld [wVBlankCount], a
    call WaitForVBlankLoop
    call RenderDungeonView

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
	cp 0
	jp nz, HandleSolidTileInteract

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
	jp z, CheckStart
	call HandleMinimap
	jp Main
CheckStart:
	ld a, [wNewKeys]
	and a, PAD_START
	jp z, Main
	call SetSaveData
	jp Main

HandleSolidTileInteract:
	cp TDOORKEY
	jr nz, .end

	call CheckKeyDoorUnlocked
	ld a, c
	; exit early if door is unlocked
	cp 1
	jp z, Main

	; otherwise, use a key to unlock door
	ld a, [wDungeonKeys]
	cp 0
	jr z, .noKeys
	dec a
	ld [wDungeonKeys], a

	call UnlockDoor

	ld de, DungeonText.doorOpen
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	
	call WaitUntilVBlank
	call ClearBottomUI

	ld a, 1
	ld [wShouldRender], a
	jp Main
	.noKeys
	ld de, DungeonText.noKeys
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	call WaitUntilVBlank
	call ClearBottomUI
	.end
	jp Main

Tiles:: INCBIN "assets/tileset.2bpp"
TilesEnd::

CursorSprite:: INCBIN "assets/cursor.2bpp"
CursorSpriteEnd::

ChestTiles:: INCBIN "assets/chest.2bpp"
ChestTilesEnd::

Tilemap::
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
TilemapEnd::

TilemapAttr::
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
TilemapAttrEnd::