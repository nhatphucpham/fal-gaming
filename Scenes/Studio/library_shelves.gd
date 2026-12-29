class_name LibraryShelves
extends RefCounted
## What the library beside the picture offers, by tab: scenes, characters,
## places, props, effects, words and sounds, taken from the vocabulary and the
## samples, so that whatever the engine learns turns up by itself.

const SCENES: StringName = &"scenes"
const PEOPLE: StringName = &"people"
const PLACES: StringName = &"places"
const PROPS: StringName = &"props"
const EFFECTS: StringName = &"effects"
const WORDS: StringName = &"words"
const SOUNDS: StringName = &"sounds"
## The script itself (ScriptPanel).
const SCRIPT: StringName = &"script"

## Tab: [icon, title].
const TABS: Dictionary[StringName, Array] = {
	SCENES: [&"template", "STUDIO_TAB_SCENES"], PEOPLE: [&"person", "STUDIO_CAST"], PLACES: [&"place", "STUDIO_TAB_PLACES"],
	PROPS: [&"prop", "STUDIO_TAB_PROPS"], EFFECTS: [&"effect", "STUDIO_STEP_EFFECT"], WORDS: [&"text", "STUDIO_TAB_WORDS"], SOUNDS: [&"sound", "STUDIO_STEP_SOUND"], SCRIPT: [&"script", "STUDIO_EDIT"],
}
## Those worth a search box.
const SEARCHED: Array[StringName] = [PEOPLE, PLACES, PROPS, EFFECTS, SOUNDS]
const SCENES_DIR: String = "res://Screenplays/Scenes"
const WIDE: float = 16.0 / 9.0
const WHITE_PLACE: String = "Cảnh: phông trắng"
## Who shows the effects and the shots.
const MODEL: String = "Liễu Mi"
const MODEL_SCRIPT: String = "Khung: ngang\nNhân vật Liễu Mi: nữ, kiếm, tóc dài đen, áo đỏ\nNhân vật Văn An: nam, thư sinh, khăn nho\nCảnh: đèo núi, đêm\nLiễu Mi đứng sẵn chỗ -20\n+ Văn An đứng sẵn chỗ 45\nChờ: 0.8\n%s\nChờ: 2"
const FACE_SCRIPT: String = "Khung: ngang\nNhân vật Văn An: nam, áo xanh\nCảnh: rừng trúc\nVăn An đứng sẵn giữa\nVăn An quay ra trước\nMáy quay: cận mặt Văn An\nChờ: 1\nHiệu ứng: %s ở Văn An\nChờ: 2"
## Where a disaster is shown, by its effect; the others in OPEN_PLACE.
const DISASTER_PLACES: Dictionary[StringName, String] = {&"fx.forest_fire": FOREST}
const FOREST: String = "Cảnh: rừng già, ngày"
## A fire is small at first: its still is of a later moment.
const SLOW_DISASTERS: Array[StringName] = [&"fx.house_fire", &"fx.forest_fire"]
const SLOW_LOOK: String = "\nChờ: 7\nMáy quay: toàn cảnh"
const OPEN_PLACE: String = "Cảnh: làng quê, ngày"
## Those who walk about behind the characters, as a step says it.
const CROWDS: Array[String] = [
	"Đám đông: 14 dân làng đi lại", "Đám đông: 14 lính đi lại", "Đám đông: 10 trẻ con đi lại", "Đám đông: 14 người hiện đại đi lại",
	"Đàn thú: 12 con thú rừng đi lại", "Đàn thú: 8 con nai gặm cỏ", "Đàn thú: 8 con ngựa gặm cỏ", "Đàn thú: 6 con cò bay qua",
]
## Around a prop on its still.
const PROP_LOOK: String = "Khung: ngang\nCảnh: phông trắng\nĐạo cụ: %s\nMáy quay: cận đạo cụ %s, cắt thẳng\nChờ: 2"
## Those of CROWDS shown in the forest.
const FOREST_CROWDS: Array[int] = [4, 5]
## Shots of one person.
const CLOSE_SHOTS: Array[StringName] = [&"shot.medium", &"shot.close", &"shot.push", &"shot.pan"]


class Shelf:
	extends RefCounted
	## A translation key, or "" for none.
	var title: String
	var items: Array[LibraryItem] = []
	## The width of each still by its height.
	var shape: float

	func _init(new_title: String, new_shape: float = 1.0) -> void:
		title = new_title
		shape = new_shape


## The shelves of a tab for the open film, null for none.
static func list(tab: StringName, film: Screenplay) -> Array[Shelf]:
	match tab:
		SCENES:
			return [_list_scenes()]
		PEOPLE:
			return _list_people(film)
		PLACES:
			return [_list_places()]
		PROPS:
			return _list_props()
		EFFECTS:
			return _list_effects()
		WORDS:
			return [_list_words()]
		SOUNDS:
			return _list_sounds()
	return []


## The still of a character standing.
static func picture_actor(actor: ScreenplayActor) -> StillPainter.Order:
	return StillPainter.Order.new("Khung: vuông\n%s\n%s\n%s đứng sẵn giữa\nChờ: 2" % [ScreenplayWriter.write_actor(actor), WHITE_PLACE, actor.name], StillPainter.Moment.SCENE)


static func capitalize(phrase: String) -> String:
	return phrase.left(1).to_upper() + phrase.substr(1)


static func _list_scenes() -> Shelf:
	var shelf := Shelf.new("", WIDE)
	for file_name: String in DirAccess.get_files_at(SCENES_DIR):
		if file_name.get_extension() != ScreenplayShelf.EXTENSION:
			continue
		var script := FileAccess.get_file_as_string(SCENES_DIR.path_join(file_name))
		shelf.items.append(LibraryItem.make_pictured(LibraryItem.Kind.SCENE, ScreenplayParser.parse(script).title, script, StillPainter.Order.new("Khung: ngang\n" + script, StillPainter.Moment.POSTER)))
	return shelf


static func _list_people(film: Screenplay) -> Array[Shelf]:
	var shelves: Array[Shelf] = []
	var groups := CharacterSamples.load_default().get_groups()
	groups.push_front(CharacterSamples.Group.new("STUDIO_OWN_CHARACTERS", CharacterShelf.list_actors()))
	if film != null:
		var cast: Array[ScreenplayActor] = []
		cast.assign(film.cast.values())
		groups.push_front(CharacterSamples.Group.new("STUDIO_IN_THIS_FILM", cast))
	for group: CharacterSamples.Group in groups:
		if group.actors.is_empty():
			continue
		var shelf := Shelf.new(group.title)
		for actor: ScreenplayActor in group.actors:
			shelf.items.append(LibraryItem.make_pictured(LibraryItem.Kind.ACTOR, actor.name, ScreenplayWriter.write_actor(actor), picture_actor(actor)))
		shelves.append(shelf)
	return shelves


static func _list_places() -> Shelf:
	var shelf := Shelf.new("", WIDE)
	for phrase: String in ScreenplayVocabulary.first_phrases(ScreenplayVocabulary.load_default().places):
		shelf.items.append(LibraryItem.make_pictured(LibraryItem.Kind.PLACE, capitalize(phrase), phrase, StillPainter.Order.new("Khung: ngang\nCảnh: %s\nChờ: 2" % phrase, StillPainter.Moment.SCENE)))
	return shelf


static func _list_effects() -> Array[Shelf]:
	var words := ScreenplayVocabulary.load_default()
	var shots := Shelf.new("STUDIO_STEP_CAMERA", WIDE)
	for phrase: String in ScreenplayVocabulary.first_phrases(words.shots):
		# Every prop has its own picture on its own tab.
		if words.shots[phrase] == StageShots.PROP_SHOT:
			continue
		shots.items.append(_picture_step(phrase, "Máy quay: %s%s" % [phrase, " %s" if CLOSE_SHOTS.has(words.shots[phrase]) else ""]))
	var shelves: Array[Shelf] = [shots]
	for group: ChoiceSheet.Group in StudioChoices.get_effects(words):
		var shelf := Shelf.new(group.title, WIDE)
		for phrase: String in group.choices:
			if group.title == "STUDIO_EFFECTS_DISASTER":
				shelf.items.append(_picture_disaster(phrase, group.choices[phrase]))
			elif group.title == "STUDIO_EFFECTS_MARKS":
				shelf.items.append(_picture_mark(phrase))
			else:
				shelf.items.append(_picture_step(phrase, "Hiệu ứng: %s%s" % [phrase, " ở %s" if group.title != "STUDIO_EFFECTS_FRAME" else ""]))
		shelves.append(shelf)
	shelves.append(_list_crowds())
	return shelves


## Those the user brought come first, then what can be held, then what stands
## in a place.
static func _list_props() -> Array[Shelf]:
	var own := Shelf.new("STUDIO_PROPS_OWN", WIDE)
	var carried := Shelf.new("STUDIO_PROPS_CARRIED", WIDE)
	var placed := Shelf.new("STUDIO_PROPS_PLACED", WIDE)
	var words := ScreenplayVocabulary.load_default()
	for phrase: String in ScreenplayVocabulary.first_phrases(words.props):
		var row := PropCatalog.get_row(words.props[phrase])
		var shelf := own if row.pack != null else carried if row.hold_id != &"" else placed
		shelf.items.append(LibraryItem.make_pictured(LibraryItem.Kind.STEP, capitalize(phrase), "Đạo cụ: %s" % phrase, StillPainter.Order.new(PROP_LOOK % [phrase, phrase], StillPainter.Moment.STEP)))
	return [own, carried, placed]


static func _list_crowds() -> Shelf:
	var shelf := Shelf.new("STUDIO_STEP_CROWD", WIDE)
	for i in CROWDS.size():
		var place := FOREST if FOREST_CROWDS.has(i) else OPEN_PLACE
		var order := StillPainter.Order.new("Khung: ngang\n%s\n%s\nChờ: 2" % [place, CROWDS[i]], StillPainter.Moment.SCENE)
		shelf.items.append(LibraryItem.make_pictured(LibraryItem.Kind.STEP, capitalize(CROWDS[i].get_slice(": ", 1)), CROWDS[i], order))
	return shelf


# It takes the whole place, so nobody is asked for.
static func _picture_disaster(phrase: String, id: StringName) -> LibraryItem:
	var line := "Hiệu ứng: %s" % phrase
	var place: String = DISASTER_PLACES.get(id, OPEN_PLACE)
	var shown := line + SLOW_LOOK if SLOW_DISASTERS.has(id) else line
	return LibraryItem.make_pictured(LibraryItem.Kind.STEP, capitalize(phrase), line, StillPainter.Order.new("Khung: ngang\n%s\n%s\nChờ: 2" % [place, shown], StillPainter.Moment.STEP))


# On a face alone: on somebody standing far off it would be a dot.
static func _picture_mark(phrase: String) -> LibraryItem:
	return LibraryItem.make_pictured(LibraryItem.Kind.STEP, capitalize(phrase), "Hiệu ứng: %s ở %%s" % phrase, StillPainter.Order.new(FACE_SCRIPT % phrase, StillPainter.Moment.STEP))


static func _picture_step(phrase: String, line: String) -> LibraryItem:
	var shown := line % MODEL if line.contains("%s") else line
	return LibraryItem.make_pictured(LibraryItem.Kind.STEP, capitalize(phrase), line, StillPainter.Order.new(MODEL_SCRIPT % shown, StillPainter.Moment.STEP))


static func _list_words() -> Shelf:
	var shelf := Shelf.new("")
	for step: Array in [
		[&"talk", ScreenplayCue.SAY, "%s: " + _say("STUDIO_NEW_LINE")], [&"script", ScreenplayCue.NARRATE, "Lời dẫn: " + _say("STUDIO_NEW_NARRATION")],
		[&"text", ScreenplayCue.CARD, "Chữ: " + _say("STUDIO_NEW_CARD")], [&"clock", ScreenplayCue.WAIT, "Chờ: 1"],
	]:
		shelf.items.append(LibraryItem.make_step(_say(StepForm.TITLES[step[1]]), step[2], step[0], StudioKit.KIND_COLORS[step[1]]))
	return shelf


## Those the user brought come first.
static func _list_sounds() -> Array[Shelf]:
	var words := ScreenplayVocabulary.load_default()
	var own := Shelf.new("STUDIO_SOUNDS_OWN")
	var shelves: Array[Shelf] = [own]
	for row: Array in [["STUDIO_STEP_MUSIC", words.musics, "Nhạc", &"music"], ["STUDIO_STEP_AMBIENCE", words.ambiences, "Âm thanh nền", &"ambience"], ["STUDIO_STEP_SOUND", words.sounds, "Âm thanh", &"sound"]]:
		var shelf := Shelf.new(row[0])
		for phrase: String in ScreenplayVocabulary.first_phrases(row[1]):
			(own if OwnSounds.has(row[1][phrase]) else shelf).items.append(LibraryItem.make_step(capitalize(phrase), "%s: %s" % [row[2], phrase], row[3], StudioTheme.SOUND))
		shelves.append(shelf)
	return shelves


static func _say(key: String) -> String:
	return TranslationServer.translate(key)
