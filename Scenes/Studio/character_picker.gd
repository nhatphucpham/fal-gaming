class_name CharacterPicker
extends StudioSheet
## Pick a character by its looks: the film's own cast first, then the
## writer's own characters and the samples; or begin a new one. The figures
## come a few at a time, so the page opens at once.
## [codeblock]
## var picker := CharacterPicker.new(cast, present)
## picker.picked.connect(show_actor)
## [/codeblock]

signal picked(actor: ScreenplayActor, home: CharacterSamples.Home)
signal new_requested()

## Of each frame, for making cards.
const BUILD_MSEC: int = 6

## [flow, actor, group] of the cards still to make.
var _waiting: Array[Array] = []
var _present: ScreenplayActor


func _init(cast: Array[ScreenplayActor], present: ScreenplayActor) -> void:
	super("STUDIO_PICK_CHARACTER")
	_present = present
	head.add_child(StudioKit.make_icon_text_button(&"add_person", "STUDIO_NEW_CHARACTER", func() -> void:
		close()
		new_requested.emit()))
	var groups := CharacterSamples.load_default().get_groups()
	var own := CharacterShelf.list_actors()
	if not own.is_empty():
		groups.push_front(CharacterSamples.Group.new("STUDIO_OWN_CHARACTERS", own, false, CharacterSamples.Home.SHELF))
	if not cast.is_empty():
		groups.push_front(CharacterSamples.Group.new("STUDIO_IN_THIS_FILM", cast, false, CharacterSamples.Home.FILM))
	for group: CharacterSamples.Group in groups:
		body.add_child(StudioKit.make_label(group.title))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override(&"h_separation", StudioKit.GAP)
		flow.add_theme_constant_override(&"v_separation", StudioKit.GAP)
		body.add_child(flow)
		for actor: ScreenplayActor in group.actors:
			_waiting.append([flow, actor, group])


func _process(_delta: float) -> void:
	var start := Time.get_ticks_msec()
	while not _waiting.is_empty() and Time.get_ticks_msec() - start < BUILD_MSEC:
		var next: Array = _waiting.pop_front()
		var actor: ScreenplayActor = next[1]
		var group: CharacterSamples.Group = next[2]
		(next[0] as Container).add_child(CharacterCard.new(actor, _is_present(actor), _pick.bind(actor, group.home), group.is_wide))
	if _waiting.is_empty():
		set_process(false)


func _is_present(actor: ScreenplayActor) -> bool:
	return actor.name == _present.name and actor.get_look_key() == _present.get_look_key()


func _pick(actor: ScreenplayActor, home: CharacterSamples.Home) -> void:
	picked.emit(actor, home)
	close()
