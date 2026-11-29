INCLUDE "src/charmap.inc"

SECTION "Battle Text", ROM0

MonsterText::
	.goblin:: db "goblin", "<END>"
	.brute:: db "brute", "<END>"
	.saber:: db "saber", "<END>"
	.rex:: db "rex", "<END>"

BattleText::
	setcharmap main
	.item1::
		db "<STRPTR>"
		dw wItemText
		db " "
		db "<NUM>"
		dw wInventory+1
		db "<END>"
	.item2::
		db "<STRPTR>"
		dw wItemText
		db " "
		db "<NUM>"
		dw wInventory+3
		db "<END>"
	.item3::
		db "<STRPTR>"
		dw wItemText
		db " "
		db "<NUM>"
		dw wInventory+5
		db "<END>"
	.item4::
		db "<STRPTR>"
		dw wItemText
		db " "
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
		db "<LINE>"
		db "  /<NUM>"
		dw wPlayer.maxHP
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
	.enemyChargeAttacks::
		db "<STRPTR>"
		dw wMonsterPtr
		db " unleashes a"
		db "<LINE>"
		db "powerful attack!"
		db "<END>"
	.enemyCharging::
		db "<STRPTR>"
		dw wMonsterPtr
		db " prepares for"
		db "<LINE>"
		db "a strong attack!"
		db "<END>"
	.enemyDefend::
		db "<STRPTR>"
		dw wMonsterPtr
		db " defends!"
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
	.wonAgainstBoss:: db "you beat the boss!", "<END>"
	.escape::
		db "you escape the"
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
