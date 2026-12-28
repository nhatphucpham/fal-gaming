class_name CrowdCasting
extends RefCounted
## Who a crowd is made of: for each kind of people, characters in the words
## of a script; for each kind of herd, animals. A new kind is a row here and
## its words in the vocabulary (`crowds`); any one animal is a kind by itself.
## A new way to behave is CrowdWalker's.

## They share the stage, each led by its own cues.
enum Troop {PEOPLE, ANIMALS, BIRDS}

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
## Whatever animals are there already, else wild ones.
const ANY_ANIMALS: StringName = &"crowd.animals"
const USUAL_ANIMALS: StringName = &"crowd.wildlife"
const HERDS: Dictionary[StringName, Array] = {
	&"crowd.wildlife": [&"doe", &"deer", &"rabbit", &"boar", &"doe", &"fox", &"bear"],
	&"crowd.deer": [&"doe", &"deer", &"doe"],
	&"crowd.horses": [&"horse", &"black_horse", &"horse", &"white_horse"],
	&"crowd.livestock": [&"buffalo", &"hen", &"cow", &"pig", &"rooster", &"duck", &"dog"],
	&"crowd.poultry": [&"hen", &"duck", &"rooster", &"white_duck"],
	&"crowd.birds": [&"heron"],
}
## What people do now and then while they stand about.
const GESTURES: Array[StringName] = [&"act.look", &"act.nod", &"act.point", &"act.think", &"act.laugh", &"act.call", &"act.shake_head"]

static var _looks: Dictionary[StringName, Array] = {}
static var _animals: Dictionary[StringName, CrowdAnimal] = {}


static func has_kind(kind_id: StringName) -> bool:
	return KINDS.has(kind_id) or HERDS.has(kind_id) or ScreenplayBeasts.OWN.has(kind_id) or kind_id == ANY_ANIMALS


static func get_troop(kind_id: StringName) -> Troop:
	if KINDS.has(kind_id):
		return Troop.PEOPLE
	return Troop.BIRDS if CrowdAnimal.FLIERS.has(HERDS.get(kind_id, [kind_id])[0]) else Troop.ANIMALS


static func get_looks(kind_id: StringName) -> Array[CrowdLook]:
	if not _looks.has(kind_id):
		var looks: Array[CrowdLook] = []
		if KINDS.has(kind_id):
			for actor: ScreenplayActor in read(kind_id).cast.values():
				looks.append(CrowdPerson.new(SideCasting.make_look(actor), GESTURES[looks.size() % GESTURES.size()]))
		else:
			for animal_id: StringName in HERDS.get(kind_id, [kind_id]):
				if not _animals.has(animal_id):
					_animals[animal_id] = CrowdAnimal.new(animal_id)
				looks.append(_animals[animal_id])
		_looks[kind_id] = looks
	return _looks[kind_id]


## The people of a kind, as a script has them.
static func read(kind_id: StringName) -> Screenplay:
	var lines: PackedStringArray = []
	for index: int in KINDS[kind_id].size():
		lines.append("Nhân vật %d: %s" % [index, KINDS[kind_id][index]])
	return ScreenplayParser.parse("\n".join(lines))
