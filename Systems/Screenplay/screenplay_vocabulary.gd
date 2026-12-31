class_name ScreenplayVocabulary
extends Resource
## The Vietnamese words a screenplay may use and the ids they stand for
## (Data/Screenplay/vocabulary.tres): one table per kind of word, phrase to
## id. A new way to say something is a new entry there, not code. Words
## match without regard to case, and without diacritics when no phrase
## matches exactly, so "chem" is understood as "chém".
## See Docs/systems/screenplay.md.
## [codeblock]
## var words := ScreenplayVocabulary.load_default()
## words.find(words.places, "rừng trúc")            # &"place.bamboo"
## words.match_start(words.actions, "chém Ba Khắc") # {phrase, id, rest}
## [/codeblock]

const PATH: String = "res://Data/Screenplay/vocabulary.tres"
## Each plain letter with the Vietnamese letters that fold to it.
const FOLDS: Dictionary[String, String] = {
	"a": "àáảãạăằắẳẵặâầấẩẫậ", "e": "èéẻẽẹêềếểễệ", "i": "ìíỉĩị", "o": "òóỏõọôồốổỗộơờớởỡợ",
	"u": "ùúủũụưừứửữự", "y": "ỳýỷỹỵ", "d": "đ",
}
## Combining marks of decomposed text (typed on some keyboards).
const COMBINING_MARKS: Array[int] = [0x300, 0x301, 0x303, 0x309, 0x323, 0x302, 0x306, 0x31B]

const MOST_MARKS: int = 3
## What may follow a phrase in a line.
const WORD_ENDS: String = " ,.:;()!?"

@export var commands: Dictionary[String, StringName] = {}
@export var actions: Dictionary[String, StringName] = {}
@export var moods: Dictionary[String, StringName] = {}
@export var weapons: Dictionary[String, StringName] = {}
@export var races: Dictionary[String, StringName] = {}
## Animals that play a part themselves, and horses to ride.
@export var beasts: Dictionary[String, StringName] = {}
@export var mounts: Dictionary[String, StringName] = {}
@export var genders: Dictionary[String, StringName] = {}
@export var hairs: Dictionary[String, StringName] = {}
@export var hats: Dictionary[String, StringName] = {}
## Worn besides clothes and a hat; the start of an id, `face`, `pin`, `ear`,
## `neck` or `back`, is where. One goes in each place.
@export var accessories: Dictionary[String, StringName] = {}
## Faces of one's own: eyes, brows and marks that tell a leading part.
@export var visages: Dictionary[String, StringName] = {}
## What blows leave on a face: from the start as a trait, in the middle of
## a film as an effect.
@export var marks: Dictionary[String, StringName] = {}
@export var builds: Dictionary[String, StringName] = {}
@export var voice_tones: Dictionary[String, StringName] = {}
@export var colors: Dictionary[String, Color] = {}
@export var spots: Dictionary[String, StringName] = {}
@export var places: Dictionary[String, StringName] = {}
@export var times: Dictionary[String, StringName] = {}
@export var weathers: Dictionary[String, StringName] = {}
@export var shots: Dictionary[String, StringName] = {}
## From where the camera looks, and how it moves on a shot.
@export var angles: Dictionary[String, StringName] = {}
@export var camera_moves: Dictionary[String, StringName] = {}
@export var effects: Dictionary[String, StringName] = {}
## Who a crowd is made of, and what it does.
@export var crowds: Dictionary[String, StringName] = {}
@export var crowd_moves: Dictionary[String, StringName] = {}
## The store of props, whether one is added or put away, and how somebody
## carries it.
@export var props: Dictionary[String, StringName] = {}
@export var prop_ways: Dictionary[String, StringName] = {}
@export var prop_holds: Dictionary[String, StringName] = {}
@export var skills: Dictionary[String, StringName] = {}
## What force is made of: the ids of FxElement.
@export var elements: Dictionary[String, StringName] = {}
@export var sounds: Dictionary[String, StringName] = {}
@export var musics: Dictionary[String, StringName] = {}
## What a place sounds like all the time.
@export var ambiences: Dictionary[String, StringName] = {}
@export var ratios: Dictionary[String, StringName] = {}
## How fast a film is acted.
@export var paces: Dictionary[String, StringName] = {}
## Finished videos a film may begin and end with.
@export var intros: Dictionary[String, StringName] = {}
@export var outros: Dictionary[String, StringName] = {}
## How loud a sound or music is.
@export var levels: Dictionary[String, StringName] = {}
## How the film goes over to a new scene.
@export var transitions: Dictionary[String, StringName] = {}
## The service's voices, by name, with whom they suit. Only offered to the
## writer: any other name is passed on to the service as it is.
@export var voices: Dictionary[String, StringName] = {}
## Small words skipped between an action and what it acts on.
@export var fillers: Array[String] = []


## A table made ready to be looked through: a script asks thousands of times.
class Index:
	extends RefCounted
	var table: Dictionary
	## Each phrase folded, with the first one that folds to it.
	var folded: Dictionary[String, String] = {}
	## Letters of the longest phrase, as written and folded.
	var longest: int = 0

	func _init(of_table: Dictionary) -> void:
		table = of_table
		for phrase: String in table:
			var plain := ScreenplayVocabulary.fold(phrase)
			if not folded.has(plain):
				folded[plain] = phrase
			longest = maxi(longest, maxi(phrase.length(), plain.length()))


## How often words of the user's own have come and gone.
var revision: int = 0

var _indices: Array[Index] = []
## `crowds` with the animals added.
var _all_crowds: Dictionary[String, StringName] = {}
## By id of something of the user's own: the app's words it stands before.
var _covered: Dictionary[StringName, Dictionary] = {}
## `effects` with the marks added.
var _all_effects: Dictionary[String, StringName] = {}

static var _default: ScreenplayVocabulary
static var _fold_map: Dictionary[int, String] = {}


static func load_default() -> ScreenplayVocabulary:
	if _default == null:
		_default = load(PATH) as ScreenplayVocabulary
	return _default


## Whom a crowd may be: people and herds, or as many as you like of any one
## animal.
func get_crowds() -> Dictionary[String, StringName]:
	if _all_crowds.is_empty():
		_all_crowds.assign(crowds.merged(beasts))
	return _all_crowds


## Effects, and what blows leave on a face.
func get_effects() -> Dictionary[String, StringName]:
	if _all_effects.is_empty():
		_all_effects.assign(effects.merged(marks))
	return _all_effects


## Not marks: they take them off, or let growths drop.
const MARK_CHANGES: Array[StringName] = [&"mark.none", &"mark.shed"]


## Whether an effect is such a mark, or changes them.
static func is_mark(effect_id: StringName) -> bool:
	return effect_id.begins_with("mark.")


## Words in one of the tables for something that is not the app's own. They
## go before the app's own words until they are removed.
func add_words(table: Dictionary[String, StringName], id: StringName, names: PackedStringArray) -> void:
	var before: Dictionary[String, StringName] = {}
	for phrase: String in table:
		if names.has(phrase) or table[phrase] == id:
			before[phrase] = table[phrase]
	if not before.is_empty():
		_covered[id] = before
	for name: String in names:
		table[name] = id
	_indices.clear()
	revision += 1


func remove_words(table: Dictionary[String, StringName], id: StringName) -> void:
	for name: String in table.keys():
		if table[name] == id:
			table.erase(name)
	table.merge(_covered.get(id, {}))
	_covered.erase(id)
	_indices.clear()
	revision += 1


func add_prop(id: StringName, names: PackedStringArray) -> void:
	add_words(props, id, names)


func remove_prop(id: StringName) -> void:
	remove_words(props, id)


## `text` lower-cased with its Vietnamese marks removed.
static func fold(text: String) -> String:
	if _fold_map.is_empty():
		for plain: String in FOLDS:
			for letter: String in FOLDS[plain]:
				_fold_map[letter.unicode_at(0)] = plain
	var out := ""
	for letter: String in text.to_lower():
		var code := letter.unicode_at(0)
		if not COMBINING_MARKS.has(code):
			out += _fold_map.get(code, letter)
	return out


## The value `text` as a whole stands for in `table`, or null.
func find(table: Dictionary, text: String) -> Variant:
	var wanted := text.strip_edges().to_lower()
	if table.has(wanted):
		return table[wanted]
	var phrase: String = _get_index(table).folded.get(fold(wanted), "")
	return table[phrase] if phrase != "" else null


## The longest phrase of `table` that `text` starts with, as whole words:
## {phrase, id, rest}, or an empty dictionary. Exact letters win over
## folded ones ("đá" is not read as "da").
func match_start(table: Dictionary, text: String) -> Dictionary:
	var source := text.strip_edges()
	var index := _get_index(table)
	var best := _find_start(table, source.to_lower(), index.longest)
	if best == "":
		# As much as matters: a letter may bring several marks along.
		var head := source.left((index.longest + 1) * (MOST_MARKS + 1))
		best = index.folded.get(_find_start(index.folded, fold(head), index.longest), "")
	return {"phrase": best, "id": table[best], "rest": _drop_words(source, best)} if best != "" else {}


# The longest key of `phrases` that `subject` starts with, as whole words.
static func _find_start(phrases: Dictionary, subject: String, longest: int) -> String:
	for length: int in range(mini(subject.length(), longest), 0, -1):
		if (length == subject.length() or WORD_ENDS.contains(subject[length])) and phrases.has(subject.left(length)):
			return subject.left(length)
	return ""


func _get_index(table: Dictionary) -> Index:
	for index: Index in _indices:
		if is_same(index.table, table):
			return index
	_indices.append(Index.new(table))
	return _indices[-1]


## The phrase of `table` closest to `text`, for "did you mean", or "".
func suggest(table: Dictionary, text: String) -> String:
	var best := ""
	var best_score := 0.45
	for phrase: String in table:
		var score := fold(phrase).similarity(fold(text))
		if score > best_score:
			best = phrase
			best_score = score
	return best


## One phrase per id, the first given.
static func first_phrases(table: Dictionary) -> Array[String]:
	var phrases: Array[String] = []
	var seen: Dictionary[Variant, bool] = {}
	for phrase: String in table:
		if not seen.has(table[phrase]):
			seen[table[phrase]] = true
			phrases.append(phrase)
	return phrases


## True when `subject` begins with `words` and the next letter, if any,
## does not continue the last word.
static func starts_with_words(subject: String, words: String) -> bool:
	if words == "" or not subject.begins_with(words):
		return false
	return subject.length() == words.length() or WORD_ENDS.contains(subject[words.length()])


# `source` after its first words, as many as `phrase` has.
func _drop_words(source: String, phrase: String) -> String:
	var parts := source.split(" ", false)
	return " ".join(parts.slice(phrase.split(" ", false).size())).strip_edges()
