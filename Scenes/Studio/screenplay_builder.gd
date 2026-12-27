class_name ScreenplayBuilder
extends StudioSheet
## Writes a screenplay without knowing its grammar: the film, its cast and
## its scenes in order, each scene's steps in order, all by choosing. The
## text stays the truth (ScreenplayDraft) and can be written by hand too.
## [codeblock]
## var builder := ScreenplayBuilder.new(source)
## builder.changed.connect(save)
## builder.scene_requested.connect(play_from_line)
## [/codeblock]

## After every change, to be saved.
signal changed(text: String)
## The writer wants to see the scene this line (from 1) is the heading of.
signal scene_requested(line_number: int)

const STEP_KINDS: Array[StringName] = [
	ScreenplayCue.SAY, ScreenplayCue.ACT, ScreenplayCue.NARRATE, ScreenplayCue.SOUND, ScreenplayCue.MUSIC, ScreenplayCue.CAMERA, ScreenplayCue.EFFECT,
	ScreenplayCue.CARD, ScreenplayCue.WAIT,
]
const SMALL_WIDTH: float = 150.0

var draft: ScreenplayDraft
## The scene whose steps are shown; one at a time keeps the page short.
var open_scene: int = 0

var _undo_button: PressButton


func _init(source: String) -> void:
	super()
	draft = ScreenplayDraft.new(source)
	_undo_button = StudioKit.make_icon_text_button(&"undo", "STUDIO_UNDO", _undo, 190.0)
	var done := StudioKit.make_icon_text_button(&"check", "STUDIO_DONE", close)
	done.theme_type_variation = &"PrimaryButton"
	head.add_child(StudioKit.make_row([done, _undo_button, StudioKit.make_icon_text_button(&"text", "STUDIO_AS_TEXT", _edit_text, 190.0)]))


func _ready() -> void:
	draft.changed.connect(_on_changed)
	_refresh()


func _on_changed() -> void:
	_refresh()
	changed.emit(draft.get_text())


func _undo() -> void:
	draft.undo()


func _refresh() -> void:
	StudioKit.empty(body)
	_undo_button.disabled = not draft.can_undo()
	open_scene = mini(open_scene, draft.scenes.size() - 1)
	var ratio := ScreenplayVocabulary.load_default().ratios.find_key(draft.play.ratio_id) as String
	body.add_child(StudioKit.make_field_button(tr("STUDIO_FILM_FORMAT") % [draft.play.title if draft.play.title != "" else tr("STUDIO_NO_TITLE"), ratio], _open_film))
	body.add_child(StudioKit.make_label("STUDIO_CAST"))
	_add_cast()
	body.add_child(StudioKit.make_label("STUDIO_SCENES"))
	for index: int in draft.scenes.size():
		_add_scene(index)
	body.add_child(StudioKit.make_icon_text_button(&"add", "STUDIO_ADD_SCENE", _add_new_scene))


# --- The film and its cast ---

func _open_film() -> void:
	add_child(FilmForm.new(draft))


func _add_cast() -> void:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override(&"h_separation", StudioKit.GAP)
	flow.add_theme_constant_override(&"v_separation", StudioKit.GAP)
	body.add_child(flow)
	for actor_name: String in draft.play.cast:
		var button := StudioKit.make_chip(actor_name, false, _edit_actor.bind(actor_name), 120.0)
		var problem := _get_problem(draft.play.cast[actor_name].line_number - 1)
		flow.add_child(button)
		if problem != "":
			button.add_theme_color_override(&"font_color", StudioTheme.LAMP)
			body.add_child(_make_problem(problem))
	var add := StudioKit.make_icon_text_button(&"add", "STUDIO_ADD_CHARACTER", _add_new_actor, 150.0)
	add.theme_type_variation = &"QuietButton"
	flow.add_child(add)


func _add_new_actor() -> void:
	var actor := ScreenplayActor.new()
	actor.name = _make_new_name()
	var form := ActorForm.new(actor, "", draft.play.cast.keys())
	form.done.connect(func(line: String) -> void: draft.add_actor(line))
	add_child(form)


func _make_new_name() -> String:
	var number := draft.play.cast.size() + 1
	while draft.play.cast.has("Nhân vật %d" % number):
		number += 1
	return "Nhân vật %d" % number


func _edit_actor(actor_name: String) -> void:
	var others: Array[String] = draft.play.cast.keys()
	others.erase(actor_name)
	var actor := draft.play.cast[actor_name]
	var form := ActorForm.new(actor, draft.lines[actor.line_number - 1], others)
	form.done.connect(func(_line: String) -> void: draft.set_actor(form.actor, actor_name))
	form.closed.connect(_forget_form)
	var uses := draft.find_lines_with(actor_name).size()
	if uses > 0:
		form.foot.add_child(StudioKit.make_label(tr("STUDIO_USED_FORMAT") % uses, &"DimLabel", true))
	else:
		form.foot.add_child(StudioKit.make_icon_text_button(&"remove", "STUDIO_REMOVE_CHARACTER", func() -> void:
			draft.remove_line(actor.line_number - 1)
			form.close()))
	add_child(form)


# What a form did to a cue or character and did not hand over is dropped.
func _forget_form() -> void:
	draft.read_again()
	_refresh()


# --- Scenes ---

func _add_scene(index: int) -> void:
	var scene := draft.scenes[index]
	var is_open := index == open_scene
	var summary := draft.lines[scene.heading].strip_edges().get_slice(":", 1).strip_edges() if scene.heading >= 0 else tr("STUDIO_BEFORE_SCENES")
	var scene_name := scene.cue.text if scene.cue != null else ""
	var title := "%d. %s" % [index + 1, "%s\n%s" % [scene_name, summary] if scene_name != "" else summary]
	var heading := StudioKit.make_button(title, _toggle_scene.bind(index), 0.0, true)
	heading.alignment = HORIZONTAL_ALIGNMENT_LEFT
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if is_open:
		heading.theme_type_variation = &"PrimaryButton"
	elif _count_problems(scene) > 0:
		heading.add_theme_color_override(&"font_color", StudioTheme.LAMP)
	body.add_child(StudioKit.make_row([
		heading, StudioKit.make_arrow(-1, draft.can_move_scene(index, -1), _move_scene.bind(index, -1)),
		StudioKit.make_arrow(1, draft.can_move_scene(index, 1), _move_scene.bind(index, 1)),
	]))
	if is_open:
		_add_open_scene(scene, index)


func _add_open_scene(scene: ScreenplayDraft.Scene, index: int) -> void:
	if scene.heading >= 0:
		if _get_problem(scene.heading) != "":
			body.add_child(_make_problem(_get_problem(scene.heading)))
		var watch := StudioKit.make_icon_text_button(&"play", "STUDIO_WATCH_SCENE", _watch.bind(scene.heading + 1))
		watch.disabled = not draft.play.is_valid()
		body.add_child(StudioKit.make_row([StudioKit.make_icon_text_button(&"place", "STUDIO_EDIT_PLACE", _edit_line.bind(scene, scene.heading)), watch]))
	for line: int in scene.steps:
		_add_step(scene, line)
	body.add_child(StudioKit.make_icon_text_button(&"add", "STUDIO_ADD_STEP", _pick_step.bind(scene, -1)))
	if scene.heading >= 0:
		body.add_child(StudioKit.make_row([
			StudioKit.make_icon_text_button(&"copy", "STUDIO_COPY_SCENE", draft.copy_scene.bind(index)), StudioKit.make_icon_text_button(&"remove", "STUDIO_REMOVE_SCENE", draft.remove_scene.bind(index)),
		]))


func _toggle_scene(index: int) -> void:
	open_scene = -1 if open_scene == index else index
	_refresh()


func _move_scene(index: int, by: int) -> void:
	if open_scene == index:
		open_scene += by
	elif open_scene == index + by:
		open_scene -= by
	draft.move_scene(index, by)


func _add_new_scene() -> void:
	var form := StepForm.new(StepForm.make_cue(ScreenplayCue.SCENE, ""), "", draft.play.cast, "")
	form.done.connect(func(line: String) -> void:
		open_scene = draft.scenes.size()
		draft.add_scene(line))
	add_child(form)


func _watch(line_number: int) -> void:
	scene_requested.emit(line_number)
	close()


# --- Steps ---

func _add_step(scene: ScreenplayDraft.Scene, line: int) -> void:
	var cue := draft.get_cue(line)
	var text := draft.lines[line].strip_edges()
	var color := StudioKit.KIND_COLORS[cue.kind] if cue != null else StudioTheme.TALLY
	body.add_child(StudioKit.make_row([
		StudioKit.make_step_button(text, color, _edit_line.bind(scene, line)),
		StudioKit.make_arrow(-1, draft.can_move_step(scene, line, -1), _move_step.bind(scene, line, -1)),
		StudioKit.make_arrow(1, draft.can_move_step(scene, line, 1), _move_step.bind(scene, line, 1)),
	]))
	if _get_problem(line) != "":
		body.add_child(_make_problem(_get_problem(line)))


func _move_step(scene: ScreenplayDraft.Scene, line: int, by: int) -> void:
	draft.move_step(scene, line, by)


# A line that was not understood is mended by hand, any other in a form.
func _edit_line(scene: ScreenplayDraft.Scene, line: int) -> void:
	var cue := draft.get_cue(line)
	if cue == null:
		var editor := ScreenplayEditor.new()
		editor.text = draft.lines[line]
		editor.heading = _get_problem(line)
		editor.closed.connect(func(text: String) -> void:
			if text.strip_edges() == "":
				draft.remove_line(line)
			else:
				draft.set_line(line, ScreenplayWriter.clean_text(text)))
		add_child(editor)
		return
	var form := StepForm.new(cue, draft.lines[line], draft.play.cast, _get_heading(scene))
	form.done.connect(func(text: String) -> void: draft.set_line(line, text))
	form.closed.connect(_forget_form)
	if line != scene.heading:
		form.foot.add_child(StudioKit.make_row([
			StudioKit.make_icon_text_button(&"add", "STUDIO_ADD_BELOW", _leave_for.bind(form, _pick_step.bind(scene, line))),
			StudioKit.make_icon_text_button(&"copy", "STUDIO_COPY", _leave_for.bind(form, func() -> void: draft.add_line(scene, draft.lines[line], line))),
			StudioKit.make_icon_text_button(&"remove", "STUDIO_REMOVE", _leave_for.bind(form, draft.remove_line.bind(line)), SMALL_WIDTH),
		]))
	add_child(form)


func _leave_for(form: StudioForm, action: Callable) -> void:
	form.close()
	action.call()


# Asks what kind of step, then its form. `after` is the line above it, -1
# for the scene's end.
func _pick_step(scene: ScreenplayDraft.Scene, after: int) -> void:
	var choices: Dictionary[String, Variant] = {}
	for kind: StringName in STEP_KINDS:
		if draft.play.cast.size() > 0 or not kind in [ScreenplayCue.SAY, ScreenplayCue.ACT]:
			choices[tr(StepForm.TITLES[kind])] = kind
	var sheet := ChoiceSheet.new("STUDIO_ADD_STEP", [ChoiceSheet.Group.new("", choices)], null)
	if draft.play.cast.is_empty():
		sheet.foot.add_child(StudioKit.make_label("STUDIO_NEEDS_CAST"))
	sheet.chosen.connect(func(kind: StringName) -> void:
		var form := StepForm.new(StepForm.make_cue(kind, _guess_actor(scene, after, kind)), "", draft.play.cast, _get_heading(scene))
		form.done.connect(func(text: String) -> void: draft.add_line(scene, text, after))
		add_child(form))
	add_child(sheet)


# People answer one another: a new line is most likely someone else's.
func _guess_actor(scene: ScreenplayDraft.Scene, after: int, kind: StringName) -> String:
	var names: Array[String] = draft.play.cast.keys()
	if names.is_empty():
		return ""
	var present: Array[String] = []
	for line: int in scene.steps:
		var cue := draft.get_cue(line)
		if cue != null and cue.actor != "" and (after < 0 or line <= after):
			present.erase(cue.actor)
			present.append(cue.actor)
	if present.is_empty():
		return names[0]
	return present[-2] if kind == ScreenplayCue.SAY and present.size() > 1 else present[-1]


func _get_heading(scene: ScreenplayDraft.Scene) -> String:
	return ScreenplayWriter.write_cue(scene.cue) if scene.cue != null else ""


# --- Mistakes, and the whole as text ---

func _get_problem(line: int) -> String:
	return draft.problems.get(line, "")


func _count_problems(scene: ScreenplayDraft.Scene) -> int:
	var count := 1 if draft.problems.has(scene.heading) else 0
	for line: int in scene.steps:
		count += 1 if draft.problems.has(line) else 0
	return count


func _make_problem(problem: String) -> Label:
	return StudioKit.make_label(problem, &"ProblemLabel", true)


func _edit_text() -> void:
	var editor := ScreenplayEditor.new()
	editor.text = draft.get_text()
	editor.closed.connect(draft.replace_text)
	add_child(editor)
