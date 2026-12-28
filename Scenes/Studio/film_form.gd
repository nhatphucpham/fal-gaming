class_name FilmForm
extends StudioSheet
## What is said once for the whole film: title, frame, subtitles
## and whether moods bring effects.
## Every change goes straight into the draft.

var draft: ScreenplayDraft


func _init(edited: ScreenplayDraft) -> void:
	super("STUDIO_FILM")
	draft = edited


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	StudioKit.empty(body)
	var words := ScreenplayVocabulary.load_default()
	body.add_child(StudioKit.make_label("STUDIO_TITLE"))
	body.add_child(StudioKit.make_field_button(draft.play.title if draft.play.title != "" else tr("STUDIO_TAP_TO_WRITE"), _write_title))
	body.add_child(StudioKit.make_label("STUDIO_RATIO"))
	var ratios: Array[Control] = []
	for phrase: String in StudioChoices.name_ids(words.ratios):
		ratios.append(_make_option(phrase, draft.play.ratio_id == words.ratios[phrase], &"command.ratio", "Khung: %s" % phrase))
	body.add_child(StudioKit.make_row(ratios))
	body.add_child(StudioKit.make_label("STUDIO_FILM_PACE"))
	var paces: Array[Control] = []
	for phrase: String in StudioChoices.name_ids(words.paces):
		paces.append(_make_option(phrase, draft.play.pace_id == words.paces[phrase], &"command.pace", "Nhịp: %s" % phrase))
	body.add_child(StudioKit.make_row(paces))
	body.add_child(StudioKit.make_switch("STUDIO_SUBTITLES", draft.play.has_subtitles, func(is_on: bool) -> void: _apply(&"command.subtitles", "Phụ đề: %s" % ("bật" if is_on else "tắt"))))
	body.add_child(StudioKit.make_switch("STUDIO_MOOD_EFFECTS", draft.play.has_mood_effects, func(is_on: bool) -> void: _apply(&"command.mood_effects", "Hiệu ứng cảm xúc: %s" % ("bật" if is_on else "tắt"))))


func _write_title() -> void:
	var editor := ScreenplayEditor.new()
	editor.text = draft.play.title
	editor.heading = tr("STUDIO_TITLE")
	editor.closed.connect(func(text: String) -> void: _apply(&"command.title", "Tên: %s" % ScreenplayWriter.clean_text(text)))
	add_child(editor)


func _make_option(phrase: String, is_chosen: bool, command_id: StringName, line: String) -> PressButton:
	return StudioKit.make_chip(phrase, is_chosen, _apply.bind(command_id, line), 0.0)


func _apply(command_id: StringName, line: String) -> void:
	draft.set_setting(command_id, line)
	_refresh()
