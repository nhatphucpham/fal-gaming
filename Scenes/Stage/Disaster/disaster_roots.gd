class_name DisasterRoots
extends DisasterQuake
## The roots of the hollow tree break out of the ground, all over the place,
## and kill whoever of the crowd is in sight (`StageCrowd.doom`). The tree
## stands there from the beginning of the scene, unless the script has put
## one there itself.

## Of all its growth this much passes before the first is out, and when the
## last is.
const FIRST: float = 0.08
const LAST: float = 0.8
const TREE: StringName = &"prop.hollow_tree"
const _TREE_X: float = 6.0


func get_layers() -> Array[Layer]:
	return [Layer.NEAR, Layer.GROUND, Layer.ROW, Layer.ROW_FRONT, Layer.FRONT, Layer.OVER]


func needs_houses() -> bool:
	return false


func change_houses(_d: StageDisaster, _houses: Array[StageHouses.House]) -> void:
	pass


func paint(pen: FxPen, d: StageDisaster, layer: Layer) -> void:
	var bark := StageRoots.Bark.new(d.light)
	if layer == Layer.NEAR:
		if not d.has_own_tree:
			StageRoots.paint_tree(pen, bark, Vector2(_TREE_X, -4), 0.8, maxf(d.time, 0.0), d.part(0.0, 0.15) * (1.0 - d.get_calm()) if d.has_begun() else 0.0)
	if not d.has_begun():
		return
	match layer:
		Layer.NEAR:
			_paint_row(pen, d, bark, 7, -7.0, 0.8, 100.0)
		Layer.ROW, Layer.ROW_FRONT:
			_paint_row(pen, d, bark, 4, d.row_y, StageBrush.get_size_at(d.row_y), 200.0 + d.row_y * 17.0)
			if layer == Layer.ROW_FRONT:
				super(pen, d, layer)
		Layer.FRONT:
			_paint_front(pen, d, bark)
		_:
			super(pen, d, layer)


# Less than when the whole earth quakes.
func _get_force(d: StageDisaster) -> float:
	return 0.55 * super(d)


func _get_grown(d: StageDisaster, n: float) -> float:
	const OUT_SEC: float = 0.55
	var at := lerpf(FIRST, LAST, FxPen.rnd(n)) * d.seconds
	return FxPen.spring((d.time - at) / OUT_SEC) * (1.0 - smoothstep(0.0, 0.8, d.get_calm())) if d.time > at else 0.0


func _paint_row(pen: FxPen, d: StageDisaster, bark: StageRoots.Bark, count: int, y: float, size: float, n: float) -> void:
	for index: int in count:
		var own := n + index * 3.0 + d.seed * 31.0
		var x := ((index + 0.15 + 0.7 * FxPen.rnd(own + 1.0)) / count - 0.5) * 2.2 * d.reach
		var tall := (30.0 + 42.0 * FxPen.rnd(own + 2.0)) * size
		var bend := (0.45 + 0.5 * FxPen.rnd(own + 5.0)) * (1.0 if FxPen.rnd(own + 7.0) < 0.5 else -1.0)
		StageRoots.paint_root(pen, bark, Vector2(x, y), tall, tall * 0.07, _get_grown(d, own), bend, d.time, own)


# Large, near the eye, and never over somebody of the cast.
func _paint_front(pen: FxPen, d: StageDisaster, bark: StageRoots.Bark) -> void:
	const ROOM: float = 26.0
	# Two at each side: the middle is for who dies there.
	const PLACES: Array[float] = [-0.92, -0.62, 0.66, 0.95]
	for index: int in PLACES.size():
		var own := 300.0 + index * 3.0 + d.seed * 31.0
		var x := PLACES[index] * d.reach + 9.0 * (FxPen.rnd(own) - 0.5)
		var is_free := true
		for spot: float in d.spots:
			is_free = is_free and absf(spot - x) > ROOM
		if is_free:
			StageRoots.paint_root(pen, bark, Vector2(x, 7.0 + 5.0 * FxPen.rnd(own + 4.0)), 40.0 + 24.0 * FxPen.rnd(own + 2.0), 4.2, _get_grown(d, own), 0.75 * signf(x + 0.01), d.time, own)
