class_name SoundSheet
extends StudioSheet
## Where the user's own sound files come in: each file chosen or dropped gets
## a name and a use, can be listened to, and is added. Below are those added
## before.
## [codeblock]
## var sheet := SoundSheet.new(paths)
## sheet.changed.connect(_reload)
## [/codeblock]

## There is another sound, or one less.
signal changed()
signal files_brought(paths: PackedStringArray)

const KIND_NAMES: Dictionary[StringName, String] = {
	OwnSounds.MUSIC: "STUDIO_STEP_MUSIC", OwnSounds.AMBIENCE: "STUDIO_STEP_AMBIENCE", OwnSounds.SOUND: "STUDIO_STEP_SOUND",
}
const NAME_WIDTH: float = 260.0


## A file not added yet.
class Pending:
	extends RefCounted
	var path: String
	var kind: StringName = OwnSounds.MUSIC
	var name: String
	var problem: String = ""


var _pending: Array[Pending] = []
var _new_rows := StudioKit.make_rows()
var _kept_rows := StudioKit.make_rows()
var _add := StudioKit.make_icon_text_button(&"check", "STUDIO_SOUNDS_ADD", add_all)
var _player := AudioStreamPlayer.new()
## What is listened to: a path; "" for nothing.
var _heard: String = ""


func _init(paths: PackedStringArray = []) -> void:
	super("STUDIO_SOUNDS")
	body.add_child(StudioKit.make_label("STUDIO_SOUNDS_ABOUT"))
	body.add_child(StudioKit.make_icon_text_button(&"import", "STUDIO_SOUNDS_FILE", func() -> void: TextFiles.open_paths(self, files_brought.emit, [AssetFiles.PATTERN])))
	for problem: String in OwnSounds.left_out:
		body.add_child(StudioKit.make_label(problem, &"ProblemLabel", true))
	body.add_child(_new_rows)
	body.add_child(_kept_rows)
	_add.theme_type_variation = &"PrimaryButton"
	foot.add_child(_add)
	_player.bus = AudioService.MUSIC_BUS
	_player.finished.connect(func() -> void:
		_heard = ""
		_list())
	add_child(_player)
	take(paths)


## Files to be named; others than sounds are left alone.
func take(paths: PackedStringArray) -> void:
	for path: String in paths:
		if not OwnSounds.is_sound_file(path) or _pending.any(func(other: Pending) -> bool: return other.path == path):
			continue
		var file := Pending.new()
		file.path = path
		_pending.append(file)
		_suggest(file)
	_list()


## Takes in every file that can be; the others stay, with the reason.
func add_all() -> void:
	_hush()
	var left: Array[Pending] = []
	for file: Pending in _pending:
		file.problem = OwnSounds.keep(file.kind, file.name, file.path)
		if file.problem != "":
			left.append(file)
	var is_changed := left.size() < _pending.size()
	_pending = left
	_list()
	if is_changed:
		changed.emit()


func _suggest(file: Pending) -> void:
	var taken: Array[String] = []
	for other: Pending in _pending:
		if other != file and other.kind == file.kind:
			taken.append(ScreenplayVocabulary.fold(other.name))
	file.name = OwnSounds.suggest_name(file.kind, file.path, taken)


func _list() -> void:
	StudioKit.empty(_new_rows)
	for file: Pending in _pending:
		_new_rows.add_child(_make_pending(file))
	_add.visible = not _pending.is_empty()
	StudioKit.empty(_kept_rows)
	var entries := OwnSounds.list_entries()
	if not entries.is_empty():
		_kept_rows.add_child(StudioKit.make_label("STUDIO_SOUNDS_OWN"))
	for entry: OwnSounds.Entry in entries:
		var label := StudioKit.make_label("%s (%s)" % [LibraryShelves.capitalize(entry.name), tr(KIND_NAMES[entry.kind])], &"Label", true)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.size_flags_vertical = Control.SIZE_FILL
		_kept_rows.add_child(StudioKit.make_row([_make_listen(entry.path, entry.kind), label, StudioKit.make_icon_button(&"remove", "STUDIO_PACKS_REMOVE", _remove.bind(entry))]))


func _make_pending(file: Pending) -> Control:
	var field := LineEdit.new()
	field.theme_type_variation = &"SheetField"
	field.text = file.name
	field.max_length = OwnSounds.MAX_NAME_LENGTH
	field.custom_minimum_size = Vector2(NAME_WIDTH, StudioKit.ROW_HEIGHT)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.tooltip_text = "STUDIO_SOUNDS_NAME"
	field.text_changed.connect(func(text: String) -> void: file.name = OwnSounds.clean_name(text))
	var chips := StudioKit.make_flow()
	for kind: StringName in KIND_NAMES:
		chips.add_child(StudioKit.make_chip(tr(KIND_NAMES[kind]), file.kind == kind, _set_kind.bind(file, kind)))
	var rows := StudioKit.make_rows()
	rows.add_child(StudioKit.make_row([_make_listen(file.path, file.kind), field, StudioKit.make_icon_button(&"close", "STUDIO_SOUNDS_LEAVE", _leave_out.bind(file))]))
	rows.add_child(chips)
	if file.problem != "":
		rows.add_child(StudioKit.make_label(file.problem, &"ProblemLabel", true))
	return rows


func _make_listen(path: String, kind: StringName) -> Control:
	var is_heard := _heard == path
	return StudioKit.make_icon_button(&"pause" if is_heard else &"play", "STUDIO_SOUNDS_STOP" if is_heard else "STUDIO_SOUNDS_LISTEN", _listen.bind(path, kind))


func _listen(path: String, kind: StringName) -> void:
	var is_same := _heard == path
	_hush()
	if not is_same:
		var stream := OwnSounds.read(path, false)
		if stream != null and AudioService.instance != null and not AudioService.instance.is_silent:
			_heard = path
			_player.stream = stream
			_player.volume_db = OwnSounds.make_sound(kind, stream).volume_db
			_player.play()
	_list()


func _hush() -> void:
	_heard = ""
	_player.stop()
	_player.stream = null


func _set_kind(file: Pending, kind: StringName) -> void:
	# A name the user gave stays.
	var was_suggested := file.name == OwnSounds.suggest_name(file.kind, file.path)
	file.kind = kind
	file.problem = ""
	if was_suggested:
		_suggest(file)
	_list()


func _leave_out(file: Pending) -> void:
	_hush()
	_pending.erase(file)
	_list()


func _remove(entry: OwnSounds.Entry) -> void:
	_hush()
	if OwnSounds.remove(entry.id):
		changed.emit()
	_list()
