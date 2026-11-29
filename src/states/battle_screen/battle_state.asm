SECTION "Battle Variables", WRAM0

wEnemy::
	.hp:: db
	.atk:: db
	.def:: db
	.xp:: db
	.gold:: db
	.metasprite:: dw

wPlayer::
	.hp:: db
	.maxHP:: db
	.atk:: db
	.def:: db
	.xp:: db
	.gold:: db
	.level:: db

wDamage:: db
wPlayerDefending:: db
wEnemyDefending:: db
wFleeing:: db

wInventory:: ds 8 ; can hold 4 different items - byte 1 is item index, byte 2 is item count
wItemText:: dw
wMonsterPtr:: dw

wEnemyID:: db
wAIState:: db
wAmbush:: db
wFightingBoss:: db