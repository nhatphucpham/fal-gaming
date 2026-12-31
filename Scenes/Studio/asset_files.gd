class_name AssetFiles
extends RefCounted
## Sorts files the user brings into props and sounds, and looks into zip
## files for them, whatever folders they lie in there. Tells what is wrong
## in the user's words; files of other kinds are left alone.
## [codeblock]
## var found := AssetFiles.gather(paths)
## packs.take(found.props, found.problems)
## [/codeblock]

const ZIP: String = "zip"
## For the system's file window.
const PATTERN: String = "*.falasset,*.zip,*.mp3,*.ogg,*.wav;Đồ vật, âm thanh, zip"
## Of all that comes out of one zip file.
const MAX_FILES: int = 1000
const MAX_BYTES: int = 1 << 30

## Sounds are read from the disk, so those of a zip file wait here until they
## are named. A test has a place of its own.
static var unpack_folder: String = "user://unpacked"

static var _unpacked: int = 0

var props: Array[PropFile] = []
## Paths.
var sounds: PackedStringArray = []
var problems: Array[String] = []


class PropFile:
	extends RefCounted
	## For the user: "do-vat.zip, ruong.falasset".
	var name: String
	var text: String

	func _init(file_name: String, content: String) -> void:
		name = file_name
		text = content


static func gather(paths: PackedStringArray) -> AssetFiles:
	var found := AssetFiles.new()
	for path: String in paths:
		if OwnSounds.is_sound_file(path):
			found.sounds.append(path)
		elif is_prop_file(path):
			found._add_prop(path.get_file(), FileAccess.get_file_as_bytes(path))
		elif path.get_extension().to_lower() == ZIP:
			found._open_zip(path)
	return found


static func is_prop_file(path: String) -> bool:
	return path.get_extension().to_lower() == PropPackShelf.EXTENSION


## Removes the sounds of zip files once nobody needs them there.
static func clear_unpacked() -> void:
	if not DirAccess.dir_exists_absolute(unpack_folder):
		return
	for folder: String in DirAccess.get_directories_at(unpack_folder):
		var place := unpack_folder.path_join(folder)
		for file: String in DirAccess.get_files_at(place):
			DirAccess.remove_absolute(place.path_join(file))
		DirAccess.remove_absolute(place)
	DirAccess.remove_absolute(unpack_folder)


func _add_prop(name: String, bytes: PackedByteArray) -> void:
	if bytes.size() > PropPackReader.MAX_BYTES:
		problems.append("%s: lớn quá %d MB." % [name, PropPackReader.MAX_BYTES >> 20])
	elif bytes.is_empty():
		problems.append("%s: không đọc được, hoặc tệp rỗng." % name)
	else:
		props.append(PropFile.new(name, bytes.get_string_from_utf8()))


func _open_zip(path: String) -> void:
	var zip_name := path.get_file()
	var zip := ZIPReader.new()
	if zip.open(path) != OK:
		problems.append("%s: không mở được, tệp zip bị hỏng." % zip_name)
		return
	var entries := Array(zip.get_files()).filter(_is_wanted)
	if entries.is_empty():
		problems.append("%s: không có đồ vật (.falasset) hay âm thanh (MP3, OGG, WAV) nào." % zip_name)
	if entries.size() > MAX_FILES:
		problems.append("%s: có %d tệp, chỉ lấy %d tệp đầu." % [zip_name, entries.size(), MAX_FILES])
		entries.resize(MAX_FILES)
	entries.sort()
	var total := 0
	for entry: String in entries:
		var bytes := zip.read_file(entry)
		total += bytes.size()
		if total > MAX_BYTES:
			problems.append("%s: lớn quá %d MB, chia ra nhiều tệp zip rồi thêm tiếp từ \"%s\"." % [zip_name, MAX_BYTES >> 20, entry.get_file()])
			break
		var name := "%s, %s" % [zip_name, entry.get_file()]
		if is_prop_file(entry):
			_add_prop(name, bytes)
		elif bytes.is_empty():
			problems.append("%s: không đọc được, hoặc tệp rỗng." % name)
		else:
			_unpack_sound(name, entry.get_file(), bytes)
	zip.close()


# macOS puts a hidden twin ("__MACOSX/._name") beside every file.
static func _is_wanted(entry: String) -> bool:
	return (is_prop_file(entry) or OwnSounds.is_sound_file(entry)) and not entry.get_file().begins_with(".")


# Each in a folder of its own: its file name is the name it is offered under.
func _unpack_sound(name: String, file_name: String, bytes: PackedByteArray) -> void:
	_unpacked += 1
	var place := unpack_folder.path_join(str(_unpacked))
	DirAccess.make_dir_recursive_absolute(place)
	var path := place.path_join(file_name.validate_filename())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_buffer(bytes):
		push_warning("Studio: cannot write %s: %s" % [path, error_string(FileAccess.get_open_error())])
		problems.append("%s: không ghi được ra máy, xem lại ổ đĩa." % name)
		return
	file.close()
	sounds.append(path)
