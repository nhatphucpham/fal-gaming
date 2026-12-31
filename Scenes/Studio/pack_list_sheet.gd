class_name PackListSheet
extends StudioSheet
## The props taken in from files, to look at or to take out again, and the
## way to bring others. Says what is wrong with files that cannot be used.
## [codeblock]
## var sheet := PackListSheet.new(problems)
## sheet.files_brought.connect(take_files)
## [/codeblock]

signal files_brought(paths: PackedStringArray)
signal look_requested(pack: PropPack)
signal removed(pack: PropPack)

const MAX_PROBLEMS: int = 20

var _packs := StudioKit.make_rows()


func _init(problems: Array[String] = []) -> void:
	super("STUDIO_PACKS")
	body.add_child(StudioKit.make_label("STUDIO_PACKS_ABOUT"))
	body.add_child(StudioKit.make_icon_text_button(&"import", "STUDIO_PACKS_FILE", func() -> void: TextFiles.open_paths(self, _bring, [AssetFiles.PATTERN])))
	problems = problems + PropPackShelf.left_out
	for problem: String in problems.slice(0, MAX_PROBLEMS):
		body.add_child(StudioKit.make_label(problem, &"ProblemLabel", true))
	if problems.size() > 0:
		body.add_child(StudioKit.make_icon_text_button(&"copy", "STUDIO_PACKS_COPY_PROBLEMS", func() -> void: DisplayServer.clipboard_set("\n".join(problems))))
	body.add_child(_packs)
	_list()


func _list() -> void:
	StudioKit.empty(_packs)
	for pack: PropPack in PropPackShelf.list_packs():
		var look := StudioKit.make_field_button(", ".join(pack.names), _leave_with.bind(look_requested, pack))
		look.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		look.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_packs.add_child(StudioKit.make_row([look, StudioKit.make_icon_button(&"remove", "STUDIO_PACKS_REMOVE", _remove.bind(pack))]))


func _remove(pack: PropPack) -> void:
	if PropPackShelf.remove(pack.id):
		removed.emit(pack)
	_list()


func _bring(paths: PackedStringArray) -> void:
	_leave_with(files_brought, paths)


func _leave_with(request: Signal, value: Variant) -> void:
	close()
	request.emit(value)
