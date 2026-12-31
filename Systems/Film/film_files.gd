class_name FilmFiles
extends RefCounted
## Where films are kept on a computer: the folder "Falemag" among the
## person's own videos, one file per export, named after the film.

const FOLDER: String = "Falemag"
const EXTENSION: String = "mp4"
const NO_NAME: String = "phim"
const LONGEST_NAME: int = 80

## Where films go; tests use a folder of their own.
static var folder: String = ""


## A path no film has yet, finished or not: an unfinished one may belong to
## another window. Its folder exists. Empty when it cannot be made.
static func make_path(title: String) -> String:
	var home := get_folder()
	if DirAccess.make_dir_recursive_absolute(home) != OK:
		return ""
	var name := make_name(title)
	var path := home.path_join("%s.%s" % [name, EXTENSION])
	var number := 2
	while FileAccess.file_exists(path) or FileAccess.file_exists(get_part_path(path)):
		path = home.path_join("%s (%d).%s" % [name, number, EXTENSION])
		number += 1
	return path


static func get_folder() -> String:
	if folder != "":
		return ProjectSettings.globalize_path(folder)
	for place: OS.SystemDir in [OS.SYSTEM_DIR_MOVIES, OS.SYSTEM_DIR_DOCUMENTS]:
		var found := OS.get_system_dir(place)
		if found != "" and DirAccess.dir_exists_absolute(found):
			return found.path_join(FOLDER)
	return OS.get_user_data_dir().path_join(FOLDER)


## The title as a file name (without extension) every system takes.
static func make_name(title: String) -> String:
	var name := title.replace("\n", " ").validate_filename().strip_edges().left(LONGEST_NAME)
	# Windows drops dots and spaces at the end.
	name = name.rstrip(". ").lstrip(".")
	return name if name != "" else NO_NAME


## What an unfinished film is called until it is done.
static func get_part_path(path: String) -> String:
	return "%s.part.%s" % [path.get_basename(), EXTENSION]


static func remove(path: String) -> void:
	if path != "" and FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
