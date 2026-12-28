class_name StageCrowd
extends Control
## The people in the background of a scene: small, in rows at their own
## depth between the backdrop and the cast. The script says how many, who
## and what they do; the rest is chance, the same each time.
## [codeblock]
## crowd.show_cue(cue, true)
## crowd.advance(time)
## crowd.follow(backdrop)
## [/codeblock]

## Depth (how much of the camera's move a row takes), where its feet are and
## how large its people are, back to front.
const ROWS: Array[Vector3] = [Vector3(0.72, -6.6, 0.42), Vector3(0.82, -5.0, 0.5), Vector3(0.92, -3.0, 0.6)]
## From one look to the next; shares no divisor with how many there are.
const LOOK_STRIDE: int = 5
const USUAL_COUNT: int = 14
## The golden section: each next one falls where there is most room.
const SPREAD: float = 0.618
## Beyond the edge of the widest shot, people still are.
const BEYOND: float = 1.2
## Filmed for a camera this much closer than the widest shot.
const CLOSER: float = 1.4

var rows: Array[Node2D] = []
## Over the people of each row: water they stand in.
var covers: Array[Node2D] = []

var _walkers: Array[CrowdWalker] = []
var _kind_id: StringName = &"crowd.folk"
var _reels: Dictionary[String, CrowdReel] = {}
var _pixels: float = 3.0
var _seed: int = 0
var _reach: float = 100.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for index: int in ROWS.size():
		var row := Node2D.new()
		var cover := Node2D.new()
		add_child(row)
		row.add_child(cover)
		rows.append(row)
		covers.append(cover)


## An empty street; `scene_seed` makes the next crowd another one.
## `wide_zoom`: pixels of a stage unit in the widest shot.
func clear(scene_seed: int, wide_zoom: float) -> void:
	for row: Node2D in rows:
		for child: Node in row.get_children():
			if child is CrowdWalker:
				row.remove_child(child)
				child.queue_free()
	_walkers.clear()
	_kind_id = &"crowd.folk"
	_seed = scene_seed
	if wide_zoom <= 0.0:
		return
	_reach = size.x / wide_zoom / 2.0 * BEYOND
	var pixels := maxf(wide_zoom * _get_screen_scale() * SidePuppet.UNIT * ROWS[-1].z * CLOSER, 0.5)
	if not is_equal_approx(pixels, _pixels):
		_pixels = pixels
		_reels.clear()


func is_empty() -> bool:
	return _walkers.is_empty()


## A crowd cue of the script. `is_there`: since the scene began.
func show_cue(cue: ScreenplayCue, time: float, is_there: bool) -> void:
	if cue.crowd_id != &"" and cue.crowd_id != _kind_id:
		for walker: CrowdWalker in _walkers:
			walker.begin(CrowdWalker.LEAVE, time, false)
			walker.show_at(time)
		_walkers = _walkers.filter(func(walker: CrowdWalker) -> bool: return not walker.is_away)
		_kind_id = cue.crowd_id
		_add(cue.count if cue.count > 0 else USUAL_COUNT, cue.id, time, is_there)
		return
	var is_ending := cue.id in [CrowdWalker.FLEE, CrowdWalker.LEAVE]
	if _walkers.is_empty() and is_ending:
		return
	var wanted := cue.count if cue.count > 0 else (_walkers.size() if not _walkers.is_empty() else USUAL_COUNT)
	for index: int in _walkers.size():
		# More than are wanted walk off.
		_walkers[index].begin(cue.id if index < wanted else CrowdWalker.LEAVE, time, is_there)
	if not is_ending:
		_add(wanted - _walkers.size(), cue.id, time, is_there)


## Something terrible: everyone runs, away from `from_side` (-1 left, 1
## right, 0 anywhere), for good or up and down the street.
func scare(time: float, from_side: float, is_leaving: bool) -> void:
	for walker: CrowdWalker in _walkers:
		if not walker.is_away:
			walker.begin(CrowdWalker.FLEE if is_leaving else CrowdWalker.PANIC, time, false, -from_side)


func advance(time: float) -> void:
	for walker: CrowdWalker in _walkers:
		walker.show_at(time)


## Goes with the camera, as `backdrop` does.
func follow(backdrop: StageBackdrop) -> void:
	for index: int in rows.size():
		rows[index].transform = backdrop.get_transform_at(ROWS[index].x)
	position = backdrop.position


func _add(count: int, move_id: StringName, time: float, is_there: bool) -> void:
	var looks := CrowdCasting.get_looks(_kind_id)
	var first := _walkers.size()
	for index: int in range(first, first + maxi(count, 0)):
		# Every look once before any comes again, and every row filled alike.
		var row := (index * 2 + index / rows.size()) % rows.size()
		var kind := (index * LOOK_STRIDE + _seed) % looks.size()
		var walker := CrowdWalker.new(looks[kind], ROWS[row].z, _seed * 1000 + index, _get_reel)
		walker.reach = _reach
		# Spread over the street, not in one heap.
		walker.first_place = lerpf(-1.0, 1.0, fposmod(index * SPREAD + 0.08 * walker.dice.randf(), 1.0))
		# One for each look, so that few are filmed.
		walker.gesture_id = CrowdCasting.GESTURES[kind % CrowdCasting.GESTURES.size()]
		walker.position.y = ROWS[row].y + walker.dice.randf_range(-0.7, 0.7)
		_put_in_row(walker, row)
		_walkers.append(walker)
		walker.begin(move_id, time, is_there)


# Farther ones first; the cover stays last.
func _put_in_row(walker: CrowdWalker, row: int) -> void:
	var at := 0
	for other: Node in rows[row].get_children():
		if other is CrowdWalker and (other as CrowdWalker).position.y < walker.position.y:
			at = other.get_index() + 1
	rows[row].add_child(walker)
	rows[row].move_child(walker, at)


func _get_reel(look: SideLook, clip_id: StringName, gait: SideMotion.Gait, is_afraid: bool) -> CrowdReel:
	var key := "%d:%s:%d:%s" % [look.get_instance_id(), clip_id, gait, is_afraid]
	if not _reels.has(key):
		_reels[key] = CrowdReel.new(look, clip_id, gait, _pixels, &"mood.fear" if is_afraid else &"mood.neutral")
	return _reels[key]


func _get_screen_scale() -> float:
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().y) if is_inside_tree() else 1.0
