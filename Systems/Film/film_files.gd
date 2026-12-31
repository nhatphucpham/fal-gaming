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


## A path no film has yet; its folder exists. Empty when it cannot be made.
## Ask for it when the film is done: others may be finished meanwhile.
static func make_path(title: String) -> String:
	var home := get_folder()
	if DirAccess.make_dir_recursive_absolute(home) != OK:
		return ""
	var name := make_name(title)
	var path := home.path_join("%s.%s" % [name, EXTENSION])
	var number := 2
	while FileAccess.file_exists(path):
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


## Where to keep a film until it is done, a file of this one export alone: no
## other window or older app writes to it or removes it. Empty when its folder
## cannot be made.
static func make_part_path(title: String) -> String:
	var home := get_folder()
	if DirAccess.make_dir_recursive_absolute(home) != OK:
		return ""
	return home.path_join("%s.%d-%d.part.%s" % [make_name(title), OS.get_process_id(), Time.get_ticks_usec(), EXTENSION])


static func remove(path: String) -> void:
	if path != "" and FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
