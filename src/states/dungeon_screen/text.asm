INCLUDE "src/charmap.inc"

SECTION "Dungeon Screen Text", ROM0

DungeonText::
	setcharmap main
	.doorOpen:: db "the door unlocks!", END_STRING_CHAR
	.noKeys:: db "no <KEY_CHAR>keys!", END_STRING_CHAR
	.chestItem::
		db "found "
		db "<STRPTR>"
		dw wItemText
		db " x"
		db "<NUM>"
		dw wItemAmount
		db "!"
		db "<END>"
	.chestKey:: db "found a key!", END_STRING_CHAR
	.emptyChest:: db "chest is empty!", END_STRING_CHAR
	.hp::
		db "hp <NUM>"
		dw wPlayer.hp
		db "/<NUM>"
		dw wPlayer.maxHP
		db "<END>"
	.numKeys::
		db "<KEY_CHAR> <NUM>"
		dw wDungeonKeys
		db "<END>"
	.foundMap:: db "found a map!", END_STRING_CHAR
	.foundMap2::
		db "press select to"
		db "<LINE>"
		db "view the map."
		db "<END>"
	.emptyRoom:: db "room is empty...", END_STRING_CHAR
	.ambush:: db "it's an ambush!", END_STRING_CHAR
	.foundGold::
		db "found "
		db "<NUM>"
		dw wGoldReward
		db " gold!"
		db "<END>"
	.bossIntro::
		db "you sense a strong"
		db "<LINE>"
		db "enemy. proceed?"
		db "<END>"