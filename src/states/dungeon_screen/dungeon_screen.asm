INCLUDE "hardware.inc"
INCLUDE "src/charmap.inc"

SECTION "Dungeon State Logic", ROM0

Init::
	halt
	call HideCursor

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
    ld a, $D7
    ld [wPlayerPosition], a

    ld a, 13
	ld [wStepsUntilBattle], a

    xor a
    ld [wPlayerArea], a
    ld [wDungeonKeys], a
    ld [wHasDungeonMap], a
    ld [wShouldRender], a
    ld [wRepeatCtr], a
    ld [wPlayer.gold], a
    ld [wPlayer.xp], a
    ld [wAmbush], a
    ld [wFightingBoss], a

    call InitEnteredRooms
    call InitUnlockedTiles

    inc a
    ld [wPlayer.level], a
    ld [wPlayer.atk], a

    inc a
    ld [wPlayerDirection], a

    ld a, $08
	ld [wPlayer.hp], a
	ld [wPlayer.maxHP], a

	ld a, 3
    ld [wTextSpeed], a

	call InitInventory

	.initUnsavedState
	xor a
    ld [wShouldRender], a

    inc a
    ld [wRepeatEnabled], a

    call ComputeTilesToRender
    call GetAreaPalette
    ld a, %10001000
	ld [wBGPIToSet], a
	call SetBGPalette

	halt
    call RenderDungeonView

; other states going back to main like battle should go here so dungeon BGM is played again
JpMain::
    ld de, SongDungeon
    call PlaySong
Main::
	ld a, [wShouldRender]
    or a
	call nz, ComputeTilesToRender

	halt

    ld a, [wShouldRender]
    or a
    call nz, RenderDungeonView

    call DrawStatusUI

    ; Check the current keys every frame and move left or right.
    call UpdateKeys

CheckUp:
    ld a, [wNewKeys]
    and a, PAD_UP
    jr z, CheckLeft
Up:
	ld a, $01
	ld [wShouldRender], a

	call GetPlayerFacingTile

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
	jp nz, .next

	; use wPlayerArea to determine what enemy to fight
	ld a, [wPlayerArea]
	ld [wEnemyID], a

	jp InitBattle

	.next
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
    jp z, CheckSelect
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
CheckSelect:
	ld a, [wNewKeys]
	and a, PAD_SELECT
	jp z, CheckStart
	; exit early if player hasn't found the map yet
	ld a, [wHasDungeonMap]
	cp 1
	jp nz, Main

	call HandleMinimap
	jp Main
CheckStart:
	ld a, [wNewKeys]
	and a, PAD_START
	jp z, Main
	jp PauseMenuInit

HandleSolidTileInteract:
	cp TDOORKEY
	jr nz, .room

	call CheckKeyDoorUnlocked

	ld a, c
	cp 0
	jp z, .lockedDoor
	; if door is unlocked, enter the room
	jp HandleRoom

	.lockedDoor
	push bc
	call ClearBottomUI
	pop bc

	; otherwise, use a key to unlock door
	ld a, [wDungeonKeys]
	cp 0
	jr z, .noKeys
	sub 1
	daa
	ld [wDungeonKeys], a

	call UnlockDoor

	ld de, DungeonText.doorOpen
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	
	halt
	call ClearBottomUI

	ld a, 1
	ld [wShouldRender], a
	jp Main
	.noKeys
	ld de, DungeonText.noKeys
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	halt
	call ClearBottomUI
	jp Main

	.room
	cp TROOM
	jp nz, .end

	call ClearBottomUI

	ld a, %10001000
	ld [wBGPIToSet], a
	ld a, 4
    ld [wNumColorsToFade], a
	call BGPaletteFadeIn

	ld a, $80
	ld [wTilesToRender+7], a
	ld [wTilesToRender+9], a
	ld [wTilesToRender+10], a
	call RenderDungeonView

	ld a, 20
	ld [wVBlankCount], a
	call WaitForVBlankLoop

	ld a, %10001000
	ld [wBGPIToSet], a

	call GetAreaPalette
	ld hl, wPaletteTargetRGB888
	call GetTargetPaletteRGBValues
	call BGPaletteFadeOut

	call HandleRoom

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