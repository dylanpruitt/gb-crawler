make:
	python scripts/update_map_screen_tilemap.py
	rgbasm -o obj/main.o main.asm
	rgbasm -o obj/input.o src/input.asm
	rgbasm -o obj/utils.o src/utils.asm
	rgbasm -o obj/palette_data.o src/utils/palette_data.asm
	rgbasm -o obj/cursor.o src/utils/cursor_state.asm
	rgbasm -o obj/save_game.o src/save_game.asm
	rgbasm -o obj/dungeon.o src/states/dungeon_screen/dungeon_state.asm
	rgbasm -o obj/dungeon_screen.o src/states/dungeon_screen/dungeon_screen.asm
	rgbasm -o obj/dungeon_text.o src/states/dungeon_screen/text.asm
	rgbasm -o obj/render_dungeon.o src/states/dungeon_screen/render_dungeon.asm
	rgbasm -o obj/text_utils.o src/text_utils.asm
	rgbasm -o obj/vblank_utils.o src/vblank_utils.asm
	rgbasm -o obj/battle_screen.o src/states/battle_screen.asm
	rgbasm -o obj/battle_utils.o src/battle_utils.asm
	rgbasm -o obj/map_screen.o src/states/map_screen/map_screen.asm
	rgbasm -o obj/map_screen_tilemap.o src/states/map_screen/tilemap.asm
	rgbgfx -o assets/tileset.2bpp assets/crawler_tileset.png
	rgbgfx -o assets/brute.2bpp assets/brute.png
	rgbgfx -o assets/goblin.2bpp assets/goblin.png
	rgbgfx -o assets/chest.2bpp assets/chest.png -u
	rgblink -o crawler.gb obj/main.o obj/input.o obj/utils.o obj/palette_data.o obj/cursor.o obj/save_game.o obj/dungeon.o obj/dungeon_screen.o obj/dungeon_text.o obj/render_dungeon.o obj/text_utils.o obj/vblank_utils.o obj/battle_screen.o obj/battle_utils.o obj/map_screen.o obj/map_screen_tilemap.o -n crawler.sym -t
	rgbfix -v -p 0xFF -m 0x1B -r 0x02 -C crawler.gb