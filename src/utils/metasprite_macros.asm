; Stores address at metasprite pointer in de.
; @param 1: ptr to metasprite address
MACRO get_metasprite_address_from_ptr
	ld a, HIGH(\1)
	ld h, a
	ld a, LOW(\1)
	ld l, a

	ld a, [hli]
	ld d, a
	ld a, [hl]
	ld e, a
ENDM

; @param de: metasprite address
; @param 1: offset in OAM to draw to
; @param 2: Y position to draw to
; @param 3: X position to draw to
MACRO render_metasprite
	ld hl, STARTOF(OAM) + \1

	.sprite
	ld a, [de]        ; once macro reads END_METASPRITE character, stop rendering
	cp END_METASPRITE
	jr z, .end

	add \2      ; set sprite Y position
	ld [hli], a
	inc de

	ld a, [de]  ; set sprite X position
	add \3
	ld [hli], a
	inc de

	ld a, [de] ; set tile index
	ld [hli], a
	inc de

	ld a, [de] ; set tile attributes
	ld [hli], a
	inc de

	jr .sprite

	.end
ENDM

; @param de: metasprite address
; @param 1: offset in OAM to modify
MACRO hide_metasprite
	ld hl, STARTOF(OAM) + \1

	.sprite
	ld a, [de]        ; once macro reads END_METASPRITE character, stop rendering
	cp END_METASPRITE
	jr z, .end

	xor a   
	ld [hli], a ; set sprite Y position
	ld [hli], a ; set sprite X position
	inc de      ; kinda hacky - puts de/hl at start of next metasprite/sprite address in OAM
	inc de
	inc de
	inc de
	inc hl
	inc hl
	jr .sprite

	.end
ENDM


;FlashOutEnemy:
;	ld a, %11111100
;    ld [rOBP0], a

;    ld a, 4
;    ld [wVBlankCount], a
;    call WaitForVBlankLoop

;    ld a, %11100100
;    ld [rOBP0], a

;    ld a, 4
;    ld [wVBlankCount], a
;    call WaitForVBlankLoop

;    ld a, %01000000
;    ld [rOBP0], a

;    ld a, 4
;    ld [wVBlankCount], a
;    call WaitForVBlankLoop

;    ld a, %00000000
;    ld [rOBP0], a

;    ld hl, STARTOF(OAM)
;	REPT 16
;		xor a
;		ld [hli], a
;		ld [hl], a
;		ld a, l
;		add 3
;		ld l, a
;	ENDR

;    ld a, %11100100
;    ld [rOBP0], a

;    ret