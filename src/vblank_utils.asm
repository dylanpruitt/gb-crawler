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
	ld a, [rLY]
	cp 144
	jr c, .loop ; wait until rLY >= 144 (in VBlank mode)

    ld a, [wVBlankCount]
    dec a
    ld [wVBlankCount], a
    ret z

    .loop2 ; wait until it's not VBlank, then keep looping
	ld a, [rLY]
	cp 144
	jr nc, .loop2
    jr .loop

WaitUntilVBlank::
	ld a, [rLY]
	cp 144
	jr c, WaitUntilVBlank
	ret