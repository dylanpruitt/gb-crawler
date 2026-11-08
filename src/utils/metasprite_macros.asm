; @param 1: metasprite address
; @param 2: offset in OAM to draw to
; @param 3: Y position to draw to
; @param 4: X position to draw to
MACRO render_metasprite
	ld de, \1
	ld hl, STARTOF(OAM) + \2

	.sprite
	ld a, [de]        ; once macro reads END_METASPRITE character, stop rendering
	cp END_METASPRITE
	jr z, .end

	add \3      ; set sprite Y position
	ld [hli], a
	inc de

	ld a, [de]  ; set sprite X position
	add \4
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