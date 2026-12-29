class_name ScreenplayMounts
extends RefCounted
## Who rides whom by now in a scene: getting on a horse makes one actor of
## two, getting down makes two of one. The parser asks it what somebody can
## do, StageTimeline whom to show; both begin every scene afresh.
## [codeblock]
## var mounts := ScreenplayMounts.new(screenplay.cast)
## var horse := mounts.mount("Phong")
## mounts.get_actor("Phong").is_mounted()
## [/codeblock]

## Whom the script does not name, but somebody rides or has got down from.
const NAMELESS: String = "Ngựa của %s"

var _cast: Dictionary[String, ScreenplayActor]
## Who is not what the cast says.
var _now: Dictionary[String, ScreenplayActor] = {}
var _horses: Dictionary[String, String] = {}


## `cast` may still grow.
func _init(cast: Dictionary[String, ScreenplayActor]) -> void:
	_cast = cast


func open_scene() -> void:
	_now.clear()
	_horses.clear()


## Nobody has got on a horse or down in this scene.
func is_empty() -> bool:
	return _now.is_empty() and _horses.is_empty()


## As it is now; null for nobody.
func get_actor(actor_name: String) -> ScreenplayActor:
	return _now.get(actor_name, _cast.get(actor_name))


static func is_horse(actor: ScreenplayActor) -> bool:
	return actor != null and ScreenplayBeasts.RIDDEN.has(actor.beast_id)


## Who sits on `horse_name`, or "".
func find_rider(horse_name: String) -> String:
	var rider: Variant = _horses.find_key(horse_name)
	return rider if rider != null else ""


## `rider_name` gets on `horse_name`, or on the first horse that is free, or
## on one that nobody has spoken of. Returns the horse's name.
func mount(rider_name: String, horse_name: String = "") -> String:
	if horse_name == "":
		horse_name = _find_free_horse()
	if horse_name == "":
		horse_name = NAMELESS % rider_name
		_now[horse_name] = _make_horse(horse_name, &"horse", get_actor(rider_name))
	var horse := get_actor(horse_name)
	var rider := get_actor(rider_name).copy()
	rider.mount_id = horse.beast_id
	# The two are one picture, as large as the horse is.
	rider.is_big = horse.is_big
	rider.is_small = horse.is_small
	_now[rider_name] = rider
	_horses[rider_name] = horse_name
	return horse_name


## Returns the name of the horse that is left standing.
func dismount(rider_name: String) -> String:
	var rider := get_actor(rider_name)
	var horse_name: String = _horses.get(rider_name, NAMELESS % rider_name)
	if get_actor(horse_name) == null:
		_now[horse_name] = _make_horse(horse_name, rider.mount_id, rider)
	_horses.erase(rider_name)
	if _cast[rider_name].is_mounted():
		_now[rider_name] = _cast[rider_name].copy()
		_now[rider_name].mount_id = &""
	else:
		_now.erase(rider_name)
	return horse_name


func _find_free_horse() -> String:
	for names: Array in [_cast.keys(), _now.keys()]:
		for actor_name: String in names:
			if is_horse(get_actor(actor_name)) and find_rider(actor_name) == "":
				return actor_name
	return ""


static func _make_horse(horse_name: String, beast_id: StringName, rider: ScreenplayActor) -> ScreenplayActor:
	var horse := ScreenplayActor.new()
	horse.name = horse_name
	horse.beast_id = beast_id
	horse.class_id = &"class.plain"
	horse.is_big = rider.is_mounted() and rider.is_big
	horse.is_small = rider.is_mounted() and rider.is_small
	return horse
