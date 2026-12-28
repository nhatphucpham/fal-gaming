class_name StageCrowd
extends Control
## The people and animals in the background of a scene: small, in rows at
## their own depth between the backdrop and the cast. The script says how
## many, who and what they do; the rest is chance, the same each time.
## People, a herd and a flock may be there at once, each a Troop.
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


class Troop:
	extends RefCounted
	## Empty: nobody has been asked for yet.
	var kind_id: StringName = &""
	var walkers: Array[CrowdWalker] = []


var rows: Array[Node2D] = []
## Over the people of each row: water they stand in.
var covers: Array[Node2D] = []

## By CrowdCasting.Troop.
var _troops: Array[Troop] = []
var _reels: Dictionary[String, CrowdReel] = {}
var _pixels: float = 3.0
var _seed: int = 0
var _reach: float = 100.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_disband()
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
	_disband()
	_seed = scene_seed
	if wide_zoom <= 0.0:
		return
	_reach = size.x / wide_zoom / 2.0 * BEYOND
	var pixels := maxf(wide_zoom * _get_screen_scale() * SidePuppet.UNIT * ROWS[-1].z * CLOSER, 0.5)
	if not is_equal_approx(pixels, _pixels):
		_pixels = pixels
		_reels.clear()


## Another film: what was filmed of people and animals it does not have is
## forgotten, the rest kept, since it is opened again at every change.
func open_film(play: Screenplay) -> void:
	var wanted: Dictionary[String, bool] = {}
	for cue: ScreenplayCue in play.cues:
		if cue.kind == ScreenplayCue.CROWD:
			for look: CrowdLook in CrowdCasting.get_looks(_get_usual_kind(cue.crowd_id)):
				wanted[look.id] = true
	for key: String in _reels.keys():
		if not wanted.has(key.rsplit(":", true, 1)[0]):
			_reels.erase(key)


func is_empty() -> bool:
	return _troops.all(func(troop: Troop) -> bool: return troop.walkers.is_empty())


## A crowd cue of the script. `is_there`: since the scene began.
func show_cue(cue: ScreenplayCue, time: float, is_there: bool) -> void:
	var troop := _find_troop(cue.crowd_id)
	var kind_id := cue.crowd_id
	if kind_id == &"" or kind_id == CrowdCasting.ANY_ANIMALS:
		kind_id = troop.kind_id
	if kind_id == &"":
		kind_id = _get_usual_kind(cue.crowd_id)
	if kind_id != troop.kind_id:
		for walker: CrowdWalker in troop.walkers:
			walker.begin(CrowdWalker.LEAVE, time, false)
			walker.show_at(time)
		troop.walkers = troop.walkers.filter(func(walker: CrowdWalker) -> bool: return not walker.is_away)
		troop.kind_id = kind_id
		_add(troop, cue.count if cue.count > 0 else USUAL_COUNT, cue.id, time, is_there)
		return
	var is_ending := cue.id in [CrowdWalker.FLEE, CrowdWalker.LEAVE]
	if troop.walkers.is_empty() and is_ending:
		return
	var there := troop.walkers.size()
	var wanted := cue.count if cue.count > 0 else (there if there > 0 else USUAL_COUNT)
	for index: int in there:
		# More than are wanted go off.
		troop.walkers[index].begin(cue.id if index < wanted else CrowdWalker.LEAVE, time, is_there)
	if not is_ending:
		_add(troop, wanted - there, cue.id, time, is_there)


## Something terrible: everyone runs, away from `from_side` (-1 left, 1
## right, 0 anywhere), for good or up and down the street. Animals never
## come back to it.
func scare(time: float, from_side: float, is_leaving: bool) -> void:
	for index: int in _troops.size():
		var move_id := CrowdWalker.FLEE if is_leaving or index != CrowdCasting.Troop.PEOPLE else CrowdWalker.PANIC
		for walker: CrowdWalker in _troops[index].walkers:
			if not walker.is_away:
				walker.begin(move_id, time, false, -from_side)


func advance(time: float) -> void:
	for troop: Troop in _troops:
		for walker: CrowdWalker in troop.walkers:
			walker.show_at(time)


## Goes with the camera, as `backdrop` does.
func follow(backdrop: StageBackdrop) -> void:
	visible = backdrop.is_from_side
	if not visible:
		return
	for index: int in rows.size():
		rows[index].transform = backdrop.get_transform_at(ROWS[index].x)
	position = backdrop.position


# Who comes when a cue does not say.
static func _get_usual_kind(asked_id: StringName) -> StringName:
	match asked_id:
		&"":
			return &"crowd.folk"
		CrowdCasting.ANY_ANIMALS:
			return CrowdCasting.USUAL_ANIMALS
	return asked_id


func _disband() -> void:
	_troops.clear()
	for index: int in CrowdCasting.Troop.size():
		_troops.append(Troop.new())


# Whom a cue is for: those it names, or if it names nobody those who are
# there, people first.
func _find_troop(kind_id: StringName) -> Troop:
	var order: Array[CrowdCasting.Troop] = [CrowdCasting.Troop.ANIMALS, CrowdCasting.Troop.BIRDS]
	if kind_id == &"":
		order.push_front(CrowdCasting.Troop.PEOPLE)
	elif kind_id != CrowdCasting.ANY_ANIMALS:
		return _troops[CrowdCasting.get_troop(kind_id)]
	for index: int in order:
		if not _troops[index].walkers.is_empty():
			return _troops[index]
	return _troops[order[0]]


func _add(troop: Troop, count: int, move_id: StringName, time: float, is_there: bool) -> void:
	var looks := CrowdCasting.get_looks(troop.kind_id)
	var troop_index := _troops.find(troop)
	var first := troop.walkers.size()
	# A flock all flies one way, close together.
	var is_flock := troop_index == CrowdCasting.Troop.BIRDS
	var way := (1.0 if _seed % 2 == 0 else -1.0) if is_flock else 0.0
	for index: int in range(first, first + maxi(count, 0)):
		# Every look once before any comes again, and every row filled alike.
		var row := (index * 2 + index / rows.size()) % rows.size()
		var kind := (index * LOOK_STRIDE + _seed) % looks.size()
		var walker := CrowdWalker.new(looks[kind], ROWS[row].z, _seed * 1000 + index + troop_index * 400, _get_reel)
		walker.reach = _reach
		# Spread over the street, not in one heap.
		walker.first_place = lerpf(-1.0, 1.0, fposmod(index * SPREAD + 0.08 * walker.dice.randf(), 1.0))
		if is_flock:
			walker.first_place = walker.first_place * 0.5 - way * 0.4
		walker.position.y = ROWS[row].y + walker.dice.randf_range(-0.7, 0.7)
		_put_in_row(walker, row)
		troop.walkers.append(walker)
		walker.begin(move_id, time, is_there, way)


# Farther ones first; the cover stays last.
func _put_in_row(walker: CrowdWalker, row: int) -> void:
	var at := 0
	for other: Node in rows[row].get_children():
		if other is CrowdWalker and (other as CrowdWalker).position.y < walker.position.y:
			at = other.get_index() + 1
	rows[row].add_child(walker)
	rows[row].move_child(walker, at)


func _get_reel(look: CrowdLook, act: CrowdLook.Act) -> CrowdReel:
	var key := "%s:%d" % [look.id, act]
	if not _reels.has(key):
		_reels[key] = look.make_reel(act, _pixels)
	return _reels[key]


func _get_screen_scale() -> float:
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().y) if is_inside_tree() else 1.0
