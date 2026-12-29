extends SceneTree

# Animals and riders: the words that make them, what they refuse to do,
# every animal in every one of its clips and gaits (sound joints, near the
# ground, not too many triangles), their moves on the stage (each allowed
# action has one, blows land in time and in reach, a leap ends where the
# timeline says and the picture never jumps), and riders of every body with
# every weapon.

const STEP_SEC: float = 1.0 / 30.0
const MOST_TRIANGLES: int = 12500
const WIDEST: float = 190.0 ## Rig units from the middle.
const HIGHEST: float = 230.0
const DEEPEST: float = 12.0 ## Under the ground line.
const FASTEST: float = 16.0 ## Rig units the picture's front may go in one step.
const FIGHTS: Array[StringName] = [&"act.attack", &"act.critical", &"act.pounce"]

var _failures: int = 0
var _bank := load(AudioService.BANK_PATH) as SoundBank


func _initialize() -> void:
	_test_words()
	_test_refusals()
	for animal_id: StringName in ScreenplayBeasts.OWN:
		_test_animal(animal_id)
		_test_actions(animal_id)
	_test_riders()
	_test_rider_voices()
	_test_leap()
	_test_way_and_room()
	_test_puppet_states()
	if _failures == 0:
		print("beast_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("beast_test: " + what)


static func _read(cast: String, lines: String = "Na đứng sẵn ở giữa") -> Screenplay:
	return ScreenplayParser.parse("%s\nCảnh: rừng trúc\n%s\n" % [cast, lines])


static func _make_actor(traits: String) -> ScreenplayActor:
	return _read("Nhân vật Na: " + traits).cast["Na"]


func _test_words() -> void:
	var words := ScreenplayVocabulary.load_default()
	for word: String in words.beasts:
		var actor := _make_actor(word)
		_check(actor.beast_id == words.beasts[word] and ScreenplayBeasts.OWN.has(actor.beast_id) and CreatureRig.has_animal(actor.beast_id), "\"%s\" is an animal" % word)
	for word: String in words.mounts:
		var actor := _make_actor("nữ, " + word)
		_check(actor.mount_id == words.mounts[word] and actor.class_id == &"class.spear" and not actor.is_beast(), "\"%s\" makes a rider" % word)
	_check(_make_actor("nữ, kiếm, cưỡi ngựa").class_id == &"class.sword", "a rider keeps the weapon asked for")
	for line: String in ["Nhân vật Na: con hổ, to lớn, giọng Thái Sơn trầm", "Nhân vật Na: nữ, kiếm, cưỡi ngựa trắng"]:
		var actor := _read(line).cast["Na"]
		var again := ScreenplayParser.parse(ScreenplayWriter.write_actor(actor, "")).cast["Na"]
		_check(again.get_look_key() == actor.get_look_key() and again.is_big == actor.is_big, "\"%s\" is written as it was read" % line)


func _test_refusals() -> void:
	for wrong: Array in [
		["con hổ, kiếm", "Na đứng sẵn"], ["con hổ, áo đỏ", "Na đứng sẵn"], ["con mèo, tóc dài", "Na đứng sẵn"], ["con hổ, cưỡi ngựa", "Na đứng sẵn"],
		["con hổ", "Na cúi chào"], ["con ngựa", "Na vồ"], ["con hổ", "Na bay"], ["nữ, kiếm", "Na gầm"], ["nữ, cưỡi ngựa", "Na quỳ"], ["nữ, cưỡi ngựa", "Na rón rén"], ["nữ, cưỡi ngựa", "Na nằm"],
	]:
		var problems := _read("Nhân vật Na: " + wrong[0], wrong[1]).problems
		_check(problems.size() == 1, "\"%s\", \"%s\" is one problem: %s" % [wrong[0], wrong[1], problems])
	for right: Array in [["con hổ", "Na gầm"], ["con mèo", "Na rón rén"], ["con vịt", "Na bay"], ["nữ, cưỡi ngựa", "Na hí"], ["nữ, kiếm, cưỡi ngựa", "Na chém"], ["nữ, hiện đại, cưỡi ngựa", "Na vẫy tay"]]:
		var problems := _read("Nhân vật Na: " + right[0], right[1]).problems
		_check(problems.is_empty(), "\"%s\", \"%s\" is fine: %s" % [right[0], right[1], problems])


# Plays every clip and gait, painting a few moments of each.
func _test_animal(animal_id: StringName) -> void:
	var figure := CreatureFigure.new(CreatureRig.make(animal_id))
	var motion := figure.motion
	for clip_id: StringName in [
		CreatureMoves.STAND, CreatureMoves.HIT, CreatureMoves.FALL, CreatureMoves.GRAZE, CreatureMoves.CALL, CreatureMoves.REAR, CreatureMoves.CHARGE, CreatureMoves.LIE, CreatureMoves.SIT,
		CreatureMoves.SWIPE, CreatureMoves.POUNCE, CreatureMoves.FLAP,
	]:
		if not motion.rig.can_play(clip_id):
			continue
		motion.play(clip_id)
		for index: int in 5:
			for step: int in 12:
				motion.step(STEP_SEC)
			_check_picture(figure, "%s in %s" % [animal_id, clip_id])
	for gait_id: StringName in [CreatureMoves.WALK, CreatureMoves.TROT, CreatureMoves.GALLOP, CreatureMoves.CREEP, CreatureMoves.RUN, CreatureMoves.FLY, CreatureMoves.SWIM]:
		if not motion.rig.has_gait(gait_id):
			continue
		motion.go(gait_id)
		var pace := motion.rig.get_stride(gait_id) / motion.rig.get_stride_frames(gait_id) * CreatureRig.FPS * STEP_SEC
		for index: int in 5:
			for step: int in 7:
				motion.travel += pace
				motion.step(STEP_SEC)
			_check_picture(figure, "%s in %s" % [animal_id, gait_id])
		_check(motion.get_step_sec() > 0.0, "%s is heard in %s" % [animal_id, gait_id])
	figure.free()


func _check_picture(figure: CreatureFigure, what: String) -> void:
	figure.record()
	var canvas := figure.motion.rig.pen.canvas
	var count := canvas.get_triangle_count()
	_check(count > 200 and count < MOST_TRIANGLES, "%s is painted with %d triangles" % [what, count])
	for point: Vector2 in canvas.get_points():
		# A leap may end this far ahead; `not` also catches what is no number.
		if not (absf(point.x) < WIDEST and point.y > -HIGHEST and point.y < DEEPEST):
			_check(false, "%s paints at %s" % [what, point])
			return


# What the parser allows is what the stage can show.
func _test_actions(animal_id: StringName) -> void:
	var actor := ScreenplayActor.new()
	actor.beast_id = animal_id
	actor.class_id = &"class.plain"
	var rig := CreatureRig.make(animal_id)
	for action_id: StringName in ScreenplayBeasts.COMMON + ScreenplayBeasts.OWN[animal_id]:
		_check(StageActions.ACTIONS.has(action_id), "%s is known to the stage" % action_id)
		var goes := StageActions.get_move(action_id) in [StageActions.Move.GO, StageActions.Move.ENTER, StageActions.Move.EXIT, StageActions.Move.TRAVEL]
		var is_seen := BeastCasting.find_move(action_id, actor) != null or action_id in [&"act.stand", &"act.look", &"act.turn_left", &"act.turn_right", &"act.appear", &"act.vanish", &"act.petrify", &"act.thaw"]
		_check(goes or is_seen, "%s has a clip for %s" % [animal_id, action_id])
		if BeastCasting.GAITS.has(action_id):
			_check(rig.has_gait(BeastCasting.GAITS[action_id]), "%s has a gait for %s" % [animal_id, action_id])
		if FIGHTS.has(action_id):
			_check_strike(action_id, actor)
		_check_voice(action_id, actor)


# Heard while the action lasts, with a sound the bank has.
func _check_voice(action_id: StringName, actor: ScreenplayActor) -> void:
	var sound_id := BeastVoices.find_sound(action_id, actor)
	if sound_id == &"":
		if BeastVoices.is_mute(actor.beast_id):
			return
		_check(action_id not in [&"act.voice", &"act.attack", &"act.hit", &"act.fall"], "%s of %s is heard" % [action_id, actor.beast_id])
		return
	_check(_bank.get_sound(sound_id) != null, "%s is in the bank" % sound_id)
	var times := BeastVoices.get_times(action_id, actor)
	_check(times.size() in [1, 2, 3, 4], "%s of %s opens the mouth %d times" % [action_id, actor.beast_id, times.size()])
	var move := BeastCasting.find_move(action_id, actor)
	for second: float in times:
		_check(second >= 0.0 and (move == null or second < move.seconds), "%s of %s is heard within it" % [action_id, actor.beast_id])


# Only the horse of a rider makes its sounds.
func _test_rider_voices() -> void:
	var rider := _make_actor("nam, kiếm, cưỡi ngựa")
	_check(BeastVoices.find_sound(&"act.rear", rider) == &"horse_neigh", "a ridden horse neighs when it rears")
	_check(BeastVoices.find_sound(&"act.attack", rider) == &"" and BeastVoices.find_hurt(rider) == &"", "a rider's own fight has no horse in it")
	_check(BeastVoices.find_sound(&"act.fall", _make_actor("nam")) == &"", "people are not animals")


func _check_strike(action_id: StringName, actor: ScreenplayActor) -> void:
	var move := BeastCasting.find_move(action_id, actor)
	_check(move.impacts.size() == 1 and move.impacts[0] > 0.0 and move.impacts[0] < move.seconds, "%s of %s lands within it" % [action_id, actor.beast_id])
	var ahead := BeastCasting.get_length_ahead(actor)
	for traits: String in ["nam", "con hổ", "nam, cưỡi ngựa"]:
		var target := _make_actor(traits)
		var gap := BeastCasting.get_strike_gap(action_id, actor, target)
		# The mouth never gets past the chest.
		var least := ahead + (BeastCasting.get_length_ahead(target) * 0.5 if BeastCasting.fits(target) else 0.0)
		for distance: float in [least, gap * 0.7, gap]:
			var way := BeastCasting.get_way(action_id, actor, target, distance)
			_check(distance - way >= minf(least, distance) - 0.1 and BeastCasting.get_reach(action_id, actor, way) <= 1.001, "%s of %s from %.0f stops before %s" % [action_id, actor.beast_id, distance, traits])


func _test_riders() -> void:
	for body: String in ["nữ", "nữ, hiện đại", "nam, võ sĩ", "nam, thư sinh", "trẻ con", "nam, mập", "nam, nghèo", "ông lão", "bà lão"]:
		for weapon_word: String in ["tay không", "kiếm", "thương", "cung", "khiên", "phép"]:
			var actor := _make_actor("%s, %s, cưỡi ngựa" % [body, weapon_word])
			var look := SideCasting.make_look(actor)
			var figure := CreatureFigure.new(CreatureRig.make(&"horse"))
			figure.rider = BeastRider.new(look)
			var rider := figure.rider
			var weapon := rider.motion.weapon
			for clip_id: StringName in [&"clip.stand", weapon.get_clip(&"act.attack", rider.motion.body), &"clip.hit"]:
				rider.play(clip_id)
				figure.motion.go(CreatureMoves.GALLOP)
				for step: int in 24:
					figure.motion.travel += 8.0
					rider.follow(figure.motion)
					figure.motion.step(STEP_SEC)
					rider.step(STEP_SEC)
				var what := "%s, %s in %s" % [body, weapon_word, clip_id]
				var saddle := BeastTack.get_seat((figure.motion.rig as BeastRig).frame).origin
				var hips := rider.motion.frame.at[SideRig.HIP] * rider.motion.body.figure_scale
				_check(hips.distance_to(saddle) < 16.0, "%s sits in the saddle, %.0f from it" % [what, hips.distance_to(saddle)])
				figure.record()
				var count := figure.get_triangle_count()
				_check(count < MOST_TRIANGLES + 7000, "%s is painted with %d triangles" % [what, count])
			figure.free()


# A tiger leaps at a man: it lands where the plan has it, and no picture on
# the way jumps.
func _test_leap() -> void:
	for facing: float in [1.0, -1.0]:
		var play := _read("Nhân vật Na: con hổ\nNhân vật Ba: nam, kiếm", "Na đứng sẵn ở %s\nBa đứng sẵn ở %s\nNa vồ Ba\nNa gầm\nChờ: 1" % (["trái", "phải"] if facing > 0.0 else ["phải", "trái"]))
		var stage := StageView.new()
		stage.size = Vector2(360, 640)
		root.add_child(stage)
		stage.set_process(false)
		stage.open(play)
		stage.play()
		var pounce := play.cues[3]
		var front := NAN
		var widest := 0.0
		while stage.time < pounce.get_end() + 0.4:
			stage.advance(STEP_SEC)
			if not stage._cast.has("Na"):
				continue
			var tiger := stage._cast["Na"]
			var figure := (tiger.puppet as BeastPuppet).figure
			figure.motion.solve()
			var now := (tiger.position.x + figure.position.x) / BeastCasting.UNIT + figure.motion.rig.get_chest().x * tiger.facing
			if not is_nan(front) and stage.time > pounce.start + pounce.move_seconds:
				widest = maxf(widest, absf(now - front))
			front = now
		_check(widest < FASTEST, "the picture leaps %.1f units in a step" % widest)
		_check(absf(stage._cast["Na"].position.x - pounce.rest_x) < 1.0, "it lands at %.1f, planned at %.1f" % [stage._cast["Na"].position.x, pounce.rest_x])
		_check(absf(pounce.rest_x - pounce.to_x) > 5.0 or pounce.move_seconds == 0.0, "the leap itself goes ahead")
		stage.free()


func _test_way_and_room() -> void:
	var play := _read("Nhân vật Na: con ngựa\nNhân vật Ba: nam, kiếm, cưỡi ngựa", "Na vào từ trái\nBa chạy vào từ phải\nBa đi tới Na\nNa chạy ra\nBa chạy kiệu tới giữa")
	_check(play.is_valid(), "the way reads: %s" % [play.problems])
	StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var cues := play.cues
	_check(cues[2].move_seconds < cues[1].move_seconds * 0.6, "a gallop is faster than a walk")
	var horse := CreatureRig.make(BeastCasting.get_animal_id(play.cast["Na"]))
	var walk_sec := absf(cues[1].to_x - cues[1].from_x) / (horse.get_stride(CreatureMoves.WALK) * BeastCasting.UNIT) * horse.get_stride_frames(CreatureMoves.WALK) / CreatureRig.FPS
	_check(absf(cues[1].move_seconds - StageActions.RAMP_SEC - walk_sec) < walk_sec * 0.05, "a walk takes %.1f s, drawn for %.1f" % [cues[1].move_seconds, walk_sec])
	var gap := absf(cues[3].to_x - cues[1].to_x)
	_check(gap >= BeastCasting.get_length_ahead(play.cast["Na"]) * 2.0, "two horses' noses do not meet at %.0f" % gap)
	_check(BeastCasting.get_gait(cues[5], play.cast["Ba"]) == CreatureMoves.TROT, "a trot is a trot")


# A fall and stone last until something ends them, a rider's too.
func _test_puppet_states() -> void:
	for traits: String in ["con hổ", "gà trống", "nữ, kiếm, cưỡi ngựa"]:
		var time := [0.0]
		var actor := StageActor.new(_make_actor(traits), func() -> float: return time[0])
		root.add_child(actor)
		var perform := func(action_id: StringName, seconds: float) -> void:
			var cue := ScreenplayCue.new()
			cue.kind = ScreenplayCue.ACT
			cue.id = action_id
			actor.perform(cue, null)
			for step: int in int(seconds / STEP_SEC):
				time[0] += STEP_SEC
				actor.advance(STEP_SEC)
		var high := actor.get_head_y()
		perform.call(&"act.fall", 2.0)
		_check(actor.is_down() and actor.get_head_y() > high * 0.85, "%s falls and lies lower" % traits)
		perform.call(&"act.voice", 1.0)
		actor.take_hit()
		_check(actor.is_down(), "%s stays down" % traits)
		perform.call(&"act.rise", 1.5)
		_check(not actor.is_down() and actor.puppet.is_calm(), "%s gets up" % traits)
		actor.take_hit()
		_check(actor.is_acting(), "%s flinches" % traits)
		perform.call(&"act.petrify", 1.0)
		perform.call(&"act.voice", 0.5)
		_check((actor.puppet as BeastPuppet).figure.motion.clip_id != CreatureMoves.CALL, "%s of stone makes no sound" % traits)
		perform.call(&"act.thaw", 1.0)
		perform.call(&"act.voice", 0.2)
		_check((actor.puppet as BeastPuppet).figure.motion.clip_id == CreatureMoves.CALL, "%s calls again" % traits)
		actor.free()
