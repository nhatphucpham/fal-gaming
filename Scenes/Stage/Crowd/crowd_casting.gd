class_name CrowdCasting
extends RefCounted
## Who a crowd is made of: for each kind, characters in the words of a
## script. A new kind is a row here and its words in the vocabulary
## (`crowds`); a new way to behave is CrowdWalker's.

const KINDS: Dictionary[StringName, Array] = {
	&"crowd.folk": [
		"nam, nghèo", "nữ, tay không, áo dài, áo xanh lá", "ông lão", "nam, thư sinh, áo xanh nhạt", "nữ, nghèo", "nam, mập, áo nâu", "bé gái, áo hồng",
		"nữ, tay không, áo dài, tóc búi, áo tím", "nam, áo ngắn, tay không, áo xám", "bà lão", "nam, lực lưỡng, võ phục, áo nâu nhạt", "bé trai, áo xanh dương",
	],
	&"crowd.soldiers": ["nam, thương khiên", "nam, khiên", "nam, thương khiên, da ngăm", "nữ, khiên", "nam, khiên, có râu", "nam, thương khiên, có râu"],
	&"crowd.children": ["bé gái, áo hồng", "bé trai, áo xanh dương", "bé gái, áo vàng", "bé trai, áo xanh lá", "bé gái, áo tím", "bé trai, áo đỏ"],
	&"crowd.modern": [
		"nữ, đồ hiện đại, áo hồng", "nam, đồ hiện đại, áo xanh dương", "nữ, đồ hiện đại, tóc ngắn, áo trắng", "nam, đồ hiện đại, áo xám", "nữ, đồ hiện đại, tóc búi, áo vàng",
		"nam, đồ hiện đại, tóc nâu, áo xanh lá", "nữ, đồ hiện đại, áo đen", "nam, đồ hiện đại, áo đỏ",
	],
}
## What people do now and then while they stand about.
const GESTURES: Array[StringName] = [&"act.look", &"act.nod", &"act.point", &"act.think", &"act.laugh", &"act.call", &"act.shake_head"]

static var _looks: Dictionary[StringName, Array] = {}


static func get_looks(kind_id: StringName) -> Array[SideLook]:
	if not _looks.has(kind_id):
		var looks: Array[SideLook] = []
		for actor: ScreenplayActor in read(kind_id).cast.values():
			looks.append(SideCasting.make_look(actor))
		_looks[kind_id] = looks
	return _looks[kind_id]


static func read(kind_id: StringName) -> Screenplay:
	var lines: PackedStringArray = []
	for index: int in KINDS[kind_id].size():
		lines.append("Nhân vật %d: %s" % [index, KINDS[kind_id][index]])
	return ScreenplayParser.parse("\n".join(lines))
