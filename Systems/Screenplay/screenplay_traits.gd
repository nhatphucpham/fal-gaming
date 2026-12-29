class_name ScreenplayTraits
extends RefCounted
## Reads one trait of a character, a part of its "Nhân vật" line between
## two commas: "kiếm", "tóc dài đen", "áo đỏ", "to lớn", "giọng Mai Anh".
## [codeblock]
## var is_known := ScreenplayTraits.new(words).read(actor, "tóc dài đen")
## [/codeblock]

var _words: ScreenplayVocabulary


func _init(words: ScreenplayVocabulary) -> void:
	_words = words


## Sets what `text` says on `actor`; false when it says nothing known.
func read(actor: ScreenplayActor, text: String) -> bool:
	var plain := text.to_lower()
	if plain == "":
		return true
	if plain.begins_with("giọng "):
		read_voice(text.substr(6).strip_edges(), func(voice: String) -> void: actor.voice = voice, actor.voice_tones)
		return true
	# Before hair and eyes: "đầu chảy máu", "mắt bầm".
	var mark: Variant = _words.find(_words.marks, text)
	if mark != null and not mark in ScreenplayVocabulary.MARK_CHANGES:
		if not actor.marks.has(mark):
			actor.marks.append(mark)
		return true
	# "Đầu trọc" says it of the head, everything else of the hair.
	if plain.begins_with("tóc ") or plain.begins_with("đầu "):
		return _read_hair(actor, text.substr(4))
	if plain.begins_with("da "):
		return _read_color(text.substr(3), func(color: Color) -> void: actor.skin_color = color)
	if plain.begins_with("mắt ") and _words.find(_words.visages, text) == null:
		return _read_color(text.substr(4), func(color: Color) -> void: actor.eye_color = color)
	for lead: String in ["đội mũ ", "mũ ", "đội "]:
		if plain.begins_with(lead):
			var hat: Variant = _words.find(_words.hats, text.substr(lead.length()))
			actor.hat_id = hat if hat != null else &""
			return hat != null
	# "Vương miện" or "nón lá" need no lead, unlike "sắt" or "lá".
	var bare_hat: Variant = _words.find(_words.hats, text) if plain.contains(" ") else null
	if bare_hat != null:
		actor.hat_id = bare_hat
		return true
	if _read_accessory(actor, text):
		return true
	var visage: Variant = _words.find(_words.visages, text)
	if visage != null:
		actor.visage_id = visage
		return true
	var beast: Variant = _words.find(_words.beasts, text)
	if beast != null:
		actor.beast_id = beast
		return true
	var mount: Variant = _words.find(_words.mounts, text)
	if mount != null:
		actor.mount_id = mount
		return true
	var weapon: Variant = _words.find(_words.weapons, text)
	if weapon != null:
		actor.class_id = weapon
		actor.is_armed_by_script = true
		return true
	var race: Variant = _words.find(_words.races, text)
	if race != null:
		actor.race_id = race
		return true
	var gender: Variant = _words.find(_words.genders, text)
	if gender != null:
		actor.gender = gender
		return true
	return _read_build(actor, text)


# "kính râm", "khăn quàng cổ xanh".
func _read_accessory(actor: ScreenplayActor, text: String) -> bool:
	var worn := _words.match_start(_words.accessories, text)
	if worn.is_empty():
		return false
	var rest: String = worn["rest"]
	if rest == "":
		actor.wear(worn["id"])
		return true
	return _read_color(rest, func(color: Color) -> void: actor.wear(worn["id"], color))


# "áo đỏ", "áo dài trắng", "to lớn", "râu".
func _read_build(actor: ScreenplayActor, text: String) -> bool:
	var rest := text
	var build := _words.match_start(_words.builds, text)
	if not build.is_empty():
		rest = build["rest"]
		match build["id"]:
			&"build.big":
				actor.is_big = true
			&"build.small":
				actor.is_small = true
			&"build.beard":
				actor.has_beard = true
			&"build.long_beard":
				actor.has_beard = true
				actor.has_long_beard = true
			&"build.beads":
				actor.has_beads = true
			&"body.old_man", &"body.old_woman":
				actor.body_id = &"body.elder"
				actor.gender = &"gender.male" if build["id"] == &"body.old_man" else &"gender.female"
			&"body.fighter", &"body.scholar", &"body.swordsman", &"body.stout", &"body.poor", &"body.elder":
				actor.body_id = build["id"]
			&"body.child", &"body.girl", &"body.boy":
				# Small too, for those whom the side rig does not play.
				actor.body_id = &"body.child"
				actor.is_small = true
				if build["id"] != &"body.child":
					actor.gender = &"gender.female" if build["id"] == &"body.girl" else &"gender.male"
			_:
				actor.dress_id = build["id"]
	elif text.to_lower().begins_with("áo "):
		rest = text.substr(3)
	else:
		return false
	return rest == "" or _read_color(rest, func(color: Color) -> void: actor.coat_color = color)


# A style and a colour in either order: "dài trắng", "đen búi cao".
func _read_hair(actor: ScreenplayActor, text: String) -> bool:
	var rest := text.strip_edges()
	while rest != "":
		var hair := _words.match_start(_words.hairs, rest)
		var color := _words.match_start(_words.colors, rest)
		if not hair.is_empty():
			actor.hair_id = hair["id"]
			rest = hair["rest"]
		elif not color.is_empty():
			actor.hair_color = color["id"]
			rest = color["rest"]
		else:
			return false
	return true


func _read_color(text: String, apply: Callable) -> bool:
	var color: Variant = _words.find(_words.colors, text)
	if color == null and text.strip_edges().begins_with("#") and Color.html_is_valid(text.strip_edges()):
		color = Color.html(text.strip_edges())
	if color == null:
		return false
	apply.call(color)
	return true


## Reads a voice: in "Thái Sơn trầm" the words at the end that name a tone
## are the tone.
func read_voice(text: String, set_voice: Callable, tones: Array[StringName]) -> void:
	var parts := text.split(" ", false)
	var first_tone := tones.size()
	while not parts.is_empty():
		var tone: Variant = _words.voice_tones.get(parts[-1].to_lower())
		if tone == null:
			break
		tones.insert(first_tone, tone)
		parts.remove_at(parts.size() - 1)
	if not parts.is_empty():
		set_voice.call(" ".join(parts))
