INCLUDE "src/constants.inc"

SECTION "Room Logic", ROM0

HandleRoom::
	ld a, [wPlayerPosition]

	; check if this is boss room
	cp $28
	jp z, HandleBossRoom

	; check if this is ambush room
	cp $25
	jp z, HandleAmbushRoom

	; check if this is map room
	cp $9A
	jp z, HandleMapRoom

	; check if this is key chest
	cp $A1
	jp z, HandleKeyRoom

	; check if this is door to different area
	cp $A7
	jr nz, .move2

	ld b, $87
	ld c, $00
	jp HandleMoveRoom

	.move2
	cp $87
	jp nz, .move3

	ld b, $A7
	ld c, $02
	jp HandleMoveRoom

	.move3
	cp $84
	jp nz, .move4

	ld a, 1
	ld [wPlayerArea], a

	ld b, $82
	ld c, $01
	jp HandleMoveRoom

	.move4
	cp $82
	jp nz, .move5

	ld a, 0
	ld [wPlayerArea], a

	ld b, $84
	ld c, $03
	jp HandleMoveRoom

	.move5
	cp $45
	jp nz, .move6

	ld a, 1
	ld [wPlayerArea], a

	ld b, $43
	ld c, $01
	jp HandleMoveRoom

	.move6
	cp $43
	jp nz, .move7

	ld a, 0
	ld [wPlayerArea], a

	ld b, $45
	ld c, $03
	jp HandleMoveRoom

	.move7
	cp $4A
	jp nz, .move8

	ld a, 2
	ld [wPlayerArea], a

	ld b, $4C
	ld c, $03
	jp HandleMoveRoom

	.move8
	cp $4C
	jp nz, .gold1

	ld a, 0
	ld [wPlayerArea], a

	ld b, $4A
	ld c, $01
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
	cp $AC
	jp nz, .item4

	ld a, IBOMB
	ld [wItemType], a
	ld a, 1
	ld [wItemAmount], a
	jp HandleItemRoom

	.item4
	cp $1E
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