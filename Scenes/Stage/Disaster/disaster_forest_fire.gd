class_name DisasterForestFire
extends DisasterFire
## The woods on fire: it creeps through the undergrowth from one side, runs
## up the trunks behind it into the leaves, and leaves black ground. Where
## there are no trees, bushes and grass burn.

const _SEATS: int = 26
const _FLANK_SEATS: int = 20
## How long after the front has passed a place burns at its highest, and how
## long until little is left, as shares of the fire's growth.
const _FLARES: float = 0.28
const _BURNS_OUT: float = 1.6
const _SCORCHED := Color("3b2a22")


func get_layers() -> Array[Layer]:
	return [Layer.FAR, Layer.MID, Layer.NEAR, Layer.GROUND, Layer.FRONT, Layer.OVER]


func needs_houses() -> bool:
	return false


func change_houses(_d: StageDisaster, _houses: Array[StageHouses.House]) -> void:
	pass


func paint(pen: FxPen, d: StageDisaster, layer: Layer) -> void:
	if not d.has_begun():
		return
	match layer:
		Layer.FAR:
			_paint_far_glow(pen, d)
		Layer.MID:
			_paint_back(pen, d)
		Layer.NEAR:
			_paint_undergrowth(pen, d)
			if d.place_id == &"place.forest":
				_paint_leaves(pen, d)
				_paint_trees(pen, d)
		Layer.GROUND:
			_paint_ground(pen, d)
		_:
			super(pen, d, layer)


# 0 before the fire reaches `x`, 1 at its highest, then down to embers.
func _get_burning_at(d: StageDisaster, x: float) -> float:
	var age := _get_age_at(d, x)
	return smoothstep(0.0, _FLARES, age) * (1.0 - 0.5 * smoothstep(_BURNS_OUT * 0.5, _BURNS_OUT, age)) * (1.0 - smoothstep(0.0, 0.85, d.get_calm()))


# How long ago the front was there, as a share of the fire's growth. It
# never comes on as a straight line.
func _get_age_at(d: StageDisaster, x: float) -> float:
	const CROSSING: float = 0.7
	var way := clampf((1.0 - x * d.side / (d.reach + 40.0)) / 2.0, -0.2, 1.2)
	return d.time / d.seconds - (way + 0.09 * sin(x * 0.09 + d.seed) + 0.05 * sin(x * 0.23)) * CROSSING


func _paint_far_glow(pen: FxPen, d: StageDisaster) -> void:
	var from := d.side * d.reach * lerpf(1.0, 0.0, d.get_grown())
	pen.haze(Vector2(from, -60), 190.0, _GLOW, 0.5 * _get_heat(d))


# Smoke between the trunks, and the fire deeper in the wood.
func _paint_back(pen: FxPen, d: StageDisaster) -> void:
	const COLUMNS: int = 7
	const PUFFS: int = 11
	const TALL: float = 230.0
	var colors := FxPalette.get_set(&"fire")
	for index: int in _FLANK_SEATS:
		var x := (float(index) / (_FLANK_SEATS - 1) - 0.5) * 2.2 * d.reach + 9.0 * (FxPen.rnd(index + 60.0) - 0.5)
		var burning := _get_burning_at(d, x + d.side * 22.0)
		_paint_row(pen, d.time * 0.85, Vector2(x - 7, -10), Vector2(x + 7, -10), 2, (13.0 + 30.0 * FxPen.rnd(index + 80.0)) * burning, colors, index * 13.0 + 400.0)
	var color := d.light.lit(_SMOKE)
	for column: int in COLUMNS:
		var x := (float(column) / (COLUMNS - 1) - 0.5) * 2.1 * d.reach
		var age := _get_age_at(d, x)
		var strength := smoothstep(0.0, 0.25, age) * (1.0 - 0.65 * d.get_calm())
		if strength <= 0.0:
			continue
		for index: int in PUFFS:
			var turn := d.time * 0.08 + float(index) / PUFFS
			var s := fposmod(turn, 1.0)
			if s > age * d.seconds * 0.08 + 0.08:
				continue
			var n := index + column * 31.0 + floorf(turn) * 7.0
			var center := Vector2(x + (FxPen.rnd(n) - 0.5) * (26.0 + 40.0 * s) - d.side * 50.0 * s * s, -22.0 - TALL * s)
			billow(pen, center, (13.0 + 34.0 * sqrt(s)) * (0.75 + 0.5 * FxPen.rnd(n + 9.0)), color.lerp(_GLOW, 0.45 * (1.0 - smoothstep(0.0, 0.35, s)) * _get_burning_at(d, x)), strength * 0.7 * minf(1.0, s * 9.0) * (1.0 - smoothstep(0.55, 1.0, s)))


func _paint_undergrowth(pen: FxPen, d: StageDisaster) -> void:
	var colors := FxPalette.get_set(&"fire")
	for index: int in _SEATS:
		var x := (float(index) / (_SEATS - 1) - 0.5) * 2.2 * d.reach + 8.0 * (FxPen.rnd(index + 20.0) - 0.5)
		var burning := _get_burning_at(d, x)
		if burning <= 0.01:
			continue
		# Highest just behind the front, low where people stand before it.
		var flare := 1.0 + 0.7 * smoothstep(0.0, 0.12, _get_age_at(d, x)) * (1.0 - smoothstep(0.2, 0.5, _get_age_at(d, x)))
		var tall := (9.0 + 21.0 * FxPen.rnd(index + 5.0)) * flare * lerpf(0.65, 1.0, smoothstep(15.0, 70.0, absf(x)))
		if index % 3 == 0:
			pen.glow(Vector2(x, -18), 46.0, _GLOW, 0.32 * burning)
		_paint_row(pen, d.time, Vector2(x - 6, -8), Vector2(x + 6, -8), 2 + index % 2, tall * burning, colors, index * 17.0)


# Up the bark, each tongue out of the one below.
func _paint_trees(pen: FxPen, d: StageDisaster) -> void:
	const RUNGS: int = 6
	var colors := FxPalette.get_set(&"fire")
	for index: int in StageWoods.TREES.size():
		var tree := StageWoods.TREES[index]
		if absf(tree.x) > d.reach + 30.0:
			continue
		var age := _get_age_at(d, tree.x) - 0.1
		var fading := _get_burning_at(d, tree.x)
		pen.glow(Vector2(tree.x, -60), 80.0, _GLOW, 0.35 * fading * smoothstep(0.0, 0.3, age))
		# The higher ones first: each stands before the foot of the next.
		for rung: int in range(RUNGS - 1, -1, -1):
			var n := index * 23.0 + rung
			var own := smoothstep(0.05 * rung, 0.05 * rung + 0.18, age) * fading * (0.85 + 0.3 * FxPen.rnd(n))
			var x := tree.x + (FxPen.rnd(n + 3.0) - 0.5) * tree.y * 0.7
			_paint_row(pen, d.time, Vector2(x - tree.y * 0.8, -8.0 - rung * 13.0), Vector2(x + tree.y * 0.8, -8.0 - rung * 13.0), 3, (56.0 - 4.0 * rung) * own, colors, n)


# The leaves glow from below, then hang there scorched.
func _paint_leaves(pen: FxPen, d: StageDisaster) -> void:
	const SPOTS: int = 11
	for index: int in SPOTS:
		var x := (float(index) / (SPOTS - 1) - 0.5) * 2.3 * d.reach
		var at := Vector2(x, -166.0 - 34.0 * FxPen.rnd(index + 240.0))
		var age := _get_age_at(d, x)
		pen.haze(at, 50.0, _SCORCHED, 0.62 * smoothstep(0.35, 1.0, age))
		pen.glow(at + Vector2(0, 24), 54.0 * (0.92 + 0.08 * sin(d.time * 6.0 + index)), _GLOW, 0.5 * smoothstep(0.2, 0.5, age) * _get_burning_at(d, x))


func _paint_ground(pen: FxPen, d: StageDisaster) -> void:
	const PATCHES: int = 15
	for index: int in PATCHES:
		var x := (float(index) / (PATCHES - 1) - 0.5) * 2.3 * d.reach
		var age := _get_age_at(d, x)
		pen.haze(Vector2(x, HORIZON + 4.0), 32.0, StageHouses.CHAR, 0.62 * smoothstep(0.1, 0.6, age), 0.3)
		if index % 2 == 0:
			pen.glow(Vector2(x, HORIZON + 6.0), 60.0, _GLOW, 0.36 * _get_burning_at(d, x), 0.2)
