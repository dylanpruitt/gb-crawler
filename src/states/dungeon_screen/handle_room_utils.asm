SECTION "Handle Room State", WRAM0
wGoldReward:: db
wRoomPosition:: db ; position player is at to interact with room
wPositionToMoveTo:: db ; position player should end up at from move room

SECTION "Handle Room Utils", ROM0

; Handles logic for room where player gets items.
; @param wItemType: type of item to add
; @param wItemAmount: number of item to add
HandleItemRoom::
	call CheckRoomAlreadyVisited
	cp 1
	jp z, .alreadyVisited

	call MarkRoomAsVisited
	call DrawChestOpenAnimation

	; get item name
	ld a, [wItemType]
	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, DungeonText.chestItem
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	call AddItemsToInventory
	jr .fade

	.alreadyVisited
	call ChestAlreadyOpen

	.fade
	call HideMetasprite
	call FadeInRoom
	call TurnPlayerAround
	call FadeOutRoom
	jp Main

; Handles logic for room where player gets gold.
; @param wGoldReward: amount of gold to add
HandleGoldRoom::
	call CheckRoomAlreadyVisited
	cp 1
	jp z, .alreadyVisited

	call MarkRoomAsVisited
	call DrawChestOpenAnimation

	ld de, DungeonText.foundGold
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	ld a, [wGoldReward]
	ld b, a
	ld a, [wPlayer.gold]
	add b
	daa
	ld [wPlayer.gold], a

	jr .fade

	.alreadyVisited
	call ChestAlreadyOpen

	.fade
	call HideMetasprite
	call FadeInRoom
	call TurnPlayerAround
	call FadeOutRoom
	jp Main

; Handles logic to move player to a different position.
; @param wPositionToMoveTo: position to move to 
HandleMoveRoom::
	call FadeInRoom

	ld a, [wPositionToMoveTo]
	ld [wPlayerPosition], a
	
	call FadeOutRoom

	jp Main

; Handles logic for room where player gets ambushed.
HandleAmbushRoom::
	ld a, 2
	ld [wEnemyID], a
	ld a, 1
	ld [wAmbush], a

	call CheckRoomAlreadyVisited
	cp 1
	jp z, .alreadyVisited

	call MarkRoomAsVisited

	ld de, DungeonText.ambush
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	jp InitBattle

	.alreadyVisited
	ld de, DungeonText.emptyRoom
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	.fade::
	xor a
	ld [wAmbush], a
	call FadeInRoom
	call TurnPlayerAround
	call FadeOutRoom
	jp JpMain

; Handles logic for room where player finds the dungeon map. 
HandleMapRoom::
	call CheckRoomAlreadyVisited
	cp 1
	jp z, .alreadyVisited

	call MarkRoomAsVisited
	call DrawChestOpenAnimation

	ld de, DungeonText.foundMap
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ld de, DungeonText.foundMap2
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	ld a, 1
	ld [wHasDungeonMap], a

	jr .fade

	.alreadyVisited
	call ChestAlreadyOpen

	.fade
	call HideMetasprite
	call FadeInRoom
	call TurnPlayerAround
	call FadeOutRoom
	jp Main

; Handles logic for room where player gets a dungeon key.
HandleKeyRoom::
	call CheckRoomAlreadyVisited
	cp 1
	jp z, .alreadyVisited

	call MarkRoomAsVisited
	call DrawChestOpenAnimation

	ld de, DungeonText.chestKey
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	ld a, [wDungeonKeys]
	add 1
	daa
	ld [wDungeonKeys], a

	jr .fade

	.alreadyVisited
	call ChestAlreadyOpen

	.fade
	call HideMetasprite
	call FadeInRoom
	call TurnPlayerAround
	call FadeOutRoom
	jp Main

; @param wRoomPosition: room position
; @return a: 1 if room was visited, 0 otherwise
CheckRoomAlreadyVisited::
	ld a, [wRoomPosition]
	ld b, a
	ld hl, wEnteredRooms

	REPT 10
		ld a, [hli]
		cp b
		jr z, .found
	ENDR
	; if not found, return a=0
	xor a
	ret
	.found
	ld a, 1
	ret

; Mark a room as visited (so players can't get the same chest twice).
; @param wRoomPosition: room position
MarkRoomAsVisited::
	ld a, [wRoomPosition]
	ld b, a
	ld hl, wEnteredRooms

	.next
	ld a, [hl]
	cp 0
	jr nz, .skip

	ld a, b
	ld [hl], a
	ret

	.skip
	inc hl
	jr .next

DrawChestOpenAnimation::
	ld de, ChestClosedMetasprite

	ld a, %10000000
	ld [wOBPIToSet], a
	ld hl, Palettes.UI
	halt
	call SetOBJPalette

	ld a, HIGH(ChestClosedMetasprite)
	ld [wMetaspriteAddress], a
	ld a, LOW(ChestClosedMetasprite)
	ld [wMetaspriteAddress+1], a
	xor a
	ld [wOAMOffset], a
	ld a, 72 + 16
	ld [wYPosition], a
	ld a, 56 + 8
	ld [wXPosition], a
	call RenderMetasprite

	ld a, 20
    ld [wVBlankCount], a
    call WaitForVBlankLoop

	ld a, HIGH(ChestOpenMetasprite)
	ld [wMetaspriteAddress], a
	ld a, LOW(ChestOpenMetasprite)
	ld [wMetaspriteAddress+1], a
	call RenderMetasprite

	ret

ChestAlreadyOpen::
	ld a, %10000000
	ld [wOBPIToSet], a
	ld hl, Palettes.UI
	halt
	call SetOBJPalette

	ld a, HIGH(ChestOpenMetasprite)
	ld [wMetaspriteAddress], a
	ld a, LOW(ChestOpenMetasprite)
	ld [wMetaspriteAddress+1], a
	xor a
	ld [wOAMOffset], a
	ld a, 72 + 16
	ld [wYPosition], a
	ld a, 56 + 8
	ld [wXPosition], a
	call RenderMetasprite

	ld de, DungeonText.emptyChest
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	ret

FadeInRoom::
	ld a, %10001000
	ld [wBGPIToSet], a
    ld a, 4
    ld [wNumColorsToFade], a
	call BGPaletteFadeIn

	ret

FadeOutRoom::
	call ComputeTilesToRender
	halt
	call RenderDungeonView
	halt
	call ClearBottomUI

	call GetAreaPalette
	ld a, %10001000
	ld [wBGPIToSet], a
	ld hl, wPaletteTargetRGB888
	call GetTargetPaletteRGBValues
	call BGPaletteFadeOut

	ret

TurnPlayerAround::
	ld a, [wPlayerDirection]
	add 2
	and %00000011
	ld [wPlayerDirection], a
	ret

; @return de: pointer to area palette
GetAreaPalette::
	ld a, [wPlayerArea]
	cp 0
	jr nz, .1
	ld de, Palettes.dungeonA1
	ret

	.1
	cp 1
	jr nz, .2
	ld de, Palettes.dungeonA2
	ret

	.2
	ld de, Palettes.dungeonA3
	ret