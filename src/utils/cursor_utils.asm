INCLUDE "hardware.inc"

SECTION "Cursor State", WRAM0
wCursor:: db ; tracks 'logical' cursor state, like index in a list
wCursorX:: db
wCursorY:: db

SECTION "Cursor Utils", ROM0
; Draws cursor to the screen.
; @param wCursorY: Y coordinate to draw to (adds 16 to show on screen)
; @param wCursorX: X coordinate to draw to (adds 8 to show on screen)
DrawCursor::
	ld hl, STARTOF(OAM) + 156
	ld a, [wCursorY]
	add 16
	ld [hli], a
	ld a, [wCursorX]
	add 8
	ld [hli], a
	ld a, 84 ; cursor tile ID
	ld [hli], a 
	xor a
	ld [hli], a ; no attributes used
	ret

; Moves cursor to 0,0 to hide it.
HideCursor::
	ld hl, STARTOF(OAM) + 156
	xor a
	ld [hli], a
	ld [hl], a
	ret

; Add to logical cursor (wCursor).
; @param b: amount to add to logical cursor
LogicalCursorAdd::
	ld a, [wCursor]
	add b
	ld [wCursor], a
	ret

; Subtract from logical cursor (wCursor).
; @param b: amount to subtract from logical cursor
LogicalCursorSub::
	ld a, [wCursor]
	sub b
	ld [wCursor], a
	ret

; Add to cursor Y position.
; @param b: amount to add to cursor Y position.
PhysicalCursorAddY::
	ld hl, STARTOF(OAM) + 156
	ld a, [hl]
	add b
	ld [hl], a
	ret

; Add to cursor X position.
; @param b: amount to add to cursor X position.
PhysicalCursorAddX::
	ld hl, STARTOF(OAM) + 157
	ld a, [hl]
	add b
	ld [hl], a
	ret

; Subtract from cursor Y position.
; @param b: amount to subtract from cursor Y position.
PhysicalCursorSubY::
	ld hl, STARTOF(OAM) + 156
	ld a, [hl]
	sub b
	ld [hl], a
	ret

; Subtract from cursor X position.
; @param b: amount to subtract from cursor X position.
PhysicalCursorSubX::
	ld hl, STARTOF(OAM) + 157
	ld a, [hl]
	sub b
	ld [hl], a
	ret