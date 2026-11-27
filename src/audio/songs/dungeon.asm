INCLUDE "src/audio/macros.asm"

SECTION "Dungeon Theme", ROM0

SongDungeon::
	db TEMPO_100
	dw DungeonCh1
	dw DungeonCh2

DungeonCh1:
    play_section .section1
    rest 2
    set_instrument Treble
    note F#6, 1
    note C6, 1
    note F6, 1
    note B5, 1
    rest 4
    set_instrument Treble2
    note B4, 1
    note F5, 5
    play_section .section1
    rest 1
    set_instrument Treble
    note Bb4, 1
    note C5, 1
    note F5, 1
    rest 1
    set_instrument Treble
    note Bb4, 1
    note C5, 1
    note F5, 1
    rest 2
    set_instrument Treble
    note C#5, 1
    note G5, 1
    rest 2
    set_instrument Treble
    note C#5, 2
    db LOOP_TO_START

    .section1
    rest 1
    set_instrument Treble
    note G4, 1
    note C5, 1
    note F5, 1
    rest 1
    set_instrument Treble
    note G4, 1
    note C5, 1
    note F5, 1
    rest 2
    set_instrument Treble2
    note B5, 1
    note F6, 5
    db SECTION_END

DungeonCh2:
    set_instrument Bass
    note G3, 4
    note Ab3, 12
    rest 16
    set_instrument Bass
    note G3, 4
    note Ab3, 8
    note F3, 4
    note Bb3, 8
    note G3, 7
    rest 1
    db LOOP_TO_START

Treble: instrument $40, $83
Treble2: instrument $40, $75
Bass: instrument $80, $60