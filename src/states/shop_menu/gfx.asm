SECTION "Shop Menu Graphics Data", ROM0
BrianSprite: INCBIN "assets/brian.2bpp"
BrianSpriteEnd:

InitShopSprite::
	ld de, BrianSprite
    ld hl, $8800
    ld bc, BrianSpriteEnd - BrianSprite
    call MemCopy

    ret

RenderShopDesk::
    ld hl, $98A6
    ld de, $1A
    ld a, $0A
    ld c, 4

    .loop
    REPT 6
        ld [hli], a
    ENDR
    dec c
    jr z, .end
    add hl, de
    jr .loop

    .end
    dec hl
    ld [hl], $11
    ret