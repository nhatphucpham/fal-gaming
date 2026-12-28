class_name SideVisage
extends RefCounted
## What makes one person's face his own, whatever his type of head: the set
## of his eyes and brows, his bones, a scar, a mole, a white lock. Moods move
## it like any other face. A new one is an entry in `_make_all` and one word
## in the vocabulary.
## [codeblock]
## look.visage = SideVisage.find(&"visage.strategist")
## [/codeblock]
## Marks are on the near side and, like clothes and hair, turn over with a
## figure that faces left.

## Added to the numbers of its type's SideSkull.
var jaw: float = 0.0
var gaunt: float = 0.0
var nose: float = 0.0
var ridge: float = 0.0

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
var skin := Color.TRANSPARENT
var hair := Color.TRANSPARENT

## From the near brow down over the cheek.
var has_brow_scar: bool = false
## Under the near eye.
var has_mole: bool = false
## A streak of another colour in the hair, with a loose strand.
var lock := Color.TRANSPARENT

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


# Calm, half-closed eyes under heavy sword-shaped brows; a blade once
# went through one of them, and the hair beside it turned white.
static func _make_strategist(out: SideVisage) -> void:
	out.jaw = 0.1
	out.gaunt = 0.2
	out.nose = 0.2
	out.ridge = 0.3
	out.eye_tilt = 0.25
	out.eye_length = 1.1
	out.eye_size = 1.06
	out.openness = 0.82
	out.brow = Vector3(0.5, 0.88, 0.1)
	out.brow_tilt = 0.75
	out.brow_drop = 0.55
	out.calm_bend = 0.4
	out.cheek = Color(SidePalette.BLUSH, 0.06)
	out.iris = Color("4d7f94")
	out.skin = Color("f6cca6")
	out.has_brow_scar = true
	out.lock = Color("e9e6ee")


# Long eyes that rise to the temples, drawn out in red; thin high brows and
# a mole that looks like a tear.
static func _make_phoenix(out: SideVisage) -> void:
	out.nose = -0.25
	out.gaunt = 0.15
	out.eye_tilt = 0.75
	out.eye_length = 1.18
	out.eye_size = 1.06
	out.openness = 0.94
	out.has_crease = true
	out.liner = Color("d8343c")
	out.brow = Vector3(0.28, 0.5, 0.1)
	out.brow_tilt = 0.9
	out.brow_color = Color("4a2230")
	out.lip_color = Color("c23a44")
	out.calm_bend = 0.7
	out.iris = Color("c98a1e")
	out.skin = Color("fbdcc4")
	out.hair = Color("4a2233")
	out.has_mole = true
