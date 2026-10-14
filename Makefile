make:
	rgbasm -o obj/main.o main.asm -P src/constants.inc
	rgbasm -o obj/input.o src/input.asm
	rgbasm -o obj/utils.o src/utils.asm
	rgbgfx -o assets/tileset.2bpp assets/crawler_tileset.png
	rgblink -o crawler.gb obj/main.o obj/input.o obj/utils.o
	rgbfix -v -p 0xFF crawler.gb