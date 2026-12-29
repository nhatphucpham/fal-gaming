class_name SideFx
extends RefCounted
## One effect a clip's key sets off: dust, a slab of rock, a stone fist. Keys
## name it as [kind, x, y, towards, size] in their "fx" option, x from the
## body; how it looks and for how long is a row of `KINDS`. A new kind is a
## row there and a function that paints it.
## [codeblock]
## var fx := SideFx.new(&"pillar", Vector2(24.0, 0.0))
## fx.age += 1.0
## SideFx.paint(canvas, fx, true)
## [/codeblock]


class Kind:
	extends RefCounted
	## In frames at 60 a second.
	var life: float
	## func(canvas: ShapeCanvas, fx: SideFx, is_front: bool): around (0, 0).
	var paint: Callable

	func _init(frames: float, painter: Callable) -> void:
		life = frames
		paint = painter


static var _kinds: Dictionary[StringName, Kind] = {
	&"dust": Kind.new(20.0, SidePuffFx.paint), &"puff": Kind.new(20.0, SidePuffFx.paint),
	&"gust": Kind.new(18.0, SidePuffFx.paint), &"stomp": Kind.new(16.0, SidePuffFx.paint_stomp),
	&"swing": Kind.new(8.0, SideGlintFx.paint_swing), &"click": Kind.new(12.0, SideGlintFx.paint_click), &"clang": Kind.new(18.0, SideGlintFx.paint_clang), &"pierce": Kind.new(9.0, SideGlintFx.paint_pierce), &"glint": Kind.new(22.0, SideGlintFx.paint_glint),
	&"steam": Kind.new(54.0, SideGlintFx.paint_steam),
	&"blow": Kind.new(60.0, SideStoneFx.paint_blow), &"gravity": Kind.new(60.0, SideStoneFx.paint_gravity),
	&"spikes": Kind.new(42.0, SideStoneFx.paint_spikes), &"pillar": Kind.new(42.0, SideStoneFx.paint_pillar),
	&"fissure": Kind.new(60.0, SideStoneFx.paint_fissure), &"sand": Kind.new(17.0, SideStoneFx.paint_sand), &"giant": Kind.new(80.0, SideStoneFist.paint),
	&"tiger": Kind.new(62.0, SideTigerFx.paint_strike), &"tiger_shadow": Kind.new(40.0, SideTigerFx.paint_shadow),
	&"gale": Kind.new(60.0, SideSwordFx.paint_gale), &"aura": Kind.new(110.0, SideSwordFx.paint_aura), &"shards": Kind.new(34.0, SideSwordFx.paint_shards), &"quake": Kind.new(26.0, SideSwordFx.paint_quake),
	&"flash": Kind.new(14.0, SideMagicFx.paint_flash), &"charge": Kind.new(60.0, SideMagicFx.paint_charge), &"trace": Kind.new(59.0, SideMagicFx.paint_trace),
	&"rune": Kind.new(80.0, SideMagicFx.paint_rune), &"slam": Kind.new(34.0, SideMagicFx.paint_slam), &"embers": Kind.new(26.0, SideMagicFx.paint_embers),
}

var kind: StringName
## In the figure's space, as far as the figure had travelled then.
var at: Vector2
var travel: float = 0.0
## 1 ahead, -1 back, 0 neither.
var towards: float = 0.0
var size: float = 1.0
## Radians; of a blow.
var angle: float = 0.0
## A stomp's other foot, from `at`.
var other_foot: float = 0.0
## What a trace drew, from `at`.
var path := PackedVector2Array()
## In frames.
var age: float = 0.0
## The same scatter every time the clip plays.
var seed_number: int = 0


func _init(kind_id: StringName, place: Vector2) -> void:
	kind = kind_id
	at = place


static func has_kind(kind_id: StringName) -> bool:
	return _kinds.has(kind_id)


func is_over() -> bool:
	return age >= _kinds[kind].life


## Draws around (0, 0) of the canvas's transform.
static func paint(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	_kinds[fx.kind].paint.call(canvas, fx, is_front)


## The same number between 0 and 1 for the same `number`, always.
static func scatter(number: float) -> float:
	return fposmod(sin(number * 127.1 + 11.7) * 43758.5453, 1.0)
