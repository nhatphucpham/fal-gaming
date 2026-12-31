class_name PropPackShelf
extends RefCounted
## The props the user has taken in from files. They are kept in
## `user://props`, one file each, and are in the store and in the script's
## words from the start of the app on. One that is only looked at is in the
## store until it is kept or let go, so a figure can hold it.
## [codeblock]
## PropPackShelf.load_all()
## PropPackShelf.show(pack)
## PropPackShelf.keep(pack)   # or PropPackShelf.let_go()
## [/codeblock]

const EXTENSION: String = "falasset"
const OLD_EXTENSION: String = "old"

## Where they are kept; a test has a place of its own.
static var folder: String = "user://props"

## Files that are kept but could not be used at the start, and why, in the
## user's words. They stay where they are.
static var left_out: Array[String] = []

static var _packs: Dictionary[StringName, PropPack] = {}
static var _shown: PropPack
## The app's own props that one of the user's stands before: a newer version
## of the app may bring one with the same id.
static var _covered: Dictionary[StringName, Covered] = {}


class Covered:
	extends RefCounted
	var row: PropCatalog.Row
	var holds: Dictionary[StringName, Array]


## Reads those kept, once at the start. What the user took in goes before
## anything a newer version of the app has under the same id or name.
static func load_all() -> void:
	for id: StringName in _packs.keys():
		_leave(_packs[id])
	_packs.clear()
	left_out.clear()
	if not DirAccess.dir_exists_absolute(folder):
		return
	var files := DirAccess.get_files_at(folder)
	files.sort()
	for file: String in files:
		if file.get_extension() != EXTENSION:
			continue
		var reading := PropPackReader.read(FileAccess.get_file_as_string(folder.path_join(file)))
		var problem := reading.problems[0] if reading.pack == null else _find_clash_among_kept(reading.pack)
		if problem != "":
			push_warning("Props: %s is left out: %s" % [file, problem])
			left_out.append("%s: %s" % [file, problem])
			continue
		_enter(reading.pack)


static func list_packs() -> Array[PropPack]:
	return _packs.values()


static func has(id: StringName) -> bool:
	return _packs.has(id)


## Why the store cannot take it, or "": its id or a name belongs to another.
static func find_clash(pack: PropPack) -> String:
	if PropCatalog.has(pack.id) and PropCatalog.get_row(pack.id).pack == null:
		return "id: \"%s\" là đồ vật có sẵn trong app." % pack.id
	var words := ScreenplayVocabulary.load_default()
	for name: String in pack.names:
		var owner: Variant = words.find(words.props, name)
		if owner != null and owner != pack.id:
			return "names: đã có món khác tên \"%s\"." % name
		if _is_way(name):
			return "names: \"%s\" là từ của câu lệnh." % name
	return ""


static func _find_clash_among_kept(pack: PropPack) -> String:
	if _packs.has(pack.id):
		return "id: đã có tệp khác cho \"%s\"." % pack.id
	var words := ScreenplayVocabulary.load_default()
	for name: String in pack.names:
		var owner: Variant = words.find(words.props, name)
		if owner != null and _packs.has(owner):
			return "names: đã có món khác tên \"%s\"." % name
		if _is_way(name):
			return "names: \"%s\" là từ của câu lệnh." % name
	return ""


static func _is_way(name: String) -> bool:
	var words := ScreenplayVocabulary.load_default()
	return words.match_start(words.prop_ways, name).get("rest") == ""


## Puts it into the store to be looked at, in the place of the one kept.
static func show(pack: PropPack) -> void:
	let_go()
	_shown = pack
	pack.enter_store()


## Ends the look at it; the one kept, if any, is back.
static func let_go() -> void:
	if _shown == null:
		return
	_shown.leave_store()
	if _packs.has(_shown.id):
		_packs[_shown.id].enter_store()
	_shown = null


## From now on every film can use it. The one it replaces stays beside it as
## `.old`. False when the disk refuses.
static func keep(pack: PropPack) -> bool:
	let_go()
	DirAccess.make_dir_recursive_absolute(folder)
	var path := _get_path(pack.id)
	if FileAccess.file_exists(path) and FileAccess.get_file_as_string(path) != pack.text:
		DirAccess.copy_absolute(path, path.get_basename() + "." + OLD_EXTENSION)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_string(pack.text):
		push_warning("Props: cannot write %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return false
	file.close()
	if _packs.has(pack.id):
		_leave(_packs[pack.id])
	_enter(pack)
	return true


## Out of the app; its file stays as `.old`. False when the disk refuses.
static func remove(id: StringName) -> bool:
	let_go()
	var path := _get_path(id)
	if DirAccess.rename_absolute(path, path.get_basename() + "." + OLD_EXTENSION) != OK:
		push_warning("Props: cannot remove %s" % path)
		return false
	_leave(_packs[id])
	_packs.erase(id)
	return true


static func _enter(pack: PropPack) -> void:
	if PropCatalog.has(pack.id):
		var covered := Covered.new()
		covered.row = PropCatalog.get_row(pack.id)
		covered.holds = SideHold.list_holds(pack.id)
		_covered[pack.id] = covered
	_packs[pack.id] = pack
	pack.enter_store()
	ScreenplayVocabulary.load_default().add_prop(pack.id, pack.names)


static func _leave(pack: PropPack) -> void:
	pack.leave_store()
	ScreenplayVocabulary.load_default().remove_prop(pack.id)
	if _covered.has(pack.id):
		PropCatalog.put_row(pack.id, _covered[pack.id].row)
		for build: StringName in SideHold.BUILDS:
			SideHold.put_hold(pack.id, build, _covered[pack.id].holds[build])
		_covered.erase(pack.id)


static func _get_path(id: StringName) -> String:
	return folder.path_join("%s.%s" % [str(id).trim_prefix("prop."), EXTENSION])
