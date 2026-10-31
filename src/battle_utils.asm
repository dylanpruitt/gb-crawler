INCLUDE "src/charmap.inc"

SECTION "Battle Variables", WRAM0

wEnemy::
	.hp:: db
	.atk:: db
	.def:: db
	.xp:: db
	.gold:: db

wPlayer::
	.hp:: db
	.maxHP:: db
	.atk:: db
	.def:: db
	.xp:: db
	.gold:: db
	.level:: db

wDamage:: db
wCursor:: db
wDefending:: db

wInventory:: ds 8 ; can hold 4 different items - byte 1 is item index, byte 2 is item count
wItemText:: dw
wMonsterPtr:: dw

SECTION "Battle Utils", ROM0

GoblinSprite:: INCBIN "assets/goblin.2bpp"
GoblinSpriteEnd::

BruteSprite:: INCBIN "assets/goblin.2bpp"
BruteSpriteEnd::

ItemText::
	.herb db "herb", "<END>"
	.repel db "repel", "<END>"
	.bomb db "bomb", "<END>"
MonsterText::
	.goblin db "goblin", "<END>"
	.brute db "brute", "<END>"
TextLookup::
	.item::
	dw ItemText.herb
	dw ItemText.repel
	dw ItemText.bomb

; Macro for initializing enemy stats.
MACRO enemy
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
; enemy macro params: HP, atk, def, xp, gold, ptr to name
cp 0
jr nz, .enemy2
enemy 2, 1, 0, 1, 1, MonsterText.goblin
ret
.enemy2
cp 1
jr nz, .enemy3
enemy 5, 3, 1, 3, 2, MonsterText.brute
ret
.enemy3
cp 2
jr nz, .enemy4
enemy 2, 1, 0, 1, 3, MonsterText.goblin
ret
.enemy4
enemy 2, 1, 0, 10, 10, MonsterText.goblin
ret

XPToNext:: db $00, $05, $20, $45, $80

BattleText::
	setcharmap main
	.item1::
		db "<STRPTR>"
		dw wItemText
		db " x"
		db "<NUM>"
		dw wInventory+1
		db "<END>"
	.item2::
		db "<STRPTR>"
		dw wItemText
		db " x"
		db "<NUM>"
		dw wInventory+3
		db "<END>"
	.item3::
		db "<STRPTR>"
		dw wItemText
		db " x"
		db "<NUM>"
		dw wInventory+5
		db "<END>"
	.item4::
		db "<STRPTR>"
		dw wItemText
		db " x"
		db "<NUM>"
		dw wInventory+7
		db "<END>"
	.intro::
		db "<STRPTR>"
		dw wMonsterPtr
		db " draws near!"
		db "<END>"
	.hp::
		db "hp <NUM>"
		dw wPlayer.hp
		db "<END>"
	.xp::
		db "xp <NUM>"
		dw wPlayer.xp
		db "<END>"
	.gold::
		db "gold <NUM>"
		dw wPlayer.gold
		db "<END>"
	.uiCmd:: db "cmd", "<END>"
	.uiAttack:: db "attack", "<END>"
	.uiDefend:: db "defend", "<END>"
	.uiItem:: db "item", "<END>"
	.uiNoItems:: db "no items in bag!", "<END>"
	.enemyDamage::
		db "<STRPTR>"
		dw wMonsterPtr
		db " took <NUM>"
		dw wDamage
		db "<LINE>"
		db " damage!"
		db "<END>"
	.defending::
		db "you defend!"
		db "<END>"
	.enemyAttacks::
		db "<STRPTR>"
		dw wMonsterPtr
		db " attacks!"
		db "<END>"
	.playerDamage::
		db "you took <NUM>"
		dw wDamage
		db "<LINE>"
		db " damage!"
		db "<END>"
	.won::
		db "you won the"
		db "<LINE>"
		db " battle!"
		db "<END>"
	.rewards::
		db "gain "
		db "<NUM>"
		dw wEnemy.xp
		db " xp and"
		db "<LINE>"
		db "<NUM>"
		dw wEnemy.gold
		db " gold!"
		db "<END>"
	.levelUp::
		db "you leveled up!", "<END>"
	.gameOver:: db "you wiped out...", "<END>"
