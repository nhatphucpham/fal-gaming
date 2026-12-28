class_name CharacterPicker
extends StudioSheet
## Pick a character by its looks: the film's own cast first, then the
## writer's own characters and the samples; or begin a new one. The figures
## come a few at a time, so the page opens at once, and only those in sight
## or nearly are kept.
## [codeblock]
## var picker := CharacterPicker.new(cast, present)
## picker.picked.connect(show_actor)
## [/codeblock]

signal picked(actor: ScreenplayActor, home: CharacterSamples.Home)
signal new_requested()

## Of each frame, for making figures.
const BUILD_MSEC: int = 6

## Figures this far above and below what is seen are there already, those
## twice as far are let go.
const NEAR: float = 220.0

var _cards: Array[CharacterCard] = []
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
			var card := CharacterCard.new(actor, _is_present(actor), _pick.bind(actor, group.home), group.is_wide)
			flow.add_child(card)
			_cards.append(card)


func _ready() -> void:
	_scroll.get_v_scroll_bar().value_changed.connect(func(_value: float) -> void: set_process(true))
	body.resized.connect(set_process.bind(true))
	_scroll.resized.connect(set_process.bind(true))


func _process(_delta: float) -> void:
	var start := Time.get_ticks_msec()
	var seen := _scroll.get_global_rect()
	for card: CharacterCard in _cards:
		var place := card.get_global_rect()
		if card.has_figure():
			if not seen.grow(NEAR * 2.0).intersects(place):
				card.show_figure(false)
		elif seen.grow(NEAR).intersects(place):
			if Time.get_ticks_msec() - start >= BUILD_MSEC:
				return
			card.show_figure(true)
	set_process(false)


func _is_present(actor: ScreenplayActor) -> bool:
	return actor.name == _present.name and actor.get_look_key() == _present.get_look_key()


func _pick(actor: ScreenplayActor, home: CharacterSamples.Home) -> void:
	picked.emit(actor, home)
	close()
