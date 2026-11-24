SECTION "Battle Graphics Data", ROM0

GoblinSprite:: INCBIN "assets/goblin.2bpp"
GoblinSpriteEnd::

BruteSprite:: INCBIN "assets/brute.2bpp"
BruteSpriteEnd::

SaberSprite:: INCBIN "assets/saber.2bpp"
SaberSpriteEnd::

RexSprite:: INCBIN "assets/rex.2bpp"
RexSpriteEnd::

InitEnemySprites::
	ld de, GoblinSprite
    ld hl, $8000
    ld bc, GoblinSpriteEnd - GoblinSprite
    call MemCopy

    ld de, CursorSprite
    ld bc, CursorSpriteEnd - CursorSprite
    call MemCopy

    ld de, BruteSprite
    ld bc, BruteSpriteEnd - BruteSprite
    call MemCopy

    ld de, SaberSprite
    ld bc, SaberSpriteEnd - SaberSprite
    call MemCopy

    ld de, RexSprite
    ld bc, RexSpriteEnd - RexSprite
    call MemCopy

    ret