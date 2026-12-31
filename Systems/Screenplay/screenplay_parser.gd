class_name ScreenplayParser
extends RefCounted
## Reads a script written in plain Vietnamese into a Screenplay: one thing
## per line, "Tên lệnh: ..." for the stage, "Tên nhân vật: ..." for a line
## said and "Tên nhân vật hành động ..." for an action. What it does not
## understand becomes a problem naming the line, with a suggestion; the
## rest is still read. The grammar is in Docs/systems/screenplay.md.
## [codeblock]
## var screenplay := ScreenplayParser.parse(FileAccess.get_file_as_string(path))
## if not screenplay.is_valid(): print("\n".join(screenplay.problems))
## [/codeblock]

const COMMENT_MARK: String = "#"
const WITH_PREVIOUS_MARK: String = "+"
## The latest "+2.5" can put a step after the one before it.
const MAX_DELAY_SEC: float = 120.0
## Who carries no weapon unless the script gives one.
const UNARMED_BODIES: Array[StringName] = [&"body.fighter", &"body.scholar", &"body.stout", &"body.poor"]
## What a child is never told to do.
## Off whatever one is on, a statue or a horse.
const DOWN_WORDS: Array[String] = ["leo xuống", "trèo xuống", "tụt xuống"]
const VIOLENT_ACTIONS: Array[StringName] = [&"act.attack", &"act.combo", &"act.critical", &"act.sword_wave", &"act.shoot", &"act.skill", &"act.palm", &"act.chant", &"act.block", &"act.raise", &"act.slam", &"act.sweep_staff", &"act.bash", &"act.stab", &"act.parry", &"act.brace"]
## Effects that change a character and are nothing without one.
const PERSONAL_EFFECTS: Array[StringName] = [
	&"fx.dissolve", &"fx.ashes", &"fx.root_grab", &"fx.eyes_beast", &"fx.eyes_demon", &"fx.eyes_fire", &"fx.eyes_trigrams", &"fx.eyes_blossom", &"fx.eyes_magic", &"fx.eyes_soulless", &"fx.eyes_normal",
]
## As many as fill the widest frame.
const MAX_CROWD: int = 40
const MAX_WAIT_SEC: float = 30.0
## How far from the middle "chỗ" may put somebody.
const MAX_PLACE_X: float = 110.0

var _words: ScreenplayVocabulary
var _traits: ScreenplayTraits
var _play := Screenplay.new()
var _mounts := ScreenplayMounts.new(_play.cast)
var _line: int = 0
var _is_with_previous: bool = false
var _delay: float = 0.0
var _commands: Dictionary[StringName, Callable] = {}
## Whether a line introduces a character, of lines asked about before.
static var _cast_lines: Dictionary[String, bool] = {}
static var _delay_pattern := RegEx.create_from_string("^\\+\\d+(?:[.,]\\d+)?(?= )")
var _seconds_pattern := RegEx.create_from_string("(?:trong |suốt )?(\\d+(?:[.,]\\d+)?) ?(?:giây|s)\\b")
var _color_pattern := RegEx.create_from_string("(?:^| )màu ")
var _place_pattern := RegEx.create_from_string("^chỗ (-?\\d+(?:[.,]\\d+)?)(?= |$)")
var _whole_number_pattern := RegEx.create_from_string("^\\d+(?= |$)")
var _number_pattern := RegEx.create_from_string("^\\d+(?:[.,]\\d+)?")


static func parse(source: String) -> Screenplay:
	var parser := ScreenplayParser.new()
	return parser._parse(source)


## Whether an effect changes a character and is nothing without one.
static func needs_actor(effect_id: StringName) -> bool:
	return PERSONAL_EFFECTS.has(effect_id) or ScreenplayVocabulary.is_mark(effect_id)


## Whether it is about a face that animals do not have.
static func is_for_people(effect_id: StringName) -> bool:
	return effect_id.begins_with("fx.eyes_") or ScreenplayVocabulary.is_mark(effect_id)


func _init() -> void:
	_words = ScreenplayVocabulary.load_default()
	_traits = ScreenplayTraits.new(_words)
	_commands = {
		&"command.title": _read_title, &"command.ratio": _read_ratio, &"command.pace": _read_pace, &"command.subtitles": _read_subtitles, &"command.mood_effects": _read_mood_effects,
		&"command.intro": _read_intro, &"command.outro": _read_outro,
		&"command.scene": _read_scene, &"command.music": _read_music, &"command.ambience": _read_ambience, &"command.camera": _read_camera,
		&"command.effect": _read_effect, &"command.crowd": _read_crowd, &"command.herd": _read_herd, &"command.prop": _read_prop, &"command.sound": _read_sound, &"command.wait": _read_wait,
		&"command.card": _read_card, &"command.narrate": _read_narration,
	}


func _parse(source: String) -> Screenplay:
	var lines := source.replace("\r", "").replace("：", ":").split("\n")
	# The cast first, so an actor may be used above its "Nhân vật" line.
	var others: Dictionary[int, String] = {}
	var cast_lines: PackedStringArray = []
	for index: int in lines.size():
		_line = index + 1
		var text := lines[index].replace("\u00a0", " ").strip_edges()
		if text == "" or text.begins_with(COMMENT_MARK):
			continue
		if _is_cast_line(text):
			_read_actor(text)
			cast_lines.append(text)
		else:
			others[_line] = text
	var memory := ScreenplayLineMemory.open(cast_lines, _words)
	for number: int in others:
		_line = number
		_recall_line(others[number], memory)
	if _play.cues.is_empty() and _play.problems.is_empty():
		_play.problems.append("Kịch bản chưa có dòng nào để diễn.")
		_play.problem_lines.append(0)
	return _play


func _is_cast_line(text: String) -> bool:
	if not text.contains(":"):
		return false
	if not _cast_lines.has(text):
		if _cast_lines.size() >= ScreenplayLineMemory.MAX_LINES:
			_cast_lines.clear()
		_cast_lines[text] = _words.match_start(_words.commands, text).get("id", &"") == &"command.actor"
	return _cast_lines[text]


# Reads a line unless it is known what it says. While somebody rides, what
# people can do depends on the lines before.
func _recall_line(raw: String, memory: ScreenplayLineMemory) -> void:
	var is_plain := _mounts.is_empty()
	var known := memory.recall(raw) if is_plain else null
	if known != null:
		known.line_number = _line
		_add(known)
		return
	var cue_count := _play.cues.size()
	var problem_count := _play.problems.size()
	_read_line(raw)
	if is_plain and _mounts.is_empty() and _play.cues.size() == cue_count + 1 and _play.problems.size() == problem_count:
		memory.keep(raw, _play.cues[-1])


func _read_line(raw: String) -> void:
	_is_with_previous = raw.begins_with(WITH_PREVIOUS_MARK)
	_delay = 0.0
	var text := raw.trim_prefix(WITH_PREVIOUS_MARK).strip_edges()
	# A character may be called "3 Râu".
	if _is_with_previous and _match_actor(text) == "":
		text = strip_mark(raw)
		_delay = clampf(_to_seconds(raw.trim_prefix(WITH_PREVIOUS_MARK)), 0.0, MAX_DELAY_SEC) if _find_delay(raw) > 0 else 0.0
	var actor := _match_actor(text)
	if actor != "":
		var rest := text.substr(actor.length()).strip_edges()
		if rest.begins_with(":") or rest.begins_with("("):
			_read_speech(actor, rest)
		else:
			_read_action(actor, rest)
		return
	var command := _words.match_start(_words.commands, text)
	if command.is_empty() or not text.contains(":"):
		var known := ", ".join(_play.cast.keys())
		_problem("không hiểu \"%s\". Dòng phải bắt đầu bằng một lệnh (Cảnh:, Máy quay:...) hoặc tên nhân vật%s." % [_short(text), " (%s)" % known if known != "" else ""])
		return
	# Options in brackets belong to the command: "Lời dẫn (giọng ...): ...".
	var colon := text.find(":")
	_commands[command["id"]].call(text.substr(colon + 1).strip_edges(), bracket_of(text.left(colon)))


# --- Cast ----------------------------------------------------------------

func _read_actor(text: String) -> void:
	var command := _words.match_start(_words.commands, text)
	var parts := (command["rest"] as String).split(":", true, 1)
	var actor := ScreenplayActor.new()
	actor.name = parts[0].strip_edges()
	actor.line_number = _line
	if actor.name == "":
		_problem("thiếu tên sau \"Nhân vật\".")
		return
	if _play.cast.has(actor.name):
		_problem("nhân vật \"%s\" đã có ở trên." % actor.name)
		return
	for part: String in parts[1].split(",", false):
		if not _traits.read(actor, part.strip_edges()):
			_problem("không hiểu \"%s\" ở nhân vật %s.%s" % [part.strip_edges(), actor.name, _hint([_words.weapons, _words.races, _words.beasts, _words.mounts, _words.builds, _words.hats], part)])
	if actor.is_beast():
		var dressing := ScreenplayBeasts.find_dressing(actor)
		if dressing != "":
			_problem(dressing)
		actor.class_id = &"class.plain"
		_play.cast[actor.name] = actor
		return
	if actor.is_mounted() and not actor.is_armed_by_script:
		# A rider who is given nothing carries a spear.
		actor.class_id = &"class.spear"
	if actor.gender == &"gender.male" and actor.body_id == &"" and actor.dress_id in [&"build.bare", &"build.wrap"]:
		# These are the strong man's, unless the script names another body.
		actor.body_id = &"body.fighter"
	elif actor.gender == &"gender.male" and actor.body_id == &"" and actor.dress_id in [&"build.rags", &"build.homespun"]:
		actor.body_id = &"body.poor"
	if actor.body_id == &"body.child":
		if actor.is_armed_by_script and actor.class_id != &"class.plain":
			_problem("%s là trẻ con nên không cầm vũ khí." % actor.name)
		actor.class_id = &"class.plain"
	if actor.body_id == &"body.elder" and not actor.is_armed_by_script:
		# An old man leans on his cane unless he rides, an old woman carries nothing.
		actor.class_id = &"class.cane" if actor.gender == &"gender.male" and not actor.is_mounted() else &"class.plain"
	if (actor.dress_id in ScreenplayDresses.MODERN or actor.body_id in UNARMED_BODIES) and not actor.is_armed_by_script:
		# Nobody in clothes of today, no scholar, no poor man and no one with such fists or belly carries
		# a sword unless told to.
		actor.class_id = &"class.plain"
	var misfit := ScreenplayDresses.find_problem(actor)
	if misfit != "":
		_problem(misfit)
	_play.cast[actor.name] = actor


# --- Lines and actions -----------------------------------------------------

func _read_speech(actor_name: String, rest: String) -> void:
	var colon := rest.find(":", maxi(rest.find(")"), 0) if rest.begins_with("(") else 0)
	if colon < 0:
		_problem("thiếu dấu hai chấm sau tên %s." % actor_name)
		return
	var cue := _new_cue(ScreenplayCue.SAY)
	var actor := _play.cast[actor_name]
	cue.actor = actor_name
	cue.voice = actor.get_voice()
	var tones: Array[StringName] = actor.voice_tones.duplicate()
	_read_manner(cue, bracket_of(rest.left(colon)), tones)
	cue.text = rest.substr(colon + 1).strip_edges()
	cue.voice_style = ScreenplayVoices.make_style(cue.mood_id, tones)
	cue.voice_tones = ",".join(tones)
	if cue.text == "":
		_problem("%s chưa có lời thoại." % actor_name)
		return
	_add(cue)


# "(giận, hét)", "(giọng Mai Anh chậm)".
func _read_manner(cue: ScreenplayCue, manner: String, tones: Array[StringName]) -> void:
	for part: String in manner.split(",", false):
		var text := part.strip_edges()
		if text.to_lower().begins_with("giọng "):
			_traits.read_voice(text.substr(6), func(voice: String) -> void: cue.voice = voice, tones)
			continue
		var mood: Variant = _words.find(_words.moods, text)
		var tone: Variant = _words.find(_words.voice_tones, text)
		if mood != null:
			cue.mood_id = mood
		elif tone != null:
			tones.append(tone)
		else:
			_problem("không hiểu cảm xúc \"%s\".%s" % [text, _hint([_words.moods], text)])


func _read_action(actor_name: String, text: String) -> void:
	var manner := bracket_of(text) if text.ends_with(")") else ""
	if manner != "":
		text = text.left(text.find("(")).strip_edges()
	text = _put_element_last(text)
	var action := _words.match_start(_words.actions, text)
	if action.is_empty() and _read_mark(actor_name, text):
		return
	if action.is_empty():
		_problem("%s không biết làm \"%s\".%s" % [actor_name, _short(text), _hint([_words.actions], text)])
		return
	if _play.cast[actor_name].body_id == &"body.child" and VIOLENT_ACTIONS.has(action["id"]):
		_problem("%s là trẻ con nên không \"%s\". Thử: giận dỗi, chạy ra, chơi trốn tìm, khóc." % [actor_name, action["phrase"]])
		return
	var performer := _mounts.get_actor(actor_name)
	action["id"] = ScreenplayBeasts.get_own_action(performer, action["id"])
	if action["id"] == &"act.climb_on" and ScreenplayMounts.is_horse(_play.cast.get(_match_actor(action["rest"]))):
		action["id"] = &"act.mount"
	elif performer.is_mounted() and DOWN_WORDS.has(action["phrase"].to_lower()):
		action["id"] = &"act.dismount"
	var beast_problem := ScreenplayBeasts.find_problem(performer, action["id"], action["phrase"])
	if _mounts.find_rider(actor_name) != "":
		beast_problem = "%s đang được %s cưỡi nên không tự làm gì được." % [actor_name, _mounts.find_rider(actor_name)]
	if beast_problem != "":
		_problem(beast_problem)
		return
	var cue := _new_cue(ScreenplayCue.ACT)
	cue.actor = actor_name
	cue.id = action["id"]
	var rest := _take_seconds(cue, action["rest"])
	if cue.id == &"act.skill":
		var skill := _words.match_start(_words.skills, _skip_fillers(rest))
		if skill.is_empty():
			_problem("chiêu nào? Các chiêu có sẵn: %s." % ", ".join(_words.skills.keys()))
			return
		cue.skill_id = skill["id"]
		rest = skill["rest"]
	elif cue.id == &"act.chant":
		# Without a name, the sky sends what it likes.
		var skill := _words.match_start(_words.skills, _skip_fillers(rest))
		if not skill.is_empty():
			cue.skill_id = skill["id"]
			rest = skill["rest"]
		else:
			rest = _read_element(cue, rest)
	elif cue.id == &"act.palm":
		rest = _read_element(cue, rest)
	elif cue.id == &"act.face" and manner == "":
		var mood := _words.match_start(_words.moods, rest)
		if mood.is_empty():
			_problem("%s %s gì? Ví dụ \"%s %s nghi ngờ\".%s" % [actor_name, action["phrase"], actor_name, action["phrase"], _hint([_words.moods], rest)])
			return
		cue.mood_id = mood["id"]
		rest = mood["rest"]
	elif StageClimbs.find(cue.id) != null:
		var prop := _words.match_start(_words.props, rest)
		if not prop.is_empty():
			if PropCatalog.get_row(prop["id"]).climb_id != StageClimbs.find(cue.id).climb_id:
				_problem("%s không \"%s\" \"%s\" được. Thử: %s." % [actor_name, action["phrase"], prop["phrase"], ", ".join(_name_climbed(cue.id))])
				return
			cue.prop_id = prop["id"]
			rest = prop["rest"]
	elif StageDeeds.takes_prop(cue.id):
		# "cho Uyên tờ giấy" as well as "tờ giấy cho Uyên".
		var whom := _match_actor(_skip_fillers(rest))
		if whom != "":
			cue.target = whom
			rest = _skip_fillers(rest).substr(whom.length()).strip_edges()
		var thing := _words.match_start(_words.props, _skip_fillers(rest))
		if not thing.is_empty():
			cue.prop_id = thing["id"]
			rest = thing["rest"]
	if manner != "" and not _read_face(cue, manner):
		return
	rest = _read_place_words(cue, rest)
	if rest != "":
		_problem("không hiểu \"%s\" sau \"%s\"." % [_short(rest), action["phrase"]])
		return
	if cue.target == actor_name:
		cue.target = ""
	if not _ride(cue):
		return
	_add(cue)


# "Lan bị bầm mắt" is "Hiệu ứng: bầm mắt ở Lan"; false when it is no mark.
func _read_mark(actor_name: String, text: String) -> bool:
	const LEADS: Array[String] = ["bị ", "nổi ", "có "]
	var said := text
	for lead: String in LEADS:
		if said.to_lower().begins_with(lead):
			said = said.substr(lead.length())
			break
	var seconds := ScreenplayCue.new()
	var mark := _words.match_start(_words.marks, said)
	if mark.is_empty() or _take_seconds(seconds, mark["rest"]).trim_suffix(".").strip_edges() != "":
		return false
	_read_effect("%s ở %s" % [said.trim_suffix("."), actor_name], "")
	return true


# Notes who gets on a horse or down; false when it cannot be.
func _ride(cue: ScreenplayCue) -> bool:
	if cue.id == &"act.dismount":
		_mounts.dismount(cue.actor)
	elif cue.id == &"act.mount":
		if cue.target != "" and not ScreenplayMounts.is_horse(_play.cast[cue.target]):
			_problem("%s không phải là ngựa nên %s không cưỡi được." % [cue.target, cue.actor])
			return false
		if cue.target != "" and _mounts.find_rider(cue.target) != "":
			_problem("%s đang có %s cưỡi rồi." % [cue.target, _mounts.find_rider(cue.target)])
			return false
		_mounts.mount(cue.actor, cue.target)
	return true


# What there is for an action that climbs.
func _name_climbed(action_id: StringName) -> Array[String]:
	var names: Array[String] = []
	for prop_id: StringName in PropCatalog.list_ids():
		if PropCatalog.get_row(prop_id).climb_id == StageClimbs.find(action_id).climb_id:
			names.append(_words.props.find_key(prop_id))
	return names


# "tung hỏa chưởng" is "tung chưởng hỏa".
func _put_element_last(text: String) -> String:
	const PALM: String = "chưởng"
	var words := text.split(" ", false)
	var at := -1
	for index: int in mini(words.size(), 5):
		if words[index].to_lower() == PALM:
			at = index
			break
	if at < 1:
		return text
	for from: int in at:
		var element := " ".join(words.slice(from, at))
		var palm := " ".join(words.slice(0, from) + PackedStringArray([PALM]))
		if _words.elements.has(element.to_lower()) and _words.find(_words.actions, palm) == &"act.palm":
			return " ".join(PackedStringArray([palm, element]) + words.slice(at + 1))
	return text


# "lửa", "bằng băng"; somebody called Phong is not the wind.
func _read_element(cue: ScreenplayCue, text: String) -> String:
	var rest := _skip_fillers(text)
	if _match_actor(rest) != "":
		return text
	var element := _words.match_start(_words.elements, rest)
	if element.is_empty():
		return text
	cue.element_id = element["id"]
	return element["rest"]


# "Lan ngồi xuống (buồn)": the face that goes with an action.
func _read_face(cue: ScreenplayCue, manner: String) -> bool:
	var mood: Variant = _words.find(_words.moods, manner)
	if mood == null:
		_problem("không hiểu cảm xúc \"%s\".%s" % [_short(manner), _hint([_words.moods], manner)])
		return false
	cue.mood_id = mood
	return true


# Reads "từ trái", "tới giữa", "chỗ -30", "vào Ba Khắc" off `text` into the cue and
# returns what is left.
func _read_place_words(cue: ScreenplayCue, text: String) -> String:
	var rest := text.strip_edges().trim_suffix(".").strip_edges()
	while rest != "":
		var next := _read_place_word(cue, rest)
		if next == rest:
			return rest
		rest = next
	return ""


# The first of them only; `text` as it is when it starts with none.
func _read_place_word(cue: ScreenplayCue, text: String) -> String:
	var actor := _match_actor(text)
	if actor != "":
		cue.target = actor
		return text.substr(actor.length()).strip_edges()
	var place := _place_pattern.search(text.to_lower()) if cue.kind in [ScreenplayCue.ACT, ScreenplayCue.PROP] else null
	if place != null:
		cue.asked_x = clampf(_to_seconds(place.get_string(1)), -MAX_PLACE_X, MAX_PLACE_X)
		return text.substr(place.get_end()).strip_edges()
	var spot := _words.match_start(_words.spots, text)
	if not spot.is_empty():
		cue.spot_id = spot["id"]
		return spot["rest"]
	return _skip_fillers(text)


# --- Stage commands ----------------------------------------------------------

func _read_title(text: String, _options: String) -> void:
	_play.title = text


func _read_ratio(text: String, _options: String) -> void:
	var ratio: Variant = _words.find(_words.ratios, text)
	if ratio == null:
		_problem("khung hình phải là dọc, ngang hoặc vuông.")
		return
	_play.ratio_id = ratio


func _read_pace(text: String, _options: String) -> void:
	var pace: Variant = _words.find(_words.paces, text)
	if pace == null:
		_problem("nhịp diễn phải là chậm, vừa hoặc nhanh.")
		return
	_play.pace_id = pace


func _read_subtitles(text: String, _options: String) -> void:
	_play.has_subtitles = not _is_off(text)


func _read_mood_effects(text: String, _options: String) -> void:
	_play.has_mood_effects = not _is_off(text)


func _read_intro(text: String, _options: String) -> void:
	_play.intro_id = _find_clip(_words.intros, text, "đoạn mở đầu")


func _read_outro(text: String, _options: String) -> void:
	_play.outro_id = _find_clip(_words.outros, text, "đoạn kết")


func _find_clip(table: Dictionary, text: String, label: String) -> StringName:
	if _is_off(text):
		return &""
	var clip: Variant = _words.find(table, text)
	if clip == null:
		_problem("không có %s \"%s\". Có: %s." % [label, _short(text), ", ".join(ScreenplayVocabulary.first_phrases(table))])
		return &""
	return clip


static func _is_off(text: String) -> bool:
	return ["tắt", "không", "tat", "khong"].has(text.to_lower())


func _read_scene(text: String, options: String) -> void:
	_mounts.open_scene()
	var cue := _new_cue(ScreenplayCue.SCENE)
	cue.text = options.strip_edges()
	var is_understood := true
	for part: String in text.split(",", false):
		var place: Variant = _words.find(_words.places, part)
		var time: Variant = _words.find(_words.times, part)
		var weather: Variant = _words.find(_words.weathers, part)
		var transition: Variant = _words.find(_words.transitions, part)
		if place != null:
			cue.id = place
		elif time != null:
			cue.time_id = time
		elif weather != null:
			cue.weather_id = weather
		elif transition != null:
			cue.transition_id = transition
		else:
			is_understood = false
			_problem("không hiểu cảnh \"%s\".%s" % [part.strip_edges(), _hint([_words.places, _words.times, _words.weathers, _words.transitions], part)])
	if cue.id == &"":
		if is_understood:
			_problem("cảnh cần một nơi chốn: %s." % ", ".join(ScreenplayVocabulary.first_phrases(_words.places)))
		return
	_add(cue)


func _read_music(text: String, _options: String) -> void:
	_add_heard(ScreenplayCue.MUSIC, _words.musics, text, "nhạc")


func _read_ambience(text: String, _options: String) -> void:
	_add_heard(ScreenplayCue.AMBIENCE, _words.ambiences, text, "âm thanh nền")


func _read_sound(text: String, _options: String) -> void:
	_add_heard(ScreenplayCue.SOUND, _words.sounds, text, "âm thanh")


func _read_camera(text: String, _options: String) -> void:
	var cue := _new_cue(ScreenplayCue.CAMERA)
	var rest := _take_seconds(cue, text).trim_suffix(".")
	while rest != "":
		rest = rest.lstrip(", ")
		var left := ScreenplayCameraWords.read_part(cue, rest, _words)
		if left == rest:
			left = _read_place_word(cue, rest)
		if left == rest and rest != "":
			_problem("không hiểu \"%s\" của máy quay.%s" % [_short(rest), _hint([_words.shots, _words.angles, _words.camera_moves], rest)])
			return
		rest = left
	var is_animal := cue.target != "" and (_mounts.get_actor(cue.target).is_beast() or _mounts.get_actor(cue.target).is_mounted())
	var problem := ScreenplayCameraWords.settle(cue, is_animal)
	if problem != "":
		_problem(problem)
		return
	_add(cue)


func _read_effect(text: String, _options: String) -> void:
	var color := _color_pattern.search(text.to_lower())
	var found := _match_color(text.substr(color.get_end())) if color != null else {}
	if color != null and found.is_empty():
		_problem("không có màu \"%s\".%s" % [_short(text.substr(color.get_end())), _hint([_words.colors], text.substr(color.get_end()))])
		return
	if color != null:
		text = text.left(color.get_start()) + " " + found["rest"]
	var cue := _add_found(ScreenplayCue.EFFECT, _words.get_effects(), text, "hiệu ứng")
	if cue == null:
		return
	if color != null:
		cue.color = found["id"]
	if cue.target == "" and needs_actor(cue.id):
		_play.cues.erase(cue)
		_problem("hiệu ứng này cần tên nhân vật, ví dụ \"Hiệu ứng: %s ở Liễu Mi\"." % _words.get_effects().find_key(cue.id))
	elif is_for_people(cue.id) and cue.target != "" and _play.cast[cue.target].is_beast():
		_play.cues.erase(cue)
		_problem("%s là con vật nên %s." % [cue.target, "mặt không hiện vết thương được" if ScreenplayVocabulary.is_mark(cue.id) else "không đổi mắt được"])
	elif cue.id in [&"fx.sword_wave", &"fx.palm"] and cue.target != "" and _play.cast[cue.target].body_id != &"body.child" and not _play.cast[cue.target].is_beast():
		# It comes out of a sword being drawn, or out of a palm.
		cue.kind = ScreenplayCue.ACT
		cue.id = &"act.sword_wave" if cue.id == &"fx.sword_wave" else &"act.palm"
		cue.actor = cue.target
		cue.target = ""


# "20 dân làng đi lại": how many, who and what they do, each of which may be
# left out.
func _read_crowd(text: String, _options: String) -> void:
	_read_troop(text, &"")


# The same, of animals.
func _read_herd(text: String, _options: String) -> void:
	_read_troop(text, &"crowd.animals")


# `usual_id`: who, when the script does not say.
func _read_troop(text: String, usual_id: StringName) -> void:
	const ANYONE: Array[String] = ["người", "con"]
	const HERDS: Array[String] = ["đàn", "bầy", "lũ", "con"]
	var words_for_all := _words.get_crowds()
	var cue := _new_cue(ScreenplayCue.CROWD)
	var rest := text.trim_suffix(".").strip_edges()
	var count := _whole_number_pattern.search(rest)
	if count != null:
		cue.count = clampi(count.get_string().to_int(), 1, MAX_CROWD)
		rest = rest.substr(count.get_end()).strip_edges()
	cue.crowd_id = usual_id
	var crowd := {}
	# First, because without its marks "đàn" is also "dân".
	for herd: String in HERDS:
		if crowd.is_empty() and ScreenplayVocabulary.starts_with_words(rest.to_lower(), herd):
			crowd = _words.match_start(words_for_all, rest.substr(herd.length()))
	# Nor is "bỏ chạy" a cow that runs.
	var is_only_move := _words.find(_words.crowd_moves, rest) != null
	if crowd.is_empty() and not is_only_move:
		crowd = _words.match_start(words_for_all, rest)
	if not crowd.is_empty():
		cue.crowd_id = crowd["id"]
		rest = crowd["rest"]
	else:
		for anyone: String in ANYONE:
			if ScreenplayVocabulary.starts_with_words(rest.to_lower(), anyone):
				rest = rest.substr(anyone.length()).strip_edges()
				break
	var move := _words.match_start(_words.crowd_moves, rest)
	if not move.is_empty():
		cue.id = move["id"]
		rest = move["rest"]
	if rest != "" or text == "":
		_problem("không hiểu \"%s\" ở đám đông. Ví dụ \"Đám đông: 20 dân làng đi lại\", \"Đàn thú: 8 con nai gặm cỏ\".%s" % [_short(rest), _hint([_words.crowd_moves, words_for_all], rest)])
		return
	if cue.id == &"":
		cue.id = &"crowd.wander"
	_add(cue)


# "thêm bình lưu ly màu lục trên ban thờ chỗ 12", "áo gấm ở Cụ Ích", "cất cây
# đàn".
func _read_prop(text: String, _options: String) -> void:
	var cue := _new_cue(ScreenplayCue.PROP)
	var rest := text.trim_suffix(".").strip_edges()
	var prop := _words.match_start(_words.props, rest)
	# Tried second, because without its marks "bó ngải" also begins with "bỏ".
	var way := _words.match_start(_words.prop_ways, rest) if prop.is_empty() else {}
	if not way.is_empty():
		cue.way_id = way["id"]
		rest = way["rest"]
		prop = _words.match_start(_words.props, rest)
	if prop.is_empty():
		_problem("không có đạo cụ \"%s\".%s" % [_short(rest), _hint([_words.props], rest)])
		return
	cue.id = prop["id"]
	rest = prop["rest"]
	while rest != "":
		var left := _read_prop_part(cue, rest)
		if left == rest:
			_problem("không hiểu \"%s\" sau đạo cụ \"%s\".%s" % [_short(rest), prop["phrase"], _hint([_words.colors, _words.props, _words.prop_holds], rest)])
			return
		rest = left
	var problem := _find_prop_problem(cue, prop["phrase"])
	if problem != "":
		_problem(problem)
		return
	_add(cue)


# Takes one part off the start of `text`; the same text when it is none.
func _read_prop_part(cue: ScreenplayCue, text: String) -> String:
	const ON: String = "trên "
	const COLOR: String = "màu "
	if text.to_lower().begins_with(COLOR):
		var color := _match_color(text.substr(COLOR.length()))
		if not color.is_empty():
			cue.color = color["id"]
			return color["rest"]
	var hold := _words.match_start(_words.prop_holds, text)
	if not hold.is_empty():
		cue.hold_id = hold["id"]
		return hold["rest"]
	if text.to_lower().begins_with(ON):
		var base := _words.match_start(_words.props, text.substr(ON.length()))
		if not base.is_empty():
			cue.prop_id = base["id"]
			return base["rest"]
	return _read_place_word(cue, text)


func _find_prop_problem(cue: ScreenplayCue, phrase: String) -> String:
	if (cue.way_id == PropKeeper.OPEN or cue.way_id == PropKeeper.SHUT) and PropCatalog.get_row(cue.id).open_seconds <= 0.0:
		return "\"%s\" không mở ra đóng vào được." % phrase
	if cue.target == "":
		if cue.way_id == ScreenplayCue.USE_PROP or cue.way_id == ScreenplayCue.REST_PROP:
			return "ai đang cầm \"%s\"? Ví dụ \"Đạo cụ: đưa ra %s ở Lan\"." % [phrase, phrase]
		return "ai cầm \"%s\"? Ví dụ \"Đạo cụ: %s ở Lan\"." % [phrase, phrase] if cue.hold_id != &"" else ""
	var actor := _mounts.get_actor(cue.target)
	if actor.is_beast() or actor.is_mounted():
		return "%s là con vật hoặc đang cưỡi ngựa nên không cầm đạo cụ được." % cue.target
	if PropCatalog.get_row(cue.id).hold_id == &"":
		return "\"%s\" không cầm được, chỉ đặt trên sân: \"Đạo cụ: %s chỗ 20\"." % [phrase, phrase]
	return ""


# A colour's name or "#ff8800" at the start of `text`.
func _match_color(text: String) -> Dictionary:
	var word := text.strip_edges().get_slice(" ", 0)
	if word.begins_with("#") and Color.html_is_valid(word):
		return {"id": Color.html(word), "rest": text.strip_edges().substr(word.length())}
	return _words.match_start(_words.colors, text)


func _read_wait(text: String, _options: String) -> void:
	var found := _number_pattern.search(text)
	if found == null:
		_problem("\"Chờ:\" cần số giây, ví dụ \"Chờ: 1.5\".")
		return
	var cue := _new_cue(ScreenplayCue.WAIT)
	cue.asked_seconds = clampf(_to_seconds(found.get_string()), 0.0, MAX_WAIT_SEC)
	_add(cue)


func _read_card(text: String, _options: String) -> void:
	var cue := _new_cue(ScreenplayCue.CARD)
	cue.text = text
	_add(cue)


func _read_narration(text: String, options: String) -> void:
	var cue := _new_cue(ScreenplayCue.NARRATE)
	cue.voice = ScreenplayVoices.NARRATOR_VOICE
	var tones: Array[StringName] = []
	_read_manner(cue, options, tones)
	cue.voice_style = ScreenplayVoices.make_style(cue.mood_id, tones)
	cue.voice_tones = ",".join(tones)
	cue.text = text
	_add(cue)


# --- Helpers -----------------------------------------------------------------

# A sound or music with how loud it is: "gió, nhỏ".
func _add_heard(kind: StringName, table: Dictionary, text: String, label: String) -> void:
	var comma := text.rfind(",")
	var level: Variant = _words.find(_words.levels, text.substr(comma + 1)) if comma >= 0 else null
	var cue := _add_found(kind, table, text.left(comma) if level != null else text, label)
	if cue != null and level != null:
		cue.level_id = level


# The cue it added, or null.
func _add_found(kind: StringName, table: Dictionary, text: String, label: String) -> ScreenplayCue:
	var cue := _new_cue(kind)
	var found := _words.match_start(table, _take_seconds(cue, text))
	if found.is_empty():
		_problem("không có %s \"%s\".%s" % [label, _short(text), _hint([table], text)])
		return null
	cue.id = found["id"]
	var rest := _read_place_words(cue, found["rest"])
	if rest != "":
		_problem("không hiểu \"%s\" sau %s \"%s\"." % [_short(rest), label, found["phrase"]])
		return null
	_add(cue)
	return cue


func _new_cue(kind: StringName) -> ScreenplayCue:
	var cue := ScreenplayCue.new()
	cue.kind = kind
	cue.line_number = _line
	cue.is_with_previous = _is_with_previous
	cue.delay = _delay
	return cue


func _add(cue: ScreenplayCue) -> void:
	_play.cues.append(cue)


func _problem(text: String) -> void:
	_play.problems.append("Dòng %d: %s" % [_line, text])
	_play.problem_lines.append(_line)


# The longest cast name `text` starts with, exactly as the cast has it.
func _match_actor(text: String) -> String:
	var best := ""
	for actor_name: String in _play.cast:
		if actor_name.length() > best.length() and ScreenplayVocabulary.starts_with_words(text.to_lower(), actor_name.to_lower()):
			best = actor_name
	return best


func _skip_fillers(text: String) -> String:
	for filler: String in _words.fillers:
		if ScreenplayVocabulary.starts_with_words(text.to_lower(), filler):
			return text.substr(filler.length()).strip_edges()
	return text


# Takes "trong 2 giây" out of `text` into the cue.
func _take_seconds(cue: ScreenplayCue, text: String) -> String:
	var found := _seconds_pattern.search(text.to_lower())
	if found == null:
		return text
	cue.asked_seconds = clampf(_to_seconds(found.get_string(1)), 0.1, MAX_WAIT_SEC)
	return (text.left(found.get_start()) + text.substr(found.get_end())).strip_edges()


static func _to_seconds(text: String) -> float:
	return text.replace(",", ".").to_float()


## A line without the "+" or "+1.5" it starts with.
static func strip_mark(line: String) -> String:
	var text := line.strip_edges()
	if not text.begins_with(WITH_PREVIOUS_MARK):
		return text
	return text.substr(maxi(_find_delay(text), WITH_PREVIOUS_MARK.length())).strip_edges()


## "+ " or "+1.5 ": what a step that starts `delay` seconds after the one
## before it begins with.
static func make_mark(delay: float) -> String:
	return WITH_PREVIOUS_MARK + (String.num(delay, 2).trim_suffix(".0") if delay >= 0.01 else "") + " "


# Where the "+1.5" at the start of a line ends; 0 when there is none.
static func _find_delay(line: String) -> int:
	var found := _delay_pattern.search(line)
	return found.get_end() if found != null else 0


## What stands in the first brackets of `text`, or "".
static func bracket_of(text: String) -> String:
	var open := text.find("(")
	var close := text.rfind(")")
	return text.substr(open + 1, close - open - 1) if open >= 0 and close > open else ""


static func _short(text: String) -> String:
	return text if text.length() <= 40 else text.left(38) + "…"


func _hint(tables: Array, text: String) -> String:
	for table: Dictionary in tables:
		var near := _words.suggest(table, text)
		if near != "":
			return " Có phải \"%s\"?" % near
	return ""
