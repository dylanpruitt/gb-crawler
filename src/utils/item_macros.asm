DEF IN_DUNGEON EQU $00
DEF IN_BATTLE EQU $01

; Logic for player to use items during battle. Assumes this won't be called on an item with INONE.
; @param hl: item index in wInventory
; @param 1: 1 if using item in battle, 0 if using item in dungeon
MACRO use_item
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

	pop hl
	ld a, [hl]
	push hl

	cp IHERB
	jr nz, .repel
	use_herb
	jr .updateItemCount

	.repel
	cp IREPEL
	jr nz, .bomb

	ld a, \1
	cp IN_BATTLE
	jr nz, .repel_dungeon
	use_repel_battle
	jr .updateItemCount
	.repel_dungeon
	use_repel_dungeon
	jr .updateItemCount

	.bomb
	cp IBOMB
	jr nz, .updateItemCount

	ld a, \1
	cp IN_BATTLE
	jr nz, .bomb_dungeon
	use_bomb_battle
	jr .updateItemCount
	.bomb_dungeon
	use_bomb_dungeon
	jr .updateItemCount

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
ENDM

; Heal player for 15 HP.
MACRO use_herb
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
ENDM

; Deal damage to an enemy.
MACRO use_bomb_battle
	; TODO print message for bomb

	ld a, [wEnemy.hp]
	ld b, 6
	call LowBoundSub

	; TODO print message for enemy damage
ENDM

; Blow up a cracked wall tile player is facing.
MACRO use_bomb_dungeon
	
ENDM

; Escape a battle.
MACRO use_repel_battle
	
ENDM

; Avoid enemies for longer.
MACRO use_repel_dungeon
	; TODO print message for repel

	ld a, 20
	ld [wStepsUntilBattle], a

	; TODO print message for enemy avoiding
ENDM