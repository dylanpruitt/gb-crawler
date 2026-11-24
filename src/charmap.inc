INCLUDE "src/constants.inc"

DEF DIGIT_OFFSET EQU $3B
DEF END_STRING_CHAR EQU $80
DEF NUMBER_FMT_CHAR EQU $81
DEF STRING_FMT_CHAR EQU $82
DEF NEWLINE_FMT_CHAR EQU $83
DEF STRING_POINTER_FMT_CHAR EQU $84

; stores dungeon tile values
newcharmap Dungeon
charmap " ", TNONE
charmap "#", TWALL
charmap "K", TDOORKEY
charmap "!", TROOM

setcharmap main
charmap " ", 0
charmap "a", $21
charmap "b", $22
charmap "c", $23
charmap "d", $24
charmap "e", $25
charmap "f", $26
charmap "g", $27
charmap "h", $28
charmap "i", $29
charmap "j", $2A
charmap "k", $2B
charmap "l", $2C
charmap "m", $2D
charmap "n", $2E
charmap "o", $2F
charmap "p", $30
charmap "q", $31
charmap "r", $32
charmap "s", $33
charmap "t", $34
charmap "u", $35
charmap "v", $36
charmap "w", $37
charmap "x", $38
charmap "y", $39
charmap "z", $3A
charmap "0", $3B
charmap "1", $3C
charmap "2", $3D
charmap "3", $3E
charmap "4", $3F
charmap "5", $40
charmap "6", $41
charmap "7", $42
charmap "8", $43
charmap "9", $44
charmap ".", $45
charmap ",", $46
charmap "!", $47
charmap "'", $48
charmap "<KEY_CHAR>", $4F
charmap "/", $54
charmap "?", $56
charmap "<END>", END_STRING_CHAR
charmap "<NUM>", NUMBER_FMT_CHAR
charmap "<STR>", STRING_FMT_CHAR
charmap "<LINE>", NEWLINE_FMT_CHAR
charmap "<STRPTR>", STRING_POINTER_FMT_CHAR