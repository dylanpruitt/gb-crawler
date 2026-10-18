; code adapated from gbdev part 3 tutorial: https://github.com/gbdev/gb-asm-tutorial/blob/c931a929eac276156d65e0cb44cf422a7d19990b/galactic-armada/src/main/utils/text-utils.asm
INCLUDE "src/charmap.inc"

SECTION "Text Variables", WRAM0

wTextSpeed:: db ; how many frames to wait before adding another letter to typewriter text
wFormatResult: ds 8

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

	ld a, [hl]

	cp FMT_CONTROL_CHAR
	call z, DrawFormattedVariable

	; return if reached end of string character (255)
	cp 255
	ret z

	ld a, [hli]
	ld [de], a

	inc de

	jr .loop

BattleText::
	.hp:: db "hp #", 255 ; # is control char for formatting

; Draw formatted variable to the screen.
; @param de: tilemap address to write to
DrawFormattedVariable:
	ld bc, wFormatResult
	REPT 8                ; I made wFormatResult 8 bytes long so
		ld a, [bc]        ; it can store numbers/small strings

		cp 255            ; once function hits EOL char, stop
		jr z, .end

		ld [de], a

		inc c
		inc de
	ENDR

	.end
	inc hl ; hl tracks where to write text to in my main
		   ; function drawing text - this prevents it from
		   ; drawing the format control character
	ret


; Stores string value of 2-digit BCD number in wFormatResult.
; @param bc: memory address of BCD number
VariableStringFormat::
	ld a, [bc]
	ld hl, wFormatResult

	and %11110000      ; get first digit, if it's 0 don't draw it
	swap a

	cp 0
	jr z, .digit2
	add DIGIT_OFFSET
	ld [hli], a

	.digit2            ; get second digit and draw
	ld a, [bc]
	and %00001111
	add DIGIT_OFFSET
	ld [hli], a
	ld [hl], 255       ; add EOL char

	ret


; Clears bottom UI tilemap. Modifies a/bc.
ClearBottomUI::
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