make:
	# update map screen tilemap so I don't have to manually do that every time dungeon tilemap changes
	python scripts/update_map_screen_tilemap.py
	rgbgfx -o assets/tileset.2bpp assets/crawler_tileset.png
	rgbgfx -o assets/player_icon.2bpp assets/player_icon.png
	rgbgfx -o assets/brute.2bpp assets/brute.png
	rgbgfx -o assets/brian.2bpp assets/brian.png
	rgbgfx -o assets/cursor.2bpp assets/cursor.png
	rgbgfx -o assets/goblin.2bpp assets/goblin.png
	rgbgfx -o assets/saber.2bpp assets/saber.png
	rgbgfx -o assets/rex.2bpp assets/rex.png
	rgbgfx -o assets/chest.2bpp assets/chest.png -u
	# generate .o files for .asm files in src/
	python scripts/generate_object_files.py
	rgblink -o crawler.gb obj/*.o -n crawler.sym -t
	rgbfix -v -p 0xFF -m 0x1B -r 0x02 -C crawler.gb