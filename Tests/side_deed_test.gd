extends SceneTree
## What people do with things and with each other: every phrase is understood,
## every body can do every clip without going through the ground, things go
## from hand to hand, and who is carried goes along until set down.
## Run: godot --headless --path . --script res://Tests/side_deed_test.gd

const STEP: float = 1.0 / 60.0
const WORDS: Dictionary[String, StringName] = {
	"xé giấy": &"act.tear", "xé một tờ": &"act.tear_out", "gấp nhỏ": &"act.fold", "nhặt lên": &"act.pick_up", "đặt xuống": &"act.put_down", "cất vào áo": &"act.put_away",
	"rút từ trong áo": &"act.take_out", "cạy": &"act.pry", "gạt đổ": &"act.knock_over", "vạch lên bàn": &"act.trace", "sờ thái dương": &"act.touch_temple", "đóng cửa gài then": &"act.close_door",
	"gõ cửa": &"act.knock", "đập cửa": &"act.pound", "tụt dây": &"act.rope_down", "bám dây": &"act.rope_hang", "cứa dây": &"act.cut_rope", "bám đá leo": &"act.climb_rock",
	"ôm chặt": &"act.cling", "bị kéo lê": &"act.dragged", "bị rễ quấn chân lôi đi": &"act.root_dragged", "bị cắn vào chân": &"act.hit_leg", "nằm trên lưng": &"act.lifted",
	"băng vết thương": &"act.bandage", "đi khập khiễng": &"act.limp", "bò": &"act.crawl", "đưa cho Mây": &"act.give", "giật lấy từ Mây": &"act.take", "nắm tay Mây": &"act.hold_hands",
	"cõng Mây": &"act.carry_back", "đang cõng Mây": &"act.carrying", "thả xuống": &"act.set_down", "tụt xuống": &"act.rise", "ôm vết thương": &"act.wounded",
}
const CAST: String = "Nhân vật Na: nam, thư sinh, tay không\nNhân vật Mây: nữ, tay không\nCảnh: phông trắng\n"

var _failures: int = 0


func _initialize() -> void:
	_test_words()
	for body_kind: SideBodies.Kind in SideBodies.Kind.values():
		_test_clips(body_kind)
		_test_back(body_kind)
	_test_loops()
	await process_frame
	_test_paper()
	_test_named_thing()
	_test_carrying()
	_test_leaving_together()
	_test_painted_together()
	if _failures == 0:
		print("side_deed_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_deed_test: " + what)


func _test_words() -> void:
	for words: String in WORDS:
		var play := ScreenplayParser.parse(CAST + "Na %s\n" % words)
		_check(play.problems.is_empty(), "'%s': %s" % [words, play.problems])
		var found: Array = play.cues.map(func(cue: ScreenplayCue) -> StringName: return cue.id)
		_check(found.has(WORDS[words]), "'%s' means %s" % [words, found])
	var given := ScreenplayParser.parse(CAST + "Na đưa cho Mây quyển sách\nNa đưa quyển sách cho Mây\n")
	for cue: ScreenplayCue in given.cues.slice(-2):
		_check(cue.target == "Mây" and cue.prop_id == &"prop.book", "a book to Mây is %s to %s" % [cue.prop_id, cue.target])
	var again := ScreenplayParser.parse("\n".join([CAST, ScreenplayWriter.write_cue(given.cues[-1])]))
	_check(again.cues[-1].target == "Mây" and again.cues[-1].prop_id == &"prop.book", "is written as '%s'" % ScreenplayWriter.write_cue(given.cues[-1]))


func _test_clips(body_kind: SideBodies.Kind) -> void:
	const IN_GROUND: float = 9.0
	var look := SideLook.new(SideLook.Outfit.GOWN, SideLook.Weapon.NONE)
	look.body = body_kind
	for table: Dictionary in [SideDeedClips.clips, SideOrdealClips.clips]:
		for clip_id: StringName in table:
			var motion := SideMotion.new(look)
			motion.play(clip_id)
			var lowest := -INF
			for _step: int in int(3.0 / SideMotion.STEP_SEC):
				motion.step(SideMotion.STEP_SEC)
				for joint: int in [SideRig.PELVIS, SideRig.KN, SideRig.KN_B, SideRig.WR, SideRig.WR_B, SideRig.CROWN]:
					lowest = maxf(lowest, motion.frame.at[joint].y - motion.frame.ground_y)
			_check(lowest < IN_GROUND, "%s in %s is %.1f in the ground" % [SideBodies.Kind.find_key(body_kind), clip_id, lowest])


# Who is carried sits close behind the waist, below the bearer's shoulders,
# and the bearer's hands are at the thighs, standing and walking.
func _test_back(body_kind: SideBodies.Kind) -> void:
	const MOST_LEAN: float = 45.0
	const STEPS: int = 90
	var look := SideLook.new(SideLook.Outfit.GOWN, SideLook.Weapon.NONE)
	look.body = body_kind
	var own_name: String = SideBodies.Kind.find_key(body_kind)
	var bearer := SideMotion.new(look)
	var rider := SideMotion.new(SideLook.new(SideLook.Outfit.GOWN, SideLook.Weapon.NONE))
	rider.seat = SideSeat.new()
	for is_going: bool in [false, true]:
		if is_going:
			bearer.go(SideMotion.Gait.CARRY)
		else:
			bearer.play(&"clip.carry")
		var last := Vector2.INF
		for step: int in STEPS * 3:
			bearer.travel += 0.4 if is_going else 0.0
			bearer.step(STEP)
			SidePiggyback.lay(rider, bearer, 1.0)
			rider.step(STEP)
			if step < STEPS / 3.0:
				continue
			var trunk := bearer.frame.trunk
			var hips := rider.frame.trunk.pelvis
			if last != Vector2.INF:
				_check(hips.distance_to(last) < 0.8, "%s: who is carried jumps by %.1f" % [own_name, hips.distance_to(last)])
			last = hips
			if step % STEPS != 0:
				continue
			_check(trunk.lean < MOST_LEAN, "%s carries bent by %.0f degrees" % [own_name, trunk.lean])
			_check(hips.x < trunk.waist.x and hips.y > trunk.nape.y + 5.0 and absf(hips.y - trunk.waist.y) < 14.0, "%s has somebody at %s, the waist at %s" % [own_name, hips, trunk.waist])
			var hand := bearer.frame.local[SideRig.HA]
			var knee := rider.frame.local[SideRig.KN]
			_check(hand.distance_to(knee) < 16.0, "%s holds a thigh from %.1f away" % [own_name, hand.distance_to(knee)])


# Where a clip begins again it is where it was.
func _test_loops() -> void:
	const MOST: float = 1.3
	const NEAR_END: float = 0.05
	for table: Dictionary in SideClips.get_tables():
		for clip_id: StringName in table:
			var loop := SideClips.get_loop_frames(clip_id)
			if loop <= 0.0:
				continue
			var motion := SideMotion.new(SideLook.new(SideLook.Outfit.GOWN, SideLook.Weapon.NONE))
			motion.play(clip_id)
			motion.step(maxf(0.0, motion.get_frames().y / SideMotion.CLIP_FPS - NEAR_END))
			var end: SidePose
			var frame: float = -1.0
			while motion.get_frames().x > frame:
				frame = motion.get_frames().x
				end = motion._pose.copy()
				motion.step(SideMotion.STEP_SEC)
			for field: int in [SidePose.X, SidePose.Y, SidePose.HX, SidePose.HY, SidePose.SP, SidePose.BD, SidePose.HD]:
				_check(absf(end.v[field] - motion._pose.v[field]) < MOST, "%s begins again %.1f off in %s" % [clip_id, end.v[field] - motion._pose.v[field], SidePose.NAMES.find_key(field)])


func _open(lines: String) -> StageView:
	var play := ScreenplayParser.parse(CAST + lines)
	_check(play.problems.is_empty(), "%s" % [play.problems])
	var stage := StageView.new()
	stage.size = Vector2(640, 360)
	root.add_child(stage)
	stage.open(play)
	stage.play()
	stage.set_process(false)
	return stage


func _run_past(stage: StageView, action_id: StringName, nth: int = 0) -> void:
	for cue: ScreenplayCue in stage._play.cues:
		if cue.id != action_id:
			continue
		if nth > 0:
			nth -= 1
			continue
		while stage.time < cue.get_end() - 2.0 * STEP:
			stage.advance(STEP)
		return


static func _get_held(stage: StageView, actor_name: String) -> StringName:
	var piece := stage.props._find_held(stage._find_actor(actor_name))
	return piece.id if piece != null else &""


func _test_paper() -> void:
	var stage := _open("Na đứng sẵn chỗ -20\nMây đứng sẵn chỗ 20\nNa xé một tờ\nNa gấp nhỏ\nNa đưa cho Mây\nMây cất vào áo\nChờ: 1")
	_run_past(stage, &"act.tear_out")
	_check(_get_held(stage, "Na") == StageDeeds.PAPER, "a leaf torn out is not in the hand")
	_run_past(stage, &"act.give")
	_check(_get_held(stage, "Na") == &"" and _get_held(stage, "Mây") == StageDeeds.PAPER, "the note has not changed hands")
	_run_past(stage, &"act.put_away")
	_check(_get_held(stage, "Mây") == &"", "the note is still in the hand")
	stage.free()


# It walks to the thing, takes it up and lays it down again.
func _test_named_thing() -> void:
	var stage := _open("Đạo cụ: quyển sách chỗ 50\nNa đứng sẵn chỗ -40\nNa nhặt lên quyển sách\nNa đi tới chỗ -20\nNa đặt xuống\nChờ: 1")
	_run_past(stage, &"act.pick_up")
	_check(_get_held(stage, "Na") == &"prop.book", "the book is still on the ground")
	_check(absf(stage.get_actor_x("Na") - 50.0) < 25.0, "it picks up a book from %.0f away" % absf(stage.get_actor_x("Na") - 50.0))
	_run_past(stage, &"act.put_down")
	_check(_get_held(stage, "Na") == &"", "the book is still in the hand")
	stage.free()


func _test_carrying() -> void:
	var stage := _open("Na đứng sẵn chỗ 10\nMây đứng sẵn chỗ -30\nNa cõng Mây\nNa đi tới chỗ 60\nMây: \"Nặng không?\"\nNa thả xuống\nChờ: 1")
	for _step: int in 60:
		stage.advance(STEP)
	var rider := stage._find_actor("Mây")
	var stood := rider.get_head_y()
	_run_past(stage, &"act.walk")
	_check(rider.get_bearer() == stage._find_actor("Na"), "nobody is carried")
	_check(absf(rider.position.x - stage.get_actor_x("Na")) < 1.0, "who is carried is left behind")
	_check(rider.get_head_y() < stood, "who is carried has the head no higher")
	_check(rider.get_index() > stage._find_actor("Na").get_index(), "who is carried is behind the bearer")
	_run_past(stage, &"act.set_down")
	stage.advance(STEP)
	_check(rider.get_bearer() == null and absf(rider.get_head_y() - stood) < 2.0, "who was set down does not stand")
	var goal: float = stage.timeline._x.get("Mây", rider.position.x)
	_check(absf(rider.position.x - goal) < 1.0, "it stands %.1f off" % (rider.position.x - goal))
	stage.free()


func _test_leaving_together() -> void:
	var stage := _open("Na đang cõng Mây\nNa đi ra bên phải\nChờ: 1")
	_run_past(stage, &"act.exit")
	for _step: int in 10:
		stage.advance(STEP)
	_check(not stage.has_actor("Na") and not stage.has_actor("Mây"), "one of the two is still there")
	stage.free()


# In the app figures at rest are painted on fewer steps than those who walk.
func _test_painted_together() -> void:
	var stage := _open("Na đang cõng Mây\nNa đi dọc đường trong 3 giây\nChờ: 1")
	_run_past(stage, &"act.carrying")
	var bearer := stage._find_actor("Na").puppet as SidePuppet
	var rider := stage._find_actor("Mây").puppet as SidePuppet
	for _step: int in 120:
		stage.advance(STEP)
		_check(is_equal_approx(bearer._painted_x, rider._painted_x), "who is carried is painted %.2f behind" % (bearer._painted_x - rider._painted_x))
	_check(rider._clasp != null and rider._clasp.visible, "the bearer's arm is not round the thigh")
	stage.free()
