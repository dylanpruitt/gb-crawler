INCLUDE "src/audio/macros.asm"

SECTION "Shop Theme", ROM0

SongShop::
	db TEMPO_100
	dw ShopCh1
	dw ShopCh2

ShopCh1:
    set_instrument Treble
    note C5, 2
    note C5, 2
    note Eb5, 2
    note C5, 2
    rest 8
    set_instrument Treble2
    note G4, 2
    note F#4, 2
    note G4, 2
    note A4, 2
    note Bb4, 4
    note G4, 4
    set_instrument Treble
    note C5, 2
    note C5, 2
    note Eb5, 2
    note C5, 2
    note G5, 4
    note F#5, 4
    note C5, 2
    set_instrument TrebleStaccato
    note C5, 2
    set_instrument Treble
    note Bb4, 2
    note C5, 2
    rest 4
    set_instrument Treble
    note G4, 4
    note G5, 8
    rest 2
    set_instrument Treble2
    note G5, 2
    note G5, 2
    note G5, 2
    note F#5, 4
    note F#5, 4
    set_instrument Treble
    note F5, 1
    note Eb5, 1
    note C5, 1
    note Eb5, 2
    set_instrument TrebleStaccato
    note Eb5, 1
    set_instrument Treble
    note C5, 4
    rest 30
    db LOOP_TO_START

ShopCh2:
    set_instrument Bass
    note C4, 2
    note C4, 2
    note Eb4, 2
    note C4, 2
    note Bb3, 2
    note C4, 2
    note C4, 2
    rest 2
    set_instrument Bass
    note C4, 2
    note Eb4, 2
    note C4, 2
    note G4, 2
    note F#4, 2
    note F4, 2
    rest 2
    set_instrument Bass
    note Eb4, 2
    note C4, 2
    note C4, 2
    note Eb4, 2
    note C4, 2
    note Bb3, 2
    note C4, 2
    note G3, 2
    note Bb3, 2
    note C4, 4
    note C4, 4
    rest 2
    set_instrument BassStaccato
    note G3, 2
    note Bb3, 2
    note B3, 2
    set_instrument Bass
    note C4, 4
    note C4, 4
    note B3, 2
    note D4, 2
    note B3, 4
    note Bb3, 2
    note D4, 2
    note Bb3, 4
    note G3, 2
    note Bb3, 2
    note B3, 2
    note C4, 2
    note Eb4, 3
    rest 1
    set_instrument Bass
    note Eb4, 4
    note D4, 2
    note F4, 2
    note D4, 4
    note C#4, 4
    note C4, 4
    note Bb3, 2
    note G3, 2
    note Bb3, 2
    note B3, 2
    db LOOP_TO_START

Treble: instrument $00, $80
Treble2: instrument $00, $85
TrebleStaccato: instrument $00, $B1

Bass: instrument $40, $A0
BassStaccato: instrument $40, $D1