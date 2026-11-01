; Draws cursor to the screen.
; @param 1: Y coordinate (adds 16 to show on screen)
; @param 2: X coordinate (adds 8 to show on screen)
MACRO draw_cursor
	ld hl, STARTOF(OAM) + 64
	ld a, \1 + 16 ; Y
	ld [hli], a
	ld a, \2 + 8 ; X
	ld [hli], a
	ld a, $10 ; tile ID - TODO maybe refactor this to an init_cursor macro?
	ld [hli], a 
	xor a
	ld [hli], a ; attributes
ENDM

; Moves cursor to 0,0 to hide it.
MACRO hide_cursor
	ld hl, STARTOF(OAM) + 64
	xor a
	ld [hli], a
	ld [hl], a
ENDM

; Add to logical cursor (wCursor).
; @param 1: amount to add to logical cursor
MACRO logical_cursor_add
	ld a, [wCursor]
	add \1
	ld [wCursor], a
ENDM

; Subtract from logical cursor (wCursor).
; @param 1: amount to subtract from logical cursor
MACRO logical_cursor_sub
	ld a, [wCursor]
	sub \1
	ld [wCursor], a
ENDM

; Add to cursor Y position.
; @param 1: amount to add to cursor Y position.
MACRO physical_cursor_add_y
	ld hl, STARTOF(OAM) + 64
	ld a, [hl]
	add \1
	ld [hl], a
ENDM

; Add to cursor X position.
; @param 1: amount to add to cursor X position.
MACRO physical_cursor_add_x
	ld hl, STARTOF(OAM) + 65
	ld a, [hl]
	add \1
	ld [hl], a
ENDM

; Subtract from cursor Y position.
; @param 1: amount to subtract from cursor Y position.
MACRO physical_cursor_sub_y
	ld hl, STARTOF(OAM) + 64
	ld a, [hl]
	sub \1
	ld [hl], a
ENDM

; Subtract from cursor X position.
; @param 1: amount to subtract from cursor X position.
MACRO physical_cursor_sub_x
	ld hl, STARTOF(OAM) + 65
	ld a, [hl]
	sub \1
	ld [hl], a
ENDM