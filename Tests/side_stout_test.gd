extends SceneTree

# The stout man of the side-view rig: the words that dress him, his clothes
# and hats in every view, a belly that swings and comes to rest, and arms
# that keep clear of his face.

const PIXEL: float = 0.5
const MOST_TRIANGLES: int = 9500
const WIDEST: float = 60.0 ## Rig units from the middle, hats and arms included.
const HIGHEST: float = 130.0

var _failures: int = 0


func _initialize() -> void:
	_test_words()
	_test_problems()
	_test_paintings()
	_test_belly()
	_test_raised_hand()
	if _failures == 0:
		print("side_stout_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_stout_test: " + what)


static func _read(cast: String) -> Screenplay:
	return ScreenplayParser.parse(cast + "\nCảnh: rừng trúc\nThịnh: Chào.\n")


func _test_words() -> void:
	var play := _read("""Nhân vật Thịnh: nam, mập, quấn khăn, râu
Nhân vật Kim: nam, to béo, áo gấm đỏ, mũ phú hộ, râu dài
Nhân vật Tâm: nam, bụng phệ, cà sa, chuỗi hạt
Nhân vật Lính: nam, mập, áo xanh, thương
Nhân vật Bà: nữ, mập""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	for actor_name: String in ["Thịnh", "Kim", "Tâm", "Lính"]:
		_check(not BeastCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
		_check(SideCasting.make_look(play.cast[actor_name]).body == SideBodies.Kind.STOUT, "%s is stout" % actor_name)
	_check(SideCasting.make_look(play.cast["Bà"]).body == SideBodies.Kind.WOMAN, "a stout woman has the woman's body")
	var thinh := SideCasting.make_look(play.cast["Thịnh"])
	_check(thinh.outfit == SideLook.Outfit.APRON and thinh.has_headband and thinh.has_beard and not thinh.has_long_beard, "apron, headcloth, short beard")
	_check(thinh.weapon == SideLook.Weapon.NONE, "bare hands unless told")
	var kim := SideCasting.make_look(play.cast["Kim"])
	_check(kim.outfit == SideLook.Outfit.SILK and kim.hat == SideLook.Hat.RICH_CAP and kim.has_long_beard, "silk, cap, long beard")
	var tam := SideCasting.make_look(play.cast["Tâm"])
	_check(tam.outfit == SideLook.Outfit.KASAYA and tam.hair == SideLook.Hair.SHAVED and tam.has_beads, "a monk is shaved without saying so")
	var linh := SideCasting.make_look(play.cast["Lính"])
	_check(linh.outfit == SideLook.Outfit.PLAIN_COAT and linh.weapon == SideLook.Weapon.SPEAR, "a coat colour alone means a coat")


# His clothes on anyone else are not passed over in silence.
func _test_problems() -> void:
	_check(not _read("Nhân vật Thịnh: nam, áo gấm").is_valid(), "silk on a slim man is reported")
	_check(not _read("Nhân vật Thịnh: nữ, mập, cà sa").is_valid(), "a monk's robe on a woman is reported")


func _test_paintings() -> void:
	var face := SideFace.new()
	for outfit: SideLook.Outfit in [SideLook.Outfit.APRON, SideLook.Outfit.PLAIN_COAT, SideLook.Outfit.SILK, SideLook.Outfit.KASAYA]:
		for hat: SideLook.Hat in [SideLook.Hat.NONE, SideLook.Hat.RICH_CAP]:
			var look := SideLook.new(outfit, SideLook.Weapon.NONE)
			look.body = SideBodies.Kind.STOUT
			look.hair = SideLook.Hair.TOPKNOT
			look.hat = hat
			look.has_headband = hat == SideLook.Hat.NONE
			look.has_beard = true
			look.has_long_beard = hat == SideLook.Hat.RICH_CAP
			var motion := SideMotion.new(look)
			var painter := SidePainter.new()
			painter.canvas.feather = PIXEL
			painter.canvas.tolerance = PIXEL * SideFigure.STRAY_PX
			for clip_id: StringName in [&"clip.stand", &"clip.turn_us", &"clip.turn_back"]:
				motion.play(motion.weapon.get_clip(clip_id, motion.body))
				for _look: int in 5:
					motion.step(0.09)
					painter.canvas.clear()
					painter.paint(motion.frame, motion.strands.points, look, face)
					var count := painter.canvas.get_triangle_count()
					_check(count > 1500 and count < MOST_TRIANGLES, "outfit %d, hat %d, %s is %d triangles" % [outfit, hat, clip_id, count])
					for point: Vector2 in painter.canvas.get_points():
						if not point.is_finite() or absf(point.x) > WIDEST or point.y < -HIGHEST:
							_check(false, "outfit %d, hat %d, %s paints at %s" % [outfit, hat, clip_id, point])
							break


static func _make_motion() -> SideMotion:
	var look := SideLook.new(SideLook.Outfit.APRON, SideLook.Weapon.NONE)
	look.body = SideBodies.Kind.STOUT
	return SideMotion.new(look)


func _test_belly() -> void:
	var motion := _make_motion()
	motion.go(SideMotion.Gait.RUN)
	var most := 0.0
	for _step: int in 240:
		motion.travel += 150.0 * SideMotion.STEP_SEC
		motion.step(SideMotion.STEP_SEC)
		most = maxf(most, absf(motion.frame.belly.y))
	_check(most > 0.6 and most < 4.0, "the belly bounces %.2f when he runs" % most)
	motion.play(&"clip.stout_stand")
	motion.step(2.0)
	_check(absf(motion.frame.belly.y) < 0.4, "and comes to rest: %.2f" % motion.frame.belly.y)
	motion.travel += 900.0
	motion.forget_travel(900.0)
	motion.step(SideMotion.STEP_SEC)
	_check(motion.frame.belly.length() < 1.5, "put elsewhere, it does not swing: %s" % motion.frame.belly)


func _test_raised_hand() -> void:
	var motion := _make_motion()
	motion.play(motion.weapon.get_clip(&"act.raise", motion.body))
	motion.step(1.2)
	var hand := motion.frame.at[SideRig.HA]
	_check(hand.y < motion.frame.at[SideRig.NECK].y - 15.0, "the hand is over the head")
	_check(motion.frame.at[SideRig.EL].x < motion.frame.at[SideRig.NECK].x + 5.0, "the arm leaves the face free")
