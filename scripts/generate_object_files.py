# This script calls rgbasm on all files in src/ so
# the Makefile isn't bloated with individual rgbasm calls
# and I don't have to manually update it each time I add new files.
import os
import subprocess

def get_asm_files(folder_path):
	asm_files = []
	dir_listing = os.listdir(folder_path)
	# ignore .inc/macro files, those are INCLUDEd in .asm files
	# and shouldn't have anything generated here
	files = [
		os.path.join(folder_path, f) for f in dir_listing
			if os.path.isfile(os.path.join(folder_path, f))
			and "macro" not in f
			and ".inc" not in f
	]
	subfolders = [
		os.path.join(folder_path, f) for f in dir_listing
			if os.path.isdir(os.path.join(folder_path, f))
	]

	asm_files.extend(files)
	for subfolder in subfolders:
		asm_files.extend(get_asm_files(subfolder))

	return asm_files

def generate_object_files(asm_files):
	for asm_file in asm_files:
		split_path = os.path.split(asm_file)
		object_filename = split_path[1].replace(".asm", ".o")

		# prefix object filename with parent folder name, if that isn't src/
		if split_path[0] != "src":
			object_filename = f"{split_path[0].split(os.path.sep)[-1]}_{object_filename}"
		# create obj/ directory if it doesn't exist
		if not os.path.exists("obj"):
			os.mkdir("obj")
		object_filepath = os.path.join("obj", object_filename)
		print(f"make obj file: {asm_file} -> {object_filepath}")
		subprocess.run(["rgbasm", "-o", object_filepath, asm_file])

generate_object_files(get_asm_files("src"))