INCLUDE "hardware.inc"
INCLUDE "src/constants.inc"

SECTION "Pick Num Items State", WRAM0
wItemMaxAmount:: db ; stores max amount of item player could buy - var is in BCD format
wAmountToBuy:: db ; amount of item player currently has selected
wTotalItemCost:: db ; tracks cost of buying wAmountToBuy items - var is in BCD format
wItemCost:: db ; cost of one item player has selected

SECTION "Pick Num Items Logic", ROM0
HandlePickNumItems::
	; initialize state
	ld a, 1
	ld [wAmountToBuy], a
	ld a, b
	ld [wItemCost], a
	ld [wTotalItemCost], a
	call CalculateItemMaxAmount

	call HideCursor
	call ClearBottomUI

	; print item player is buying
	ld a, [wCursor]
	cp 0
	jr nz, .1
	ld de, ShopMenuText.buyingItem1
	jr .print
	.1
	cp 1
	jr nz, .2
	ld de, ShopMenuText.buyingItem2
	jr .print
	.2
	cp 2
	jr nz, .3
	ld de, ShopMenuText.buyingItem3
	jr .print
	.3
	ld de, ShopMenuText.buyingItem4

	.print
	ld hl, $99C1
	call DrawText

	ld de, ShopMenuText.numItemsToBuy
	ld hl, $99CF
	call DrawText

	ld de, ShopMenuText.totalCost
	ld hl, $99E3
	call DrawText

	ld de, ShopMenuText.haveGold
	ld hl, $9A03
	call DrawText
PickNumMain:
	halt
	call UpdateKeys
CheckUp:
	ld a, [wNewKeys]
	and a, PAD_UP
	jr z, CheckLeft
HandleUp:
	; up input adds 5 from amount to buy, unless input is >wItemMaxAmount-5 or wItemMaxAmount < 6 in which case wAmountToBuy is set to wItemMaxAmount
	ld a, [wItemMaxAmount]
	cp 6
	jr c, .highBound

	ld b, a
	ld a, [wAmountToBuy]
	add 5
	daa

	cp b
	jr nc, .highBound
	jr .next

	.highBound
	ld a, [wItemMaxAmount]

	.next
	ld [wAmountToBuy], a

	call UpdateCostText

	jr PickNumMain

CheckLeft:
	ld a, [wNewKeys]
	and a, PAD_LEFT
	jr z, CheckDown
HandleLeft:
	ld a, [wAmountToBuy]
	cp 2
	jr c, PickNumMain

	sub 1
	daa
	ld [wAmountToBuy], a

	call UpdateCostText

	jr PickNumMain

CheckDown:
	ld a, [wNewKeys]
	and a, PAD_DOWN
	jr z, CheckRight
HandleDown:
	; down input subtracts 5 from amount to buy, unless input is <=5 in which case wAmountToBuy is set to 1
	ld a, [wAmountToBuy]
	cp 7
	jr c, .lowBound

	sub 5
	daa
	jr .next

	.lowBound
	ld a, 1

	.next
	ld [wAmountToBuy], a
	
	call UpdateCostText

	jr PickNumMain

CheckRight:
	ld a, [wNewKeys]
	and a, PAD_RIGHT
	jr z, CheckA
HandleRight:
	ld a, [wItemMaxAmount]
	ld b, a
	ld a, [wAmountToBuy]
	cp b
	jr nc, PickNumMain

	add 1
	daa
	ld [wAmountToBuy], a

	call UpdateCostText

	jr PickNumMain

CheckA:
	ld a, [wNewKeys]
	and a, PAD_A
	jr z, CheckB
	jr BuyItems

CheckB:
	ld a, [wNewKeys]
	and a, PAD_B
	jp z, PickNumMain
	jp HandleBuyState

BuyItems:
	; update player gold
	ld a, [wTotalItemCost]
	ld b, a
	ld a, [wPlayer.gold]
	sub b
	daa
	ld [wPlayer.gold], a

	; if player bought dungeon keys, update wDungeonKeys. otherwise add items to inventory below
	ld a, [wCursor]
	cp 3
	jr nz, .addItems

	ld a, [wDungeonKeys]
	ld b, a
	ld a, [wAmountToBuy]
	add b
	daa
	ld [wDungeonKeys], a

	jr .next

	.addItems
	; set item type
	ld a, [wCursor]
	cp 0
	jr nz, .1
	ld a, IHERB
	jr .addItemsNext
	.1
	cp 1
	jr nz, .2
	ld a, IREPEL
	jr .addItemsNext
	.2
	ld a, IBOMB

	.addItemsNext
	ld [wItemType], a
	ld a, [wAmountToBuy]
	ld [wItemAmount], a
	call AddItemsToInventory

	.next
	halt
	call ClearBottomUI

	ld de, ShopMenuText.boughtStuff
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	jp HandleBuyState

; @param wCursor: index of item player is buying (set in buy_items.asm)
; @param b: cost of item (carried over from buy_items.asm)
; @return wAmountToBuy
CalculateItemMaxAmount:
	ld a, [wPlayer.gold]
	ld c, 0

	.loop
	cp b
	jr c, .end
	sub b
	daa

	ld d, a
	ld a, c
	add 1
	daa
	ld c, a
	ld a, d
	jr .loop

	.end
	ld a, c
	ld [wItemMaxAmount], a
	ret

UpdateCostText:
	call CalculateTotalItemCost

	halt
	ld de, ShopMenuText.numItemsToBuy
	ld hl, $99CF
	call DrawText

	ld de, ShopMenuText.totalCost
	ld hl, $99E3
	call DrawText
	ret

; @param wAmountToBuy: amount of item to buy
; @param wItemCost: cost of one item
; @return wTotalItemCost
CalculateTotalItemCost:
	ld a, [wAmountToBuy]
	ld b, a
	ld a, [wItemCost]
	ld c, a

	xor a
	ld [wTotalItemCost], a
	ld d, a

	.loop
	ld a, [wTotalItemCost]
	add c
	daa
	ld [wTotalItemCost], a

	; wAmountToBuy uses BCD so I have to use daa here instead of a simple 'inc d'
	; otherwise a value like '20' will be treated as $20 (32)
	ld a, d
	add 1
	daa
	ld d, a

	cp b
	jr c, .loop

	ret