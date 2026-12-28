class_name DeskLayout
extends RefCounted
## Where the writer put the panels of the studio and how large they are,
## kept on this device. A tall window and a wide one are laid out apart.
## [codeblock]
## var layout := DeskLayout.load_saved()
## layout.move(true, DeskLayout.COMMANDS, SIDE_RIGHT)
## layout.save()
## [/codeblock]

const COMMANDS: String = "commands"
const INSPECTOR: String = "inspector"
const TIMELINE: String = "timeline"

const SIDE_NAMES: Dictionary[Side, String] = {SIDE_LEFT: "left", SIDE_TOP: "top", SIDE_RIGHT: "right", SIDE_BOTTOM: "bottom"}
## Where each panel may stand; its first is where it stands at first.
const WIDE_SIDES: Dictionary[String, Array] = {
	INSPECTOR: [SIDE_RIGHT, SIDE_LEFT], TIMELINE: [SIDE_BOTTOM, SIDE_TOP], COMMANDS: [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM],
}
const TALL_SIDES: Dictionary[String, Array] = {TIMELINE: [SIDE_BOTTOM, SIDE_TOP], COMMANDS: [SIDE_BOTTOM, SIDE_TOP]}
const INSPECTOR_WIDTH: float = 420.0
const LIBRARY_WIDTH: float = 430.0
const WIDTHS := Vector2(320.0, 800.0)
const TIMELINE_SCALES := Vector2(1.0, 3.0)

## Where it is kept; tests use a file of their own.
static var path: String = "user://studio_layout.json"

var inspector_width: float = INSPECTOR_WIDTH
var library_width: float = LIBRARY_WIDTH
## 1 is the smallest timeline.
var timeline_scale: float = 1.0

## Per window shape, the side of each panel; the last put at a side is the
## outermost there.
var _wide: Dictionary[String, Side] = {}
var _tall: Dictionary[String, Side] = {}


func _init() -> void:
	reset()


## A missing or broken file gives the layout of the beginning.
static func load_saved() -> DeskLayout:
	var layout := DeskLayout.new()
	if not FileAccess.file_exists(path):
		return layout
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return layout
	var data: Dictionary = json.data
	layout._read_sides(true, data.get("wide"))
	layout._read_sides(false, data.get("tall"))
	layout.set_inspector_width(_as_number(data.get("inspector_width"), INSPECTOR_WIDTH))
	layout.set_library_width(_as_number(data.get("library_width"), LIBRARY_WIDTH))
	layout.set_timeline_scale(_as_number(data.get("timeline_scale"), 1.0))
	return layout


func save() -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Studio: cannot save the layout: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({
		"wide": _write_sides(_wide), "tall": _write_sides(_tall), "inspector_width": inspector_width, "library_width": library_width, "timeline_scale": timeline_scale,
	}))


func reset() -> void:
	inspector_width = INSPECTOR_WIDTH
	library_width = LIBRARY_WIDTH
	timeline_scale = 1.0
	for is_wide: bool in [true, false]:
		var sides := _get_sides(is_wide)
		sides.clear()
		for panel: String in get_choices(is_wide):
			sides[panel] = get_choices(is_wide)[panel][0]


static func get_choices(is_wide: bool) -> Dictionary[String, Array]:
	return WIDE_SIDES if is_wide else TALL_SIDES


func get_side(is_wide: bool, panel: String) -> Side:
	return _get_sides(is_wide)[panel]


## The panels at a side, from the picture outwards.
func get_panels(is_wide: bool, side: Side) -> Array[String]:
	var sides := _get_sides(is_wide)
	return sides.keys().filter(func(panel: String) -> bool: return sides[panel] == side)


## Puts a panel at a side, outermost; false when it cannot stand there.
func move(is_wide: bool, panel: String, side: Side) -> bool:
	if not get_choices(is_wide).has(panel) or not get_choices(is_wide)[panel].has(side):
		return false
	var sides := _get_sides(is_wide)
	sides.erase(panel)
	sides[panel] = side
	return true


func set_inspector_width(width: float) -> void:
	inspector_width = clampf(width, WIDTHS.x, WIDTHS.y)


func set_library_width(width: float) -> void:
	library_width = clampf(width, WIDTHS.x, WIDTHS.y)


## The library opens beside its tabs, on the left when they lie across.
func get_library_side() -> Side:
	var side := get_side(true, COMMANDS)
	return side if side == SIDE_RIGHT else SIDE_LEFT


func set_timeline_scale(scale: float) -> void:
	timeline_scale = clampf(scale, TIMELINE_SCALES.x, TIMELINE_SCALES.y)


func _get_sides(is_wide: bool) -> Dictionary[String, Side]:
	return _wide if is_wide else _tall


# Panels in their saved order; what the file does not know stays in place.
func _read_sides(is_wide: bool, saved: Variant) -> void:
	if not saved is Array:
		return
	for entry: Variant in saved:
		if entry is Array and (entry as Array).size() == 2:
			var side: Variant = SIDE_NAMES.find_key(entry[1])
			if side != null:
				move(is_wide, str(entry[0]), side)


static func _write_sides(sides: Dictionary[String, Side]) -> Array:
	return sides.keys().map(func(panel: String) -> Array: return [panel, SIDE_NAMES[sides[panel]]])


static func _as_number(value: Variant, usual: float) -> float:
	return value if value is float and is_finite(value) else usual
