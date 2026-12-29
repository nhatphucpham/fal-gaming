extends SceneTree

# Headless test of what changes the whole place: crowds and disasters. The
# script's words for them read and go through JSON, a crowd is the size
# asked for, behaves, and is the same however its moment is reached, and
# every disaster plays, changes what it should and calms.

const SIZE := Vector2(360, 640)
const PEOPLE: String = "Nhân vật Lan: nữ, kiếm\nNhân vật Bé: bé gái\n"

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	_test_words()
	_test_json()
	_test_plan()
	_test_looks()
	await _test_crowd()
	await _test_distance()
	await _test_memory()
	await _test_herds()
	await _test_same_again()
	await _test_disasters()
	await _test_roots()
	print("disaster_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: %s" % what)


func _open(source: String) -> StageView:
	var play := ScreenplayParser.parse(source)
	_check(play.is_valid(), "reads: %s" % [play.problems])
	var stage := StageView.new()
	stage.size = SIZE
	root.add_child(stage)
	stage.set_process(false)
	stage.open(play)
	return stage


func _list_places(crowd: StageCrowd) -> PackedFloat32Array:
	var places := PackedFloat32Array()
	for row: Node2D in crowd.rows:
		for child: Node in row.get_children():
			if child is CrowdWalker and not (child as CrowdWalker).is_away:
				places.append((child as CrowdWalker).position.x)
	return places


# What is heavy is painted once and let go when no film needs it.
func _test_memory() -> void:
	var stage := _open("Cảnh: làng quê\nĐám đông: 8 lính đi lại\nChờ: 1\nCảnh: rừng già\nChờ: 1")
	stage.seek(0.8)
	await process_frame
	var reels := stage._crowd._reels.duplicate()
	_check(not reels.is_empty(), "a crowd is filmed")
	stage.open(ScreenplayParser.parse("Cảnh: làng quê\nĐám đông: 9 lính đi lại\nChờ: 1"))
	_check(stage._crowd._reels.size() >= reels.size() and reels.keys().all(func(key: String) -> bool: return stage._crowd._reels[key] == reels[key]), "the same people are not filmed again after a change")
	stage.open(ScreenplayParser.parse("Cảnh: làng quê\nĐám đông: 5 trẻ con đi lại\nChờ: 1"))
	_check(not reels.keys().any(func(key: String) -> bool: return stage._crowd._reels.has(key)), "another film's people are forgotten")
	stage.queue_free()
	var backdrop := StageBackdrop.new()
	backdrop.show_place(&"place.village", &"time.day")
	var ground := backdrop._get_scenery(StageBackdrop.GROUND)
	backdrop.show_place(&"place.village", &"time.day", true)
	_check(backdrop._get_scenery(StageBackdrop.GROUND) == ground, "a place is painted once for all its scenes, and for a long walk")
	backdrop.show_place(&"place.village", &"time.night")
	_check(backdrop._get_scenery(StageBackdrop.GROUND) != ground and backdrop._scenery.size() == 1, "at night it is painted anew, the day forgotten")
	backdrop.free()
	var kept := StillPainter._kept_bytes
	var picture := ImageTexture.create_from_image(Image.create_empty(512, 512, false, Image.FORMAT_RGBA8))
	for index: int in 60:
		StillPainter._remember("test %d" % index, picture)
	_check(kept == 0 and StillPainter._kept_bytes <= StillPainter.MAX_KEPT_BYTES and StillPainter._kept.size() == 48 and not StillPainter._kept.has("test 11") and StillPainter._kept.has("test 59"), "the pictures used last are kept, as many as may be")


func _test_words() -> void:
	for expected: Array in [
		["20 dân làng đi lại", 20, &"crowd.folk", CrowdWalker.WANDER], ["chạy trốn", 0, &"", CrowdWalker.FLEE], ["12 lính", 12, &"crowd.soldiers", CrowdWalker.WANDER],
		["8 người đứng xem.", 8, &"", CrowdWalker.WATCH], ["trẻ con chạy loạn", 0, &"crowd.children", CrowdWalker.PANIC], ["500 dân làng đi lại", ScreenplayParser.MAX_CROWD, &"crowd.folk", CrowdWalker.WANDER],
		["bỏ chạy", 0, &"", CrowdWalker.FLEE], ["8 con nai gặm cỏ", 8, &"doe", CrowdWalker.GRAZE], ["đàn cò bay qua", 0, &"heron", CrowdWalker.PASS], ["9 con gia súc đi lại", 9, &"crowd.livestock", CrowdWalker.WANDER],
		["muông thú chạy trốn", 0, CrowdCasting.ANY_ANIMALS, CrowdWalker.FLEE], ["12 con ngựa", 12, &"crowd.horses", CrowdWalker.WANDER],
	]:
		var play := ScreenplayParser.parse("Đám đông: " + expected[0])
		_check(play.is_valid() and [play.cues[0].count, play.cues[0].crowd_id, play.cues[0].id] == expected.slice(1), "\"%s\" is a crowd: %s" % [expected[0], play.problems])
	for expected: Array in [["6 con đi lại", 6, CrowdCasting.ANY_ANIMALS], ["bỏ chạy", 0, CrowdCasting.ANY_ANIMALS], ["3 con gấu", 3, &"bear"]]:
		var cue := ScreenplayParser.parse("Đàn thú: " + expected[0]).cues[0]
		_check([cue.count, cue.crowd_id] == expected.slice(1), "\"%s\" is a herd" % expected[0])
	for wrong: String in ["", "20 con rồng", "đi lại lung tung"]:
		_check(ScreenplayParser.parse("Đám đông: %s\nChờ: 1" % wrong).problems.size() == 1, "\"%s\" is no crowd" % wrong)
	var words := ScreenplayVocabulary.load_default()
	for crowd_id: StringName in words.get_crowds().values():
		_check(CrowdCasting.has_kind(crowd_id), "%s has someone in it" % crowd_id)
	for move_id: StringName in words.crowd_moves.values():
		_check(CrowdWalker.MOVES.has(move_id), "%s is something a crowd does" % move_id)
	_check(ScreenplayParser.parse("Thảm họa: động đất").cues[0].id == &"fx.earthquake", "a disaster may be called one")


func _test_json() -> void:
	var source := "Cảnh: làng quê, ngày\nĐám đông: 20 dân làng đi lại\nHiệu ứng: lũ ở bên trái trong 6 giây\n+ Đám đông: chạy trốn\nHiệu ứng: nước rút\n"
	for uses_ids: bool in [false, true]:
		var reading := ScreenplayJsonReader.read(ScreenplayJsonWriter.write(source, uses_ids))
		_check(reading.problems.is_empty(), "the JSON reads: %s" % [reading.problems])
		_check(not ScreenplayJsonWriter.write(source, uses_ids).contains("\"line\""), "JSON has a part for all of it")
		var cue := reading.screenplay.cues[1]
		_check(cue.kind == ScreenplayCue.CROWD and cue.count == 20 and cue.crowd_id == &"crowd.folk" and reading.screenplay.cues[3].is_with_previous, "a crowd goes through JSON")
	var bad := ScreenplayJsonReader.read("{\"cast\": [], \"scenes\": [{\"place\": \"làng quê\", \"steps\": [{\"crowd\": \"đi lại\", \"count\": \"nhiều\"}]}]}")
	_check(bad.problems.size() == 1 and bad.problems[0].contains("count"), "a count that is none is told: %s" % [bad.problems])


func _test_plan() -> void:
	var play := ScreenplayParser.parse("Cảnh: làng quê\nĐám đông: đi lại\nHiệu ứng: cháy nhà\nHiệu ứng: cháy nhà trong 1 giây\nChờ: 1\n")
	StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	_check(play.cues[1].seconds == 0.0, "a crowd takes no time")
	_check(play.cues[2].seconds == StageDisasters.get_cue_sec(&"fx.house_fire", 0.0) and play.cues[2].seconds < StageDisasters.table[&"fx.house_fire"][1], "the story goes on while it burns")
	_check(play.cues[3].seconds == 1.0, "and waits no longer than a quick disaster lasts")
	var bank := load(AudioService.BANK_PATH) as SoundBank
	for id: StringName in StageDisasters.table:
		for sound: Array in StageDisasters.table[id][4]:
			_check(bank.get_sound(sound[0]) != null and StageAudio.LEVELS_DB.has(sound[4]), "%s sounds" % id)


func _test_looks() -> void:
	for kind_id: StringName in CrowdCasting.KINDS:
		var problems := CrowdCasting.read(kind_id).problems.filter(func(problem: String) -> bool: return problem.begins_with("Dòng"))
		_check(problems.is_empty(), "%s are dressed: %s" % [kind_id, problems])
		_check(CrowdCasting.get_looks(kind_id).size() == CrowdCasting.KINDS[kind_id].size(), "%s are all there" % kind_id)
	for kind_id: StringName in CrowdCasting.HERDS:
		for animal_id: StringName in CrowdCasting.HERDS[kind_id]:
			_check(ScreenplayBeasts.OWN.has(animal_id), "%s in %s is an animal" % [animal_id, kind_id])
	# Whatever any animal does in a herd can be filmed.
	for animal_id: StringName in ScreenplayBeasts.OWN:
		var look: CrowdLook = CrowdCasting.get_looks(animal_id)[0]
		for act: CrowdLook.Act in CrowdLook.Act.values():
			var reel := look.make_reel(act, 1.0)
			_check(reel.get_mesh(0) != null and (reel.seconds > 0.0) != (reel.speed > 0.0), "%s does %s" % [animal_id, CrowdLook.Act.find_key(act)])


func _test_crowd() -> void:
	var stage := _open("Cảnh: làng quê\nĐám đông: 20 dân làng đi lại\nChờ: 6\nĐám đông: 8 người đứng xem\nChờ: 10\nĐám đông: chạy trốn\nChờ: 12\nCảnh: rừng trúc\nChờ: 1\n")
	var crowd := stage._crowd
	stage.seek(1.0)
	var before := _list_places(crowd)
	_check(before.size() == 20, "twenty are there as the scene opens: %d" % before.size())
	before.sort()
	_check(before[-1] - before[0] > 100.0, "over the whole street")
	stage.seek(3.0)
	var moved := _list_places(crowd)
	moved.sort()
	_check(moved != before, "and walk about")
	stage.seek(16.0)
	_check(_list_places(crowd).size() >= 8 and _list_places(crowd).size() < 20, "those too many leave: %d" % _list_places(crowd).size())
	stage.seek(28.0)
	_check(_list_places(crowd).is_empty(), "then all have fled")
	stage.seek(30.5)
	_check(crowd.is_empty(), "the next scene has nobody")
	stage.queue_free()
	await process_frame


# All over the ground, the farther the smaller and the darker, wherever the
# camera is.
func _test_distance() -> void:
	for place: String in ["làng quê", "phông xanh"]:
		var stage := _open(PEOPLE + "Cảnh: %s\nLan đứng sẵn bên trái\nĐám đông: 24 dân làng đi lại\nChờ: 2\nMáy quay: cận cảnh Lan\nChờ: 9\n" % place)
		var crowd := stage._crowd
		_check(crowd.covers.is_empty(), "no water, nothing to paint it on")
		crowd.add_covers()
		for moment: float in [0.5, 6.0, 10.0]:
			stage.seek(moment)
			var last_haze := 1.0
			var last_unit := 0.0
			var last_y := -INF
			for index: int in crowd.rows.size():
				var lane := crowd.rows[index]
				var walkers := lane.get_children()
				_check(walkers.size() == 4, "every lane is filled alike: %d" % walkers.size())
				for walker: CrowdWalker in walkers:
					_check(absf(walker.position.y - StageCrowd.LANES[index]) <= CrowdWalker.OFF_LANE and walker.position.y > StageBrush.GROUND_TOP, "they stand on the ground, near their lane")
				var haze: Color = (lane.material as ShaderMaterial).get_shader_parameter(&"haze")
				var unit := lane.transform.y.y * StageBrush.get_size_at(StageCrowd.LANES[index])
				var feet_y := (lane.transform * Vector2(0, StageCrowd.LANES[index])).y
				_check(unit > last_unit and feet_y > last_y, "nearer is larger and lower")
				_check(haze.a < last_haze if place == "làng quê" else haze.a == 0.0, "and clearer, but on a plain ground all are")
				_check(crowd.covers[index].transform == lane.transform, "water lies where they stand")
				last_haze = haze.a
				last_unit = unit
				last_y = feet_y
			_check(last_unit < stage._world.transform.y.y, "nobody is as large as the cast")
		stage.queue_free()
		await process_frame


func _count_troop(stage: StageView, troop: CrowdCasting.Troop) -> int:
	return stage._crowd._troops[troop].walkers.filter(func(walker: CrowdWalker) -> bool: return not walker.is_away).size()


# People, a herd and a flock are there together, and fire drives off all.
func _test_herds() -> void:
	var stage := _open("Cảnh: rừng\nĐám đông: 3 dân làng đi lại\nĐàn thú: 9 con thú rừng đi lại\nĐàn thú: 5 con cò bay qua\nChờ: 4\nĐàn thú: 6 con gặm cỏ\nChờ: 20\nChờ: 20\nHiệu ứng: cháy rừng\nChờ: 12\n")
	stage.seek(0.1)
	_check(_list_places(stage._crowd).size() == 17, "they are there before the scene has faded in")
	stage.seek(1.0)
	var counts: Array[int] = []
	for troop: CrowdCasting.Troop in CrowdCasting.Troop.values():
		counts.append(_count_troop(stage, troop))
	_check(counts == [3, 9, 5], "three troops at once: %s" % [counts])
	for walker: CrowdWalker in stage._crowd._troops[CrowdCasting.Troop.BIRDS].walkers:
		_check(not walker._leg.is_stop and walker._height >= CrowdWalker.FLYING_HEIGHT.x, "birds are in the air")
	await process_frame
	stage.seek(43.0)
	counts = [_count_troop(stage, CrowdCasting.Troop.PEOPLE), _count_troop(stage, CrowdCasting.Troop.ANIMALS)]
	_check(counts == [3, 6], "a herd is told apart from the people: %s" % [counts])
	stage.seek(stage.timeline.total_seconds - 0.5)
	_check(_list_places(stage._crowd).is_empty(), "all have run from the fire: %d" % _list_places(stage._crowd).size())
	_check(stage._disasters._houses.is_empty(), "no houses are brought into the forest to burn")
	stage.queue_free()
	await process_frame


# In one go, in small steps or after having been elsewhere.
func _test_same_again() -> void:
	var stage := _open(PEOPLE + "Cảnh: làng quê\nĐám đông: 12 người đi lại\nChờ: 2\nHiệu ứng: động đất\nChờ: 4\n")
	stage.seek(5.0)
	var first := _list_places(stage._crowd)
	stage.seek(1.0)
	stage.seek(5.0)
	_check(_list_places(stage._crowd) == first and first.size() == 12, "the same moment looks the same")
	stage.seek(0.0)
	while stage.time < 4.99:
		stage.advance(minf(1.0 / 60.0, 5.0 - stage.time))
	var played := _list_places(stage._crowd)
	var farthest := 0.0
	for index: int in first.size():
		farthest = maxf(farthest, absf(played[index] - first[index]))
	# Cues begin on the step that passes them, so not to the last digit.
	_check(farthest < 4.0, "played or jumped to: %.2f apart" % farthest)
	stage.queue_free()
	await process_frame


# The roots kill the grown ones in sight, and somebody of the cast only when
# told.
func _test_roots() -> void:
	const SCENE := "Cảnh: rừng, đêm\n%sBé đứng sẵn bên trái\nĐám đông: 14 dân làng đứng xem\nChờ: 1\nHiệu ứng: rễ cây trồi lên\nChờ: 12\nHiệu ứng: rễ quấn chết ở Bé\nChờ: 3\n"
	var stage := _open(PEOPLE + SCENE % "")
	var get_dead := func() -> Array[bool]:
		var dead: Array[bool] = []
		for walker: CrowdWalker in stage._crowd._troops[CrowdCasting.Troop.PEOPLE].walkers:
			dead.append(walker.is_dead())
		return dead
	stage.seek(0.9)
	_check(not get_dead.call().has(true) and not stage._disasters._disasters[0].has_own_tree, "all live, and a tree stands there")
	stage.seek(5.0)
	var some: Array[bool] = get_dead.call()
	_check(some.has(true) and some.has(false), "they die one after another")
	stage.seek(11.0)
	for walker: CrowdWalker in stage._crowd._troops[CrowdCasting.Troop.PEOPLE].walkers:
		_check(walker.is_away or walker.is_dead() != walker.look.is_child, "in the end all grown ones in sight are dead")
	_check(get_dead.call().has(true), "and some were in sight")
	stage.seek(5.0)
	_check(get_dead.call() == some, "the same ones at the same moment")
	var actor: StageActor = stage._cast.values()[0]
	_check(not actor.is_down(), "the cast lives")
	stage.seek(stage.timeline.total_seconds - 0.1)
	actor = stage._cast.values()[0]
	_check(actor.is_down(), "until the roots are told to take one")
	stage.queue_free()
	await process_frame
	stage = _open(PEOPLE + SCENE % "Đạo cụ: Ông Rỗng ở giữa\n")
	stage.seek(3.0)
	_check(stage._disasters._disasters[0].has_own_tree, "one tree is enough")
	stage.queue_free()
	await process_frame


func _test_disasters() -> void:
	var words := ScreenplayVocabulary.load_default()
	var turn := 0
	for id: StringName in StageDisasters.table:
		turn += 1
		var phrase: String = words.effects.find_key(id)
		# The village, and every other place with a third of them.
		for place_id: StringName in StagePlaces.PAINTERS.keys() + StagePlaces.OWN.keys() + StagePlaces.PLAIN.keys():
			turn += 1
			if not words.places.values().has(place_id) or (turn % 3 > 0 and place_id != &"place.village"):
				continue
			var stage := _open(PEOPLE + "Cảnh: %s\nBé đứng sẵn bên trái\nĐám đông: 3 người đi lại\nHiệu ứng: %s trong 2 giây\nChờ: 2.5\nHiệu ứng: lắng xuống trong 1 giây\nChờ: 1\n" % [words.places.find_key(place_id), phrase])
			stage.seek(1.8)
			await process_frame
			var disasters := stage._disasters
			var disaster := disasters._disasters[0]
			_check(disaster.has_begun() and disaster.id == id and disaster.place_id == place_id, "%s at %s" % [phrase, place_id])
			stage.seek(4.0)
			disaster = disasters._disasters[0]
			if disaster.painter is DisasterWater:
				var level := (disaster.painter as DisasterWater).get_level(disaster, 0.0)
				_check(level > 2.0 and level < disaster.deepest + 0.01 and disaster.deepest < 40.0, "%s stays below a child's face: %.1f" % [phrase, level])
			await process_frame
			stage.seek(stage.timeline.total_seconds - 1.0)
			await process_frame
			_check(disasters._disasters[0].get_calm() > 0.0 and disasters.get_sway().length() < 1.0, "%s calms down" % phrase)
			stage.queue_free()
			await process_frame
	var village := _open("Cảnh: làng quê\nChờ: 1\nHiệu ứng: cháy nhà trong 2 giây\nChờ: 8\nCảnh: làng quê\nChờ: 1\n")
	village.seek(0.8)
	var houses := village._disasters._houses
	_check(houses.size() > 0 and houses.all(func(house: StageHouses.House) -> bool: return house.burnt == 0.0), "whole before the fire")
	village.seek(9.0)
	village._disasters._change_houses()
	houses = village._disasters._houses
	_check(houses.all(func(house: StageHouses.House) -> bool: return house.burnt > 0.9), "burnt after it")
	village.seek(12.5)
	_check(village._disasters.is_empty() and not village._backdrop.is_without_houses, "another scene, another village")
	village.queue_free()
	await process_frame
