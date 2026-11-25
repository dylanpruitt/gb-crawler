; code adapated from gbdev part 3 tutorial: https://github.com/gbdev/gb-asm-tutorial/blob/c931a929eac276156d65e0cb44cf422a7d19990b/galactic-armada/src/main/utils/text-utils.asm
INCLUDE "src/charmap.inc"

SECTION "Text Variables", WRAM0

wTextSpeed:: db ; how many frames to wait before adding another letter to typewriter text

SECTION "Text Logic", ROM0

; Draw typewriter text to the screen. Handles format control characters.
; @param de: source string
; @param hl: address to write to
DrawTypewriterText::
    call WaitUntilVBlank
.loop
	ld a, [wTextSpeed]
	ld [wVBlankCount], a

	call WaitForVBlankLoop

	ld a, [de]
	inc de
	; $00-7F are regular characters, $80-FF are control characters.
    add a, a ; Check bit 7.
    jr c, .controlChar
    rra ; Put it back into place.
    ld [hli], a ; ...and write it.
    jr .loop

.controlChar
    call HandleControlChar
    jr .loop

; Draw text to tilemap all at once. Handles format control characters.
; @param de: Source string.
;        hl: Where to write it to
DrawTextUnsafe::
    jr DrawText.loop
DrawText::
    call WaitUntilVBlank
.loop
    ld a, [de]
    inc de
    ; $00-7F are regular characters, $80-FF are control characters.
    add a, a ; Check bit 7.
    jr c, .controlChar
    rra ; Put it back into place.
    ld [hli], a ; ...and write it.
    jr .loop

.controlChar
    call HandleControlChar
    jr .loop

HandleControlChar:
    push hl ; Save dest ptr.
    ; Compute pointer to the control char's handler function.
    add a, LOW(.handlers)
    ld l, a
    adc a, HIGH(.handlers)
    sub l
    ld h, a
    ; Jump to it.
    ld a, [hli]
    ld h, [hl]
    ld l, a
    jp hl

; pointers to functions handling format control characters
.handlers
    dw EndString           ; `charmap "<END>", $80`
    dw PrintTwoDigitNumber ; `charmap "<NUM>", $81`
    dw PrintString         ; `charmap "<STR>", $82`
    dw Newline             ; `charmap "<LINE>", $83`
    dw PrintStringPointer  ; `charmap "<STRPTR>", $84`

EndString:
    pop hl ; Dest pointer.
    pop af ; We do not want to return to `DrawText`.
    ret

PrintTwoDigitNumber:
    ; Read the address of the number to print.
    ld a, [de]
    inc de
    ld l, a
    ld a, [de]
    inc de
    ld h, a
    ; Read it.
    ld a, [hl]
    ld b, a ; Saving for later...
    pop hl ; Dest pointer.
    swap a ; Put the upper digit in the lower nibble for printing.
    call .printDigit
    ld a, b ; And now, get back the original lower nibble...
    ; ...and fall through.
.printDigit
    and $0F
    add a, '0'
    ld [hli], a
    ret

PrintString:
	; Read the address of the string to print.
	ld a, [de]
    inc de
    ld c, a
    ld a, [de]
    inc de
    ld b, a

	pop hl ; dest pointer
.loop
	; Read it.
    ld a, [bc]
    cp END_STRING_CHAR
	ret z

	ld [hli], a
	inc bc
	jr .loop

; Moves hl to a new line when drawing text.
; Implementation feels hacky...could probably improve this somehow.
Newline:
    pop hl
    ld a, l
    cp $E1
    jr nc, .row2
    ld hl, $99E1
    ret
    .row2
    ld a, h
    cp $9A
    ret nc
    ld hl, $9A01
    ret

PrintStringPointer:
    ; Read the address of the string pointer.
    ld a, [de]
    inc de
    ld l, a
    ld a, [de]
    inc de
    ld h, a

    ; Read the address string pointer is pointing to.
    ld a, [hli]
    ld b, a
    ld a, [hl]
    ld c, a

    pop hl ; dest pointer
.loop
    ; Read the string being pointed at.
    ld a, [bc]
    cp END_STRING_CHAR
    ret z

    ld [hli], a
    inc bc
    jr .loop


; Clears bottom UI tilemap. Modifies a/bc.
ClearBottomUI::
    halt

	ld bc, $99A1 ; address at start of dungeon screen
	ld a, $02 ; store tile value to update

    REPT 10
        ld [bc], a
        inc bc
    ENDR

    ld bc, $99C1
    xor a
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

    ld bc, $9A27
    ld a, $06
    ld [bc], a

	ret

; Removes 'CMD' text + stray menu tile from UI for shop/pause menu.
ClearLeftoverUI::
    ld a, $02
    ld hl, $99AB
    ld [hli], a
    ld [hli], a
    ld [hli], a

    ld hl, $9A2A
    ld [hl], $06
    ret