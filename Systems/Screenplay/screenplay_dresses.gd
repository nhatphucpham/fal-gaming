class_name ScreenplayDresses
extends RefCounted
## Who can wear what in a screenplay, so clothes that nobody has cut for a
## body become a problem that says so. The clothes themselves are drawn
## elsewhere (SideWardrobe, SideCostume); a test keeps the two in step.
## [codeblock]
## var problem := ScreenplayDresses.find_problem(actor)
## [/codeblock]

## Clothes of today, which nobody carries a sword in unless told to.
const MODERN: Array[StringName] = [&"build.modern", &"build.shirt", &"build.suit", &"build.tee", &"build.hoodie", &"build.trench", &"build.frock", &"build.short_skirt", &"build.short_frock", &"build.pupil", &"build.doctor", &"build.army", &"build.sport"]
const WOMENS: Array[StringName] = [&"build.four_flaps", &"build.nhat_binh", &"build.frock", &"build.short_skirt", &"build.short_frock"]
## Only for grown women, and only for grown men.
const GROWN_WOMENS: Array[StringName] = [&"build.short_skirt", &"build.short_frock"]
const GROWN_MENS: Array[StringName] = [&"build.bare"]
## Drawn for the stout man only.
const STOUT: Array[StringName] = [&"build.apron", &"build.silk", &"build.monk"]
## Costumes that nobody has cut for the strong man.
const NARROW: Array[StringName] = [
	&"build.ao_dai", &"build.ba_ba", &"build.hanfu", &"build.dragon", &"build.official", &"build.pilgrim",
	&"build.shirt", &"build.suit", &"build.tee", &"build.hoodie", &"build.trench", &"build.pupil", &"build.doctor", &"build.army", &"build.sport",
]
## Bodies that no short skirt is cut for.
const _NO_SHORT_SKIRT: Array[StringName] = [&"body.child", &"body.elder"]
## Bodies that a man's `build.modern` is cut for.
const _MODERN_BODIES: Array[StringName] = [&"", &"body.scholar", &"body.swordsman"]


## Why `actor` cannot wear their clothes, "" when they can.
static func find_problem(actor: ScreenplayActor) -> String:
	var dress := actor.dress_id
	var is_woman := actor.gender == &"gender.female"
	if dress == &"build.modern" and not _can_be_modern(actor):
		return "đồ hiện đại mới chỉ có cho người lớn dáng thon; %s chưa mặc được. Áo sơ mi, áo thun, áo vest thì ai cũng mặc được." % actor.name
	if dress in STOUT and (actor.body_id != &"body.stout" or is_woman):
		return "tạp dề, áo gấm và cà sa mới chỉ có cho nam mập (thêm \"mập\"); %s chưa mặc được." % actor.name
	if dress in WOMENS and not is_woman:
		return "áo tứ thân, áo nhật bình và các loại váy chỉ dành cho nữ; %s không mặc được." % actor.name
	if dress in GROWN_WOMENS and actor.body_id in _NO_SHORT_SKIRT:
		return "váy ngắn và đầm ngắn chỉ có cho phụ nữ trẻ; %s mặc váy liền được." % actor.name
	if dress in GROWN_MENS and (is_woman or actor.body_id == &"body.child"):
		return "ở trần chỉ có cho đàn ông; %s cần một bộ đồ." % actor.name
	if dress in NARROW and actor.body_id == &"body.fighter" and not is_woman:
		return "nam lực lưỡng mới chỉ mặc được võ phục, đồ dạ hành hoặc mình trần; %s chưa mặc được bộ này." % actor.name
	return ""


static func can_wear(actor: ScreenplayActor, dress_id: StringName) -> bool:
	var trial := ScreenplayActor.new()
	trial.gender = actor.gender
	trial.body_id = actor.body_id
	trial.dress_id = dress_id
	return find_problem(trial) == ""


static func _can_be_modern(actor: ScreenplayActor) -> bool:
	if actor.body_id in [&"body.child", &"body.elder"]:
		return false
	return actor.gender == &"gender.female" or _MODERN_BODIES.has(actor.body_id)
