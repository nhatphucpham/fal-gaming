class_name PropPackReader
extends RefCounted
## Reads a prop's file (.falasset, JSON; see Docs/systems/prop_packs.md) and
## says in the user's words all that is wrong with it. A file with a problem
## gives no pack, so whoever has one may trust it.
## [codeblock]
## var reading := PropPackReader.read(FileAccess.get_file_as_string(path))
## if reading.pack == null:
##     print(reading.problems)
## [/codeblock]

const FORMAT: int = 1
## Of a file, of a view's stages, of a stage's steps.
const MAX_BYTES: int = 8 << 20
const MAX_FRAMES: int = 48
const MAX_STROKES: int = 2000
const MAX_SIZE: float = 1000.0
const MAX_OFF: float = 4000.0
## Names a script's line would read as something else.
const LONGEST_NAME: int = 40
const HOLD_IDS: Dictionary[String, StringName] = {"hand": PropCatalog.HAND, "arms": PropCatalog.HUG}
const HAND_KINDS: Dictionary[String, SideHold.Kind] = {
	"flat": SideHold.Kind.FLAT, "cup": SideHold.Kind.CUP, "fist": SideHold.Kind.FIST, "pinch": SideHold.Kind.PINCH, "hook": SideHold.Kind.HOOK,
}

var pack: PropPack
var problems: Array[String] = []

var _made := PropPack.new()


static func read(text: String) -> PropPackReader:
	var reader := PropPackReader.new()
	reader._read(text)
	if reader.problems.is_empty():
		reader.pack = reader._made
	return reader


func _read(text: String) -> void:
	if text.length() > MAX_BYTES:
		_problem("tệp", "lớn quá %d MB" % (MAX_BYTES >> 20))
		return
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		_problem("tệp", "không phải tệp đồ vật (.falasset)")
		return
	var data: Dictionary = json.data
	if data.get("format") != float(FORMAT):
		_problem("format", "bản app này chỉ đọc được đồ vật dạng %d" % FORMAT)
		return
	_made.text = text
	_read_names(data)
	_made.size = _get_vector(data, "size", "")
	if _made.size.x <= 0.0 or _made.size.y <= 0.0 or maxf(_made.size.x, _made.size.y) > MAX_SIZE:
		_problem("size", "cỡ phải lớn hơn 0 và không quá %d" % int(MAX_SIZE))
	_made.top = _get_number(data, "top", "", _made.size.y)
	_made.main_color = _get_color(data.get("color"), "color")
	for color: Variant in _get_list(data, "colors", "", true):
		_made.colors.append(_get_color(color, "colors"))
	_made.open_seconds = _get_number(data, "open_seconds", "", 0.0)
	_read_views(data)
	if data.has("hold"):
		_read_holds(_get_table(data, "hold", ""))
	if data.has("glow"):
		var glow := _get_table(data, "glow", "")
		_made.glow = _get_color(glow.get("color"), "glow.color")
		_made.glow_at = _get_vector(glow, "at", "glow.")
		_made.glow_radius = _get_number(glow, "radius", "glow.", 0.0)


func _read_names(data: Dictionary) -> void:
	var id := RegEx.create_from_string("^prop\\.[a-z][a-z0-9_]*$")
	if not data.get("id") is String or id.search(data["id"]) == null:
		_problem("id", "phải có dạng \"prop.ten_mon\"")
	else:
		_made.id = StringName(data["id"])
	for value: Variant in _get_list(data, "names", ""):
		var name := str(value).strip_edges().to_lower()
		if name == "" or name.length() > LONGEST_NAME or name.contains("\n") or name.contains(",") or name.contains(":"):
			_problem("names", "tên \"%s\" không viết được trong kịch bản" % name.left(LONGEST_NAME))
		_made.names.append(name)
	if _made.names.is_empty():
		_problem("names", "cần ít nhất một tên gọi")


# --- Drawings ---

func _read_views(data: Dictionary) -> void:
	var views := _get_table(data, "views", "")
	for key: String in views:
		if not PropPack.STANDING.has(StringName(key)):
			_problem("views." + key, "không có góc này")
			continue
		_made.views[StringName(key)] = _read_view(views, key, "views.")
	if not _made.views.has(PropPack.SIDE):
		_problem("views.side", "món nào cũng phải có hình nhìn ngang")
	for field: String in ["held", "held_above"]:
		var turned: Dictionary[int, PropPack.View] = {}
		var table := _get_table(data, field, "", true)
		for key: String in table:
			if not key.is_valid_int() or absi(key.to_int()) > 180:
				_problem("%s.%s" % [field, key], "góc phải là số độ")
				continue
			turned[key.to_int()] = _read_view(table, key, field + ".")
		_made.set(field, turned)


func _read_view(table: Dictionary, key: String, path: String) -> PropPack.View:
	var view := PropPack.View.new()
	var data := _get_table(table, key, path)
	var at := path + key
	var frames := _get_list(data, "frames", at + ".")
	if frames.is_empty() or frames.size() > MAX_FRAMES:
		_problem(at + ".frames", "cần từ 1 đến %d hình" % MAX_FRAMES)
	for index: int in frames.size():
		view.frames.append(_read_strokes(frames[index], "%s.frames[%d]" % [at, index]))
	view.over = _read_strokes(data.get("over", []), at + ".over")
	return view


func _read_strokes(value: Variant, path: String) -> Array[PropPack.Stroke]:
	var strokes: Array[PropPack.Stroke] = []
	if not value is Array or value.size() > MAX_STROKES:
		_problem(path, "phải là danh sách không quá %d nét" % MAX_STROKES)
		return strokes
	var clips := 0
	for index: int in value.size():
		var at := "%s[%d]" % [path, index]
		if not value[index] is Dictionary:
			_problem(at, "phải là một nét vẽ")
			continue
		var stroke := _read_stroke(value[index], at + ".")
		if stroke == null:
			continue
		clips += int(stroke.kind == PropPack.Kind.CLIP) - int(stroke.kind == PropPack.Kind.UNCLIP)
		if clips < 0:
			_problem(at, "đóng một khuôn cắt chưa mở")
			clips = 0
			continue
		strokes.append(stroke)
	if clips > 0:
		_problem(path, "còn %d khuôn cắt chưa đóng" % clips)
	return strokes


func _read_stroke(data: Dictionary, path: String) -> PropPack.Stroke:
	var stroke := PropPack.Stroke.new()
	if data.has("unclip"):
		stroke.kind = PropPack.Kind.UNCLIP
		return stroke
	if data.has("swing") or data.has("spin"):
		stroke.kind = PropPack.Kind.SWING if data.has("swing") else PropPack.Kind.SPIN
		stroke.parts = _read_strokes(data.get("swing", data.get("spin")), path + "parts")
		stroke.pivot = _get_vector(data, "at", path)
		stroke.degrees = _get_number(data, "degrees", path, 0.0)
		stroke.seconds = _get_number(data, "seconds", path, 0.0)
		if stroke.seconds <= 0.0:
			_problem(path + "seconds", "phải lớn hơn 0")
		_made.is_restless = true
		return stroke
	stroke.points = _get_points(data, path)
	if data.has("fill"):
		stroke.kind = PropPack.Kind.FILL
		stroke.colors.append(_get_tint(data["fill"], path + "fill"))
	elif data.has("gradient"):
		_read_gradient(stroke, data, path)
	elif data.has("line"):
		stroke.kind = PropPack.Kind.LINE
		stroke.colors.append(_get_tint(data["line"], path + "line"))
		stroke.width = _get_number(data, "width", path, 1.0)
		stroke.is_closed = data.get("closed") == true
	elif data.has("ink"):
		stroke.kind = PropPack.Kind.INK
		stroke.width = _get_number(data, "ink", path, 0.0)
	elif data.has("clip"):
		stroke.kind = PropPack.Kind.CLIP
	else:
		_problem(path, "không biết loại nét này")
		return null
	if stroke.points.size() < (2 if stroke.kind == PropPack.Kind.LINE else 3):
		_problem(path + "points", "thiếu điểm")
	return stroke


func _read_gradient(stroke: PropPack.Stroke, data: Dictionary, path: String) -> void:
	stroke.kind = PropPack.Kind.GRADIENT
	for color: Variant in _get_list(data, "gradient", path):
		stroke.colors.append(_get_tint(color, path + "gradient"))
	stroke.from = _get_vector(data, "from", path)
	stroke.to = _get_vector(data, "to", path)
	for offset: Variant in _get_list(data, "offsets", path):
		stroke.offsets.append(float(offset) if offset is float else 0.0)
	if stroke.colors.size() < 2 or stroke.offsets.size() != stroke.colors.size():
		_problem(path + "offsets", "mỗi màu cần một mốc")


# --- Holds ---

func _read_holds(data: Dictionary) -> void:
	if not HOLD_IDS.has(data.get("with")):
		_problem("hold.with", "phải là một trong: %s" % ", ".join(HOLD_IDS.keys()))
		return
	_made.hold_id = HOLD_IDS[data["with"]]
	_made.grip = _get_vector(data, "grip", "hold.")
	for build: StringName in SideHold.BUILDS:
		if build != SideHold.ANYBODY and not data.has(String(build)):
			continue
		var table := _get_table(data, build, "hold.")
		var path := "hold.%s." % build
		_made.holds[build] = [_read_hold(table, "carried", path), _read_hold(table, "used", path)]


func _read_hold(table: Dictionary, key: String, path: String) -> SideHold:
	var data := _get_table(table, key, path)
	var at := path + key + "."
	var hands: Array[SideHold.Hand] = []
	for side: String in ["near", "far"]:
		hands.append(_read_hand(_get_table(data, side, at), at + side + ".") if data.has(side) else null)
	if hands[0] == null and hands[1] == null:
		_problem(at + "near", "cần ít nhất một bàn tay")
	var hold := SideHold.new(SideHold.Shape.ROUND, _get_space(data, "at", at), Vector2.ZERO, hands[0], hands[1])
	hold.is_hanging = data.get("hanging") == true
	hold.is_on_arms = data.get("over_arms") == true
	return hold


func _read_hand(data: Dictionary, path: String) -> SideHold.Hand:
	if not HAND_KINDS.has(data.get("kind")):
		_problem(path + "kind", "phải là một trong: %s" % ", ".join(HAND_KINDS.keys()))
		return null
	var fingers := _get_space(data, "fingers", path)
	var palm := _get_space(data, "palm", path)
	if fingers.cross(palm).is_zero_approx():
		_problem(path + "palm", "lòng bàn tay và ngón tay phải khác hướng")
		return null
	var hand := SideHold.Hand.new(HAND_KINDS[data["kind"]], _get_space(data, "at", path), fingers, palm, _get_number(data, "gap", path, 1.0))
	if data.has("elbow"):
		hand.elbow = _get_space(data, "elbow", path)
	return hand


# --- Fields ---

func _problem(path: String, what: String) -> void:
	problems.append("%s: %s." % [path, what])


func _get_table(data: Dictionary, key: String, path: String, is_optional: bool = false) -> Dictionary:
	if data.get(key) is Dictionary:
		return data[key]
	if data.has(key) or not is_optional:
		_problem(path + key, "phải là một nhóm")
	return {}


func _get_list(data: Dictionary, key: String, path: String, is_optional: bool = false) -> Array:
	if data.get(key) is Array:
		return data[key]
	if data.has(key) or not is_optional:
		_problem(path + key, "phải là một danh sách")
	return []


func _get_number(data: Dictionary, key: String, path: String, usual: float) -> float:
	if not data.has(key):
		return usual
	if data[key] is float and is_finite(data[key]) and absf(data[key]) <= MAX_OFF:
		return data[key]
	_problem(path + key, "phải là một số")
	return usual


func _get_numbers(data: Dictionary, key: String, path: String) -> PackedFloat32Array:
	var numbers := PackedFloat32Array()
	for value: Variant in _get_list(data, key, path):
		if not value is float or not is_finite(value) or absf(value) > MAX_OFF:
			_problem(path + key, "chỉ gồm các số")
			return []
		numbers.append(value)
	return numbers


func _get_vector(data: Dictionary, key: String, path: String) -> Vector2:
	var numbers := _get_numbers(data, key, path)
	if numbers.size() == 2:
		return Vector2(numbers[0], numbers[1])
	_problem(path + key, "cần 2 số")
	return Vector2.ZERO


func _get_space(data: Dictionary, key: String, path: String) -> Vector3:
	var numbers := _get_numbers(data, key, path)
	if numbers.size() == 3:
		return Vector3(numbers[0], numbers[1], numbers[2])
	_problem(path + key, "cần 3 số")
	return Vector3.ZERO


# One number after the other: x, y, x, y.
func _get_points(data: Dictionary, path: String) -> PackedVector2Array:
	var numbers := _get_numbers(data, "points", path)
	var points := PackedVector2Array()
	if numbers.size() % 2 != 0:
		_problem(path + "points", "lẻ một số")
		return points
	for index: int in range(0, numbers.size(), 2):
		points.append(Vector2(numbers[index], numbers[index + 1]))
	return points


func _get_color(value: Variant, path: String) -> Color:
	if value is String and Color.html_is_valid(value):
		return Color.html(value)
	_problem(path, "phải là mã màu như \"#9a5f36\"")
	return Color.BLACK


# "#rrggbb", "main", "main-0.3" or "main+0.15".
func _get_tint(value: Variant, path: String) -> PropPack.Tint:
	const MAIN: String = "main"
	var tint := PropPack.Tint.new()
	if value is String and value.begins_with(MAIN):
		var shift: String = value.substr(MAIN.length())
		tint.is_main = true
		if shift != "":
			if not shift.is_valid_float() or absf(shift.to_float()) > 1.0:
				_problem(path, "độ đậm nhạt phải từ -1 đến +1")
			tint.shift = clampf(shift.to_float(), -1.0, 1.0)
		return tint
	tint.color = _get_color(value, path)
	return tint
