SECTION "Shop Menu State", WRAM0
wTalkState:: db ; left uninitialized intentionally as a psuedo-random value

SECTION "Shop Menu Talk", ROM0
HandleTalkState::
	ld a, [wTalkState]
	and %00000011

	; pick message based on wTalkState
	cp 0
	jr nz, .1
	ld de, ShopMenuText.talk1
	jr .print

	.1
	cp 1
	jr nz, .2
	ld de, ShopMenuText.talk2
	jr .print

	.2
	cp 2
	jr nz, .3
	ld de, ShopMenuText.talk3
	jr .print

	.3
	ld de, ShopMenuText.talk4

	.print
	; update wTalkState
	ld a, [wTalkState]
	inc a
	ld [wTalkState], a

	call ClearBottomUI
	call HideCursor

	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress

	jp ShopMenuInit