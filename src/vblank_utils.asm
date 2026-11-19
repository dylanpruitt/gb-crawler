; code adapted from gbdev part 3 tutorial: https://github.com/gbdev/gb-asm-tutorial/blob/c931a929eac276156d65e0cb44cf422a7d19990b/galactic-armada/src/main/utils/vblank-utils.asm
INCLUDE "hardware.inc"

SECTION "VBlankVariables", WRAM0

wVBlankCount:: db 

SECTION "VBlankFunctions", ROM0

WaitForOneVBlank::
    ld a, 1
    ld [wVBlankCount], a

; Waits for wVBlankCount
WaitForVBlankLoop::
	.loop
	halt

    ld a, [wVBlankCount]
    dec a
    ld [wVBlankCount], a
    ret z
    jr .loop

WaitUntilVBlank::
	halt
	ret