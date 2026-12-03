# GBC Dungeon Crawler
When complete, this will be a simple demo of a dungeon crawler. There is one floor a player can navigate, and they can fight enemies, find treasure, and shop for items. Beating the floor boss completes the demo.

I made this so I could have a programming project to get hands on with and learn something new. Although the game's scope is pretty small, it still covers a lot of bases (rendering, metasprites, text formatting, audio, saving/loading games, working with GBC palettes, etc.), and I've been pretty happy with the project as a whole.

### How To Play
Download [crawler.gb](https://github.com/dylanpruitt/gb-crawler/releases/download/v1.0/crawler.gb) and run it in a GBC emulator - I recommend Emulicious in case you also want to build/debug the ROM locally (see below).

### Setup & Running Locally

GNU Make/RGBDS/Python are required to build this ROM locally - see [this guide](https://gbdev.io/gb-asm-tutorial/part1/setup.html) for more information on GBC dev environment setup.

After you have a local env set up, run `make` in the repo root directory to create a `crawler.gb` ROM. You can then run that ROM in an emulator like [Emulicious](https://emulicious.net/).

### How it was Made
See [the docs folder](docs/making-of.md) for a deeper dive on some interesting technical bits I learned and ran into while working on this.