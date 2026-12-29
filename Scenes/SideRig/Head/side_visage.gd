class_name SideVisage
extends RefCounted
## What makes one person's face his own, whatever his type of head: the set
## of his eyes and brows, his bones, and the hair he is known by. Moods move
## it like any other face. A new one is an entry in `_make_all` and one word
## in the vocabulary.
## [codeblock]
## look.visage = SideVisage.find(&"visage.strategist")
## [/codeblock]

## Added to the numbers of its type's SideSkull.
var jaw: float = 0.0
var gaunt: float = 0.0
var nose: float = 0.0
var ridge: float = 0.0
## How deep the shade on its planes is (SideRelief): 0 for a flat face, 1 is strong.
var relief: float = 0.0
## His face drawn anew in detail; null for the features of its type.
var fine: SideFineFace

## How far the outer end of the eye is higher than the inner one.
var eye_tilt: float = 0.0
## Its outer half against the usual one.
var eye_length: float = 1.0
var eye_size: float = 1.0
## How open it is when calm.
var openness: float = 1.0
## A second line over the lid; tired shade under the eye.
var has_crease: bool = false
var has_bags: bool = false
## Paint drawn out from the corner of the eye; clear for none.
var liner := Color.TRANSPARENT
## Powder on the lid, deepest at its outer end; clear for none.
var lid_color := Color.TRANSPARENT
## Full lips, the lower one shining this much; 0 for plain ones.
var gloss: float = 0.0

## Half its width at the nose, at its thickest and where it ends; 0 for the
## plain line of the head.
var brow := Vector3.ZERO
## Its outer end higher, and all of it closer to the eye.
var brow_tilt: float = 0.0
var brow_drop: float = 0.0
## Clear for the colour of its type.
var brow_color := Color.TRANSPARENT

var lip_color := Color.TRANSPARENT
## How the mouth rests: 1 smiles, 0 is flat.
var calm_bend: float = 1.0
var cheek := Color.TRANSPARENT
## When the script names none.
var iris := Color.TRANSPARENT
## Light caught in the lower half of the iris, and a dark rim round it.
var has_deep_iris: bool = false
## Single lashes at the outer end of the upper lid.
var lashes: int = 0
var skin := Color.TRANSPARENT
var hair := Color.TRANSPARENT

## Worn when the script names no other, and the second colour in it.
var hairdo: StringName = &""
var hair_accent := Color.TRANSPARENT
## What it is tied with.
var ribbon := Color.TRANSPARENT

static var _all: Dictionary[StringName, SideVisage] = {}


## By a script's word; null for the face of its type.
static func find(visage_id: StringName) -> SideVisage:
	if _all.is_empty():
		_make_all()
	return _all.get(visage_id)


static func get_ids() -> Array[StringName]:
	find(&"")
	return _all.keys()


## The points of an open or shut eye as this face has them. `nose`: which
## way the nose is.
func set_eye(points: PackedVector2Array, center: Vector2, nose_way: float) -> PackedVector2Array:
	const HALF: float = 2.15
	var out := points.duplicate()
	for index: int in out.size():
		var outward := (center.x - out[index].x) * nose_way
		if outward > 0.0:
			out[index].x = center.x - outward * eye_length * nose_way
		out[index].y -= eye_tilt * clampf(outward / HALF, -0.6, 1.3)
	return out


static func _make_all() -> void:
	_make_strategist(_add(&"visage.strategist"))
	_make_phoenix(_add(&"visage.phoenix"))


static func _add(visage_id: StringName) -> SideVisage:
	var out := SideVisage.new()
	_all[visage_id] = out
	return out


# Calm steel-blue eyes under sword-shaped brows, and one grey lock.
static func _make_strategist(out: SideVisage) -> void:
	out.jaw = 0.1
	out.gaunt = 0.2
	out.nose = 0.2
	out.ridge = 0.3
	out.relief = 0.3
	out.eye_tilt = 0.25
	out.eye_length = 1.1
	out.eye_size = 1.02
	out.openness = 0.84
	out.has_deep_iris = true
	out.has_crease = true
	out.brow = Vector3(0.42, 0.74, 0.1)
	out.brow_tilt = 0.2
	out.brow_drop = 0.35
	out.brow_color = Color("2b272d")
	out.calm_bend = 0.65
	out.cheek = Color(SidePalette.BLUSH, 0.08)
	out.iris = Color("46606e")
	out.skin = Color("f6cca6")
	out.hair = Color("26242b")
	out.hairdo = &"hair.wolf"
	out.hair_accent = Color("8f909b")
	out.ribbon = Color("4d5a66")
	out.jaw = -0.55
	out.gaunt = 0.1
	out.nose = 0.0
	out.ridge = 0.0
	out.eye_tilt = 0.0
	out.eye_length = 1.0
	out.openness = 1.0
	out.lip_color = Color("c07e6b")
	var fine := SideFineFace.new()
	fine.profile = "Q9.5-15.4 9.5-14.5Q9.45-13.6 9.15-12.8Q9.05-12.1 9.4-11.2Q9.95-9.6 10.65-8Q10.9-7.3 10.55-6.95Q10.1-6.7 9.5-6.65Q9.25-6.3 9.35-5.7Q9.65-5.3 9.5-4.9Q9.35-4.5 9.1-4.4Q9.35-4.1 9.2-3.7Q9-3.2 8.75-3Q8.6-2.6 8.75-2.1Q8.85-1.4 8.5-1Q8.1-.6 7.4-.6L6.9-.7"
	fine.far_side = "Q9.6-15 9.55-13.4Q9.4-12 8.85-10.8Q9.15-9.4 9.05-8.2Q8.85-6.6 8.2-4.6Q7.8-3.2 7.35-2Q6.95-.85 6-.7L4-.75"
	fine.half_front = "Q8.75-11.8 8.4-10L7.55-7Q7.15-5.3 6.4-4.3Q6-3.75 5.1-3.1L2.6-.95Q2-.35 1.15-.28Q.6-.25 0-.25"
	fine.front_width = 0.93
	fine.eye = "M2.5-10.55Q3-11.5 3.8-11.85Q4.9-12.1 5.7-11.75Q6.2-11.45 6.45-10.95Q5.8-10.2 4.8-10Q3.6-9.9 2.9-10.25Z"
	fine.lid = "M2.4-10.5Q3-11.55 3.8-11.9Q4.9-12.15 5.75-11.8Q6.3-11.5 6.6-10.9"
	fine.low_lid = "M2.9-10.25Q3.6-9.9 4.8-10Q5.8-10.2 6.45-10.95"
	fine.side_eye = "M8.3-11.7Q8.6-10.9 8.05-10.15Q6.9-10 5.7-10.9Q6.6-11.9 8.3-11.7Z"
	fine.side_lid = "M8.6-11.65Q7.6-12.1 6.7-11.8Q6-11.5 5.35-10.8"
	fine.side_low_lid = "M8.05-10.1Q6.9-9.95 5.7-10.9"
	fine.lid_weight = Vector3(0.06, 0.18, 0.1)
	fine.fold = 0.6
	fine.iris_size = Vector2(1.12, 1.32)
	fine.brow = Vector3(0.16, 0.36, 0.05)
	fine.mouth_half = 1.8
	fine.lip_top = "M-1.8-4.85Q-.9-5.25-.4-5.2Q0-5.1 .4-5.2Q.9-5.25 1.8-4.85"
	fine.lip_low = "M-1.8-4.85Q-1.2-4.2-.6-4.05Q0-3.95 .6-4.05Q1.2-4.2 1.8-4.85"
	fine.lip_strength = 0.3
	out.fine = fine


# Narrow amber eyes that rise to the temples, under thin brows.
static func _make_phoenix(out: SideVisage) -> void:
	out.nose = -0.25
	out.gaunt = 0.15
	out.relief = 0.22
	out.eye_tilt = 0.5
	out.eye_length = 1.18
	out.eye_size = 0.98
	out.openness = 0.72
	out.has_deep_iris = true
	out.has_crease = true
	out.liner = Color("3a2229")
	out.lashes = 2
	out.brow = Vector3(0.18, 0.34, 0.08)
	out.brow_tilt = -0.3
	out.brow_color = Color("5f3d36")
	out.lid_color = Color("d09a80", 0.3)
	out.cheek = Color("ee9a86", 0.24)
	out.lip_color = Color("d27c70")
	out.gloss = 0.35
	out.calm_bend = 1.3
	out.iris = Color("8a5d2e")
	out.skin = Color("fbdcc4")
	out.hair = Color("4a2c2b")
	out.hairdo = &"hair.phoenix"
	out.hair_accent = Color("7c4a3c")
	out.ribbon = Color("96564a")
	out.jaw = 0.0
	out.gaunt = 0.0
	out.nose = 0.0
	out.eye_tilt = 0.0
	out.eye_length = 1.0
	out.openness = 1.0
	var fine := SideFineFace.new()
	fine.profile = "Q9.4-15.1 9.25-14.2Q9-13.2 8.9-12.4Q8.95-11.4 9.45-10.1Q10.1-8.6 10.6-7.85Q10.8-7.3 10.4-6.95Q9.9-6.7 9.4-6.65Q9.15-6.3 9.25-5.7Q9.6-5.3 9.5-4.85Q9.35-4.5 9.05-4.4Q9.35-4.1 9.2-3.65Q8.95-3.2 8.6-3.05Q8.5-2.6 8.55-2.2Q8.6-1.5 8.2-1Q7.8-.65 7.3-.65L6.9-.7"
	fine.far_side = "Q9.5-15 9.4-13.4Q9.2-12 8.75-11Q9-9.6 8.9-8.4Q8.6-6.6 7.9-4.5Q7.4-3 6.9-1.9Q6.5-.9 5.6-.72L4-.75"
	fine.half_front = "Q8.7-11.6 8.3-9.7Q7.9-7.6 7.2-6.1Q6.5-4.7 5.2-3.5L2.6-1.35Q1.7-.6 .9-.43Q.4-.35 0-.35"
	fine.eye = "M2.5-10.25Q3-11.5 3.9-12Q4.9-12.35 5.8-12Q6.4-11.6 6.75-11Q6.1-10.1 4.9-9.85Q3.6-9.7 2.9-10.05Z"
	fine.lid = "M2.4-10.2Q2.95-11.55 3.9-12.05Q4.9-12.4 5.85-12.05Q6.45-11.65 6.85-11"
	fine.low_lid = "M2.9-10.05Q3.6-9.7 4.9-9.85Q6.1-10.1 6.7-10.95"
	fine.side_eye = "M8.25-12Q8.55-10.95 8-9.95Q6.7-9.85 5.5-10.9Q6.5-12.2 8.25-12Z"
	fine.side_lid = "M8.55-11.9Q7.4-12.45 6.4-12.05Q5.7-11.7 5.15-10.95"
	fine.side_low_lid = "M8-9.9Q6.7-9.8 5.5-10.9"
	fine.lid_weight = Vector3(0.05, 0.17, 0.1)
	fine.wing = Vector2(0.4, -0.1)
	fine.fold = 0.65
	fine.iris_size = Vector2(1.28, 1.56)
	fine.brow = Vector3(0.09, 0.2, 0.04)
	fine.mouth_half = 1.45
	fine.lip_top = "M-1.45-4.85Q-.75-5.28-.32-5.24Q0-5.12 .32-5.24Q.75-5.28 1.45-4.85"
	fine.lip_low = "M-1.45-4.85Q-1-4.2-.5-4.05Q0-3.97 .5-4.05Q1-4.2 1.45-4.85"
	fine.lip_strength = 0.6
	out.fine = fine

