INCLUDE "src/charmap.inc"

SECTION "Dungeon Variables", WRAM0
wPlayerPosition:: db
wPlayerArea:: db
wPlayerDirection:: db
wStepsUntilBattle:: db
wDungeonKeys:: db
wUnlockedTiles:: ds 4
wEnteredRooms:: ds 10
wHasDungeonMap:: db

SECTION "Dungeon Map", ROM0, ALIGN[8]
DungeonMap::
    setcharmap Dungeon
    db "################"
    db "#     ##!##    #"
    db "# # # !#     #!#"
    db "#!# ######## ###"
    db "### K     K    #"
    db "#   # ### # ## #"
    db "# # # #!# #    #"
    db "# ### # ####  ##"
    db "#  K     #!##  #"
    db "#######K## #   #"
    db "!   ### #  # # #"
    db "## ##     ##!#!#"
    db "#     ###   ##!#"
    db "# ### # ##   # #"
    db "#  !#      #   #"
    db "############!###"
.end