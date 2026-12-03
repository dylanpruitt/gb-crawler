
### Making Of 'Crawler'

This game wouldn't have been possible without the people at [gbdev](https://gbdev.io/), who created a tutorial for making Game Boy games and answered lots of questions I had about Assembly.

All graphics/audio were made from scratch by hand, by me.

### Rendering
Rendering the dungeon view to the screen was the first big thing I did on this project.
After creating functions to render to the screen, I realized it was way too slow and would need to be optimized.

#### The Vertical Blank Mode
The GBC [draws pixels to the screen line-by-line](https://gbdev.io/pandocs/Rendering.html#ppu-modes) (like scanlines) and has a short period of time where it returns from the bottom to the top of the screen called the vertical blank (commonly referred to as VBlank). Tile/sprite data is stored in video RAM (VRAM) and is only accessed during the game during VBlank - attempting to write VRAM while the GBC is drawing pixels causes the screen to look glitchy and can cause issues with the LCD on real hardware.

I noticed the rendered tilemap looked off when testing my render logic and opened the debugger to find that my code, even starting at the beginning of VBlank, was taking twice as long to finish rendering - in other words, it continued to unsafely write to VRAM outside of VBlank. Because of this, I was forced almost immediately to learn how to optimize Assembly up front, which helped me a lot working through the rest of the project.

#### Cycle Counting
All CPU instructions in Assembly have an associated cost in cycles (how long the CPU spends running them) and bytes (how much space they take up in the GBC ROM). [This reference](https://rgbds.gbdev.io/docs/v1.0.4/gbz80.7) for Z80 ASM shows this cost for each instruction, and was extremely useful while developing this game.

'Cycle counting' is a common practice for GBC development where you total the cost of each instruction to see how long a function would take to run, and try to cut down on cycles where it's possible.

I asked how to optimize the below function (`ClearBackgroundOld`) in the gbdev discord server, where I was shown it could be significantly optimized (`ClearBackgroundNew`). Each CPU instruction below is annotated with cycle/byte cost (`Xc/Xb`).

> [!NOTE]
> `ClearBackground` no longer exists in the code, and was replaced by `ClearBuffer`, which does the same thing but renders to a buffer instead of directly to VRAM. More on that in a bit.

Old version:  
![old ClearBackground function](clear_background_old.png)

New version:  
![new ClearBackground function](clear_background_new.png)

`ClearBackgroundNew` uses a couple of tricks to optimize the function. In the inner loop of `ClearBackgroundOld`, I check if the function reached the end of a row every time a tile is updated:
```avrasm
    cp 12               ; 2c/2b
    jr nz, .col         ; 3c/2b taken (2c untaken)
```
This code block costs 5 cycles to run once. That means by being run 156 times (the amount of tiles that are updated), it adds a whopping **780** cycles to the function's runtime.

`ClearBackgroundNew` uses the `REPT` keyword in `.loop` to avoid this - `REPT N` is syntactic sugar that translates to "duplicate this code block N times in the compiled ROM". As strange as this may sound, it's a powerful tool for optimization, and in this case it removes the need to do the above check entirely. 

It is possible to use nested `REPT` statements to remove the need to track/check `c` as well, but because the code is duplicated it bloats the ROM, for not much gain in speed. The check for `$99A3` (address the function hits after finishing) isn't as bad because it only runs at the end of each row, but it's also brittle - if code never hits that address the loop will never end. Using `c` to track how many rows should be updated is also nice for this too.

This code block from `ClearBackgroundOld` can be rewritten better:
```avrasm
    ld [hl], $0A        ; 3c/2b
    inc hl              ; 2c/1b
```

There is a `ld [hli], a` command than loads a value to `hl` and then increments `hl`. Using that shaves off 3 cycles for each tile rendered, which is another **468** cycles saved.

Loading numbers to registers is always more expensive than loading one register to another; `ClearBackgroundNew` takes advantage of this by preloading registers and loading directly from `a` to `hl`.

`add hl, de` uses the same idea; there isn't a single CPU instruction to add an 8-bit number to a 16-bit register so `ClearBackgroundOld` takes 7 cycles to add an offset to hl:
```avrasm
    ; add $14 to hl to set it to start of next row
    ld a, $14           ; 2c/2b
    add l               ; 1c/1b
    ld l, a             ; 1c/1b
    adc h               ; 1c/1b
    sub l               ; 1c/1b
    ld h, a             ; 1c/1b
```

Preloading the offset (`$14`) to de takes up two registers, which is a significant cost on the GBC, but allows the same add operation to take 2 cycles instead of 7.

Putting all of these tricks together, the new function is nearly 5 times faster than the old one, although both of them are functional Assembly code. Starting with this made me a lot better at Assembly, and it continues to blow my mind how much of a difference there is between optimized and unoptimized Assembly code.

#### Buffered Rendering  
Even after optimizing render code like the above example, it could still be improved even more. The old code calculated what tiles to update and updated them during VBlank, but the GBC doesn't *need* to determine what tiles to update during VBlank - so that code could be run outside of VBlank.

I ended up using a tilemap buffer and updating that outside of VBlank, so that I only need to push that buffer to VRAM during VBlank, as an extra precaution against overshooting VBlank. The `ClearBuffer` function I mentioned earlier is used like `ClearBackground`, but just resets the tilemap buffer.

### Strings & Text Formatting
Working with strings in Assembly is pretty interesting; in most modern programming languages you can declare a variable as a string, and it "just works".

In Assembly, you have to think a bit more about how to store a string - one approach is to have a byte hold a string length, followed by that number of characters, but the only approach I've seen used for the GBC is having a special delimiter character to signal the end of a string.

[text_utils.asm](../src/text_utils.asm) contains a bunch of methods to deal with printing/formatting strings - this was mostly recycled from gbdev examples/better versions of functions I got when I asked for feedback. String formatting was particularly interesting to me because I'd never thought about how to implement it before, and I had a very difficult time figuring out how to print string variables at first.

Another interesting bit here is that integers that show up on the UI (player health, gold, xp, number of items, etc.) are stored in a format called [packed binary coded decimal](https://gbdev.io/gb-asm-tutorial/part2/bcd.html), or BCD for short.

In a byte, there are two 'nibbles' (digits ranging from 0-F), like this: `0F`

In a packed BCD format, the nibbles only use digits from 0-9, like this: `88`

Under the hood, this means you have to do some extra work when adding/subtracting BCD values so you don't accidentally end up with something like `1F`, but it has two nice advantages:
- you can store 2 digits in a single byte; nothing in the game that's displayed needs to track an integer value >99 so they all just use one byte
- and there's no extra work to convert to decimal before rendering it to a screen, it's already in that format (the main advantage of BCD)

### Metasprites
The GBC has 'objects' (sprites that have transparency + can be moved) but these can only be 8x8 or 8x16 in size. To render a larger sprite, like 32x32, a group of objects (called a '[metasprite](https://gbdev.io/gb-asm-tutorial/part3/sprites-metasprites.html)') are all rendered together. I store metasprite data in [metasprite_data.asm](https://github.com/dylanpruitt/gb-crawler/blob/main/src/utils/metasprite_data.asm) and logic to handle metasprites in [metasprite_utils.asm](https://github.com/dylanpruitt/gb-crawler/blob/main/src/utils/metasprite_utils.asm) - this is a stripped down version of logic from the link above, but in this game I only care about showing/hiding metasprites and do not work with animation, so it's good enough.

There's not a whole lot going on here, but the 8x8/8x16 sprite size limitation is interesting and not obvious to people who haven't worked with the GBC before.

### Handling Color for GBC
All Game Boy ROMs have a section called the 'header' which provides metadata about the game to the Game Boy. You can make a game GBC-compatible/GBC-only by setting the [CGB flag](https://gbdev.io/pandocs/The_Cartridge_Header.html#0143--cgb-flag) in the header.

However, working with color is significantly harder than just monochrome (GB). Tile/sprite data is stored in [palettes](https://gbdev.io/gb-asm-tutorial/part1/palettes.html) - this lets you modify a palette to change sprite colors instead of changing each pixel's color individually. GB palettes only have 4 shades to choose from, so each color value can be stored in 2 bits; that means a whole palette can be stored in one byte.

GBC palettes, on the other hand, use 2 bytes to store data for each color in RGB555 format (each red, green, blue value takes up 5 bits). This is a clunky format (you can see a good visual [here](https://gbdev.io/pandocs/Palettes.html#lcd-color-palettes-cgb-only)) and makes it difficult to do something like palette fading (slowly changing palette colors to fade to white, black, etc.) because you need to convert the packed values from RGB555 to RGB888 (one byte for each R/G/B value) to check the colors aren't over/underflowing. Once you've done that, you have to convert them back to RGB555 to update the GBC palette.

Also, CRAM (where palette data is stored) is essentially 'fake memory' in the GBC and access must be controlled through a `rBGPI` hardware register.

Also also, color appears [differently on the GBC than a computer screen](https://gbdev.io/pandocs/Palettes.html#rgb-translation-by-cgbs) because the GBC isn't backlit. This isn't too bad for lighter colors but darker colors with some contrast may appear virtually indistinguishable on real hardware, which is another 'gotcha' with GBC development (although, I guess it's not a big deal if you just run on an emulator).

### Cursor Utils
To handle a cursor in UI, I created [cursor_utils.asm](https://github.com/dylanpruitt/gb-crawler/blob/main/src/utils/cursor_utils.asm) which has several methods to draw/hide a cursor to the screen, and update physical and logical cursors separately.

A physical cursor is the actual sprite you see on-screen (so that updates its position); the logical cursor tracks what the player has selected (like a command from a list or what item the player will pick to use). The logic in `cursor_utils.asm` is pretty simple, but powerful, and it's one of my favorite things I did entirely on my own in this project.

### Audio
The game's audio engine was written from scratch entirely by me, and was easily the most challenging part of this project. The finished code isn't too different from the design I had in the beginning, but I ran into constant issues with memory and audio playing out of sync while developing it.

The GBC has 4 audio channels - 2 square waves, a 'wave' channel, and a noise channel. My engine only uses the 2 square channels to keep it simple (I wanted to see how to make an audio engine from scratch, and there weren't any tutorials for that for the GBC).

All BGM for the game was originally composed on [LSDj](https://www.littlesounddj.com/lsd/index.php), a popular tracker for GameBoy music. I thought this was a simple wrapper over the Game Boy and it'd be easy to translate into an engine, which was incredibly wrong.

The Game Boy has a [timer CPU interrupt](https://gbdev.io/pandocs/Interrupt_Sources.html#int-50--timer-interrupt) that can be used to precisely configure music tempo, but it alters VBlank timing and I was strongly discouraged from using it when I asked about it. Instead, the audio engine updates during VBlank, which is simpler but means it's more limited on what tempo it can play.

Each song starts with a pointer to data for the 2 channels and a tempo to play; each individual note is programmed for each channel. I broke up some repetitive parts of songs into 'sections', so I can write `play_section ...` instead of duplicating notes from the entire section to play it again. You can see an example song layout [here](https://github.com/dylanpruitt/gb-crawler/blob/main/src/audio/songs/battle1.asm).

### Saving/Loading
Thankfully, saving/loading game data isn't too hard. To do that, you have to specify a cartridge type + SRAM size in the header (SRAM is where save data is stored). I also use a ['psuedo-checksum'](https://gbdev.io/gb-asm-tutorial/cheatsheet.html#save-data) at the beginning of SRAM to tell whether save data exists or not - when uninitialized, SRAM is full of garbage values, so having a few bytes match a specific value signals that data has been written to.

### Wrapping It Up 
I had a lot of fun working on this - I wanted to do something that was an ambitious programming project where I could get hands-on and finish it entirely without an LLM, but also small enough that I could actually do it in a decent amount of time, and overall I think this what exactly what I was looking for.

I learned a lot about Assembly, how things work 'under the hood', a lot of quirks of the Game Boy, and how to deal with things like strings + string formatting that are very easy to take for granted as 'they just work' in modern languages.

You can download the .gb ROM from this Github repo and play the game for yourself using a GBC emulator.