class_name ScreenplayShelf
extends RefCounted
## The screenplays a writer can open: the samples shipped in
## res://Screenplays and the ones saved on this device in
## user://screenplays. An edited sample is saved on the device under the
## same name and shown instead of the shipped one.
## [codeblock]
## for file_name: String in ScreenplayShelf.list_files():
##     var text := ScreenplayShelf.read(file_name)
## [/codeblock]

const SAMPLES_DIR: String = "res://Screenplays"
const EXTENSION: String = "txt"
## A new script starts from this.
const TEMPLATE: String = """Tên: Kịch bản mới
Khung: dọc
Nhân vật Lan: nữ, kiếm, tóc dài đen, áo xanh, giọng Mai Anh
Nhân vật Hùng: nam, thương, áo nâu, giọng Hải Đăng

Cảnh: rừng trúc, bình minh, lá rơi
Nhạc: nhẹ nhàng
Lan vào từ trái
+ Hùng vào từ phải
Hùng (vui): Lâu quá không gặp!
Lan (cười): Huynh vẫn như xưa.
"""

## Where edited scripts are kept; tests use a folder of their own.
static var user_dir: String = "user://screenplays"


## File names of every script, the samples first.
static func list_files() -> PackedStringArray:
	var names: PackedStringArray = []
	for file_name: String in _files_in(SAMPLES_DIR):
		if not _is_deleted_sample(file_name):
			names.append(file_name)
	for file_name: String in _files_in(user_dir):
		if not names.has(file_name) and not _is_deleted_sample(file_name):
			names.append(file_name)
	return names


## The same, those worked on here last first and the untouched samples after.
static func list_recent() -> PackedStringArray:
	var names := Array(list_files())
	var times: Dictionary[String, int] = {}
	for file_name: String in names:
		var path := user_dir.path_join(file_name)
		times[file_name] = FileAccess.get_modified_time(path) if FileAccess.file_exists(path) else 0
	# Files of one second, and the samples, by name.
	names.sort_custom(func(one: String, other: String) -> bool: return times[one] > times[other] or times[one] == times[other] and one.naturalnocasecmp_to(other) > 0)
	return PackedStringArray(names)


## The script's text; empty when there is none.
static func read(file_name: String) -> String:
	for folder: String in [user_dir, SAMPLES_DIR]:
		var path := folder.path_join(file_name)
		if FileAccess.file_exists(path):
			return FileAccess.get_file_as_string(path)
	return ""


## Saves on this device; false when the disk refuses.
static func save(file_name: String, text: String) -> bool:
	DirAccess.make_dir_recursive_absolute(user_dir)
	var file := FileAccess.open(user_dir.path_join(file_name), FileAccess.WRITE)
	if file == null:
		push_warning("Screenplay: cannot save %s: %s" % [file_name, error_string(FileAccess.get_open_error())])
		return false
	return file.store_string(text)


## Takes a script away for good. A shipped sample cannot go, so an empty copy
## on the device hides it; saving the script again brings either back.
static func delete(file_name: String) -> bool:
	# A browser stores its files for good after one is written, not after one
	# is removed: the empty copy comes first for every script.
	if not save(file_name, ""):
		return false
	if FileAccess.file_exists(SAMPLES_DIR.path_join(file_name)):
		return true
	return DirAccess.remove_absolute(user_dir.path_join(file_name)) == OK


static func _is_deleted_sample(file_name: String) -> bool:
	var path := user_dir.path_join(file_name)
	return FileAccess.file_exists(SAMPLES_DIR.path_join(file_name)) and FileAccess.file_exists(path) and FileAccess.get_file_as_bytes(path).is_empty()


## A name no script has yet, for a new one.
static func make_new_name() -> String:
	# A deleted sample keeps its name.
	var taken := list_files() + _files_in(SAMPLES_DIR)
	var number := 1
	while taken.has("kich_ban_%d.%s" % [number, EXTENSION]):
		number += 1
	return "kich_ban_%d.%s" % [number, EXTENSION]


static func _files_in(folder: String) -> PackedStringArray:
	var names: PackedStringArray = []
	var dir := DirAccess.open(folder)
	if dir == null:
		return names
	for file_name: String in dir.get_files():
		if file_name.get_extension() == EXTENSION:
			names.append(file_name)
	return names
