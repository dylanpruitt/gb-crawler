INCLUDE "hardware.inc"

SECTION "Audio Engine Utils", ROM0
; Initializes audio registers/signals audio engine should start updating in VBlank loop.
InitAudioEngine::
    ld a, %10000011
    ld [rAUDENA], a
    xor a
    ld [wPlayingAudio], a
    ret

StopPlayingAudio::
    xor a
    ld [wPlayingAudio], a
    ld a, $00
    ldh [rAUD1ENV], a
    ldh [rAUD2ENV], a
    ret

; Starts playing a song at address stored in de. Uses hl.
; @param de: address of song to play
PlaySong::
    ld h, d
    ld l, e
    ld a, [hli]
    ; initialize tick vars
    ld [wTickRate], a
    ld a, 0
    ld [wCounter], a
    ld [wCh1TicksToHold], a
    ld [wCh2TicksToHold], a
    inc a
    ld [wPlayingAudio], a
    ; set channel pointers
    ld a, [hli]
    ld [wChannel1Pointer+1], a
    ld [wChannel1StartPointer+1], a
    ld a, [hli]
    ld [wChannel1Pointer], a
    ld [wChannel1StartPointer], a
    ld a, [hli]
    ld [wChannel2Pointer+1], a
    ld [wChannel2StartPointer+1], a
    ld a, [hli]
    ld [wChannel2Pointer], a
    ld [wChannel2StartPointer], a

    ret