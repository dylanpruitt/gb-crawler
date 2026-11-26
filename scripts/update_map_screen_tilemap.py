# This script updates the tilemap at src/states/map_screen/tilemap.asm so that I don't have
# to edit it by hand anytime I change the dungeon map.
# Uses directory pathing that only works from root folder so Makefile can use it,
# kinda hacky but it's only intended to be run from there.
def main():
	reading_map = False
	dungeon_map = ""

	# read dungeon map and store chars to write to tilemap file
	with open("src/states/dungeon_screen/dungeon_state.asm", "rt") as dungeon_src:
		for line in dungeon_src:
			if "DungeonMap::" in line and "wHasDungeonMap" not in line:
				reading_map = True
			if reading_map and "db" in line:
				split_line = line.split("\"")[1]
				hex_chars_to_write = ""
				for ch in split_line:
					if ch == "#":
						hex_chars_to_write += "$53, "
					if ch == " ":
						hex_chars_to_write += "$00, "
					if ch == "K":
						hex_chars_to_write += "$50, "
					if ch == "!":
						hex_chars_to_write += "$55, "
				dungeon_map += f"	DB $00, $04, {hex_chars_to_write}$08, $00, 0,0,0,0,0,0,0,0,0,0,0,0\n"

	# read tilemap file, stripping out what would be rendered for the map
	tilemap_file_contents = ""
	marked_line_to_edit = False
	with open("src/states/map_screen/tilemap.asm", "rt") as tilemap_file:
		for line in tilemap_file:
			if "DB $00, $04" not in line:
				tilemap_file_contents += line
			elif not marked_line_to_edit:
				marked_line_to_edit = True
				tilemap_file_contents += "<<replace_me>>"

	# write to tilemap file, adding stuff to render for the map
	tilemap_file_contents = tilemap_file_contents.replace("<<replace_me>>", dungeon_map)
	with open("src/states/map_screen/tilemap.asm", "wt") as new_tilemap_file:
		new_tilemap_file.write(tilemap_file_contents)


if __name__ == "__main__":
	main()