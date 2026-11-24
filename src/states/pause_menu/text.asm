INCLUDE "src/charmap.inc"

SECTION "Pause Menu Text", ROM0

PauseMenuText::
	setcharmap main
	.uiSave:: db "save", "<END>"
	.uiOption:: db "option", "<END>"
	.textSpeed:: db "set text speed", "<END>"
	.textSpeed2:: db "1 2 3 4 5", "<END>"
	.testMessage:: db "press a to save", "<END>"
	.savedTextSpeed:: db "saved text speed!", "<END>"