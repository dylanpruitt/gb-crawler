INCLUDE "src/charmap.inc"

SECTION "Battle Variables", WRAM0

wEnemy::
	.hp:: db
	.atk:: db
	.def:: db
	.xp:: db
	.gold:: db
	.name:: ds 8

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

SECTION "Battle Utils", ROM0

Goblin: db "goblin", "<END>"

GoblinSprite:: INCBIN "assets/goblin.2bpp"
GoblinSpriteEnd::

BruteSprite:: INCBIN "assets/goblin.2bpp"
BruteSpriteEnd::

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
ENDM

; Initializes enemy state. Uses hl to set wEnemy stats.
; @param a: enemy ID
InitEnemy::
; enemy macro params: HP, atk, def, xp, gold
cp 0
jr nz, .enemy2
enemy 2, 1, 0, 1, 2
ret
.enemy2
cp 1
jr nz, .enemy3
enemy 5, 3, 1, 3, 4
ret
.enemy3
cp 2
jr nz, .enemy4
enemy 2, 1, 0, 1, 3
ret
.enemy4
enemy 2, 1, 0, 1, 3
ret

XPToNext:: db $00, $05, $20, $45, $80

BattleText::
	setcharmap main
	.intro::
		db "<STR>"
		dw Goblin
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
		db "<STR>"
		dw Goblin
		db " took <NUM>"
		dw wDamage
		db "<LINE>"
		db " damage!"
		db "<END>"
	.defending::
		db "you defend!"
		db "<END>"
	.enemyAttacks::
		db "<STR>"
		dw Goblin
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
