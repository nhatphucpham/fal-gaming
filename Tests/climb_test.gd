extends SceneTree

# Climbing and riding: the words and what they refuse, hands that keep to the edge whoever climbs and however high it is,
# a way up, over, down and out without a jump, where the timeline puts what is climbed, and one who gets on a horse and
# down again without anybody lost or shown twice.

const STEP_SEC: float = 1.0 / 30.0
const CAST: String = "Nhân vật Na: %s\nNhân vật Hùng: nam, kiếm\nNhân vật Mây: con ngựa trắng\nCảnh: phông trắng, cắt thẳng\n"
const WORDS: Dictionary[String, StringName] = {
	"leo lên": &"act.climb_on", "leo lên tượng": &"act.climb_on", "leo lên voi đá": &"act.climb_on", "leo qua tường": &"act.climb_over", "trèo tường": &"act.climb_over",
	"chui xuống hầm": &"act.climb_down", "chui lên": &"act.climb_out", "lên ngựa": &"act.mount", "leo lên ngựa": &"act.mount", "leo lên Mây": &"act.mount", "lên ngựa Mây": &"act.mount",
}
const REFUSED: Array[String] = [
	"Na lên ngựa Hùng", "Na xuống ngựa", "Na leo qua ban thờ", "Na leo lên cửa hầm", "Mây leo qua tường", "Na lên ngựa Mây\nHùng lên ngựa Mây", "Na lên ngựa Mây\nMây chạy ra",
	"Na lên ngựa\nNa leo qua tường", "Na lên ngựa\nNa lên ngựa",
]
## One for each way of having the hands full.
const WEAPONS: Array[SideLook.Weapon] = [
	SideLook.Weapon.NONE, SideLook.Weapon.SWORD, SideLook.Weapon.SPEAR, SideLook.Weapon.CANE, SideLook.Weapon.SHIELD, SideLook.Weapon.SPEAR_SHIELD,
]
## Half as wide and as high as things may be, in rig units; the last one is above the heads of children.
const SIZES: Dictionary[StringName, Array] = {
	&"clip.climb_on": [Vector2(12, 40), Vector2(20, 48), Vector2(14, 84)],
	&"clip.climb_over": [Vector2(7, 66), Vector2(9, 50), Vector2(6, 84)],
	&"clip.climb_down": [Vector2(20, 8)],
}

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	_test_words()
	_test_catalog()
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		for weapon: SideLook.Weapon in WEAPONS:
			if weapon == SideLook.Weapon.NONE or not SideBodies.get_body(body_kind).is_harmless:
				_test_hands(body_kind, weapon)
	_test_places()
	for who: String in ["nữ, kiếm", "bé gái", "nam, mập", "bà lão", "nam, thương khiên"]:
		_test_stage(who)
		_test_riding(who)
	print("climb_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


static func _read(lines: String, who: String = "nữ, tay không") -> Screenplay:
	return ScreenplayParser.parse(CAST % who + lines)


func _open(lines: String, who: String = "nữ, tay không") -> StageView:
	var play := _read(lines, who)
	_check(play.is_valid(), "\"%s\" reads: %s" % [lines, play.problems])
	var stage := StageView.new()
	stage.size = Vector2(640, 360)
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	stage.play()
	return stage


func _test_words() -> void:
	for words: String in WORDS:
		var play := _read("Na " + words)
		_check(play.is_valid() and play.cues[-1].id == WORDS[words], "\"%s\" is %s: %s" % [words, WORDS[words], play.problems])
	for down: String in ["xuống ngựa", "leo xuống"]:
		_check(_read("Na lên ngựa\nNa " + down).cues[-1].id == &"act.dismount", "a rider's \"%s\"" % down)
	_check(_read("Na leo lên tượng\nNa leo xuống").cues[-1].id == &"act.rise", "down from a statue")
	for lines: String in REFUSED:
		_check(_read(lines).problems.size() == 1, "\"%s\" is a problem: %s" % [lines, _read(lines).problems])
	_check(_read("Na lên ngựa Mây\nCảnh: rừng trúc\nMây hí").is_valid(), "a new scene begins without riders")


func _test_catalog() -> void:
	for id: StringName in [&"act.climb_on", &"act.climb_over", &"act.climb_down", &"act.climb_out"]:
		var climb := StageClimbs.find(id)
		_check(SideClimbClips.WAYS.has(climb.clip_id) and PropCatalog.get_row(climb.usual_prop_id).climb_id == climb.climb_id, "%s has its clip and its prop" % id)


# Each hand that holds on is at the place it holds, and the body goes there smoothly.
func _test_hands(body_kind: SideBodies.Kind, weapon: SideLook.Weapon) -> void:
	const FASTEST: float = 18.0 ## Rig units a step, in a leap or a fall.
	const LOOSEST: float = 5.5
	const LEAP_SEC: float = 0.8
	for clip_id: StringName in SIZES:
		for size: Vector2 in SIZES[clip_id]:
			var look := SideLook.new(SideLook.Outfit.ROBE, weapon)
			look.body = body_kind
			var motion := SideMotion.new(look)
			var sunk := clip_id == &"clip.climb_down"
			motion.climb = SideClimb.new(size.x + 16.0, size.x, size.y)
			motion.play(clip_id, true, SideMotion.Posture.STANDING)
			var who := "%s with %s, %s of %s" % [SideBodies.Kind.find_key(body_kind), SideLook.Weapon.find_key(weapon), clip_id, size]
			var before := Vector2.ZERO
			var worst := 0.0
			var worst_sec := 0.0
			var fastest := 0.0
			for step: int in ceili(SideClips.get_frames(clip_id) / SideMotion.CLIP_FPS / STEP_SEC):
				motion.step(STEP_SEC)
				fastest = maxf(fastest, motion.climb.place.distance_to(before))
				before = motion.climb.place
				# Until the leap is over they only reach for a high edge.
				if step * STEP_SEC > LEAP_SEC or (sunk and step > 0):
					var gap := _get_gap(motion)
					if gap > worst:
						worst = gap
						worst_sec = step * STEP_SEC
			_check(fastest < FASTEST, "%s goes smoothly: %.1f" % [who, fastest])
			_check(worst < LOOSEST, "%s holds on: %.1f at %.2f" % [who, worst, worst_sec])
			if clip_id == &"clip.climb_over":
				_check(absf(before.y) < 0.5 and before.x > motion.climb.middle + size.x, "%s is on the ground beyond: %s" % [who, before])
			elif sunk:
				_check(before.y < -90.0 * motion.body.leg_scale, "%s is gone: %s" % [who, before])
			else:
				_check(before.y >= 0.0 and absf(before.x - motion.climb.middle) < 1.0, "%s sits on top: %s" % [who, before])


func _get_gap(motion: SideMotion) -> float:
	var gap := 0.0
	for side: int in 2:
		if motion.climb.get_hold(side) >= 1.0 and not _is_busy(motion.frame.pose.v, side):
			gap = maxf(gap, motion.frame.local[SideRig.HA + side].distance_to(motion.climb._get_local(side)))
	return gap


static func _is_busy(v: PackedFloat32Array, side: int) -> bool:
	return v[SidePose.HOLD] > 0.0 if side == SideRig.NEAR else v[SidePose.SHIELD] > 0.0 and v[SidePose.SLUNG] < 1.0


func _find_cue(stage: StageView, id: StringName) -> ScreenplayCue:
	for cue: ScreenplayCue in stage.timeline.cues:
		if cue.id == id:
			return cue
	return null


# What is climbed is what the script put there, else something is brought, apart from what stands there.
func _test_places() -> void:
	var stage := _open("Đạo cụ: bức tường chỗ 60\nNa đứng sẵn chỗ -20\nNa leo qua tường")
	var cue := _find_cue(stage, &"act.climb_over")
	_check(cue.climbed_x == 60.0 and not cue.brings_prop, "the wall that is there: %s" % cue.climbed_x)
	stage.free()
	stage = _open("Na đứng sẵn giữa\nNa leo qua tường\nNa leo lên tượng\nNa leo xuống\nNa leo qua tường\nNa chui xuống hầm")
	var stands: Dictionary[StringName, float] = {}
	var brought := 0
	for one: ScreenplayCue in stage.timeline.cues:
		if one.brings_prop:
			brought += 1
			stands[one.climbed_id] = one.climbed_x
	_check(brought == 3 and stands.size() == 3, "each of them once: %s" % stands)
	for id: StringName in stands:
		for other: StringName in stands:
			_check(id == other or absf(stands[id] - stands[other]) > 60.0, "%s and %s stand apart: %s" % [id, other, stands])
	stage.advance(STEP_SEC)
	_check(stage.props.get_pieces().size() == 3, "they are there from the beginning")
	stage.free()


# On the stage nobody jumps from one place to another, going back in time included.
func _test_stage(who: String) -> void:
	const FARTHEST: float = 9.0 ## Stage units a step; out of the cellar from its middle.
	var stage := _open("Na đứng sẵn chỗ -40\nNa leo lên tượng chỗ 0\nNa vẫy tay\nNa leo xuống\nNa leo qua tường chỗ 90\nNa chui xuống hầm chỗ -80\nChờ: 1\nNa chui lên", who)
	var before := -40.0
	while stage.is_playing:
		stage.advance(STEP_SEC)
		var actor: StageActor = stage._cast.get("Na")
		if actor != null and actor.visible:
			var x := actor.position.x
			_check(absf(x - before) < FARTHEST, "%s goes on at %.2f: %.1f to %.1f" % [who, stage.time, before, x])
			before = x
		else:
			before = -80.0
	stage.free()


# Two become one and two again, and the horse is where it was left.
func _test_riding(who: String) -> void:
	var stage := _open("Mây đứng sẵn chỗ 30\nNa đứng sẵn chỗ -40\nChờ: 0.5\nNa lên ngựa Mây\nNa đi tới bên trái\nNa xuống ngựa\nChờ: 1\nNa đi ra bên phải", who)
	var up := _find_cue(stage, &"act.mount")
	var down := _find_cue(stage, &"act.dismount")
	var names := func() -> Array: return stage._get_troupe().filter(func(actor: StageActor) -> bool: return actor.visible).map(func(actor: StageActor) -> String: return actor.actor.name)
	while stage.time < up.start - 0.1:
		stage.advance(STEP_SEC)
	_check(names.call().size() == 2 and not stage._cast["Na"].actor.is_mounted(), "%s and a horse: %s" % [who, names.call()])
	while stage.time < up.start + up.seconds + 0.1:
		stage.advance(STEP_SEC)
	_check(names.call() == ["Na"] and stage._cast["Na"].actor.is_mounted(), "%s rides: %s" % [who, names.call()])
	while stage.time < down.start + down.seconds + 0.3:
		stage.advance(STEP_SEC)
	_check(names.call().size() == 2 and not stage._cast["Na"].actor.is_mounted(), "%s has got down: %s" % [who, names.call()])
	var horse_x := stage.get_actor_x("Mây")
	while stage.is_playing:
		stage.advance(STEP_SEC)
	_check(stage.get_actor_x("Mây") == horse_x, "the horse of %s waits" % who)
	stage.free()
