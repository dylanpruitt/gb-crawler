INCLUDE "src/constants.inc"

SECTION "Battle Utils", ROM0

GoblinSprite:: INCBIN "assets/goblin.2bpp"
GoblinSpriteEnd::

BruteSprite:: INCBIN "assets/goblin.2bpp"
BruteSpriteEnd::

; Macro for initializing enemy stats.
MACRO enemy
	ld [wEnemyID], a

	ld hl, wEnemy.hp
	ld [hl], \1 ; HP
	inc hl
	ld [hl], \2 ; ATK
	inc hl
	ld [hl], \3 ; DEF
	inc hl
	ld [hl], \4 ; XP
	inc hl
	ld [hl], \5 ; GOLD
	inc hl

	ld a, HIGH(\6)
	ld [wMonsterPtr], a
	ld a, LOW(\6)
	ld [wMonsterPtr+1], a

	ld a, HIGH(\7) ; metasprite
	ld [hli], a
	ld a, LOW(\7)
	ld [hl], a
ENDM

InitInventory::
	ld hl, wInventory
	ld a, IHERB ; add 1 herb
	ld [hli], a
	ld a, $04
	ld [hli], a
	ld a, IREPEL ; add 1 repel
	ld [hli], a
	ld a, $01
	ld [hli], a
	ld a, INONE ; no item in this space
	ld [hli], a
	ld [hli], a
	ld a, IBOMB ; add 1 bomb
	ld [hli], a
	ld a, $01
	ld [hli], a

; Initializes enemy state. Uses hl to set wEnemy stats.
; @param a: enemy ID
InitEnemy::
; enemy macro params: HP, atk, def, xp, gold, ptr to name, ptr to metasprite
cp 0
jr nz, .enemy2
enemy 2, 1, 0, 1, 1, MonsterText.goblin, GoblinMetasprite
ret
.enemy2
cp 1
jr nz, .enemy3
enemy 5, 3, 1, 3, 2, MonsterText.brute, GoblinMetasprite
ret
.enemy3
cp 2
jr nz, .enemy4
enemy 2, 1, 0, 1, 3, MonsterText.goblin, GoblinMetasprite
ret
.enemy4
enemy 2, 1, 0, 10, 10, MonsterText.goblin, GoblinMetasprite
ret

XPToNext:: db $00, $05, $20, $45, $80