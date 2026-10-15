INCLUDE "src/constants.inc"

SECTION "Dungeon Variables", WRAM0
wPlayerPosition:: db
wPlayerDirection:: db

SECTION "Dungeon", ROM0, ALIGN[8]
DungeonMap::
pushc
newcharmap Dungeon
charmap " ", TNONE
charmap "#", TWALL
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "##  ############"
    db "## # ###########"
    db "#    ###########"
    db "### ############"
    db "##  ############"
    db "#      #########"
    db "# #  ###########"
    db "# # ############"
    db "#   ############"
    db "################"
.end: popc