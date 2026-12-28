class_name AppSettings
extends RefCounted
## Settings kept between sessions in user://settings.json: whether sound is
## muted. A missing or broken file gives the defaults; each save rewrites the
## file with the other settings kept; a failed write is warned about once.

const PATH: String = "user://settings.json"

## Where the settings live when no path is given. Only tests change it, so
## they never touch the user's settings.
static var path: String = PATH
static var _has_warned: bool = false


## True when the user muted the sound (false without a setting).
static func load_muted(file_path: String = "") -> bool:
	var muted: Variant = _read(file_path).get("muted", false)
	return muted is bool and muted


static func save_muted(muted: bool, file_path: String = "") -> void:
	_write("muted", muted, file_path)


static func _read(file_path: String) -> Dictionary:
	var source := file_path if file_path != "" else path
	if not FileAccess.file_exists(source):
		return {}
	var json := JSON.new()
	var data: Variant = json.data if json.parse(FileAccess.get_file_as_string(source)) == OK else null
	return data if data is Dictionary else {}


static func _write(key: String, value: Variant, file_path: String) -> void:
	var target := file_path if file_path != "" else path
	var data := _read(target)
	data[key] = value
	var file := FileAccess.open(target, FileAccess.WRITE)
	if file == null:
		if not _has_warned:
			_has_warned = true
			push_warning("AppSettings: could not write %s (error %d)" % [target, FileAccess.get_open_error()])
		return
	file.store_string(JSON.stringify(data))
	file.close()
