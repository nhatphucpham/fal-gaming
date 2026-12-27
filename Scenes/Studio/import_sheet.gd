class_name ImportSheet
extends StudioSheet
## Takes in a script written elsewhere, as JSON or as text, pasted or from
## a file, and says what it did not understand. One with mistakes can still
## be opened, to be mended in the studio.
## [codeblock]
## var sheet := ImportSheet.new()
## sheet.chosen.connect(add_script)
## add_child(sheet)
## [/codeblock]

signal chosen(text: String)

const MAX_PROBLEMS: int = 20

var _result := StudioKit.make_rows()
var _pasted: String = ""


func _init() -> void:
	super("STUDIO_IMPORT")
	body.add_child(StudioKit.make_label("STUDIO_IMPORT_ABOUT"))
	body.add_child(StudioKit.make_row([
		StudioKit.make_icon_text_button(&"text", "STUDIO_IMPORT_PASTE", _paste), StudioKit.make_icon_text_button(&"import", "STUDIO_IMPORT_FILE", func() -> void: TextFiles.open(self, take)),
	]))
	body.add_child(_result)


## Reads what was brought and shows what came of it.
func take(source: String) -> void:
	StudioKit.empty(_result)
	_pasted = source
	if source.strip_edges() == "":
		return
	var text := source
	var play: Screenplay
	var problems: Array[String] = []
	if ScreenplayJsonReader.is_json(source):
		var reading := ScreenplayJsonReader.read(source)
		text = reading.text
		play = reading.screenplay
		problems = reading.problems
	else:
		play = ScreenplayParser.parse(source)
		problems = play.problems
	if play != null:
		_result.add_child(StudioKit.make_label(tr("STUDIO_IMPORT_FOUND_FORMAT") % [play.title if play.title != "" else tr("STUDIO_NO_TITLE"), play.cast.size(), _count_scenes(play)], &"Label", true))
	if not problems.is_empty():
		_show_problems(problems)
	# A text without a single line understood is not a script at all.
	if play != null and (not play.cues.is_empty() or not play.cast.is_empty()):
		var open := StudioKit.make_button("STUDIO_IMPORT_OPEN" if problems.is_empty() else "STUDIO_IMPORT_OPEN_ANYWAY", _choose.bind(text))
		open.theme_type_variation = &"PrimaryButton"
		_result.add_child(open)


func _show_problems(problems: Array[String]) -> void:
	for problem: String in problems.slice(0, MAX_PROBLEMS):
		var label := StudioKit.make_label(problem, &"DimLabel", true)
		label.add_theme_color_override(&"font_color", StudioTheme.LAMP)
		_result.add_child(label)
	if problems.size() > MAX_PROBLEMS:
		_result.add_child(StudioKit.make_label(tr("STUDIO_MORE_FORMAT") % (problems.size() - MAX_PROBLEMS), &"DimLabel", true))
	# To be sent back to whoever, or whatever, wrote it. On a page of its
	# own, whose copy button a phone's browser obeys.
	_result.add_child(StudioKit.make_icon_text_button(&"copy", "STUDIO_IMPORT_COPY_PROBLEMS", _write_page.bind("\n".join(problems), "", func(_text: String) -> void: pass)))


func _paste() -> void:
	_write_page(_pasted, tr("STUDIO_IMPORT_PASTE_HERE"), take)


func _write_page(text: String, heading: String, done: Callable) -> void:
	var editor := ScreenplayEditor.new()
	editor.text = text
	editor.heading = heading
	editor.closed.connect(done)
	add_child(editor)


func _choose(text: String) -> void:
	chosen.emit(text)
	close()


static func _count_scenes(play: Screenplay) -> int:
	return play.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SCENE).size()
