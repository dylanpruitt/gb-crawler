make:
	rgbasm -o main.o main.asm -P src/constants.inc
	rgblink -o crawler.gb main.o input.o utils.o
	rgbfix -v -p 0xFF crawler.gb
