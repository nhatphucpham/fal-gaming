class_name SideCords
extends RefCounted
## Which soft strands a look carries, and how long: SideStrands keeps one
## place for each kind, empty when nobody wears it. Hair and outfit choose
## apart from each other.
## [codeblock]
## var strands := SideStrands.new(SideCords.get_cords(look))
## [/codeblock]


## One strand: how many points, how far apart, and the joint it hangs from.
class Cord:
	extends RefCounted
	var count: int
	var segment: float
	var anchor: int
	## A long gown: it lies softly on the legs, a push moves it at once.
	var is_gown: bool = false

	func _init(points: int, length: float, joint: int) -> void:
		count = points
		segment = length
		anchor = joint


## As long as fits a child, of a grown-up's.
const CHILDS_HAIR: float = 0.62

static var _long_hair: Dictionary[int, Cord] = {
	SideStrands.HAIR: Cord.new(10, 5.6, SideRig.NAPE), SideStrands.LOCK: Cord.new(5, 2.5, SideRig.TEMPLE),
	SideStrands.RIBBON_A: Cord.new(7, 4.6, SideRig.NAPE), SideStrands.RIBBON_B: Cord.new(6, 4.2, SideRig.NAPE),
}
static var _headband: Dictionary[int, Cord] = {
	SideStrands.RIBBON_A: Cord.new(6, 4.0, SideRig.KNOT), SideStrands.RIBBON_B: Cord.new(5, 3.6, SideRig.KNOT),
}
static var _coat_tails: Dictionary[int, Cord] = {
	SideStrands.TAIL_F: Cord.new(12, 3.2, SideRig.BELT_F), SideStrands.TAIL_B: Cord.new(12, 3.25, SideRig.BELT_B),
}
static var _gown_tails: Dictionary[int, Cord] = {SideStrands.TAIL_F: _make_gown(SideRig.BELT_F), SideStrands.TAIL_B: _make_gown(SideRig.BELT_B)}
static var _cuffs: Dictionary[int, Cord] = {SideStrands.CUFF_F: Cord.new(2, SideCuff.LENGTH, SideRig.WR), SideStrands.CUFF_B: Cord.new(2, SideCuff.LENGTH, SideRig.WR_B)}
## Of a slender man: a cap's ribbons, a high tail, hair down the back.
static var _cap_ribbons: Dictionary[int, Cord] = {SideStrands.RIBBON_A: Cord.new(7, 3.7, SideRig.KNOT), SideStrands.RIBBON_B: Cord.new(7, 3.4, SideRig.KNOT)}
static var _pony: Dictionary[int, Cord] = {SideStrands.HAIR: Cord.new(8, 4.3, SideRig.KNOT)}
static var _half_up: Dictionary[int, Cord] = {SideStrands.HAIR: Cord.new(8, 4.5, SideRig.NAPE)}
static var _beard: Dictionary[int, Cord] = {SideStrands.BEARD: Cord.new(5, 3.1, SideRig.CHIN)}
static var _sash_end: Dictionary[int, Cord] = {SideStrands.TAIL_F: Cord.new(7, 3.0, SideRig.BELT_F)}
## The hem of a short shirt.
static var _shirt_hem: Dictionary[int, Cord] = {
	SideStrands.TAIL_F: Cord.new(5, 2.5, SideRig.BELT_F), SideStrands.TAIL_B: Cord.new(5, 2.5, SideRig.BELT_B),
}

static var _child_hair: Dictionary[int, Cord] = {SideStrands.HAIR: Cord.new(4, 1.45, SideRig.NAPE)}
static var _child_ribbons: Dictionary[int, Cord] = {
	SideStrands.RIBBON_A: Cord.new(5, 2.7, SideRig.KNOT), SideStrands.RIBBON_B: Cord.new(5, 2.5, SideRig.TEMPLE),
}
static var _child_flaps: Dictionary[int, Cord] = {
	SideStrands.TAIL_F: Cord.new(6, 2.0, SideRig.BELT_F), SideStrands.TAIL_B: Cord.new(6, 2.05, SideRig.BELT_B),
}


static func get_cords(look: SideLook) -> Dictionary[int, Cord]:
	var out := _get_own_cords(look)
	if look.hairdo != null and look.hairdo.links > 0 and not SideHat.hides_hair(look.hat):
		out[SideStrands.HAIR] = Cord.new(look.hairdo.links, look.hairdo.link_length * (CHILDS_HAIR if look.body == SideBodies.Kind.CHILD else SideBodies.get_body(look.body).head_size), SideRig.NAPE)
	if look.accessories.any(func(worn: SideAccessory) -> bool: return worn.is_cape):
		out[SideStrands.CAPE] = SideCape.get_cord(SideBodies.get_body(look.body))
	return out


# Coat tails for longer legs.
static func _cut_for(body: SideBody, cords: Dictionary[int, Cord]) -> Dictionary[int, Cord]:
	if body.cloth == 1.0:
		return cords
	var out: Dictionary[int, Cord] = {}
	for kind: int in cords:
		out[kind] = Cord.new(cords[kind].count, cords[kind].segment * body.cloth, cords[kind].anchor)
		out[kind].is_gown = cords[kind].is_gown
	return out


static func _get_own_cords(look: SideLook) -> Dictionary[int, Cord]:
	var out: Dictionary[int, Cord] = {}
	if look.body == SideBodies.Kind.CHILD:
		return _get_child_cords(look)
	var head := SideBodies.get_body(look.body).head
	if head == SideBody.Head.STOUT:
		return out
	if head == SideBody.Head.SCHOLAR:
		_add_scholars_hair(out, look)
	elif not SideLook.CLOSE_CUTS.has(look.hair):
		out.merge(_long_hair)
	if look.has_headband:
		out.merge(_headband, true)
	var body := SideBodies.get_body(look.body)
	if look.has_beard and body.head == SideBody.Head.OLD_MAN:
		out.merge(_beard)
	match look.outfit:
		SideLook.Outfit.ROBE, SideLook.Outfit.MODERN:
			out.merge(_cut_for(body, _coat_tails))
			if look.costume != null and look.costume.has_wide_sleeves:
				out.merge(_cuffs)
		SideLook.Outfit.GOWN:
			out.merge(_cut_for(body, _gown_tails))
			out.merge(_cuffs)
		SideLook.Outfit.TUNIC:
			out.merge(_cut_for(body, _gown_tails))
		SideLook.Outfit.RAGS, SideLook.Outfit.HOMESPUN:
			out.merge(_shirt_hem)
		SideLook.Outfit.ELDER_COAT:
			out.merge(_get_flaps(body, 1.0))
		SideLook.Outfit.ELDER_LONG_COAT:
			out.merge(_get_flaps(body, 1.25))
		_:
			out.merge(_sash_end)
	return out


static func _get_child_cords(look: SideLook) -> Dictionary[int, Cord]:
	var out := _child_flaps.duplicate()
	match SideChildHair.get_cut(look.hair):
		SideLook.Hair.BUNS:
			out.merge(_child_hair)
			out.merge(_child_ribbons)
		SideLook.Hair.SHORT:
			out.merge(_child_hair)
	return out


## What tells one set of strands from another.
static func get_key(look: SideLook) -> String:
	var key := ""
	var cords := get_cords(look)
	for kind: int in cords:
		key += "%d:%d:%d:%d " % [kind, cords[kind].count, roundi(cords[kind].segment * 100.0), int(cords[kind].is_gown)]
	return key


# The two flaps of an old couple's coat, `length` times a short one's.
static func _get_flaps(body: SideBody, length: float) -> Dictionary[int, Cord]:
	const POINTS: int = 6
	var link := (body as SideElderBody).flap if body is SideElderBody else 4.3
	return {SideStrands.TAIL_F: Cord.new(POINTS, link * length, SideRig.BELT_F), SideStrands.TAIL_B: Cord.new(POINTS, link * length * 1.02, SideRig.BELT_B)}


static func _add_scholars_hair(out: Dictionary[int, Cord], look: SideLook) -> void:
	if SideHat.hides_hair(look.hat):
		return
	var is_tail := look.has_high_tail()
	var hangs := not is_tail and look.hair in [SideLook.Hair.HALF_UP, SideLook.Hair.LONG, SideLook.Hair.PONYTAIL]
	if hangs or (is_tail and look.hat != SideLook.Hat.CAP):
		out.merge(_pony if is_tail else _half_up)
	if look.hat == SideLook.Hat.CAP or (look.hat == SideLook.Hat.NONE and (is_tail or hangs)):
		out.merge(_cap_ribbons)


static func _make_gown(joint: int) -> Cord:
	var cord := Cord.new(10, 5.1, joint)
	cord.is_gown = true
	return cord
