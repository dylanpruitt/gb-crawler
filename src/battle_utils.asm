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

wCursor:: db
wTest:: dw

SECTION "Battle Utils", ROM0

Goblin: db "goblin", "<END>"

GoblinSprite:: INCBIN "assets/goblin.2bpp"
GoblinSpriteEnd::

BruteSprite:: INCBIN "assets/goblin.2bpp"
BruteSpriteEnd::

; Initializes enemy state. Uses hl to set wEnemy stats.
; @param a: enemy ID
InitEnemy::

cp 0
jr nz, .brute

ld hl, wEnemy.hp
ld [hl], 2 ; HP
inc hl
ld [hl], 1 ; ATK
inc hl
ld [hl], 0 ; DEF
inc hl
ld [hl], 1 ; XP
inc hl
ld [hl], 3 ; GOLD
inc hl
ret

.brute
cp 1
jr nz, .enemy3

ld hl, wEnemy.hp
ld [hl], 5 ; HP
inc hl
ld [hl], 3 ; ATK
inc hl
ld [hl], 1 ; DEF
inc hl
ld [hl], 3 ; XP
inc hl
ld [hl], 7 ; GOLD
ret

.enemy3
cp 2
jr nz, .enemy4

ld hl, wEnemy.hp
ld [hl], 2 ; HP
inc hl
ld [hl], 1 ; ATK
inc hl
ld [hl], 0 ; DEF
inc hl
ld [hl], 1 ; XP
inc hl
ld [hl], 3 ; GOLD
ret

.enemy4
ld hl, wEnemy.hp
ld [hl], 2 ; HP
inc hl
ld [hl], 1 ; ATK
inc hl
ld [hl], 0 ; DEF
inc hl
ld [hl], 1 ; XP
inc hl
ld [hl], 3 ; GOLD
ret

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
	.uiCmd:: db "cmd", "<END>"
	.uiAttack:: db "attack", "<END>"
	.uiDefend:: db "defend", "<END>"
	.uiItem:: db "item", "<END>"