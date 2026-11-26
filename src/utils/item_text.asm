INCLUDE "src/charmap.inc"

SECTION "Item Text", ROM0

ItemText::
	.herb:: db "herb", "<END>"
	.repel:: db "repel", "<END>"
	.bomb:: db "bomb", "<END>"
	.use::
		db "you use "
		db "<STRPTR>"
		dw wItemText
		db "!"
		db "<END>"
	.useHerb::
		db "you heal 15 hp!", "<END>"
	.useBomb::
		db "you throw a bomb!", "<END>"
	.useRepel::
		db "the repel wards"
		db "<LINE>"
		db "off monsters."
		db "<END>"
	.cantUseBomb::
		db "can't use bomb!", "<END>"
	.cantUseRepel::
		db "can't run from"
		db "<LINE>"
		db "this battle!"
		db "<END>"

TextLookup::
	.item::
	dw ItemText.herb
	dw ItemText.repel
	dw ItemText.bomb