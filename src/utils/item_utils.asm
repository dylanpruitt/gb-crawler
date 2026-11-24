INCLUDE "src/constants.inc"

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
	dec a

	ld [hld], a
	cp 0
	jr nz, .end

	ld a, INONE
	ld [hl], a

	.end
	ret

; Heal player for 15 HP.
useHerb:
	ld a, [wPlayer.maxHP]
	ld c, a
	ld b, 15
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
	ld b, 6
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