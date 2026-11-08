INCLUDE "src/charmap.inc"

SECTION "Dungeon Variables", WRAM0
wPlayerPosition:: db
wPlayerDirection:: db
wStepsUntilBattle:: db
wDungeonKeys:: db

SECTION "Dungeon", ROM0, ALIGN[8]
DungeonMap::
    setcharmap Dungeon
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "################"
    db "##  O###########"
    db "## #############"
    db "#  K ###########"
    db "### ############"
    db "##  ############"
    db "#      #########"
    db "# #  ###########"
    db "# # ############"
    db "#   ############"
    db "################"
.end