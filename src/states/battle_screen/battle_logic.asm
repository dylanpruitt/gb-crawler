INCLUDE "src/constants.inc"
INCLUDE "src/audio/macros.asm"

SECTION "Battle Logic", ROM0
PlayerAttack::
	call ClearBottomUI
	call HideCursor

	ld a, [wPlayer.atk]
	ld b, a
	ld a, [wEnemyDefending]
	cp 1
	jr nz, .attack
	; if enemy is defending, halve attack damage and reset wEnemyDefending
	srl b
	xor a
	ld [wEnemyDefending], a

	.attack
	ld a, [wEnemy.hp]
	call LowBoundSub ; subtract player attack from enemy HP
	ld [wEnemy.hp], a
	ld a, b
	ld [wDamage], a

	ld de, BattleText.enemyDamage
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ret

PlayerDefend::
	call ClearBottomUI
	call HideCursor

	ld a, 1
	ld [wPlayerDefending], a

	ld de, BattleText.defending
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ret

GetBattleRewards:
	ld de, BattleText.rewards
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ld a, [wPlayer.xp]   ; add xp
	ld hl, wEnemy.xp
	add [hl]
	daa
	ld [wPlayer.xp], a
	ld a, [wPlayer.gold] ; add gold
	inc hl
	add [hl]
	daa
	ld [wPlayer.gold], a
	; level up logic
	ld a, [wPlayer.level]
	ld b, a
	ld hl, XPToNext
	ld a, l
	add b
	ld l, a
	ld a, [hl]
	ld b, a
	ld a, [wPlayer.xp]
	cp b
	call nc, PromotePlayer
	ret

CheckEnemyDied::
	ld a, [wEnemy.hp]
	cp 0
	jp nz, EnemyPhase

	call StopPlayingAudio

	; fade out enemy metasprite
	ld a, %10000000
	ld [wOBPIToSet], a
	call OBJPaletteFadeIn

	ld h, HIGH(wEnemy.metasprite)
	ld l, LOW(wEnemy.metasprite)
	call LoadMetaspriteAddressFromHL

	xor a
	ld [wOAMOffset], a
	call HideMetasprite

	ld a, %10000000
	ld [wOBPIToSet], a
	ld hl, Palettes.UI
	call SetOBJPalette

	ld a, [wFightingBoss]
	cp 1
	jr nz, .next

	ld de, BattleText.wonAgainstBoss
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	ld a, %10000000
	ld [wBGPIToSet], a
	ld a, 8
	ld [wNumColorsToFade], a
	call BGPaletteFadeIn

	jp InitWinScreen

	.next
	ld a, 1
	ld [wRepeatEnabled], a

	ld de, BattleText.won
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	call GetBattleRewards

	ld a, 10
	ld [wStepsUntilBattle], a
	
	ld a, [wAmbush]
	cp 1
	jp nz, JpMain
	jp HandleAmbushRoom.fade

EnemyPhase:
	ld a, [wEnemyID]
	cp 0
	jr nz, .isBrute
	; goblins attack every turn
	jr EnemyAttack

	.isBrute
	cp 1
	jr nz, .isSaber
		; brute AI follows a 2-turn pattern:
		; 1: charge up
		; 2: charge attack
		ld a, [wAIState]
		cp 0
		jr nz, .charged
		inc a
		ld [wAIState], a
		jp EnemyCharging

		.charged
		xor a
		ld [wAIState], a
		jp EnemyChargeAttack

	.isSaber
	cp 2
	jr nz, .isRex
		; saber AI follows a 2-turn pattern:
		; 1: attack
		; 2: defend
		ld a, [wAIState]
		cp 0
		jr nz, .defend
		inc a
		ld [wAIState], a
		jp EnemyAttack

		.defend
		xor a
		ld [wAIState], a
		jp EnemyDefend

	.isRex
		; rex AI is a bit more random, attack can go into anything
		; but other than that each move has a specific one after it
		; 0: attack -> 1 or 3
		; 1: charge up -> 2
		; 2: charge attack -> 0
		; 3: defend -> 0
		ld a, [wAIState]
		cp 0
		jr nz, .rex1

		ld b, a
		; not truly random, but adds some variation to what comes after attack
		ld a, [wEnemy.hp]
		inc a
		add b
		and %00000011
		cp 2
		jr nz, .rexValidMove
		xor a

		.rexValidMove
		ld [wAIState], a
		jp EnemyAttack

		.rex1
		cp 1
		jr nz, .rex2

		inc a
		ld [wAIState], a
		jp EnemyCharging

		.rex2
		cp 2
		jr nz, .rex3

		xor a
		ld [wAIState], a
		jp EnemyChargeAttack

		.rex3
		xor a
		ld [wAIState], a
		jp EnemyDefend


EnemyAttack:
	ld de, BattleText.enemyAttacks
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	; enemy attacks
	ld a, [wEnemy.atk]
	ld b, a
	ld a, [wPlayerDefending]
	cp 1
	jr nz, .attack
	srl b

	.attack
	ld a, [wPlayer.hp]
	call LowBoundSub ; subtract player attack from enemy HP
	ld [wPlayer.hp], a
	ld a, b
	ld [wDamage], a

	ld de, BattleText.playerDamage
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI
	jp CheckPlayerDied

EnemyCharging:
	ld de, BattleText.enemyCharging
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI
	jp InitCommandPhase

EnemyChargeAttack:
	ld de, BattleText.enemyChargeAttacks
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	; enemy attacks for extra damage
	ld a, [wEnemy.atk]
	add $04
	ld b, a
	ld a, [wPlayerDefending]
	cp 1
	jr nz, EnemyAttack.attack
	srl b

	jr EnemyAttack.attack

EnemyDefend:
	ld a, 1
	ld [wEnemyDefending], a

	ld de, BattleText.enemyDefend
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	jp InitCommandPhase

CheckPlayerDied:
	ld a, [wPlayer.hp]
	cp 0
	jp nz, InitCommandPhase

	call StopPlayingAudio

	ld de, BattleText.gameOver
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	xor a
	ld [wOAMOffset], a
	call HideMetasprite

	ld a, %10000000
	ld [wBGPIToSet], a
	ld a, 8
	ld [wNumColorsToFade], a
	call BGPaletteFadeIn

	jp EntryPoint

PromotePlayer:
	ld de, BattleText.levelUp
	ld hl, $99C1
	call DrawTypewriterText

	ld a, [wPlayer.maxHP]
	add $03
	daa
	ld [wPlayer.hp], a
	ld [wPlayer.maxHP], a
	ld a, [wPlayer.atk]
	inc a
	ld [wPlayer.atk], a
	ld a, [wPlayer.level]
	inc a
	ld [wPlayer.level], a

	call WaitForAPress
	call ClearBottomUI
	ret

EscapeBattle::
	ld de, BattleText.escape
	ld hl, $99C1
	call DrawTypewriterText
	call WaitForAPress
	call ClearBottomUI

	call StopPlayingAudio

	; fade out enemy metasprite
	ld a, %10000000
	ld [wOBPIToSet], a
	call OBJPaletteFadeIn

	ld h, HIGH(wEnemy.metasprite)
	ld l, LOW(wEnemy.metasprite)
	call LoadMetaspriteAddressFromHL

	xor a
	ld [wOAMOffset], a
	call HideMetasprite

	ld a, %10000000
	ld [wOBPIToSet], a
	ld hl, Palettes.UI
	call SetOBJPalette

	ld a, 1
	ld [wRepeatEnabled], a

	ld a, 13
	ld [wStepsUntilBattle], a
	
	jp JpMain