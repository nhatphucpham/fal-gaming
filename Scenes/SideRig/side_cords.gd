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

	func _init(points: int, length: float, joint: int) -> void:
		count = points
		segment = length
		anchor = joint


static var _long_hair: Dictionary[int, Cord] = {
	SideStrands.HAIR: Cord.new(10, 5.6, SideRig.NAPE), SideStrands.LOCK: Cord.new(5, 3.6, SideRig.TEMPLE),
	SideStrands.RIBBON_A: Cord.new(7, 4.6, SideRig.NAPE), SideStrands.RIBBON_B: Cord.new(6, 4.2, SideRig.NAPE),
}
static var _headband: Dictionary[int, Cord] = {
	SideStrands.RIBBON_A: Cord.new(6, 4.0, SideRig.KNOT), SideStrands.RIBBON_B: Cord.new(5, 3.6, SideRig.KNOT),
}
static var _coat_tails: Dictionary[int, Cord] = {
	SideStrands.TAIL_F: Cord.new(12, 3.2, SideRig.BELT_F), SideStrands.TAIL_B: Cord.new(12, 3.25, SideRig.BELT_B),
}
static var _sash_end: Dictionary[int, Cord] = {SideStrands.TAIL_F: Cord.new(7, 3.0, SideRig.BELT_F)}

static var _child_hair: Dictionary[int, Cord] = {SideStrands.HAIR: Cord.new(4, 1.45, SideRig.NAPE)}
static var _child_ribbons: Dictionary[int, Cord] = {
	SideStrands.RIBBON_A: Cord.new(5, 2.7, SideRig.KNOT), SideStrands.RIBBON_B: Cord.new(5, 2.5, SideRig.TEMPLE),
}
static var _child_flaps: Dictionary[int, Cord] = {
	SideStrands.TAIL_F: Cord.new(6, 2.0, SideRig.BELT_F), SideStrands.TAIL_B: Cord.new(6, 2.05, SideRig.BELT_B),
}


static func get_cords(look: SideLook) -> Dictionary[int, Cord]:
	var out: Dictionary[int, Cord] = {}
	if look.body == SideBodies.Kind.CHILD:
		return _get_child_cords(look)
	if not SideLook.CLOSE_CUTS.has(look.hair):
		out.merge(_long_hair)
	if look.has_headband:
		out.merge(_headband, true)
	match look.outfit:
		SideLook.Outfit.ROBE, SideLook.Outfit.MODERN:
			out.merge(_coat_tails)
		_:
			out.merge(_sash_end)
	return out


static func _get_child_cords(look: SideLook) -> Dictionary[int, Cord]:
	var out := _child_flaps.duplicate()
	match SideChildHead.get_cut(look.hair):
		SideLook.Hair.BUNS:
			out.merge(_child_hair)
			out.merge(_child_ribbons)
		SideLook.Hair.SHORT:
			out.merge(_child_hair)
	return out


## What tells one set of strands from another.
static func get_key(look: SideLook) -> String:
	if look.body == SideBodies.Kind.CHILD:
		return "child:%d" % SideChildHead.get_cut(look.hair)
	return "%d:%d:%d" % [int(SideLook.CLOSE_CUTS.has(look.hair)), int(look.has_headband), int(look.outfit > SideLook.Outfit.MODERN)]
