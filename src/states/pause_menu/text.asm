INCLUDE "src/charmap.inc"

SECTION "Pause Menu Text", ROM0

PauseMenuText::
	setcharmap main
	.uiSave:: db "save", "<END>"
	.uiOption:: db "option", "<END>"