INCLUDE "src/constants.inc"

; adapted from https://gbdev.io/gb-asm-tutorial/part3/sprites-metasprites.html
; metasprite data contains Y offset from start, X offset from start, tile index, tile attributes
; TODO: also specify palette on metasprites?
SECTION "Metasprite Data", ROM0

GoblinMetasprite::
	db 0,0,0,0
	db 0,8,1,0
	db 0,16,2,0
	db 0,24,3,0
	db 8,0,4,0
	db 8,8,5,0
	db 8,16,6,0
	db 8,24,7,0
	db 16,0,8,0
	db 16,8,9,0
	db 16,16,10,0
	db 16,24,11,0
	db 24,0,12,0
	db 24,8,13,0
	db 24,16,14,0
	db 24,24,15,0
	db END_METASPRITE

ChestClosedMetasprite::
	db 0,0,17,0
	db 0,8,18,0
	db 0,16,18,0
	db 0,24,19,0
	db 8,0,20,0
	db 8,8,21,0
	db 8,16,22,0
	db 8,24,23,0
	db 16,0,24,0
	db 16,8,25,0
	db 16,16,26,0
	db 16,24,27,0
	db END_METASPRITE

ChestOpenMetasprite::
	db 0,0,28,0
	db 0,8,29,0
	db 0,16,30,0
	db 0,24,31,0
	db 8,0,32,0
	db 8,8,33,0
	db 8,16,34,0
	db 8,24,35,0
	db 16,0,24,0
	db 16,8,25,0
	db 16,16,26,0
	db 16,24,27,0
	db END_METASPRITE