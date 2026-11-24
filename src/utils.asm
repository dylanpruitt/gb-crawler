SECTION "Utils", ROM0

; Copy bytes from one area to another.
; @param de: Source
; @param hl: Destination
; @param bc: Length
MemCopy::
	ld a, [de]
	ld [hli], a
	inc de
	dec bc
	ld a, b
	or a, c
	jr nz, MemCopy
	ret

ClearOAM::
	ld [hli], a
	dec b
	jr nz, ClearOAM
	ret

; Subtract b from a, setting a to 0 if it would underflow.
; @param a: number to subtract from
; @param b: number to subtract a by
LowBoundSub::
	sub b
	jr c, .underflow
	daa
	ret
	.underflow
	xor a
	ret

; Add b to a, setting a to c if it's higher than c.
; @param a: number to add
; @param b: number to add to a
; @param c: upper bound for a+b
HighBoundAdd::
	add b
	daa
	cp c
	ret c
	ld a, c
	ret