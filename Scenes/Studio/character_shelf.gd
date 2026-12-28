class_name CharacterShelf
extends RefCounted
## The writer's own characters, kept on this device to be put into any film:
## one "Nhân vật" line each, in a text file. A line this version does not
## understand is not offered, but stays in the file.
## [codeblock]
## CharacterShelf.save(actor)
## for actor: ScreenplayActor in CharacterShelf.list_actors():
##     print(actor.name)
## [/codeblock]

## Tests use a file of their own.
static var path: String = "user://characters.txt"


static func list_actors() -> Array[ScreenplayActor]:
	var actors: Array[ScreenplayActor] = []
	for line: String in _read_lines():
		var actor := CharacterSamples.read(line)
		if actor != null:
			actors.append(actor)
		else:
			push_warning("Studio: cannot read the kept character: %s" % line)
	return actors


static func list_names() -> Array[String]:
	var names: Array[String] = []
	names.assign(list_actors().map(func(actor: ScreenplayActor) -> String: return actor.name))
	return names


## Keeps `actor` in the place of the one called `old_name`, or as a new one,
## the latest first; false when the disk refuses.
static func save(actor: ScreenplayActor, old_name: String = "") -> bool:
	var lines := _read_lines()
	var at := _find(lines, old_name)
	var line := ScreenplayWriter.write_actor(actor, lines[at] if at >= 0 else "")
	if at >= 0:
		lines[at] = line
	else:
		lines.insert(0, line)
	return _write_lines(lines)


static func remove(actor_name: String) -> bool:
	var lines := _read_lines()
	var at := _find(lines, actor_name)
	if at < 0:
		return true
	lines.remove_at(at)
	return _write_lines(lines)


## `wanted`, or with the first number that makes it a name not in `taken`.
static func make_free_name(wanted: String, taken: Array[String]) -> String:
	var number := 2
	var free := wanted
	while taken.has(free):
		free = "%s %d" % [wanted, number]
		number += 1
	return free


static func _find(lines: PackedStringArray, actor_name: String) -> int:
	for index: int in lines.size():
		var actor := CharacterSamples.read(lines[index])
		if actor != null and actor.name == actor_name:
			return index
	return -1


static func _read_lines() -> PackedStringArray:
	return FileAccess.get_file_as_string(path).split("\n", false) if FileAccess.file_exists(path) else PackedStringArray()


static func _write_lines(lines: PackedStringArray) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Studio: cannot save %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return false
	return file.store_string("\n".join(lines))
