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
	.talk1::
		db "i like money.", "<END>"
	.talk2::
		db "my name's brian."
		db "<LINE>"
		db "i'm a"
		db "<LINE>"
		db "heartbreaker."
		db "<END>"
	.talk3::
		db "you can use a"
		db "<LINE>"
		db "repel in battle"
		db "<LINE>"
		db "to run away."
		db "<END>"
	.talk4::
		db "i hate this job.", "<END>"
	.item1::
		db "herb  03", "<END>"
	.item2::
		db "repel 05", "<END>"
	.item3::
		db "bomb  05", "<END>"
	.item4::
		db "key", "<KEY_CHAR>", "  05", "<END>"