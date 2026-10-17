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