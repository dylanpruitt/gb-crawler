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

TextLookup::
	.item::
	dw ItemText.herb
	dw ItemText.repel
	dw ItemText.bomb