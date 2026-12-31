class_name PackDesk
extends RefCounted
## Where props from files come in. One alone is looked at (PackSheet) before
## it is kept; several come to one page (PackBatchSheet), where each can be
## looked at and all are kept at once.
## [codeblock]
## var packs := PackDesk.new(_lay_over)
## packs.changed.connect(_reload)
## packs.take(found.props, found.problems)
## packs.open_list()
## [/codeblock]

## The store has another prop, or one less.
signal changed()
signal said(word: String)
## Files were chosen, of any kind AssetFiles knows.
signal files_brought(paths: PackedStringArray)

## Takes a StudioSheet and shows it.
var _lay_over: Callable
var _files: Array[AssetFiles.PropFile] = []
var _problems: Array[String] = []
## The list or the look at one prop, which may lie over the batch.
var _open_sheet: StudioSheet
var _batch: PackBatchSheet


func _init(lay_over: Callable) -> void:
	_lay_over = lay_over


func open_list(problems: Array[String] = []) -> void:
	var sheet := PackListSheet.new(problems)
	sheet.files_brought.connect(files_brought.emit)
	sheet.look_requested.connect(_look_at)
	sheet.removed.connect(func(pack: PropPack) -> void: _tell_changed([pack]))
	_show(sheet)


func take(files: Array[AssetFiles.PropFile], problems: Array[String]) -> void:
	_files.append_array(files)
	_problems.append_array(problems)
	_take_next()


func _take_next() -> void:
	# Who looks at one prop is not disturbed; the others wait.
	if _files.is_empty() and _problems.is_empty() or _open_sheet is PackSheet:
		return
	if _open_sheet != null:
		# Its place is needed; what comes next is begun here.
		_open_sheet.closed.disconnect(_on_closed)
		_open_sheet.close()
		_open_sheet = null
	var files := _files
	var problems := _problems
	_files = []
	_problems = []
	if _batch != null:
		_batch.take(files, problems)
	elif files.is_empty():
		open_list(problems)
	elif files.size() == 1 and problems.is_empty():
		_take_one(files[0])
	else:
		_open_batch(files, problems)


func _take_one(file: AssetFiles.PropFile) -> void:
	var reading := PropPackReader.read(file.text)
	var problems := reading.problems
	if reading.pack != null:
		var clash := PropPackShelf.find_clash(reading.pack)
		if clash == "":
			_look_at(reading.pack)
			return
		problems = [clash]
	open_list(problems)


func _open_batch(files: Array[AssetFiles.PropFile], problems: Array[String]) -> void:
	_batch = PackBatchSheet.new()
	_batch.look_requested.connect(_look_at)
	_batch.kept.connect(func(packs: Array[PropPack]) -> void:
		_tell_changed(packs)
		said.emit(_batch.tr("STUDIO_BATCH_KEPT_FORMAT") % packs.size()))
	_batch.closed.connect(func() -> void: _batch = null)
	_batch.take(files, problems)
	_lay_over.call(_batch)


func _look_at(pack: PropPack) -> void:
	var sheet := PackSheet.new(pack)
	sheet.decided.connect(func(word: String) -> void:
		if _batch != null:
			_batch.leave_out(pack)
		_tell_changed([pack])
		said.emit(word))
	_show(sheet)


func _show(sheet: StudioSheet) -> void:
	_open_sheet = sheet
	sheet.closed.connect(_on_closed)
	_lay_over.call(sheet)


func _on_closed() -> void:
	_open_sheet = null
	_take_next.call_deferred()


# The library's pictures of them are of those before.
func _tell_changed(packs: Array[PropPack]) -> void:
	for pack: PropPack in packs:
		StillPainter.forget_naming(pack.names)
	changed.emit()
