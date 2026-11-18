INCLUDE "src/audio/macros.asm"

SECTION "Song Battle 1", ROM0

SongBattle1::
    db TEMPO_180
    dw Channel1
    dw Channel2

Channel1:
    set_instrument TestInstrument
    play_section .section1
    play_section .section1
    play_section .section1
    play_section .section2
    play_section .section1
    play_section .section1
    play_section .section1
    play_section .section2
    play_section .section3
    db LOOP_TO_START

    .section1
    note G5, 6
    note A5, 6
    note Bb5, 8

    note G5, 4
    note A5, 4
    note Bb5, 4
    db SECTION_END
    .section2
    note G5, 6
    note D6, 6
    note C6, 4
    note G5, 4
    note F#5, 4
    note G5, 4
    note A5, 4
    db SECTION_END
    .section3
    note Bb5, 6
    note C6, 6
    note D6, 8
    note Bb5, 4
    note C6, 4
    note D6, 4
    note C6, 6
    note F6, 6
    note Eb6, 8
    note D6, 2
    note Eb6, 2
    note F6, 2
    note Eb6, 2
    note D6, 2
    note Eb6, 2
    note Eb6, 6
    note D6, 6
    note C6, 4
    note Eb6, 6
    note D6, 6
    note C6, 4
    note Bb5, 6
    note C6, 6
    note D6, 4
    note Bb5, 4
    note A5, 4
    note G5, 4
    note F#5, 4
    db SECTION_END

Channel2:
    set_instrument TestInstrument
    play_section .section1
    play_section .section2
    play_section .section1
    play_section .section3
    play_section .section4
    play_section .section1
    play_section .section2
    play_section .section1
    play_section .section3
    play_section .section4
    play_section .section5
    play_section .section3
    play_section .section3
    play_section .section6
    db LOOP_TO_START

    ; section 1
    .section1
    note G3, 2
    note G4, 2
    note G3, 2
    note G4, 2
    note G3, 2
    note G4, 2
    note G3, 2
    note G4, 2
    note G3, 2
    note G4, 2

    note G3, 4
    note A3, 4
    note Bb3, 4
    db SECTION_END
    .section2
    note A3, 2
    note A4, 2
    note A3, 2
    note A4, 2
    note A3, 2
    note A4, 2
    note Bb3, 2
    note Bb4, 2
    note Bb3, 2
    note Bb4, 2
    note C4, 2
    note Bb3, 2
    note A3, 2
    note G3, 2
    note A3, 2
    note Bb3, 2
    db SECTION_END
    .section3
    note C4, 2
    note C5, 2
    note C4, 2
    note C5, 2
    note C4, 2
    note C5, 2
    note C4, 2
    note C5, 2
    db SECTION_END
    .section4
    note C4, 2
    note C5, 2
    note D5, 2
    note A4, 2
    note F#4, 2
    note D4, 2
    note A3, 2
    note F#3, 2
    db SECTION_END
    .section5
    note F3, 4
    note Bb3, 4
    note Eb4, 4
    note G3, 6
    note C4, 6
    note F4, 8
    note G3, 4
    note C4, 4
    note F4, 4
    note A3, 6
    note Eb4, 6
    note D4, 4
    note Bb3, 4
    db SECTION_END
    .section6
    note Bb3, 2
    note Bb4, 2
    note C4, 2
    note Bb3, 2
    note A3, 4
    note Bb3, 4
    note Bb3, 2
    note Bb4, 2
    note D5, 2
    note A4, 2
    note F#4, 2
    note D4, 2
    note A3, 2
    note F#3, 2
    db SECTION_END

TestInstrument: instrument $40, $F1
TestInstrument2: instrument $40, $F0
Staccato: instrument $80, $F4