; Dungeon Tiles
DEF TNONE EQU $00 ; empty tile
DEF TWALL EQU $80 ; wall tile - bit 7 is checked for solidity so anything >= $80 will be rendered
DEF TDOOR EQU $81 ; key door
DEF TCHESTU EQU $82 ; unopened chest
DEF TCHESTO EQU $83 ; opened chest

; Directions
DEF DNORTH EQU $00
DEF DWEST EQU $01
DEF DSOUTH EQU $02
DEF DEAST EQU $03

; Items
DEF IHERB EQU $00
DEF IREPEL EQU $02
DEF IBOMB EQU $04
DEF INONE EQU $FF