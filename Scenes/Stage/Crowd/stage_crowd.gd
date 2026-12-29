class_name StageCrowd
extends Control
## The people and animals in the background of a scene, all over the ground
## between the backdrop and the cast: the farther, the smaller and the greyer
## and darker. They stand in lanes, a little off them. The script says how
## many, who and what they do; the rest is chance, the same each time.
## People, a herd and a flock may be there at once, each a Troop.
## [codeblock]
## crowd.show_cue(cue, true)
## crowd.advance(time)
## crowd.follow(backdrop)
## [/codeblock]

## Where on the ground the middle of each lane is, back to front.
const LANES: Array[float] = [-24.8, -22.4, -20.0, -17.6, -15.1, -12.6]
## The lanes that fill first are far from each other.
const LANE_TURNS: Array[int] = [3, 0, 5, 1, 4, 2]
## How much of the haze's colour the nearest and the farthest lane have.
const HAZE_SHARES := Vector2(0.06, 0.58)
const _SHADE := Color("2f3136")
const _HAZE: Shader = preload("res://Scenes/Stage/Crowd/crowd_haze.gdshader")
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


## Those of each lane, the nearer before the farther.
var rows: Array[Node2D] = []
## Over the people of each lane: water they stand in. None until
## `add_covers`, since few films have a disaster.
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
	for index: int in LANES.size():
		var row := Node2D.new()
		row.y_sort_enabled = true
		var haze := ShaderMaterial.new()
		haze.shader = _HAZE
		row.material = haze
		add_child(row)
		rows.append(row)


## Fills `covers`, once.
func add_covers() -> void:
	if not covers.is_empty():
		return
	for row: Node2D in rows:
		var cover := Node2D.new()
		cover.transform = row.transform
		row.add_sibling(cover)
		covers.append(cover)


## An empty street; `scene_seed` makes the next crowd another one.
## `wide_zoom`: pixels of a stage unit in the widest shot.
func clear(scene_seed: int, wide_zoom: float) -> void:
	for row: Node2D in rows:
		for child: Node in row.get_children():
			row.remove_child(child)
			child.queue_free()
	_disband()
	_seed = scene_seed
	if wide_zoom <= 0.0:
		return
	_reach = size.x / wide_zoom / 2.0 * BEYOND
	var pixels := maxf(wide_zoom * _get_screen_scale() * SidePuppet.UNIT * StageBrush.get_size_at(LANES[-1]) * CLOSER, 0.5)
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


## Roots take all the people within `seconds`, one after another, but for
## those who are out of sight by then: they do not come back. Children get
## away.
func doom(time: float, seconds: float) -> void:
	const SOONEST: float = 0.12
	for walker: CrowdWalker in _troops[CrowdCasting.Troop.PEOPLE].walkers:
		if not walker.look.is_child:
			walker.doom_at(time + seconds * walker.dice.randf_range(SOONEST, 1.0))
		elif not walker.is_away:
			walker.begin(CrowdWalker.FLEE, time, false, 1.0 if walker.position.x > 0.0 else -1.0)


func advance(time: float) -> void:
	for troop: Troop in _troops:
		for walker: CrowdWalker in troop.walkers:
			walker.show_at(time)


## Films everyone as they are now, until the clock says `until_msec`, one
## frame at least; returns whether nothing is left to film.
func film_shown(until_msec: float) -> bool:
	for troop: Troop in _troops:
		for walker: CrowdWalker in troop.walkers:
			while not walker.is_filmed():
				walker.film_next()
				if Time.get_ticks_msec() >= until_msec:
					return false
	return true


## The air between the eye and each lane under `light`; a plain ground, to
## cut figures out of, `has_air` not.
func show_light(light: StageLight, has_air: bool) -> void:
	# A dark grey with a breath of the hour in it, never the pale of the sky.
	var color := _SHADE.lerp(light.near, 0.2)
	for index: int in rows.size():
		var far := inverse_lerp(LANES[-1], LANES[0], LANES[index])
		(rows[index].material as ShaderMaterial).set_shader_parameter(&"haze", Color(color, lerpf(HAZE_SHARES.x, HAZE_SHARES.y, far) if has_air else 0.0))


## Goes with the camera, as `backdrop` does.
func follow(backdrop: StageBackdrop) -> void:
	visible = backdrop.is_from_side
	if not visible:
		return
	for index: int in rows.size():
		rows[index].transform = backdrop.get_lane_transform(LANES[index])
		if not covers.is_empty():
			covers[index].transform = rows[index].transform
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
		# Every look once before any comes again, and every lane filled alike.
		var lane := LANE_TURNS[(index + index / LANES.size()) % LANES.size()]
		var kind := (index * LOOK_STRIDE + _seed) % looks.size()
		var walker := CrowdWalker.new(looks[kind], LANES[lane], _seed * 1000 + index + troop_index * 400, _get_reel)
		walker.reach = _reach
		# Spread over the street, not in one heap.
		walker.first_place = lerpf(-1.0, 1.0, fposmod(index * SPREAD + 0.08 * walker.dice.randf(), 1.0))
		if is_flock:
			walker.first_place = walker.first_place * 0.5 - way * 0.4
		rows[lane].add_child(walker)
		troop.walkers.append(walker)
		walker.begin(move_id, time, is_there, way)


func _get_reel(look: CrowdLook, act: CrowdLook.Act) -> CrowdReel:
	var key := "%s:%d" % [look.id, act]
	if not _reels.has(key):
		_reels[key] = look.make_reel(act, _pixels)
	return _reels[key]


func _get_screen_scale() -> float:
	return absf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().y) if is_inside_tree() else 1.0
