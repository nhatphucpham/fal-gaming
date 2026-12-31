class_name PropCatalog
extends RefCounted
## The store of props: things a script puts on the stage, into somebody's
## hands or on their back ("Đạo cụ: cây đàn ở Khiêm"). Every film can use
## all of them. A new one is a row here, its painter and its words in the
## vocabulary (`props`); see Docs/systems/props.md.
## [codeblock]
## PropCatalog.paint(&"prop.lute", brush, PropLook.new())
## [/codeblock]

const HAND: StringName = &"hold.hand"
const HUG: StringName = &"hold.hug"
const BACK: StringName = &"hold.back"


## Measures are those of the side rig: a grown person is 100 tall. The
## origin is where the thing touches the ground, in its middle.
class Row:
	extends RefCounted
	## func(brush: SideBrush, look: PropLook) -> void
	var paint: Callable
	## How far it reaches to each side together, and up.
	var size: Vector2
	## How it is carried unless the script says; empty for what stays where
	## it is.
	var hold_id: StringName = &""
	## The point of it that lies in the hand or against the chest, and how far
	## it then leans, in degrees.
	var grip := Vector2.ZERO
	var turn: float = 0.0
	## Lies on the ground, so its shape there depends on the way it is seen.
	var is_flat: bool = false
	## Part of the place: behind everything else, and faces the stage's side.
	var is_set: bool = false
	## Its painter draws it as a thing in space (PropLook.eye, `upright`), so it
	## turns with the view; others face us from wherever they are seen.
	var is_solid: bool = false
	## Scenery that runs across the way people go, or into the ground under it.
	var is_across: bool = false
	## Where something that is put on it stands.
	var top: float = 0.0
	## What people climb: how (StageClimbs), and its top, from its origin: from
	## where to where, and how high ("size.y").
	var climb_id: StringName = &""
	var ledge := Rect2()
	## Its light and how far that reaches; it is painted again and again.
	var glow := Color(0, 0, 0, 0)
	var glow_at := Vector2.ZERO
	var glow_radius: float = 0.0
	## Has parts that swing or spin, and is painted again and again too.
	var is_restless: bool = false
	## How long it takes to open; 0 for what does not.
	var open_seconds: float = 0.0
	## The file it came from; null for what is drawn by the app's own code.
	var pack: PropPack

	func _init(painter: Callable, measures: Vector2) -> void:
		paint = painter
		size = measures
		top = measures.y

	func carried(id: StringName, at: Vector2, lean: float = 0.0) -> Row:
		hold_id = id
		grip = at
		turn = lean
		return self

	func flat() -> Row:
		is_flat = true
		top = 0.0
		return self

	func scenery(stand_at: float = 0.0) -> Row:
		is_set = true
		top = stand_at
		return self

	func solid() -> Row:
		is_solid = true
		return self

	func across() -> Row:
		is_across = true
		return self

	func climbed(id: StringName, from: float, to: float, height: float) -> Row:
		climb_id = id
		ledge = Rect2(from, 0.0, to - from, height)
		return self

	func lit(color: Color, at: Vector2, radius: float) -> Row:
		glow = color
		glow_at = at
		glow_radius = radius
		return self

	func opens(seconds: float) -> Row:
		open_seconds = seconds
		return self

	func has_glow() -> bool:
		return glow_radius > 0.0

	## Around it, from its own origin.
	func get_rect() -> Rect2:
		var tall := size.y * PropLook.SIDE_LYING if is_flat else size.y
		return Rect2(-size.x / 2.0, -tall / 2.0 if is_flat else -tall, size.x, tall)


static var _rows: Dictionary[StringName, Row] = {}


static func has(id: StringName) -> bool:
	return _get_rows().has(id)


static func get_row(id: StringName) -> Row:
	return _get_rows()[id]


## For a prop from a file (PropPack).
static func put_row(id: StringName, row: Row) -> void:
	_get_rows()[id] = row


static func erase_row(id: StringName) -> void:
	_get_rows().erase(id)


static func list_ids() -> Array[StringName]:
	return _get_rows().keys()


## Paints it with its origin at the brush's own.
static func paint(id: StringName, brush: SideBrush, look: PropLook) -> void:
	_get_rows()[id].paint.call(brush, look)


static func _get_rows() -> Dictionary[StringName, Row]:
	if _rows.is_empty():
		_rows = {
			&"prop.lute": Row.new(PropInstruments.paint_lute, Vector2(32, 66)).carried(HUG, Vector2(0, -24), 24.0),
			&"prop.big_lute": Row.new(PropInstruments.paint_big_lute, Vector2(38, 82)).carried(HUG, Vector2(0, -30), 24.0),
			&"prop.wrapped_lute": Row.new(PropInstruments.paint_wrapped_lute, Vector2(34, 68)).carried(HUG, Vector2(0, -26), 24.0),
			&"prop.mat": Row.new(PropHousewares.paint_mat, Vector2(104, 64)).flat().solid().carried(HUG, Vector2.ZERO),
			&"prop.glass_vase": Row.new(PropHousewares.paint_vase, Vector2(16, 30)).carried(HAND, Vector2(0, -12)),
			&"prop.glass_shards": Row.new(PropHousewares.paint_shards, Vector2(44, 34)).flat().solid().carried(HAND, Vector2.ZERO),
			&"prop.oil_lamp": Row.new(PropHousewares.paint_lamp, Vector2(16, 26)).carried(HAND, Vector2(0, -25.5)).lit(Color("ffab45"), Vector2(0, -13.5), 78.0),
			&"prop.leaf_bowl": Row.new(PropHousewares.paint_leaf_bowl, Vector2(17, 9)).carried(HAND, Vector2(0, -1)),
			&"prop.moxa": Row.new(PropHousewares.paint_moxa, Vector2(18, 8)).carried(HAND, Vector2(0, -3.5), -12.0),
			&"prop.coins": Row.new(PropHousewares.paint_coins, Vector2(13, 20)).carried(HAND, Vector2(0, -19)),
			&"prop.brocade_coat": Row.new(PropPapers.paint_coat, Vector2(26, 8)).solid().carried(HUG, Vector2(0, -9), -4.0),
			&"prop.scroll": Row.new(PropPapers.paint_scroll, Vector2(20, 7)).carried(HAND, Vector2(0, -3), -14.0),
			&"prop.sealed_letter": Row.new(PropPapers.paint_letter, Vector2(19, 25)).carried(HAND, Vector2(0, -4), 4.0),
			&"prop.paper": Row.new(PropPapers.paint_page, Vector2(14, 18)).carried(HAND, Vector2(0, -16.5)).opens(0.5),
			&"prop.table": Row.new(PropMeal.paint_table, Vector2(46, SideBoard.HEIGHT)).solid(),
			&"prop.stool": Row.new(PropMeal.paint_stool, Vector2(22, SideBoard.STOOL_HEIGHT)).solid(),
			&"prop.meal": Row.new(PropMeal.paint_meal, Vector2(38, 14)).carried(HUG, Vector2(0, -1)),
			&"prop.rice_bowl": Row.new(PropMeal.paint_rice_bowl, Vector2(12, 9)).carried(HAND, Vector2(0, -0.5)),
			&"prop.book": Row.new(PropPapers.paint_book, Vector2(21, 7)).carried(HAND, Vector2(0, -2.6), -14.0),
			&"prop.plumeria": Row.new(PropYard.paint_plumeria, Vector2(210, 250)).scenery(),
			DisasterRoots.TREE: Row.new(PropYard.paint_hollow_tree, Vector2(340, 340)).scenery(),
			&"prop.stone_goat": Row.new(PropYard.paint_goat, Vector2(50, 60)).scenery(50.0).solid().climbed(StageClimbs.ON, -21.0, 9.0, 40.6),
			&"prop.plinth": Row.new(PropYard.paint_plinth, Vector2(50, 25)).scenery(25.0),
			&"prop.altar": Row.new(PropYard.paint_altar, Vector2(124, 78)).scenery(54.0).solid(),
			&"prop.locked_door": Row.new(PropYard.paint_door, Vector2(236, 168)).scenery().solid().opens(1.4),
			&"prop.stone_elephant": Row.new(PropClimb.paint_elephant, Vector2(94, 58)).scenery(44.0).solid().climbed(StageClimbs.ON, -36.0, 10.0, 44.0),
			&"prop.wall": Row.new(PropClimb.paint_wall, Vector2(24, 77)).scenery(76.0).solid().across().climbed(StageClimbs.OVER, -10.0, 10.0, 76.0),
			&"prop.cellar": Row.new(PropClimb.paint_cellar, Vector2(80, 50)).scenery().solid().across().climbed(StageClimbs.DOWN, -23.0, 24.0, 7.0),
			&"prop.wet_footprints": Row.new(PropYard.paint_footprints, Vector2(164, 34)).flat().solid(),
		}
	return _rows
