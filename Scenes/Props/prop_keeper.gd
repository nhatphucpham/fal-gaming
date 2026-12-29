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

## Behind the characters, and over them for what is just changing hands.
var behind := Node2D.new()
var front := Node2D.new()

## The last one touched is the last.
var _pieces: Array[PropPiece] = []


func clear() -> void:
	for piece: PropPiece in _pieces:
		piece.queue_free()
	_pieces.clear()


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


## Stands there from the scene's beginning, though the script never put it
## there: somebody will climb it.
func stand(prop_id: StringName, x: float) -> void:
	var piece := PropPiece.new(prop_id, ScreenplayActor.NO_COLOR)
	piece.x = x
	_pieces.append(piece)
	_lay_in_order(piece)


func advance(delta: float, now: float) -> void:
	for piece: PropPiece in _pieces.duplicate():
		if piece.holder != null and not is_instance_valid(piece.holder):
			_drop(piece)
			continue
		piece.advance(delta, now)
		_lay_in_order(piece)


func follow(lens: StageLens) -> void:
	for piece: PropPiece in _pieces:
		piece.show_in(lens)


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
	if cue.prop_id != &"":
		for piece: PropPiece in _pieces:
			if piece.id == cue.prop_id and piece.holder == null:
				spot = Vector2(piece.x, piece.height + piece.row.top * SidePuppet.UNIT)
	if not is_nan(cue.asked_x):
		spot.x = origin_x + cue.asked_x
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
	var layer := front if piece.is_gliding() and not is_hidden else behind
	if piece.get_parent() == layer:
		return
	if piece.get_parent() != null:
		piece.get_parent().remove_child(piece)
	layer.add_child(piece)
	var index := 0
	for other: PropPiece in layer.get_children():
		if other != piece and _get_rank(other) <= _get_rank(piece):
			index += 1
	layer.move_child(piece, index)


static func _get_rank(piece: PropPiece) -> int:
	return 0 if piece.row.is_set else (1 if piece.row.is_flat else 2)
