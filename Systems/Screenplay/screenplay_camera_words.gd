class_name ScreenplayCameraWords
extends RefCounted
## What a "Máy quay:" line says besides the shot and whom it is of: from
## where the camera looks, how it moves, whether it cuts, how much closer it
## is and how far beside. The parts come in any order, with or without
## commas between them; reading and writing them is here, so the parser and
## the writer stay in step.
## [codeblock]
## Máy quay: cận mắt Lan, từ trước mặt, đẩy vào trong 3 giây, cắt thẳng, phóng 1.3, lệch 10 -5
## [/codeblock]

const KEEP: StringName = &"shot.keep"
const PROP: StringName = &"shot.prop"
## Shots that were moves before there were any; nothing can be added to them.
const PLAIN_SHOTS: Dictionary[StringName, StringName] = {&"shot.push": &"move.push", &"shot.shake": &"move.shake"}
## Seen from its side only: animals have no front or back drawn.
const TURNED_ANGLES: Array[StringName] = [&"angle.front", &"angle.behind"]
const LEAST_ZOOM: float = 0.4
const MOST_ZOOM: float = 4.0
const MOST_SHIFT: float = 50.0
const CUT: String = "cắt thẳng"

static var _zoom_pattern := RegEx.create_from_string("^phóng (\\d+(?:[.,]\\d+)?)(?= |,|$)")
static var _shift_pattern := RegEx.create_from_string("^lệch (-?\\d+(?:[.,]\\d+)?) (-?\\d+(?:[.,]\\d+)?)(?= |,|$)")
static var _cut_pattern := RegEx.create_from_string("^cắt(?: thẳng)?(?= |,|$)")


## Takes one part off the start of `text` into `cue` and returns what is
## left; the same text when it starts with something else.
static func read_part(cue: ScreenplayCue, text: String, words: ScreenplayVocabulary) -> String:
	var lower := text.to_lower()
	var zoom := _zoom_pattern.search(lower)
	if zoom != null:
		cue.zoom = clampf(_to_number(zoom.get_string(1)), LEAST_ZOOM, MOST_ZOOM)
		return text.substr(zoom.get_end())
	var shift := _shift_pattern.search(lower)
	if shift != null:
		cue.shift = Vector2(_to_number(shift.get_string(1)), _to_number(shift.get_string(2))).clampf(-MOST_SHIFT, MOST_SHIFT)
		return text.substr(shift.get_end())
	var cut := _cut_pattern.search(lower)
	if cut != null:
		cue.is_cut = true
		return text.substr(cut.get_end())
	if cue.id == PROP and cue.prop_id == &"":
		var prop := words.match_start(words.props, text)
		if not prop.is_empty():
			cue.prop_id = prop["id"]
			return prop["rest"]
	# The longest wins: "lia trái" is a move, "lia" a shot. The first thing
	# said is a shot when it may be both.
	var best := {}
	var field := &""
	for table: Array in [[&"id", words.shots], [&"angle_id", words.angles], [&"move_id", words.camera_moves]]:
		var found := words.match_start(table[1], text)
		var is_free: bool = cue.get(table[0]) == &"" or (table[0] == &"id" and cue.move_id == &"" and PLAIN_SHOTS.has(cue.id))
		if not found.is_empty() and is_free and (best.is_empty() or (found["phrase"] as String).length() > (best["phrase"] as String).length()):
			best = found
			field = table[0]
	if best.is_empty():
		return text
	if field == &"id" and cue.id != &"":
		cue.move_id = PLAIN_SHOTS[cue.id]
	cue.set(field, best["id"])
	return best["rest"]


## What is wrong with the whole, or "". `is_animal`: the target is one, or
## rides one. Makes a shot of what is a move by now.
static func settle(cue: ScreenplayCue, is_animal: bool) -> String:
	var is_plain := cue.angle_id == &"" and cue.move_id == &"" and not cue.is_cut and cue.zoom == 1.0 and cue.shift == Vector2.ZERO
	if cue.id == &"" and is_plain:
		return "máy quay cần một cỡ cảnh, một góc hoặc một chuyển động, ví dụ \"Máy quay: cận mặt Lan, từ trước mặt\"."
	if cue.id == PROP and cue.prop_id == &"":
		return "cận đạo cụ nào? Ví dụ \"Máy quay: cận đạo cụ cây đàn\"."
	if PLAIN_SHOTS.has(cue.id) and not is_plain:
		if cue.move_id != &"":
			return "một lần quay chỉ có một chuyển động máy."
		cue.move_id = PLAIN_SHOTS[cue.id]
		cue.id = KEEP
	if cue.id == &"":
		cue.id = KEEP
	if cue.id == &"shot.auto" and not is_plain:
		return "\"tự động\" để máy quay tự chọn, nên không đi kèm góc hay chuyển động."
	if is_animal and TURNED_ANGLES.has(cue.angle_id):
		return "%s là con vật hoặc đang cưỡi ngựa nên chỉ quay được từ bên cạnh, từ trên hoặc từ dưới." % cue.target
	return ""


## The parts of `cue` as words, each after a comma; `say` is
## func(table: Dictionary, id: StringName) -> String.
static func write(cue: ScreenplayCue, words: ScreenplayVocabulary, say: Callable) -> String:
	var parts: PackedStringArray = [""]
	if cue.angle_id != &"":
		parts.append("từ " + say.call(words.angles, cue.angle_id))
	if cue.move_id != &"":
		parts.append(say.call(words.camera_moves, cue.move_id))
	if cue.is_cut:
		parts.append(CUT)
	if cue.zoom != 1.0:
		parts.append(write_zoom(cue.zoom))
	if cue.shift != Vector2.ZERO:
		parts.append(write_shift(cue.shift))
	return ", ".join(parts)


static func write_zoom(zoom: float) -> String:
	return "phóng " + String.num(zoom, 2)


static func write_shift(shift: Vector2) -> String:
	return "lệch %s %s" % [String.num(shift.x, 1), String.num(shift.y, 1)]


static func _to_number(text: String) -> float:
	return text.replace(",", ".").to_float()
