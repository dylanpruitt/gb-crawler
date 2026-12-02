SECTION "Shop Menu Graphics Data", ROM0
BrianSprite: INCBIN "assets/brian.2bpp"
BrianSpriteEnd:

InitShopSprite::
	ld de, BrianSprite
    ld hl, $8800
    ld bc, BrianSpriteEnd - BrianSprite
    call MemCopy

    ret