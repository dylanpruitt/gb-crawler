INCLUDE "src/charmap.inc"

SECTION "Dungeon Screen Text", ROM0

DungeonText::
	setcharmap main
	.doorOpen:: db "the door unlocks!", END_STRING_CHAR
	.noKeys::
		db "no keys!", END_STRING_CHAR