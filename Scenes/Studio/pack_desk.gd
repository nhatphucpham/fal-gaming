class_name PackDesk
extends Node
## Where files with props come in: dropped onto the window or chosen, one
## after the other, each is looked at (PackSheet) before it is kept.
## [codeblock]
## var packs := PackDesk.new(_lay_over)
## packs.changed.connect(_reload)
## add_child(packs)
## packs.open_list()
## [/codeblock]

## The store has another prop, or one less.
signal changed()
signal said(word: String)

## Takes a StudioSheet and shows it.
var _lay_over: Callable
var _texts: Array[String] = []
var _open_sheet: StudioSheet


func _init(lay_over: Callable) -> void:
	_lay_over = lay_over


func _ready() -> void:
	get_window().files_dropped.connect(take_files)


func open_list(problems: Array[String] = []) -> void:
	var sheet := PackListSheet.new(problems)
	sheet.file_brought.connect(take)
	sheet.look_requested.connect(_look_at)
	sheet.removed.connect(func(pack: PropPack) -> void: _tell_changed(pack))
	_show(sheet)


## Other files than those of props are left to others.
func take_files(paths: PackedStringArray) -> void:
	for path: String in paths:
		if path.get_extension().to_lower() == PropPackShelf.EXTENSION:
			_texts.append(FileAccess.get_file_as_string(path))
	_take_next()


func take(text: String) -> void:
	_texts.append(text)
	_take_next()


func _take_next() -> void:
	if _texts.is_empty() or _open_sheet is PackSheet:
		return
	if _open_sheet != null:
		# Its place is needed; what comes next is begun here.
		_open_sheet.closed.disconnect(_on_closed)
		_open_sheet.close()
		_open_sheet = null
	var reading := PropPackReader.read(_texts.pop_front())
	var problems := reading.problems
	if reading.pack != null:
		var clash := PropPackShelf.find_clash(reading.pack)
		if clash == "":
			_look_at(reading.pack)
			return
		problems = [clash]
	open_list(problems)


func _look_at(pack: PropPack) -> void:
	var sheet := PackSheet.new(pack)
	sheet.decided.connect(func(word: String) -> void:
		_tell_changed(pack)
		said.emit(word))
	_show(sheet)


func _show(sheet: StudioSheet) -> void:
	_open_sheet = sheet
	sheet.closed.connect(_on_closed)
	_lay_over.call(sheet)


func _on_closed() -> void:
	_open_sheet = null
	_take_next.call_deferred()


# The library's pictures of it are of the one before.
func _tell_changed(pack: PropPack) -> void:
	StillPainter.forget_naming(pack.names)
	changed.emit()
