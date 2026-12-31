class_name PackBatchSheet
extends StudioSheet
## Several props from files at once: a picture of each, whether it can be
## taken in and why not, and one button that keeps all that can. Those that
## cannot stay on the page with the reason.
## [codeblock]
## var sheet := PackBatchSheet.new()
## sheet.take(files, problems)
## add_child(sheet)
## [/codeblock]

signal look_requested(pack: PropPack)
## Those just taken in; the page closes by itself when nothing is left on it.
signal kept(packs: Array[PropPack])

const PICTURE_SIDE: float = 150.0


## One file.
class Item:
	extends RefCounted
	var file_name: String
	## Null for a file that cannot be read.
	var pack: PropPack
	var problems: Array[String] = []
	## Those only this moment brings: a name that another has now.
	var clash: String = ""
	var row: Control
	## Null without a pack.
	var look: Button
	var state := StudioKit.make_label("", &"DimLabel", true)

	func can_keep() -> bool:
		return pack != null and clash == ""


## Read one each frame: a large one takes a while.
var _waiting: Array[AssetFiles.PropFile] = []
var _items: Array[Item] = []
## Of files that never became an item, such as a broken zip file.
var _problems: Array[String] = []
var _progress := StudioKit.make_label("", &"DimLabel", true)
var _problem_rows := StudioKit.make_rows()
var _item_rows := StudioKit.make_rows()
var _keep := StudioKit.make_icon_text_button(&"check", "STUDIO_PACK_KEEP", keep_all, 260.0)
var _copy := StudioKit.make_icon_text_button(&"copy", "STUDIO_PACKS_COPY_PROBLEMS", _copy_problems, 260.0)


func _init() -> void:
	super("STUDIO_BATCH")
	head.add_child(StudioKit.make_label("STUDIO_BATCH_ABOUT"))
	head.add_child(_progress)
	body.add_child(_problem_rows)
	body.add_child(_item_rows)
	_keep.theme_type_variation = &"PrimaryButton"
	var answers := StudioKit.make_row([_copy, _keep])
	answers.alignment = BoxContainer.ALIGNMENT_END
	foot.add_child(answers)


func take(files: Array[AssetFiles.PropFile], problems: Array[String]) -> void:
	_waiting.append_array(files)
	for problem: String in problems:
		_problems.append(problem)
		_problem_rows.add_child(StudioKit.make_label(problem, &"ProblemLabel", true))
	_refresh()


func _process(_delta: float) -> void:
	if _waiting.is_empty():
		set_process(false)
		return
	_add_item(_waiting.pop_front())
	_refresh()


func keep_all() -> void:
	var done: Array[PropPack] = []
	for item: Item in _items.duplicate():
		# One kept just before may have the name now.
		if item.can_keep():
			item.clash = PropPackShelf.find_clash(item.pack)
		if not item.can_keep():
			continue
		if PropPackShelf.keep(item.pack):
			done.append(item.pack)
			_drop(item)
		else:
			item.problems = [tr("STUDIO_PACK_NOT_KEPT_FORMAT") % item.pack.names[0]]
	_refresh()
	if not done.is_empty():
		kept.emit(done)
	if _items.is_empty() and _problems.is_empty() and _waiting.is_empty():
		close()


## Takes one off the page: it is kept by itself, or not wanted.
func leave_out(pack: PropPack) -> void:
	for item: Item in _items:
		if item.pack == pack:
			_leave_out(item)
			return


func _leave_out(item: Item) -> void:
	_drop(item)
	_refresh()
	if _items.is_empty() and _problems.is_empty() and _waiting.is_empty():
		close()


func _drop(item: Item) -> void:
	_items.erase(item)
	item.row.queue_free()


func _add_item(file: AssetFiles.PropFile) -> void:
	var item := Item.new()
	item.file_name = file.name
	var reading := PropPackReader.read(file.text)
	item.pack = reading.pack
	item.problems = reading.problems
	_items.append(item)
	item.row = _make_row(item)
	_item_rows.add_child(item.row)


func _make_row(item: Item) -> Control:
	var words := StudioKit.make_rows()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var buttons: Array[Control] = [words]
	if item.pack != null:
		var picture := PackCell.make_standing(item.pack, PropPack.SIDE, "")
		picture.set_height(PICTURE_SIDE)
		picture.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		buttons.push_front(picture)
		words.add_child(StudioKit.make_label(", ".join(item.pack.names), &"Label", true))
		item.look = StudioKit.make_button("STUDIO_BATCH_LOOK", func() -> void: look_requested.emit(item.pack), 110.0)
		item.look.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		buttons.append(item.look)
	words.add_child(StudioKit.make_label(item.file_name, &"DimLabel", true))
	words.add_child(item.state)
	var leave := StudioKit.make_icon_button(&"close", "STUDIO_SOUNDS_LEAVE", _leave_out.bind(item))
	leave.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons.append(leave)
	return StudioKit.make_row(buttons)


func _refresh() -> void:
	set_process(not _waiting.is_empty())
	_progress.visible = not _waiting.is_empty()
	_progress.text = tr("STUDIO_BATCH_READING_FORMAT") % _waiting.size()
	_find_clashes()
	var ready := 0
	for item: Item in _items:
		ready += int(item.can_keep())
		_show_state(item)
	_keep.text = tr("STUDIO_BATCH_KEEP_FORMAT") % ready
	# Not while files are read: "all" would be only those so far.
	_keep.disabled = ready == 0 or not _waiting.is_empty()
	_copy.visible = not _list_problems().is_empty()


func _show_state(item: Item) -> void:
	var problems := _list_item_problems(item)
	# It could be kept from there.
	if item.look != null:
		item.look.disabled = not item.can_keep()
	item.state.theme_type_variation = &"DimLabel" if problems.is_empty() else &"ProblemLabel"
	if problems.is_empty():
		item.state.text = tr("STUDIO_BATCH_REPLACES" if PropPackShelf.has(item.pack.id) else "STUDIO_BATCH_NEW")
	else:
		item.state.text = "\n".join(problems.slice(0, PackListSheet.MAX_PROBLEMS))


# With the store, and with those above it on this page.
func _find_clashes() -> void:
	var owners: Dictionary[String, String] = {}
	for item: Item in _items:
		if item.pack == null:
			continue
		var words: Array[String] = [str(item.pack.id)]
		for name: String in item.pack.names:
			words.append(ScreenplayVocabulary.fold(name))
		item.clash = ""
		for word: String in words:
			if owners.has(word):
				item.clash = "names: trùng mã hoặc tên với \"%s\" ở trên, bỏ một trong hai." % owners[word]
		if item.clash == "":
			item.clash = PropPackShelf.find_clash(item.pack)
		if item.can_keep():
			for word: String in words:
				owners[word] = item.pack.names[0]


static func _list_item_problems(item: Item) -> Array[String]:
	return item.problems if item.clash == "" else item.problems + ([item.clash] as Array[String])


func _list_problems() -> Array[String]:
	var all := _problems.duplicate()
	for item: Item in _items:
		for problem: String in _list_item_problems(item):
			all.append("%s: %s" % [item.file_name, problem])
	return all


func _copy_problems() -> void:
	DisplayServer.clipboard_set("\n".join(_list_problems()))
