class_name PropKeeper
extends RefCounted
## Who has which prop on the stage and where the others stand. It performs
## the prop cues of a script and finds a prop for the camera.
## [codeblock]
## keeper.show_cue(cue, actor, origin_x, false)
## keeper.follow(lens)
## var frame := keeper.get_view(&"prop.lute", lens)
## [/codeblock]

const ADD: StringName = &"way.add"
const AWAY: StringName = &"way.away"
const OPEN: StringName = &"way.open"
const SHUT: StringName = &"way.shut"
## From hand to hand, or down on the ground.
const GLIDE_SEC: float = 0.35
## How far from where it stood a thing falls that is swept off, in stage units.
const FALLS_AHEAD: float = 16.0

## Behind the characters, and over them for what is just changing hands.
var behind := Node2D.new()
var front := Node2D.new()

## The last one touched is the last.
var _pieces: Array[PropPiece] = []
var _seating := PropSeating.new()
## Seen along the stage all stand among the characters.
var _is_along: bool = false


func clear() -> void:
	for piece: PropPiece in _pieces:
		piece.queue_free()
	_pieces.clear()
	_seating.clear()
	_is_along = false


func get_pieces() -> Array[PropPiece]:
	return _pieces


## `target` holds it, if the cue names somebody. `origin_x`: where the middle
## of the stage is by now. `is_there`: the scene has just begun, so nothing is
## seen to move.
func show_cue(cue: ScreenplayCue, target: StageActor, origin_x: float, is_there: bool) -> void:
	if cue.way_id == AWAY:
		_take_away(cue, target, origin_x)
		return
	if target != null and (cue.way_id == ScreenplayCue.USE_PROP or cue.way_id == ScreenplayCue.REST_PROP):
		var has_it := _find_in_hands(cue, target)
		if has_it != null:
			_use(has_it, cue, is_there)
			return
	if cue.way_id == OPEN or cue.way_id == SHUT:
		_open(cue, target, origin_x, is_there)
		return
	var spot := _find_spot(cue, origin_x)
	var goal_x := target.position.x if target != null else spot.x
	var piece := _find_nearest(cue.id, goal_x, target) if cue.way_id != ADD else null
	if piece == null:
		piece = PropPiece.new(cue.id, cue.color)
	else:
		_pieces.erase(piece)
		# From one's arms to one's own back it does not fly past everybody.
		if not is_there and (target == null or piece.holder != target):
			piece.glide(piece.get_spot(), GLIDE_SEC)
		if cue.color.a > 0.0:
			piece.look.color = cue.color
	_let_go(piece)
	if target != null:
		_empty_hands(target)
		piece.holder = target
		piece.carried = SideCarried.new(cue.id, cue.hold_id, piece.look.color)
		piece.carried.is_coming = piece.is_gliding()
		if cue.way_id == ScreenplayCue.USE_PROP:
			_use(piece, cue, is_there)
		target.puppet.carry(piece.carried)
	piece.x = goal_x
	piece.height = spot.y
	_pieces.append(piece)
	_lay_in_order(piece)
	piece.queue_redraw()


## Whoever is about to do `deed` with a thing they do not have yet, though the
## script says so, has had it all along.
func prepare(cue: ScreenplayCue, deed: StageDeeds.Deed, actor: StageActor) -> void:
	if deed.from != StageDeeds.From.ACTOR:
		return
	var held := _find_held(actor)
	var id := cue.prop_id
	if id == &"" and held == null:
		id = deed.usual_prop_id
	if id == &"" or (held != null and held.id == id):
		return
	var piece := PropPiece.new(id, ScreenplayActor.NO_COLOR)
	if id == StageDeeds.PAPER:
		piece.is_open = cue.id == &"act.fold"
		piece.finish_opening()
	_hand_to(piece, actor)


## The moment of `deed`: the thing changes hands, falls, opens or shuts.
func do(cue: ScreenplayCue, deed: StageDeeds.Deed, actor: StageActor, target: StageActor) -> void:
	var piece := _find_for(cue, deed, actor, target)
	if piece == null and deed.to == StageDeeds.To.ACTOR:
		var id := cue.prop_id if cue.prop_id != &"" else deed.usual_prop_id
		if id != &"":
			piece = PropPiece.new(id, ScreenplayActor.NO_COLOR)
			piece.is_open = id == StageDeeds.PAPER and cue.id == &"act.tear_out"
			piece.finish_opening()
	if piece == null:
		return
	match deed.to:
		StageDeeds.To.NOBODY:
			if cue.id != &"act.tear" or cue.prop_id != &"" or StageDeeds.TORN.has(piece.id):
				_let_go(piece)
				_drop(piece)
		StageDeeds.To.ACTOR:
			_hand_to(piece, actor)
		StageDeeds.To.TARGET when target != null and target != actor:
			_hand_to(piece, target)
		StageDeeds.To.GROUND:
			_lay_down(piece, piece.get_spot().x, GLIDE_SEC / 2.0)
		StageDeeds.To.FLOOR:
			_lay_down(piece, piece.x + actor.facing * FALLS_AHEAD, GLIDE_SEC)
			piece.is_open = true
		StageDeeds.To.OPEN, StageDeeds.To.SHUT:
			piece.is_open = deed.to == StageDeeds.To.OPEN


# The one `cue` names, or the one it can only mean.
func _find_for(cue: ScreenplayCue, deed: StageDeeds.Deed, actor: StageActor, target: StageActor) -> PropPiece:
	const AT_HAND: float = 46.0
	if deed.from == StageDeeds.From.ACTOR or deed.from == StageDeeds.From.TARGET:
		var held := _find_held(actor if deed.from == StageDeeds.From.ACTOR else target)
		if held != null and cue.prop_id in [&"", held.id]:
			return held
	var nearest: PropPiece
	for piece: PropPiece in _pieces:
		var away := absf(piece.x - actor.position.x)
		var fits := piece.id == cue.prop_id
		if cue.prop_id == &"":
			fits = away < AT_HAND and _is_meant(piece, deed.from)
		if deed.from == StageDeeds.From.NOWHERE:
			fits = fits and piece.holder == actor
		elif deed.from != StageDeeds.From.TARGET:
			fits = fits and piece.holder == null
		if fits and (nearest == null or away < absf(nearest.x - actor.position.x)):
			nearest = piece
	return nearest


static func _is_meant(piece: PropPiece, from: StageDeeds.From) -> bool:
	match from:
		StageDeeds.From.GROUND:
			return piece.row.hold_id != &"" and not piece.row.is_set
		StageDeeds.From.TOP:
			return piece.height > 0.0
		StageDeeds.From.LEAF:
			return piece.row.open_seconds > 0.0
	return false


# In somebody's hands, not on their back.
func _find_held(actor: StageActor) -> PropPiece:
	for piece: PropPiece in _pieces:
		if piece.holder == actor and actor != null and not piece.carried.is_on_back():
			return piece
	return null


# From one hand to the other, or new into the hands.
func _hand_to(piece: PropPiece, actor: StageActor) -> void:
	const PASS_SEC: float = 0.18
	if _pieces.has(piece):
		_pieces.erase(piece)
		piece.glide(piece.get_spot(), PASS_SEC)
	_let_go(piece)
	_empty_hands(actor)
	piece.holder = actor
	piece.carried = SideCarried.new(piece.id, &"", piece.look.color)
	piece.carried.look.opening = piece.look.opening
	piece.carried.is_coming = piece.is_gliding()
	actor.puppet.carry(piece.carried)
	piece.x = actor.position.x
	piece.height = 0.0
	_pieces.append(piece)
	_lay_in_order(piece)
	piece.queue_redraw()


func _lay_down(piece: PropPiece, x: float, seconds: float) -> void:
	piece.glide(piece.get_spot(), seconds)
	_let_go(piece)
	piece.x = x
	piece.height = 0.0
	_lay_in_order(piece)
	piece.queue_redraw()


## Stands there from the scene's beginning, though the script never put it
## there: somebody will climb it.
func stand(prop_id: StringName, x: float) -> void:
	var piece := PropPiece.new(prop_id, ScreenplayActor.NO_COLOR)
	piece.x = x
	_pieces.append(piece)
	_lay_in_order(piece)


## Whoever does what `cue` says sits down at a table that stands there, or up
## on the thing they climb.
func serve(cue: ScreenplayCue, actor: StageActor) -> void:
	_seating.serve(cue, actor, _pieces)
	if cue.climbed_id != &"":
		var climbed := _find_nearest(cue.climbed_id, cue.climbed_x, null)
		if climbed != null:
			climbed.rider = actor


func advance(delta: float, now: float) -> void:
	for piece: PropPiece in _pieces.duplicate():
		if piece.holder != null and not is_instance_valid(piece.holder):
			_drop(piece)
			continue
		piece.advance(delta, now)
		if not _is_along:
			_lay_in_order(piece)


## After the characters have been put where the camera sees them. `troupe`:
## their layer.
func follow(shots: StageShots, troupe: Node2D) -> void:
	var lens := shots.lens
	_seating.cover(lens, _pieces)
	_seating.share_lanes(shots)
	for piece: PropPiece in _pieces:
		piece.show_in(lens)
		if lens.is_along() and shots.hides(piece.get_spot().x) and not _seating.is_used(piece):
			piece.visible = false
	_seating.refresh()
	if lens.is_along():
		_sort_by_depth(lens, troupe)
	elif _is_along:
		for piece: PropPiece in _pieces:
			_lay_in_order(piece)
	_is_along = lens.is_along()


# Along the stage the nearest are in front, characters and things alike.
func _sort_by_depth(lens: StageLens, troupe: Node2D) -> void:
	var depths: Dictionary[Node, float] = {}
	for node: Node in troupe.get_children():
		if node is StageActor:
			depths[node] = node.position.x * lens.way
	for piece: PropPiece in _pieces:
		if piece.get_parent() != troupe:
			_move_to(piece, troupe)
		depths[piece] = _get_depth(piece, lens)
	var row := depths.keys()
	row.sort_custom(func(a: Node, b: Node) -> bool: return depths[a] > depths[b] if depths[a] != depths[b] else a.get_index() < b.get_index())
	for index: int in row.size():
		if (row[index] as Node).get_index() != index:
			troupe.move_child(row[index], index)


# Of its middle, along the way the camera looks. What people sit at or on is
# painted before them, what stands on a thing after it.
func _get_depth(piece: PropPiece, lens: StageLens) -> float:
	const NEXT: float = 0.01
	if piece.is_flying():
		return -INF
	var depth := piece.get_spot().x * lens.way
	if piece.row.is_flat:
		return INF
	if piece.has_rider():
		return maxf(depth, piece.rider.position.x * lens.way) + NEXT
	if piece.height > 0.0:
		for other: PropPiece in _pieces:
			if other != piece and other.holder == null and other.height < piece.height and absf(other.x - piece.x) <= other.row.size.x / 2.0 * SidePuppet.UNIT:
				return _get_depth(other, lens) - NEXT
	return maxf(depth, _seating.get_sitters_depth(piece, lens.way)) + NEXT * 2.0


static func _move_to(piece: PropPiece, layer: Node) -> void:
	if piece.get_parent() != null:
		piece.get_parent().remove_child(piece)
	layer.add_child(piece)


## The prop named, the last touched first; empty when there is none. In the
## picture's stage units.
func get_view(prop_id: StringName, lens: StageLens) -> Rect2:
	for index: int in range(_pieces.size() - 1, -1, -1):
		if _pieces[index].id == prop_id:
			return _pieces[index].get_view(lens)
	return Rect2()


func _take_away(cue: ScreenplayCue, target: StageActor, origin_x: float) -> void:
	var found := _find_named(cue, target, origin_x)
	if found != null:
		_let_go(found)
		_drop(found)


func _open(cue: ScreenplayCue, target: StageActor, origin_x: float, is_there: bool) -> void:
	var piece := _find_named(cue, target, origin_x)
	if piece == null:
		return
	piece.is_open = cue.way_id == OPEN
	if is_there:
		piece.finish_opening()


# The one a cue is about: whose it is, where it is, or the last touched.
func _find_named(cue: ScreenplayCue, target: StageActor, origin_x: float) -> PropPiece:
	var found: PropPiece
	if target != null:
		for piece: PropPiece in _pieces:
			if piece.id == cue.id and piece.holder == target:
				found = piece
	elif cue.spot_id != &"" or not is_nan(cue.asked_x) or cue.prop_id != &"":
		found = _find_nearest(cue.id, _find_spot(cue, origin_x).x, null)
	else:
		for piece: PropPiece in _pieces:
			if piece.id == cue.id:
				found = piece
	return found


# What `actor` has in their hands already and as the cue asks.
func _find_in_hands(cue: ScreenplayCue, actor: StageActor) -> PropPiece:
	for piece: PropPiece in _pieces:
		if piece.id == cue.id and piece.holder == actor and not piece.carried.is_on_back() and cue.hold_id in [&"", piece.carried.hold_id]:
			return piece
	return null


func _use(piece: PropPiece, cue: ScreenplayCue, is_there: bool) -> void:
	piece.carried.use_goal = 1.0 if cue.way_id == ScreenplayCue.USE_PROP else 0.0
	if cue.color.a > 0.0:
		piece.look.color = cue.color
		piece.carried.look.color = cue.color
	if is_there:
		piece.carried.settle()


# Along the stage and how high: on top of another prop when the cue says so.
func _find_spot(cue: ScreenplayCue, origin_x: float) -> Vector2:
	var spot := Vector2(origin_x + StageTimeline.SPOTS.get(cue.spot_id, 0.0), 0.0)
	var under: PropPiece
	if cue.prop_id != &"":
		for piece: PropPiece in _pieces:
			if piece.id == cue.prop_id and piece.holder == null:
				under = piece
				spot = Vector2(piece.x, piece.height + piece.row.top * SidePuppet.UNIT)
	if not is_nan(cue.asked_x):
		spot.x = origin_x + cue.asked_x
		# Nothing hangs over the edge of what it lies on.
		if under != null:
			var free := maxf((under.row.size.x - PropCatalog.get_row(cue.id).size.x) / 2.0 * SidePuppet.UNIT, 0.0)
			spot.x = clampf(spot.x, under.x - free, under.x + free)
	return spot


# Whoever asks for what they hold already gets that very one.
func _find_nearest(prop_id: StringName, x: float, holder: StageActor) -> PropPiece:
	var nearest: PropPiece
	for piece: PropPiece in _pieces:
		if piece.id != prop_id:
			continue
		if holder != null and piece.holder == holder:
			return piece
		if nearest == null or absf(piece.get_spot().x - x) < absf(nearest.get_spot().x - x):
			nearest = piece
	return nearest


func _empty_hands(actor: StageActor) -> void:
	for piece: PropPiece in _pieces.duplicate():
		if piece.holder == actor:
			_drop(piece)


func _let_go(piece: PropPiece) -> void:
	if piece.holder != null and is_instance_valid(piece.holder):
		piece.holder.puppet.carry(null)
	piece.holder = null
	piece.carried = null


func _drop(piece: PropPiece) -> void:
	_pieces.erase(piece)
	piece.queue_free()


# Scenery first, then what lies on the ground, then the rest; what changes
# hands is over everybody, but behind who takes it on the side we do not see.
func _lay_in_order(piece: PropPiece) -> void:
	var is_hidden := piece.holder != null and piece.holder.puppet.is_turned_away() != piece.carried.is_on_back()
	var layer := front if piece.is_flying() and not is_hidden else behind
	if piece.get_parent() == layer:
		return
	_move_to(piece, layer)
	var index := 0
	for other: PropPiece in layer.get_children():
		if other != piece and _get_rank(other) <= _get_rank(piece):
			index += 1
	layer.move_child(piece, index)


static func _get_rank(piece: PropPiece) -> int:
	return 0 if piece.row.is_set else (1 if piece.row.is_flat else 2)
