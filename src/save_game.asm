INCLUDE "hardware.inc"

SECTION "Save Variables", SRAM

wCheckSum1:: db ; should be F3 if initialized
wCheckSum2:: db ; should be C8 if initialized
wCheckSum3:: db ; should be D4 if initialized
wSPlayerPosition:: db
wSPlayerDirection:: db
wSPlayerArea:: db
wSStepsUntilBattle:: db
wSDungeonKeys:: db
wSHasDungeonMap:: db
wSUnlockedTiles:: ds 4
wSEnteredRooms:: ds 10
wSPlayerHP:: db
wSPlayerMaxHP:: db
wSPlayerAtk:: db
wSPlayerDef:: db
wSPlayerXP:: db
wSPlayerGold:: db
wSPlayerLevel:: db
wSInventory:: ds 8
wSTextSpeed:: db

SECTION "Save Logic", ROM0

; Set save data.
SetSaveData::
	ld a, RAMG_SRAM_ENABLE
    ld [rRAMG], a

	ld a, $F3 ; set checksum
	ld [wCheckSum1], a
	ld a, $C8
	ld [wCheckSum2], a
	ld a, $D4
	ld [wCheckSum3], a

    ld a, [wPlayerPosition] ; save dungeon-related state
    ld [wSPlayerPosition], a
    ld a, [wPlayerDirection]
    ld [wSPlayerDirection], a
    ld a, [wPlayerArea]
    ld [wSPlayerArea], a
    ld a, [wStepsUntilBattle]
    ld [wSStepsUntilBattle], a
    ld a, [wDungeonKeys]
    ld [wSDungeonKeys], a
    ld a, [wHasDungeonMap]
    ld [wSHasDungeonMap], a

    ld de, wUnlockedTiles
    ld hl, wSUnlockedTiles
    REPT 4
        ld a, [de]
        ld [hli], a
        inc de
    ENDR

    ld de, wEnteredRooms
    ld hl, wSEnteredRooms
    REPT 10
        ld a, [de]
        ld [hli], a
        inc de
    ENDR

    ld a, [wPlayer.hp] ; save player stats
    ld [wSPlayerHP], a
    ld a, [wPlayer.maxHP]
    ld [wSPlayerMaxHP], a
    ld a, [wPlayer.atk]
    ld [wSPlayerAtk], a
    ld a, [wPlayer.def]
    ld [wSPlayerDef], a
    ld a, [wPlayer.xp]
    ld [wSPlayerXP], a
    ld a, [wPlayer.gold]
    ld [wSPlayerGold], a
    ld a, [wPlayer.level]
    ld [wSPlayerLevel], a

    ld a, [wInventory] ; save player inventory
    ld [wSInventory], a
    ld a, [wInventory+1]
    ld [wSInventory+1], a
    ld a, [wInventory+2]
    ld [wSInventory+2], a
    ld a, [wInventory+3]
    ld [wSInventory+3], a
    ld a, [wInventory+4]
    ld [wSInventory+4], a
    ld a, [wInventory+5]
    ld [wSInventory+5], a
    ld a, [wInventory+6]
    ld [wSInventory+6], a
    ld a, [wInventory+7]
    ld [wSInventory+7], a

    ld a, [wTextSpeed]
    ld [wSTextSpeed], a

    ld a, RAMG_SRAM_DISABLE
    ld [rRAMG], a
    ret

; Load save data. Need to use CheckSaveData first to make sure save is valid!
LoadSaveData::
	ld a, RAMG_SRAM_ENABLE
    ld [rRAMG], a

    ld a, [wSPlayerPosition] ; load dungeon-related state
    ld [wPlayerPosition], a
    ld a, [wSPlayerDirection]
    ld [wPlayerDirection], a
    ld a, [wSPlayerArea]
    ld [wPlayerArea], a
    ld a, [wSStepsUntilBattle]
    ld [wStepsUntilBattle], a
    ld a, [wSDungeonKeys]
    ld [wDungeonKeys], a
    ld a, [wSHasDungeonMap]
    ld [wHasDungeonMap], a

    ld de, wSUnlockedTiles
    ld hl, wUnlockedTiles
    REPT 4
        ld a, [de]
        ld [hli], a
        inc de
    ENDR

    ld de, wSEnteredRooms
    ld hl, wEnteredRooms
    REPT 10
        ld a, [de]
        ld [hli], a
        inc de
    ENDR

    ld a, [wSPlayerHP] ; load player stats
    ld [wPlayer.hp], a
    ld a, [wSPlayerMaxHP]
    ld [wPlayer.maxHP], a
    ld a, [wSPlayerAtk]
    ld [wPlayer.atk], a
    ld a, [wSPlayerDef]
    ld [wPlayer.def], a
    ld a, [wSPlayerXP]
    ld [wPlayer.xp], a
    ld a, [wSPlayerGold]
    ld [wPlayer.gold], a
    ld a, [wSPlayerLevel]
    ld [wPlayer.level], a

    ld a, [wSInventory] ; load player inventory
    ld [wInventory], a
    ld a, [wSInventory+1]
    ld [wInventory+1], a
    ld a, [wSInventory+2]
    ld [wInventory+2], a
    ld a, [wSInventory+3]
    ld [wInventory+3], a
    ld a, [wSInventory+4]
    ld [wInventory+4], a
    ld a, [wSInventory+5]
    ld [wInventory+5], a
    ld a, [wSInventory+6]
    ld [wInventory+6], a
    ld a, [wSInventory+7]
    ld [wInventory+7], a

    ld a, [wSTextSpeed]
    ld [wTextSpeed], a

    ld a, RAMG_SRAM_DISABLE
    ld [rRAMG], a
    ret

; Returns b=1 if save data exists, b=0 otherwise.
CheckSaveData::
	ld a, RAMG_SRAM_ENABLE
    ld [rRAMG], a

	ld b, 0
	ld a, [wCheckSum1]
	cp $F3
	jr nz, .ret
	ld a, [wCheckSum2]
	cp $C8
	jr nz, .ret
	ld a, [wCheckSum3]
	cp $D4
	jr nz, .ret

	inc b
	.ret
	ld a, RAMG_SRAM_DISABLE
    ld [rRAMG], a
    ret