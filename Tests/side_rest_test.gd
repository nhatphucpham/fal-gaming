extends SceneTree
## Sitting at a table, kneeling, reading and eating on the side-view rig:
## whoever does it and whatever they carry, the page faces the reader's eyes
## and the eyes go to the page, both hands are free for it, a meal does not
## come and go, and each posture is kept until they rise.
## Run: godot --headless --path . --script res://Tests/side_rest_test.gd

const READS: Array[StringName] = [&"act.read", &"act.read_letter"]
const LOW: Dictionary[StringName, SideMotion.Posture] = {
	&"act.kneel": SideMotion.Posture.KNEELING, &"act.kneel_both": SideMotion.Posture.ON_KNEES,
	&"act.sit": SideMotion.Posture.SEATED, &"act.sit_table": SideMotion.Posture.AT_TABLE, &"act.lie": SideMotion.Posture.LYING,
}
const WORDS: Dictionary[String, StringName] = {
	"quỳ": &"act.kneel_both", "quỳ gối": &"act.kneel_both", "quỳ một gối": &"act.kneel", "ngồi": &"act.sit", "ngồi vào bàn": &"act.sit_table",
	"nằm": &"act.lie", "nằm ngửa": &"act.lie", "nằm ngửa ra": &"act.lie",
	"đọc sách": &"act.read", "đọc giấy": &"act.read_letter", "đọc thư": &"act.read_letter", "ăn": &"act.eat", "ăn cơm": &"act.dine",
}

var _failures: int = 0


func _initialize() -> void:
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		for weapon_kind: SideLook.Weapon in SideLook.Weapon.values():
			if weapon_kind != SideLook.Weapon.NONE and SideBodies.get_body(body_kind).is_harmless:
				continue
			var look := SideLook.new(SideLook.Outfit.ROBE, weapon_kind)
			look.body = body_kind
			_test_reading(look)
			_test_eating(look)
	_test_loops()
	_test_postures()
	_test_words()
	_test_buttocks()
	if _failures == 0:
		print("side_rest_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_rest_test: " + what)


static func _name(look: SideLook) -> String:
	return "%s with %s" % [SideBodies.Kind.find_key(look.body), SideLook.Weapon.find_key(look.weapon)]


static func _play(look: SideLook, action_id: StringName, posture: SideMotion.Posture) -> SideMotion:
	var motion := SideMotion.new(look)
	var id := SideMoves.find(action_id, motion.weapon, motion.body).clip_id
	motion.play(SideGestures.get_instead(id, posture), true, posture)
	return motion


# A weapon is put aside alike in every posture.
static func _get_postures(look: SideLook) -> Array:
	return SideMotion.Posture.values() if look.weapon == SideLook.Weapon.NONE else [SideMotion.Posture.STANDING, SideMotion.Posture.AT_TABLE]


static func _is_free_handed(motion: SideMotion) -> bool:
	var v := motion.frame.pose.v
	return (v[SidePose.HOLD] <= 0.0 or v[SidePose.LOOSE] > 0.0) and v[SidePose.SHEATHED] > 0.0 and (v[SidePose.SHIELD] <= 0.0 or v[SidePose.SLUNG] >= 1.0)


# The page is ahead of the face and below the eyes, its written side to them,
# and they look down at it.
func _test_reading(look: SideLook) -> void:
	const SETTLED_SEC: float = 1.0
	const MOST_ASKEW_DEG: float = 25.0
	const NEAREST: float = 9.0
	const FURTHEST: float = 42.0
	const LEAST_DOWN: float = 0.4
	for action_id: StringName in READS:
		for posture: SideMotion.Posture in _get_postures(look):
			var motion := _play(look, action_id, posture)
			motion.step(SETTLED_SEC)
			var what := "%s, %s, %s" % [_name(look), action_id, SideMotion.Posture.find_key(posture)]
			_check(_is_free_handed(motion), "%s: the hands are free" % what)
			for _moment: int in 5:
				motion.step(0.5)
				var frame := motion.frame
				_check(SideReading.is_read(int(frame.pose.v[SidePose.PROP])), "%s: something is held" % what)
				var page := SideReading.get_page(frame)
				var way := SideReading.get_eye(frame) - page.middle
				var askew := absf(rad_to_deg(page.to_eye.angle_to(way)))
				_check(askew < MOST_ASKEW_DEG, "%s: the page is %.0f degrees askew" % [what, askew])
				var far := way.length() / page.size
				_check(way.x < 0.0 and way.y < 0.0 and far > NEAREST and far < FURTHEST, "%s: the page is at %s of the eyes" % [what, -way])
				_check(page.up.y < 0.0, "%s: the page is upright" % what)
				_check(SideReading.get_gaze(frame).y > LEAST_DOWN, "%s: the eyes look at it: %.2f" % [what, SideReading.get_gaze(frame).y])


# With the bowl at the lips the chopsticks come to them, both arms folded and
# the elbows under the shoulders; before and after, they are out of the rice.
func _test_eating(look: SideLook) -> void:
	const TO_LIPS: float = 1.0
	const RICE := Vector2(1.0, -6.0) ## From the hand under the bowl.
	const OUT_OF_RICE: float = 5.0
	const PICKED_UP: int = 14 ## The moment by which both hands have their things.
	const MOST_REACH: float = 0.9
	for posture: SideMotion.Posture in _get_postures(look):
		if posture == SideMotion.Posture.STANDING:
			continue
		var motion := _play(look, &"act.eat", posture)
		var size := motion.body.arm_scale
		var to_lips := INF
		var to_rice := INF
		var reach := 0.0
		var elbow := INF
		var what := "%s eats, %s" % [_name(look), SideMotion.Posture.find_key(posture)]
		for moment: int in 60:
			motion.step(0.05)
			var frame := motion.frame
			var tip := SideMeal.get_tip(frame)
			var use := frame.pose.v[SidePose.USE]
			to_lips = minf(to_lips, tip.distance_to(frame.lips) / size)
			if use <= 0.0 and moment > PICKED_UP:
				to_rice = minf(to_rice, tip.distance_to(frame.local[SideRig.HA_B] + RICE * size) / size)
			elif use >= 1.0:
				for side: int in 2:
					var shoulder := frame.local[SideRig.SH + side]
					reach = maxf(reach, shoulder.distance_to(frame.local[SideRig.WR + side]) / (motion.body.upper_arm + motion.body.forearm))
					elbow = minf(elbow, frame.local[SideRig.EL + side].y - shoulder.y)
		_check(motion.frame.pose.v[SidePose.PROP] == SideProps.Held.RICE and _is_free_handed(motion), "%s: rice in free hands" % what)
		_check(to_lips < TO_LIPS, "%s: the chopsticks are never nearer to the lips than %.1f" % [what, to_lips])
		_check(to_rice > OUT_OF_RICE, "%s: the chopsticks stand %.1f from the rice" % [what, to_rice])
		_check(reach < MOST_REACH, "%s: an arm is %.2f of its length" % [what, reach])
		_check(elbow > 0.0, "%s: an elbow is %.1f over its shoulder" % [what, -elbow])


# What goes on starts again where it ends: the same thing in the hand and the
# same table.
func _test_loops() -> void:
	const FIELDS: Array[String] = ["prop", "table", "set", "watch"]
	for clip_id: StringName in SideRestClips.LOOP_FRAMES:
		var total := SideClips.get_frames(clip_id)
		var from := total - SideRestClips.LOOP_FRAMES[clip_id]
		_check(from >= 0.0, "%s: a loop is not longer than its clip" % clip_id)
		var body := SideBodies.get_body(SideBodies.Kind.WOMAN)
		var free := PackedFloat32Array()
		free.resize(SidePose.COUNT)
		var keys := SideKeys.new(SideClips.get_keys(clip_id), body, SideWeapon.get_weapon(SideLook.Weapon.NONE), null, true)
		var first := keys.get_pose(from, free)
		var last := keys.get_pose(total, free)
		for field: String in FIELDS:
			var index: int = SidePose.NAMES[field]
			_check(is_equal_approx(first.v[index], last.v[index]), "%s: \"%s\" goes from %.2f to %.2f" % [clip_id, field, last.v[index], first.v[index]])


# They stay down through reading, eating and a nod, and rise the way they
# went down.
func _test_postures() -> void:
	for action_id: StringName in LOW:
		var puppet := _make_puppet()
		_act(puppet, action_id)
		for next: StringName in [&"act.read", &"act.nod", &"act.read_letter", &"act.eat", &"act.dine"]:
			_act(puppet, next)
			_check(puppet._posture == LOW[action_id], "%s, then %s: posture %s" % [action_id, next, puppet._posture])
		_check(puppet.figure.motion.frame.pose.v[SidePose.HY] < 32.0, "%s: still low after a meal" % action_id)
		_act(puppet, &"act.rise")
		_check(puppet._posture == SideMotion.Posture.STANDING and puppet.figure.motion.frame.pose.v[SidePose.HY] > 46.0, "%s: rises" % action_id)
		_check(puppet.figure.motion.frame.pose.v[SidePose.SET] < 0.02 or puppet.figure.motion.frame.pose.v[SidePose.TABLE] == 0.0, "%s: the furniture is gone" % action_id)
		puppet.free()


func _test_words() -> void:
	for word: String in WORDS:
		var play := ScreenplayParser.parse("Nhân vật Mi: nữ, tay không\nCảnh: rừng trúc\nMi %s\n" % word)
		var ids := play.cues.map(func(cue: ScreenplayCue) -> StringName: return cue.id)
		_check(play.is_valid() and ids.has(WORDS[word]), "\"%s\" is %s: %s %s" % [word, WORDS[word], ids, play.problems])
	var rider := ScreenplayParser.parse("Nhân vật Mi: nữ, kiếm, cưỡi ngựa\nCảnh: rừng trúc\nMi ăn cơm\n")
	_check(not rider.is_valid(), "nobody sits down to a meal in the saddle")


func _make_puppet() -> SidePuppet:
	var play := ScreenplayParser.parse("Nhân vật Mi: nữ, kiếm\nCảnh: rừng trúc\nMi: Chào.\n")
	return SidePuppet.new(play.cast["Mi"], func() -> float: return 0.0, 1.0)


func _act(puppet: SidePuppet, action_id: StringName, seconds: float = 4.0) -> void:
	var cue := ScreenplayCue.new()
	cue.id = action_id
	puppet.perform(cue, -1.0)
	for _step: int in int(seconds * 30.0):
		puppet.advance(1.0 / 30.0, 0.0)


# A scholar's gown neither falls straight from the sash nor swells all at once.
func _test_buttocks() -> void:
	const LEAST: float = 6.5
	const MOST: float = 13.0
	const FASTEST: float = 1.0
	var look := SideLook.new(SideLook.Outfit.GOWN, SideLook.Weapon.NONE)
	look.body = SideBodies.Kind.SCHOLAR
	for action_id: StringName in [&"act.bow", &"act.kneel", &"act.sit", &"act.cling", &"act.climb_rock", &"act.pick_up"]:
		var motion := _play(look, action_id, SideMotion.Posture.STANDING)
		var last := -1.0
		for step: int in 240:
			motion.step(SideMotion.STEP_SEC)
			var subject := SideSubject.new(motion.frame, motion.strands.points, look, SideFace.new(), look.palette, false)
			if subject.is_full:
				continue
			var seat := SideSeated.get_buttocks(subject, 1.0, SideGown.AT_REST)
			var out := 0.0
			for point: Vector2 in seat:
				out = maxf(out, (point - subject.at[SideRig.PELVIS]).dot(SideSeated.get_behind(subject)))
			if not _check_range(out, LEAST, MOST, "%s at step %d" % [action_id, step]):
				break
			if last >= 0.0 and absf(out - last) > FASTEST:
				_check(false, "%s: the buttocks jump by %.1f at step %d" % [action_id, out - last, step])
				break
			last = out


func _check_range(value: float, least: float, most: float, what: String) -> bool:
	_check(value >= least and value <= most, "%s: the buttocks are %.1f out" % [what, value])
	return value >= least and value <= most
