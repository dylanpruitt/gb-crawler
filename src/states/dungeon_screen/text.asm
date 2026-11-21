INCLUDE "src/charmap.inc"

SECTION "Dungeon Screen Text", ROM0

DungeonText::
	setcharmap main
	.doorOpen:: db "the door unlocks!", END_STRING_CHAR
	.noKeys:: db "no keys!", END_STRING_CHAR
	.chestKey:: db "found a key!", END_STRING_CHAR
	.emptyChest:: db "chest is empty!", END_STRING_CHAR
	.hp::
		db "hp <NUM>"
		dw wPlayer.hp
		db "/<NUM>"
		dw wPlayer.maxHP
		db "<END>"