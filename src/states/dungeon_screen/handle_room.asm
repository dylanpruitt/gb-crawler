INCLUDE "src/constants.inc"

SECTION "Room Logic", ROM0

HandleRoom::
	ld a, [wPlayerPosition]
	ld [wRoomPosition], a

	; check if this is boss room
	cp $28
	jp z, InitBossRoomPrompt

	; check if this is ambush room
	cp $25
	jp z, HandleAmbushRoom

	; check if this is map room
	cp $9A
	jp z, HandleMapRoom

	; check if this is key chest
	cp $A1
	jp z, HandleKeyRoom

	; check if this is shop room
	cp $77
	jp nz, .move1

	ld de, SongShop
	call PlaySong
	jp ShopMenuInit

	; check if this is door to different area
	.move1
	cp $A7
	jr nz, .move2

	ld a, $87
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	.move2
	cp $87
	jp nz, .move3

	ld a, $A7
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	.move3
	cp $84
	jp nz, .move4

	ld a, 1
	ld [wPlayerArea], a

	ld a, $82
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	.move4
	cp $82
	jp nz, .move5

	ld a, 0
	ld [wPlayerArea], a

	ld a, $84
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	.move5
	cp $45
	jp nz, .move6

	ld a, 1
	ld [wPlayerArea], a

	ld a, $43
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	.move6
	cp $43
	jp nz, .move7

	ld a, 0
	ld [wPlayerArea], a

	ld a, $45
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	.move7
	cp $49
	jp nz, .move8

	ld a, 2
	ld [wPlayerArea], a

	ld a, $4B
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	.move8
	cp $4B
	jp nz, .gold1

	ld a, 0
	ld [wPlayerArea], a

	ld a, $49
	ld [wPositionToMoveTo], a
	jp HandleMoveRoom

	; check if this is room with gold chest
	.gold1
	cp $DE
	jp nz, .gold2

	ld a, $10
	ld [wGoldReward], a
	jp HandleGoldRoom

	.gold2
	cp $21
	jp nz, .item1

	ld a, $16
	ld [wGoldReward], a
	jp HandleGoldRoom

	; check if this is room with item chest
	.item1
	cp $E2
	jp nz, .item2

	ld a, IHERB
	ld [wItemType], a
	ld a, 1
	ld [wItemAmount], a
	jp HandleItemRoom

	.item2
	cp $EC
	jp nz, .item3

	ld a, IHERB
	ld [wItemType], a
	ld a, 1
	ld [wItemAmount], a
	jp HandleItemRoom

	.item3
	cp $1E
	jp nz, .item4

	ld a, IBOMB
	ld [wItemType], a
	ld a, 1
	ld [wItemAmount], a
	jp HandleItemRoom

	.item4
	cp $AE
	jp nz, .item5

	ld a, IHERB
	ld [wItemType], a
	ld a, 2
	ld [wItemAmount], a
	jp HandleItemRoom

	.item5
	ld a, IBOMB
	ld [wItemType], a
	ld a, 2
	ld [wItemAmount], a
	jp HandleItemRoom