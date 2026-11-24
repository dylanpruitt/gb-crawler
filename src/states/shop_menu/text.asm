INCLUDE "src/charmap.inc"

SECTION "Shop Menu Text", ROM0

ShopMenuText::
	setcharmap main
	.shopIntro::
		db "buy"
		db "<LINE>"
		db "somethin"
		db "<LINE>"
		db "will ya!"
		db "<END>"
	.uiBuy:: db "buy", "<END>"
	.uiTalk:: db "talk", "<END>"
	.uiExit:: db "exit", "<END>"