class_name CharacterSamples
extends Resource
## The characters the studio can show without a film: the known ones, one
## "Nhân vật" line each (Data/Screenplay/samples.tres), and one of every
## body, weapon, people and animal of the vocabulary that none of them
## shows, so that whatever the engine learns turns up by itself.
## [codeblock]
## for group: CharacterSamples.Group in CharacterSamples.load_default().get_groups():
##     print(group.title, group.actors.size())
## [/codeblock]

const PATH: String = "res://Data/Screenplay/samples.tres"
const BODY_PREFIX: String = "body."
## Tables of the vocabulary with others than people, and what a group of
## each is called. A table the vocabulary has not got is passed over.
const OTHER_TABLES: Dictionary[StringName, String] = {
	&"races": "STUDIO_SAMPLES_RACES", &"beasts": "STUDIO_SAMPLES_BEASTS", &"mounts": "STUDIO_SAMPLES_MOUNTS",
}
## Those on four legs need wider pictures.
const WIDE_TABLES: Array[StringName] = [&"beasts", &"mounts"]
## Who is there anyway.
const PLAIN_IDS: Array[StringName] = [&"race.human"]


## Where a character lives, and so where a change of it is kept: nowhere,
## in the open film, or among the writer's own (CharacterShelf).
enum Home { SAMPLE, FILM, SHELF }


class Group:
	extends RefCounted
	## A translation key.
	var title: String
	var actors: Array[ScreenplayActor]
	var is_wide: bool
	var home: Home = Home.SAMPLE

	func _init(new_title: String, new_actors: Array[ScreenplayActor], is_new_wide: bool = false, new_home: Home = Home.SAMPLE) -> void:
		title = new_title
		actors = new_actors
		is_wide = is_new_wide
		home = new_home


@export var lines: PackedStringArray = []


static func load_default() -> CharacterSamples:
	return load(PATH) as CharacterSamples


## Every sample by kind; no group is empty.
func get_groups() -> Array[Group]:
	var words := ScreenplayVocabulary.load_default()
	var known: Array[ScreenplayActor] = []
	for line: String in lines:
		known.append(read(line))
	known.append_array(_find_missing(words, known))
	var groups: Array[Group] = [Group.new("STUDIO_SAMPLES", known)]
	for table: StringName in OTHER_TABLES:
		var phrases: Variant = words.get(table)
		if phrases == null:
			continue
		var actors: Array[ScreenplayActor] = []
		for phrase: String in ScreenplayVocabulary.first_phrases(phrases):
			if not PLAIN_IDS.has(phrases[phrase]):
				actors.append(_make(phrase))
		if not actors.is_empty():
			groups.append(Group.new(OTHER_TABLES[table], actors, WIDE_TABLES.has(table)))
	return groups


## The character of one "Nhân vật" line; null when it is none.
static func read(line: String) -> ScreenplayActor:
	var cast := ScreenplayParser.parse(line).cast
	return cast.values()[0] if not cast.is_empty() else null


# Bodies and weapons none of the known characters has.
static func _find_missing(words: ScreenplayVocabulary, known: Array[ScreenplayActor]) -> Array[ScreenplayActor]:
	var missing: Array[ScreenplayActor] = []
	var phrases := ScreenplayVocabulary.first_phrases(words.builds).filter(func(phrase: String) -> bool: return words.builds[phrase].begins_with(BODY_PREFIX))
	phrases.append_array(ScreenplayVocabulary.first_phrases(words.weapons))
	for phrase: String in phrases:
		var actor := _make(phrase)
		var is_shown := func(other: ScreenplayActor) -> bool:
			return other.body_id == actor.body_id and (actor.body_id != &"" or other.class_id == actor.class_id)
		if not known.any(is_shown) and not missing.any(is_shown):
			missing.append(actor)
	return missing


# Someone with one trait, called by it.
static func _make(phrase: String) -> ScreenplayActor:
	return read("Nhân vật %s: %s" % [phrase.left(1).to_upper() + phrase.substr(1), phrase])
