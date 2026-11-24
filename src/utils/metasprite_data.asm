INCLUDE "src/constants.inc"

; adapted from https://gbdev.io/gb-asm-tutorial/part3/sprites-metasprites.html
; metasprite data contains Y offset from start, X offset from start, tile index, tile attributes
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

BruteMetasprite::
	db 0,0,17,0
	db 0,8,18,0
	db 0,16,19,0
	db 0,24,20,0
	db 8,0,21,0
	db 8,8,22,0
	db 8,16,23,0
	db 8,24,24,0
	db 16,0,25,0
	db 16,8,26,0
	db 16,16,27,0
	db 16,24,28,0
	db 24,0,29,0
	db 24,8,30,0
	db 24,16,31,0
	db 24,24,32,0
	db END_METASPRITE

SaberMetasprite::
	db 0,0,33,0
	db 0,8,34,0
	db 0,16,35,0
	db 0,24,36,0
	db 8,0,37,0
	db 8,8,38,0
	db 8,16,39,0
	db 8,24,40,0
	db 16,0,41,0
	db 16,8,42,0
	db 16,16,43,0
	db 16,24,44,0
	db 24,0,45,0
	db 24,8,46,0
	db 24,16,47,0
	db 24,24,48,0
	db END_METASPRITE

RexMetasprite::
	db 0,0,49,0
	db 0,8,50,0
	db 0,16,51,0
	db 0,24,52,0
	db 0,32,53,0
	db 0,40,54,0
	db 8,0,55,0
	db 8,8,56,0
	db 8,16,57,0
	db 8,24,58,0
	db 8,32,59,0
	db 8,40,60,0
	db 16,0,61,0
	db 16,8,62,0
	db 16,16,63,0
	db 16,24,64,0
	db 16,32,65,0
	db 16,40,66,0
	db 24,0,67,0
	db 24,8,68,0
	db 24,16,69,0
	db 24,24,70,0
	db 24,32,71,0
	db 24,40,72,0
	db 32,0,73,0
	db 32,8,74,0
	db 32,16,75,0
	db 32,24,76,0
	db 32,32,77,0
	db 32,40,78,0
	db 40,0,79,0
	db 40,8,80,0
	db 40,16,81,0
	db 40,24,82,0
	db 40,32,83,0
	db 40,40,84,0
	db END_METASPRITE

ChestClosedMetasprite::
	db 0,0,85,0
	db 0,8,86,0
	db 0,16,86,0
	db 0,24,87,0
	db 8,0,88,0
	db 8,8,89,0
	db 8,16,90,0
	db 8,24,91,0
	db 16,0,92,0
	db 16,8,93,0
	db 16,16,94,0
	db 16,24,95,0
	db END_METASPRITE

ChestOpenMetasprite::
	db 0,0,96,0
	db 0,8,97,0
	db 0,16,98,0
	db 0,24,99,0
	db 8,0,100,0
	db 8,8,101,0
	db 8,16,102,0
	db 8,24,103,0
	db 16,0,92,0
	db 16,8,93,0
	db 16,16,94,0
	db 16,24,95,0
	db END_METASPRITE