class_name SideProps
extends RefCounted
## Things a figure uses besides a weapon: a book or a letter (SideReading), a fan, a brush, a cup, the
## sheet it wrote on, rice (SideMeal), a toy (SideToys), and the desk or tea table before it. The pose says
## which (PROP, TABLE); the thing lies in the near hand and points where
## a sword's blade would. A new one is a row in `_held` and its painter.
## [codeblock]
## pose.v[SidePose.PROP] = SideProps.Held.BOOK
## [/codeblock]

## What a hand holds; a bun has one bite less for every step above BUN, up
## to three (LAST_BITE).
enum Held { NOTHING, BOOK, FAN, BRUSH, CUP, SHEET, STICK, PINWHEEL, LEAF_FAN, INCENSE, BETEL, NEEDLE, HANDKERCHIEF, BOWL, BUN, LETTER = 18, RICE, PAPER, CLOTH, ROPE, ROOT }
## BOARD is bare, with a stool; as SET goes on to 2, a meal is laid on it.
enum Table { NONE, DESK, TEA, BENCH, BRAZIER, BOARD }

const LAST_BITE: int = Held.BUN + 3

## The reference's units on a body whose legs are the clips' size; things
## are made to measure for the others.
const SIZE: float = 0.962

const _PAPER := Color("fff6df")
const _WOOD := Color("7a4a35")
const _BRISTLES := Color("2b2038")
const _CHINA := Color("eaf6f0")

static var _held: Dictionary[int, Callable] = {
	Held.FAN: _paint_fan, Held.BRUSH: _paint_brush, Held.CUP: _paint_cup, Held.LEAF_FAN: SideHousewares.paint_leaf_fan,
	Held.INCENSE: SideHousewares.paint_incense, Held.BETEL: SideHousewares.paint_betel, Held.HANDKERCHIEF: SideHousewares.paint_handkerchief,
}


## Before the figure is painted: what it sits on, and a table it turned
## away from; under it, what it draws on the ground.
static func paint_behind(brush: SideBrush, s: SideSubject) -> void:
	SideToys.paint_sketch(brush, s)
	if s.carried != null and s.carried.is_behind(s):
		SidePropHand.paint_all(brush, s, SidePropHand.Part.BEHIND, [SideRig.FAR, SideRig.NEAR])
		s.carried.paint(brush, s)
		SidePropHand.paint_all(brush, s, SidePropHand.Part.AHEAD, [SideRig.FAR, SideRig.NEAR])
		s.carried.paint_over(brush, s)
	if s.is_plain:
		return
	if _has_table(s):
		_paint_furniture_behind(brush, s)
	if int(s.v[SidePose.PROP]) == Held.RICE and _hides_far_hand(s) and _is_free(s):
		SideMeal.paint_bowl(brush, s)


# Seen from behind, the body is before what the far hand holds.
static func _hides_far_hand(s: SideSubject) -> bool:
	const FROM: float = -0.3
	return s.frame.is_flat and s.frame.sine < FROM


static func _paint_furniture_behind(brush: SideBrush, s: SideSubject) -> void:
	if s.v[SidePose.TABLE] == Table.BENCH:
		if not s.is_full:
			SideBench.paint(brush, s)
		else:
			SideLap.paint_bench(brush, s)
		return
	if s.v[SidePose.TABLE] == Table.BOARD:
		if SideBoard.is_behind(s):
			SideBoard.paint_table(brush, s)
		SideBoard.paint_stool(brush, s)
		return
	if s.v[SidePose.TABLE] == Table.TEA:
		SideFurniture.paint_stool(brush, s)
	if s.is_full and s.is_front:
		return # It stands before the figure: paint_front.
	if s.is_full:
		SideFurniture.paint_end_on(brush, s)
	elif s.is_back:
		SideFurniture.paint_table(brush, s)


## Between the body and the near arm.
static func paint_middle(brush: SideBrush, s: SideSubject) -> void:
	_paint_middle(brush, s)
	if s.before_arm.is_valid():
		s.before_arm.call()


static func _paint_middle(brush: SideBrush, s: SideSubject) -> void:
	SideLoadPainter.paint(brush, s, SideLoadPainter.Place.MIDDLE)
	if s.is_plain or s.is_full:
		return
	if s.carried != null and not s.carried.is_on_back() and not s.carried.is_behind(s):
		SidePropHand.paint_all(brush, s, SidePropHand.Part.BEHIND, [s.far, s.near])
		s.carried.paint(brush, s)
		SidePropHand.paint_all(brush, s, SidePropHand.Part.AHEAD, [s.far])
		if s.frame.held == null:
			s.carried.paint_over(brush, s)
	if _has_table(s) and s.v[SidePose.TABLE] == Table.BOARD:
		if not SideBoard.is_behind(s):
			SideBoard.paint_table(brush, s)
	elif _has_table(s) and s.v[SidePose.TABLE] != Table.BENCH:
		SideFurniture.paint_table(brush, s)
	SideDeeds.paint_bandage(brush, s)
	paint_held(brush, s)


## Seen from the front, over the body and under the forearms.
static func paint_before_arms(brush: SideBrush, s: SideSubject) -> void:
	if s.frame.held != null and s.is_front and s.is_full and not s.is_plain and not s.frame.held.hold.is_on_arms and not s.carried.is_behind(s):
		_paint_carried(brush, s)


static func _paint_carried(brush: SideBrush, s: SideSubject) -> void:
	SidePropHand.paint_all(brush, s, SidePropHand.Part.BEHIND, [SideRig.FAR, SideRig.NEAR])
	s.carried.paint(brush, s)


## Over everything.
static func paint_front(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain:
		return
	if s.is_full and s.is_front and _has_table(s) and s.v[SidePose.TABLE] != Table.BENCH:
		SideFurniture.paint_end_on(brush, s)
	if s.frame.held != null:
		if s.is_above or s.carried.is_behind(s):
			pass # AbovePainter has painted it among the arms, or paint_behind.
		elif s.is_front and s.is_full:
			if s.frame.held.hold.is_on_arms:
				_paint_carried(brush, s)
			SidePropHand.paint_all(brush, s, SidePropHand.Part.AHEAD, [SideRig.FAR, SideRig.NEAR])
			s.carried.paint_over(brush, s)
		elif not s.is_full:
			SidePropHand.paint_all(brush, s, SidePropHand.Part.AHEAD, [s.near])
			s.carried.paint_over(brush, s)
	elif s.carried != null and s.is_full and s.carried.is_on_back() == s.is_back:
		s.carried.paint(brush, s)
		s.carried.paint_over(brush, s)
	if s.v[SidePose.PROP] == Held.PINWHEEL and _is_free(s):
		SideToys.paint_sails(brush, s)
	if not s.is_front:
		return
	if s.v[SidePose.PROP] == Held.SHEET:
		_paint_sheet(brush, s)
	elif s.is_full:
		paint_held(brush, s)


static func _has_table(s: SideSubject) -> bool:
	return s.v[SidePose.TABLE] != Table.NONE and s.v[SidePose.SET] > 0.02


## What the near hand holds, but for a weapon.
static func paint_held(brush: SideBrush, s: SideSubject) -> void:
	var prop := int(s.v[SidePose.PROP])
	if prop == Held.NEEDLE:
		SideHousewares.paint_needle(brush, s)
		return
	if not _is_free(s):
		return
	if prop == Held.STICK or prop == Held.PINWHEEL:
		SideToys.paint(brush, s)
	elif SideReading.is_read(prop):
		SideReading.paint(brush, s)
	elif prop == Held.RICE:
		if _hides_far_hand(s):
			SideMeal.paint_chopsticks(brush, s)
		else:
			SideMeal.paint(brush, s)
	elif prop >= Held.PAPER:
		SideDeeds.paint(brush, s, prop)
	elif prop >= Held.BOWL and prop <= LAST_BITE:
		SideFood.paint(brush, s, prop)
	if _held.has(prop):
		_held[prop].call(brush, _get_place(s), s.v[SidePose.USE])


# In the near palm, pointing where a blade would.
static func _get_place(s: SideSubject) -> Transform2D:
	var angle := deg_to_rad(90.0 - s.v[SidePose.L] - s.v[SidePose.GRIP]) + s.frame.rotation
	var way := Vector2.from_angle(angle) * Vector2(s.frame.face, 1.0)
	return Transform2D(way, Vector2(-way.y, way.x) * s.frame.face, s.joint(SideRig.HA, SideRig.NEAR)).scaled_local(Vector2(SIZE, SIZE))


## There is something in the near hand besides a weapon.
static func is_held(s: SideSubject) -> bool:
	return s.v[SidePose.PROP] > 0.0 and _is_free(s)


## Whether that one keeps the far hand busy too.
static func takes_both(prop: int) -> bool:
	return prop == Held.RICE or prop == Held.SHEET or prop >= Held.PAPER or SideReading.is_read(prop)


# A weapon in the near hand leaves no room; a cane that stands alone does.
static func _is_free(s: SideSubject) -> bool:
	return (not s.has_spear or s.v[SidePose.LOOSE] > 0.0) and s.v[SidePose.SHEATHED] > 0.0


# Paper on ribs that spread round the pin in the palm.
static func _paint_fan(brush: SideBrush, place: Transform2D, use: float) -> void:
	const REACH: float = 18.5
	const FOLDS: int = 14
	const SPREAD: float = 2.06
	if use < 0.06:
		brush.draw(place * SideBrush.limb(Vector2(-2, 0), Vector2(REACH - 1.0, 0), 1.0, 1.4), _WOOD)
		return
	var ray := func(share: float, reach: float) -> Vector2: return place * (Vector2.from_angle(SPREAD * use * (share - 0.5)) * REACH * reach)
	var rim := PackedVector2Array()
	var root := PackedVector2Array()
	for index: int in FOLDS + 1:
		rim.append(ray.call(float(index) / FOLDS, 1.0 - (index % 2) * 0.032))
		root.append(ray.call(1.0 - float(index) / FOLDS, 0.46))
	for rib: int in 8:
		brush.trim(PackedVector2Array([place.origin, ray.call(rib / 7.0, 0.5)]), _WOOD.lightened(0.2), 1.0)
	brush.draw(rim + root, Color("fff8e6"))
	for index: int in range(0, FOLDS, 2):
		var a := float(index) / FOLDS
		var b := float(index + 1) / FOLDS
		brush.fill(PackedVector2Array([ray.call(a, 0.47), ray.call(a, 0.98), ray.call(b, 0.97), ray.call(b, 0.47)]), Color(0.47, 0.38, 0.31, 0.16))
	brush.trim(ShapeCanvas.smooth([ray.call(0.12, 0.96), ray.call(0.3, 0.76), ray.call(0.52, 0.7), ray.call(0.74, 0.8)], 8), Color("5b4152"), 1.0)
	for flower: Vector2 in [Vector2(0.3, 0.88), Vector2(0.44, 0.62), Vector2(0.56, 0.82), Vector2(0.7, 0.66), Vector2(0.8, 0.88)]:
		brush.fill(SideBrush.dot(ray.call(flower.x, flower.y), 1.25), Color("e8607a"))
	for edge: float in [0.0, 1.0]:
		var guard := PackedVector2Array([place.origin, ray.call(edge, 1.0)])
		brush.line_around(guard, 1.3, 1.3)
		brush.trim(guard, _WOOD, 1.3)


static func _paint_brush(brush: SideBrush, place: Transform2D, _use: float) -> void:
	brush.add(place * SideBrush.limb(Vector2(-11, 0), Vector2(6, 0), 0.75, 0.75), Color("c98d4e"))
	brush.add(place * SideBrush.limb(Vector2(6, 0), Vector2(11, 0), 1.25, 0.15), _BRISTLES)
	brush.flush()


# Stands upright whatever the hand does, and tips to the mouth with `use`.
static func _paint_cup(brush: SideBrush, place: Transform2D, use: float) -> void:
	const TIP: float = 0.7
	var face := signf(place.determinant())
	var cup := Transform2D(0.0, place.origin + Vector2(3.2 * face, -1.6)) * Transform2D(Vector2(face * SIZE, 0), Vector2(0, SIZE), Vector2.ZERO) * Transform2D(-TIP * use, Vector2.ZERO)
	brush.add(cup * ShapeCanvas.smooth([Vector2(3.2, -2.4), Vector2(2.8, 0.6), Vector2(1.4, 2.2), Vector2(-1.4, 2.2), Vector2(-2.8, 0.6), Vector2(-3.2, -2.4)], 8), _CHINA)
	brush.shade_area(cup * PackedVector2Array([Vector2(-4, -3), Vector2(-1.6, -3), Vector2(-1.0, 0.6), Vector2(0, 3), Vector2(-4, 3)]), Color("a9cfc4"))
	brush.flush()
	brush.trim(cup * PackedVector2Array([Vector2(-2.8, -1), Vector2(2.8, -1)]), Color("4c8fb4"), 0.8)


# Held up by its upper corners; the word reads right whichever way the
# figure is shown.
static func _paint_sheet(brush: SideBrush, s: SideSubject) -> void:
	const HEIGHT: float = 28.0
	const WORD_WIDTH: float = 42.0
	var a := s.at[SideRig.HA]
	var b := s.at[SideRig.HA_B]
	var left := minf(a.x, b.x) - 3.0
	var width := maxf(absf(a.x - b.x) + 6.0, 3.0)
	var top := minf(a.y, b.y) + 0.5
	brush.add(PackedVector2Array([Vector2(left, top), Vector2(left + width, top), Vector2(left + width, top + HEIGHT), Vector2(left, top + HEIGHT)]), Color("fffaf0"))
	brush.shade_area(PackedVector2Array([Vector2(left, top + HEIGHT - 3.0), Vector2(left + width, top + HEIGHT - 3.0), Vector2(left + width, top + HEIGHT), Vector2(left, top + HEIGHT)]), Color("e4d6c2"))
	brush.flush()
	var zoom := minf(1.0, width / WORD_WIDTH) * 1.12
	SideWriting.paint(brush, Transform2D(Vector2(-zoom if s.face.is_mirrored else zoom, 0), Vector2(0, zoom), Vector2(left + width / 2.0, top + HEIGHT / 2.0)), 1.0)
