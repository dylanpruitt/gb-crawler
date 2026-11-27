INCLUDE "src/constants.inc"
SECTION "Item Vars", WRAM0
wItemType:: db ; INONE, IHERB, IBOMB, IREPEL
wItemAmount:: db ; used in AddItemsToInventory to add certain number of wItemType items

SECTION "Item Utils", ROM0
; Logic for player to use items during battle. Assumes this won't be called on an item with INONE.
; @param hl: address in wInventory storing item index (IHERB, IBOMB, IREPEL)
UseItemBattle::
	ld a, [hl]
	push hl

	; get offset address in TextLookup, then go there to find the item name
	ld hl, TextLookup.item
	add l
	ld l, a
	; set wItemText to point to item name
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	; print message about using item
	ld de, ItemText.use
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	pop hl
	ld a, [hl]
	push hl

	cp IHERB
	jr nz, .repel
	call useHerb
	jr .updateItemCount

	.repel
	cp IREPEL
	jr nz, .bomb

	ld a, [wFightingBoss]
	cp 1
	jr nz, .repelOK
	; if player is fighting the boss, they can't use repel to flee
	ld de, ItemText.cantUseRepel
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI
	pop hl
	ret

	.repelOK
	call useRepelBattle
	jr .updateItemCount

	.bomb
	cp IBOMB
	jr nz, .updateItemCount
	call useBomb ; bombs aren't used in the dungeon, just in battle

	; get item count and decrement - if new count is 0 set item to INONE
	.updateItemCount
	pop hl
	inc hl
	ld a, [hl]
	sub 1
	daa

	ld [hld], a
	cp 0
	jr nz, .end

	ld a, INONE
	ld [hl], a

	.end
	ret

; Logic for player to use items in dungeon. Assumes this won't be called on an item with INONE.
; @param hl: address in wInventory storing item index (IHERB, IBOMB, IREPEL)
UseItemDungeon::
	ld a, [hl]
	ld b, a
	push hl

	; get offset address in TextLookup, then go there to find the item name
	ld hl, TextLookup.item
	add l
	ld l, a
	; set wItemText to point to item name
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	; can't use bombs outside of battle - prints a message and exits early if player tries
	ld a, b

	cp IBOMB
	jr nz, .notBomb

	ld de, ItemText.cantUseBomb
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	pop hl
	ret

	.notBomb
	; print message about using item
	ld de, ItemText.use
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	pop hl
	ld a, [hl]
	push hl

	cp IHERB
	jr nz, .repel
	call useHerb
	jr .updateItemCount

	.repel
	cp IREPEL
	ret nz
	call useRepelDungeon
	jr .updateItemCount
	

	; get item count and decrement - if new count is 0 set item to INONE
	.updateItemCount
	pop hl
	inc hl
	ld a, [hl]
	sub 1
	daa

	ld [hld], a
	cp 0
	ret nz

	ld a, INONE
	ld [hl], a

	ret

; Heal player for 15 HP.
useHerb:
	ld a, [wPlayer.maxHP]
	ld c, a
	ld b, $15
	ld a, [wPlayer.hp]
	call HighBoundAdd
	ld [wPlayer.hp], a

	ld de, ItemText.useHerb
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI
	ret

; Deal 6 damage to an enemy.
useBomb:
	ld a, [wEnemy.hp]
	ld b, $06
	call LowBoundSub
	ld [wEnemy.hp], a
	ld a, b
	ld [wDamage], a

	ld de, BattleText.enemyDamage
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI
	ret

; Escape a battle without any reward.
useRepelBattle:
	ld a, 1
	ld [wFleeing], a
	ret

; Avoid enemies for longer.
useRepelDungeon:
	ld a, [wStepsUntilBattle]
	add 20
	ld [wStepsUntilBattle], a

	ld de, ItemText.useRepel
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ret

; Sets b to 1 if player has items, sets b to 0 otherwise.
CheckPlayerInventory::
	ld b, 1
	ld hl, wInventory
	REPT 4
		ld a, [hli]
		cp INONE
		ret nz
		inc hl
	ENDR
	dec b
	ret

DrawItemPicker::
	call ClearBottomUI
	ld a, [wInventory]
	cp INONE
	jr z, .item2

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item1
	ld hl, $99C2
	call DrawText
	.item2
	ld a, [wInventory+2]
	cp INONE
	jr z, .item3

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item2
	ld hl, $99CA
	call DrawText
	.item3
	ld a, [wInventory+4]
	cp INONE
	jr z, .item4

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item3
	ld hl, $99E2
	call DrawText
	.item4
	ld a, [wInventory+6]
	cp INONE
	ret z

	ld hl, TextLookup.item
	add l
	ld l, a
	ld a, [hli]
	ld [wItemText+1], a
	ld a, [hl]
	ld [wItemText], a

	ld de, BattleText.item4
	ld hl, $99EA
	call DrawText
	ret

; Adds items to inventory, stacking them if the item type already exists in player inventory
; @param wItemType: type of item to add
; @param wItemAmount: number of item to add
AddItemsToInventory::
	ld a, [wItemType]
	ld b, a
	ld c, 0
	ld hl, wInventory

	; if item type already exists in inventory, stack those items instead of adding to new slot
	.loop
	ld a, [hl]
	cp b
	jr z, .addItems

	ld a, c
	cp 3
	jr z, .checkEmpty

	inc c
	; offset to next item type
	inc hl
	inc hl
	jr .loop

	; check for empty slot to use - should always have at least one open since the demo only has 3 items
	.checkEmpty
	ld c, 0
	ld hl, wInventory

	.loop2
	ld a, [hl]
	cp INONE
	jr z, .useEmptySlot

	ld a, c
	cp 3
	ret z

	inc c
	; offset to next item type
	inc hl
	inc hl
	jr .loop2

	.useEmptySlot
	; change INONE slot to item type + initialize item amount to wItemAmount 
	ld a, b
	ld [hli], a
	ld a, [wItemAmount]
	ld [hl], a
	ret

	.addItems
	ld a, [wItemAmount]
	ld c, a
	; next byte stores item amount
	inc hl
	ld a, [hl]
	add c
	daa
	ld [hl], a
	ret