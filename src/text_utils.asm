; code adapated from gbdev part 3 tutorial: https://github.com/gbdev/gb-asm-tutorial/blob/c931a929eac276156d65e0cb44cf422a7d19990b/galactic-armada/src/main/utils/text-utils.asm
INCLUDE "src/charmap.inc"

SECTION "Text Variables", WRAM0

wTextSpeed:: db ; how many frames to wait before adding another letter to typewriter text

SECTION "Text Logic", ROM0

; Draw typewriter text to the screen.
; @param de: tilemap address to write to
; @param hl: memory address of text to write - text should end in 255 (used as end of string char)
DrawTypewriterText::
	call ClearBottomUI

	.loop
	ld a, [wTextSpeed]
	ld [wVBlankCount], a

	call WaitForVBlankLoop

	; return if reached end of string character (255)
	ld a, [hl]
	cp 255
	ret z

	ld a, [hli]
	ld [de], a

	inc de

	jr .loop

; Clears bottom UI tilemap. Modifies a/bc.
ClearBottomUI:
	ld bc, $99C1 ; address at start of dungeon screen
	ld a, $00 ; store tile value to update

	REPT 18
		ld [bc], a
		inc bc
	ENDR

	ld bc, $99E1
	REPT 18
		ld [bc], a
		inc bc
	ENDR

	ld bc, $9A01
	REPT 18
		ld [bc], a
		inc bc
	ENDR

	ret