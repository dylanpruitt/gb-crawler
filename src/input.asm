; from gb-asm-tutorial
INCLUDE "hardware.inc"

SECTION "Input Variables", WRAM0
wCurKeys: db
wNewKeys:: db
wRepeatCtr:: db
wRepeatEnabled:: db

SECTION "UpdateKeys", ROM0

; Waits for player to press A button during VBlank phase, then returns.
WaitForAPress::
    ld a, [rLY]
    cp 144
    jr c, WaitForAPress

    call UpdateKeys

    ld a, [wNewKeys]
    and a, PAD_A
    jr z, WaitForAPress

    ret

UpdateKeys::
    ; Poll half the controller
    ld a, JOYP_GET_BUTTONS
    call .onenibble
    ld b, a ; B7-4 = 1; B3-0 = unpressed buttons

    ; Poll the other half
    ld a, JOYP_GET_CTRL_PAD
    call .onenibble
    swap a ; A3-0 = unpressed directions; A7-4 = 1
    xor a, b ; A = pressed buttons + directions
    ld b, a ; B = pressed buttons + directions

    ; And release the controller
    ld a, JOYP_GET_NONE
    ldh [rJOYP], a

    ; Combine with previous wCurKeys to make wNewKeys
    ld a, [wCurKeys]
    xor a, b ; A = keys that changed state
    and a, b ; A = keys that changed to pressed
    ld [wNewKeys], a
    ld a, b
    ld [wCurKeys], a

    ; Handle key repeats (adapted from https://github.com/daid/baba.is.gameboy/blob/fe41fa8a6a835ab3c7176826bef0e053e9b12894/input.asm#L68)
    ld a, [wRepeatEnabled]
    cp 0
    ret z

    ld hl, wRepeatCtr
    ld c, [hl]
    ld [hl], 0
    and a
    ret z ; if nothing's currently held down, reset wRepeatCtr to 0
    inc c ; increment wRepeatCtr, if it's <20 return early
    ld [hl], c
    ld a, c
    cp 20
    ret nz
    xor a ; if wRepeatCtr is 20, reset to 0 and set [wCurKeys] to 0
    ld [hl], a
    ld [wCurKeys], a ; doing that makes wNewKeys whatever's being held now!

    ret

.onenibble
    ldh [rJOYP], a ; switch the key matrix
    call .knownret ; burn 10 cycles calling a known ret
    ldh a, [rJOYP] ; ignore value while waiting for the key matrix to settle
    ldh a, [rJOYP]
    ldh a, [rJOYP] ; this read counts
    or a, $F0 ; A7-4 = 1; A3-0 = unpressed keys
.knownret
    ret