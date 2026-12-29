extends SceneTree
## Who a screenplay's words put on the side rig, and in what.
## Run: godot --headless --path . --script res://Tests/side_casting_test.gd

var _failures: int = 0


func _initialize() -> void:
	_test_fighter_words()
	_test_slender_words()
	_test_poor_words()
	_test_poor_clips()
	_test_elder_words()
	_test_soldiers()
	_test_lights()
	_test_peoples()
	_test_all_words()
	_test_costumes()
	_test_bare_skin()
	_test_emperor()
	_test_worn_things()
	_test_marks()
	if _failures == 0:
		print("side_casting_test: OK")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, what: String) -> void:
	if not condition:
		_failures += 1
		push_error("side_casting_test: " + what)


# The words of a script that dress a fighter.
func _test_fighter_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Hổ: nam, võ sĩ, băng trán, thương
Nhân vật Tăng: nam, lực lưỡng, võ phục, đầu trọc, chuỗi hạt
Nhân vật Lam: nam, đô vật, áo xanh, có râu
Nhân vật Đá: nam, mình trần
Nhân vật Nữ: nữ, võ sĩ
Cảnh: rừng trúc
Hổ: Chào.
""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	for actor_name: String in ["Hổ", "Tăng", "Lam", "Đá"]:
		_check(not BeastCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
	_check(SideCasting.make_look(play.cast["Nữ"]).body == SideBodies.Kind.WOMAN, "a strong woman has a woman's body")
	var ho := SideCasting.make_look(play.cast["Hổ"])
	_check(ho.body == SideBodies.Kind.FIGHTER and ho.outfit == SideLook.Outfit.BARE_CHEST and ho.weapon == SideLook.Weapon.SPEAR and ho.has_headband, "bare chest, spear and headband")
	var tang := SideCasting.make_look(play.cast["Tăng"])
	_check(tang.outfit == SideLook.Outfit.WRAP and tang.hair == SideLook.Hair.SHAVED and tang.weapon == SideLook.Weapon.NONE and tang.has_beads, "a wrapped coat, shaved, beads, bare hands")
	var lam := SideCasting.make_look(play.cast["Lam"])
	_check(lam.outfit == SideLook.Outfit.WRAP and lam.has_beard, "a coat colour alone means a coat")


# The words of a script that dress a slender man.
func _test_slender_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật An: nam, thư sinh
Nhân vật Phong: nam, kiếm khách
Nhân vật Đồ: nam, tay không, khăn xếp, có râu, áo tím
Nhân vật Tử: nam, thư sinh, áo ngắn, thương, tóc dài
Nhân vật Yên: nữ, kiếm khách
Cảnh: rừng trúc
An: Chào.
""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	for actor_name: String in play.cast:
		_check(not BeastCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
	var an := SideCasting.make_look(play.cast["An"])
	_check(an.body == SideBodies.Kind.SCHOLAR and an.outfit == SideLook.Outfit.GOWN and an.hat == SideLook.Hat.CAP and an.weapon == SideLook.Weapon.NONE, "a gown, a cap, no weapon")
	var phong := SideCasting.make_look(play.cast["Phong"])
	_check(phong.outfit == SideLook.Outfit.TUNIC and phong.hair == SideLook.Hair.PONYTAIL and phong.has_sword(), "a tunic, a high tail, a sword")
	var teacher := SideCasting.make_look(play.cast["Đồ"])
	_check(teacher.outfit == SideLook.Outfit.GOWN and teacher.hat == SideLook.Hat.TURBAN and teacher.has_beard, "a gown, a turban, a beard")
	var tu := SideCasting.make_look(play.cast["Tử"])
	_check(tu.outfit == SideLook.Outfit.TUNIC and tu.weapon == SideLook.Weapon.SPEAR and tu.hair == SideLook.Hair.HALF_UP, "clothes, hair and weapon are free")
	_check(SideCasting.make_look(play.cast["Yên"]).body == SideBodies.Kind.WOMAN, "a swordswoman is a woman")


func _test_poor_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Còm: nam, nghèo
Nhân vật Đói: nam, áo rách, tóc rối, có râu
Nhân vật Nâu: nam, gầy yếu, áo vải thô, băng trán, kiếm
Nhân vật Xám: nam, ăn xin, áo xanh, đầu trọc, thương
Nhân vật Bà: nữ, nghèo
Cảnh: rừng trúc
Còm: Chào.
Còm xin ăn
Còm ăn bánh
Đói ngồi bó gối
Đói ho
Nâu ngất xỉu
Xám cảm ơn
Xám van xin
""")
	_check(play.is_valid(), "the poor read: %s" % ", ".join(play.problems))
	for actor_name: String in ["Còm", "Đói", "Nâu", "Xám"]:
		var actor: ScreenplayActor = play.cast[actor_name]
		_check(not BeastCasting.fits(actor) and SideCasting.make_look(actor).body == SideBodies.Kind.PAUPER, "%s has the thin body" % actor_name)
	var poor := SideCasting.make_look(play.cast["Bà"])
	_check(poor.body == SideBodies.Kind.WOMAN and poor.palette.colors[SidePalette.COAT] == SidePalette.THREADBARE[SidePalette.COAT], "a poor woman has a woman's body in worn cloth")
	var com := SideCasting.make_look(play.cast["Còm"])
	_check(com.outfit == SideLook.Outfit.RAGS and com.hair == SideLook.Hair.TOPKNOT and com.weapon == SideLook.Weapon.NONE, "rags, a knot, nothing in his hands")
	var nau := SideCasting.make_look(play.cast["Nâu"])
	_check(nau.outfit == SideLook.Outfit.HOMESPUN and nau.has_headband and nau.weapon == SideLook.Weapon.SWORD, "whole clothes, headband and sword")
	var xam := SideCasting.make_look(play.cast["Xám"])
	_check(xam.outfit == SideLook.Outfit.HOMESPUN and xam.hair == SideLook.Hair.SHAVED and xam.weapon == SideLook.Weapon.SPEAR, "a coat colour, shaved, a spear")


# What he holds comes and goes, he shivers only when told to, and he stays
# down once he has fainted or sat down.
func _test_poor_clips() -> void:
	var actor: ScreenplayActor = ScreenplayParser.parse("Nhân vật Còm: nam, nghèo\nCảnh: rừng trúc\nCòm: Chào.").cast["Còm"]
	var held := {}
	var motion := SideMotion.new(SideCasting.make_look(actor))
	motion.play(&"clip.eat")
	while not motion.has_ended():
		motion.step(SideMotion.STEP_SEC)
		held[roundi(motion.frame.pose.v[SidePose.PROP])] = true
	_check(held.has(SideProps.Held.BUN) and held.has(SideProps.Held.BUN + 3) and held.has(SideProps.Held.NOTHING), "a bun is eaten bite by bite: %s" % [held.keys()])
	var puppet := SidePuppet.new(actor, func() -> float: return 0.0, 1.0)
	for action_id: StringName in [&"act.faint", &"act.huddle"]:
		var cue := ScreenplayCue.new()
		cue.id = action_id
		puppet.perform(ScreenplayCue.new(), -1.0)
		puppet.perform(cue, -1.0)
		for _step: int in 900:
			puppet.advance(1.0 / 60.0, 0.0)
		_check(puppet.figure.motion.clip_id == SideMoves.CLIPS[action_id], "%s lasts: %s" % [action_id, puppet.figure.motion.clip_id])
		_check(puppet.get_head_y() > SidePuppet.HEAD_Y + 15.0, "the camera finds a low head after %s" % action_id)
		if puppet.is_down():
			cue = ScreenplayCue.new()
			cue.id = &"act.rise"
			puppet.perform(cue, -1.0)
			puppet.advance(0.1, 0.0)
			_check(not puppet.is_down(), "he gets up again")
	puppet.free()


# The words of a script that dress the old.
func _test_elder_words() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Ông Bách: ông lão
Nhân vật Bà Mận: bà lão, áo đỏ
Nhân vật Ông Lang: nam, người già, áo dài, khăn xếp, tay không
Nhân vật Bà Tú: cụ bà, áo dài, khăn mỏ quạ, chổi
Nhân vật Cụ Tổ: ông cụ, thương, đầu trọc
Nhân vật Mi: nữ, gậy
Cảnh: rừng trúc
Ông Bách ngồi xuống
Bà Mận nhai trầu
Ông Bách vuốt râu
Bà Tú quét sân
Ông Bách mắng Bà Mận
Bà Mận: Ông ngồi xuống đi.
""")
	_check(play.is_valid(), "the cast reads: %s" % ", ".join(play.problems))
	for actor_name: String in play.cast:
		_check(not BeastCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
	var bach := SideCasting.make_look(play.cast["Ông Bách"])
	_check(bach.body == SideBodies.Kind.OLD_MAN and bach.weapon == SideLook.Weapon.CANE and bach.hair == SideLook.Hair.TOPKNOT and bach.has_beard, "white topknot, beard and cane")
	var man := SideCasting.make_look(play.cast["Bà Mận"])
	_check(man.body == SideBodies.Kind.OLD_WOMAN and man.weapon == SideLook.Weapon.NONE and man.hair == SideLook.Hair.BUN and not man.has_beard, "a bun and empty hands")
	var lang := SideCasting.make_look(play.cast["Ông Lang"])
	_check(lang.outfit == SideLook.Outfit.ELDER_LONG_COAT and lang.hat == SideLook.Hat.TURBAN and lang.weapon == SideLook.Weapon.NONE, "a long coat, a turban, bare hands")
	var tu := SideCasting.make_look(play.cast["Bà Tú"])
	_check(tu.outfit == SideLook.Outfit.ELDER_LONG_COAT and tu.hat == SideLook.Hat.KERCHIEF and tu.weapon == SideLook.Weapon.BROOM, "a long coat, a kerchief, a broom")
	var founder := SideCasting.make_look(play.cast["Cụ Tổ"])
	_check(founder.weapon == SideLook.Weapon.SPEAR and founder.hair == SideLook.Hair.SHAVED, "an old man takes any weapon")
	_check(SideCasting.make_look(play.cast["Mi"]).weapon == SideLook.Weapon.CANE, "anybody takes a cane")


# Bow, shield and staff, armour and hats.
func _test_soldiers() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Lính: nam, khiên
Nhân vật Vệ: nữ, khiên, áo xanh, tóc dài
Nhân vật Tướng: nam, võ sĩ, giáp, thương, mũ lông vũ
Nhân vật Xạ: nữ, cung, mũ trùm
Nhân vật Pháp: nam, trượng, áo dài
Nhân vật Nhỏ: nam, kiếm, nhỏ bé
Nhân vật Khiên: nữ, khiên
Nhân vật Giáo: nam, thương khiên
Nhân vật Lưng: nam, khiên sau lưng
Nhân vật Gùi: nữ, thương khiên sau lưng
Cảnh: rừng trúc
Xạ bắn Lính
Pháp đánh Lính
""")
	_check(play.is_valid(), "the soldiers read: %s" % ", ".join(play.problems))
	var linh := SideCasting.make_look(play.cast["Lính"])
	_check(linh.weapon == SideLook.Weapon.SHIELD and linh.has_armor and linh.hat == SideLook.Hat.IRON, "a shield alone makes a soldier")
	var ve := SideCasting.make_look(play.cast["Vệ"])
	_check(ve.weapon == SideLook.Weapon.SHIELD and not ve.has_armor and ve.hat == SideLook.Hat.NONE, "a coat asked for is not hidden by armour")
	var khien := SideCasting.make_look(play.cast["Khiên"])
	_check(khien.has_armor and khien.palette.colors[SidePalette.COAT] == SidePalette.SOLDIER_WOMAN[SidePalette.COAT], "a woman soldier in blue")
	var others: Dictionary[String, SideLook.Weapon] = {"Giáo": SideLook.Weapon.SPEAR_SHIELD, "Lưng": SideLook.Weapon.SLUNG_SHIELD, "Gùi": SideLook.Weapon.SLUNG_SPEAR_SHIELD}
	for actor_name: String in others:
		var look := SideCasting.make_look(play.cast[actor_name])
		_check(look.weapon == others[actor_name] and look.has_armor and look.hat == SideLook.Hat.IRON, "%s is a soldier too" % actor_name)
	var general := SideCasting.make_look(play.cast["Tướng"])
	_check(general.body == SideBodies.Kind.FIGHTER and general.outfit == SideLook.Outfit.WRAP and general.has_armor and general.hat == SideLook.Hat.FEATHER, "armour over a coat, a feathered helmet")
	_check(SideCasting.make_look(play.cast["Xạ"]).hat == SideLook.Hat.HOOD, "an archer's hood")
	var mage := SideCasting.make_look(play.cast["Pháp"])
	_check(mage.weapon == SideLook.Weapon.STAFF and mage.outfit == SideLook.Outfit.GOWN, "a mage in a scholar's gown")
	for actor_name: String in ["Xạ", "Pháp"]:
		for action_id: StringName in [&"act.shoot", &"act.attack", &"act.combo", &"act.critical"]:
			_check(StageActions.is_ranged(action_id, play.cast[actor_name]) and StageActions.has_missile(action_id, play.cast[actor_name]), "%s strikes from afar with %s" % [actor_name, action_id])
	_check(not StageActions.has_missile(&"act.attack", play.cast["Lính"]), "a sword does not fly")
	var small := StageActor.new(play.cast["Nhỏ"], func() -> float: return 0.0)
	var usual := StageActor.new(play.cast["Lính"], func() -> float: return 0.0)
	_check(small.get_scale_factor() < usual.get_scale_factor(), "a small man is small")
	small.free()
	usual.free()


# A torch, a wand and a staff, and what is done with them.
func _test_lights() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Tuần: nam, đuốc
Nhân vật Đồng: nữ, gậy phép
Nhân vật Đạo: nam, trượng phép
Cảnh: rừng trúc
Tuần rón rén đến giữa
Tuần soi đường
Tuần châm lửa
Đồng vẽ vòng phép
Đạo quét trượng
Đạo nện trượng
Đồng đánh Tuần
""")
	_check(play.is_valid(), "the lights read: %s" % ", ".join(play.problems))
	var weapons: Dictionary[String, SideLook.Weapon] = {"Tuần": SideLook.Weapon.TORCH, "Đồng": SideLook.Weapon.WAND, "Đạo": SideLook.Weapon.STAFF}
	for actor_name: String in weapons:
		_check(SideCasting.make_look(play.cast[actor_name]).weapon == weapons[actor_name], "%s holds the right thing" % actor_name)
	var told: Array[StringName] = []
	for cue: ScreenplayCue in play.cues:
		told.append(cue.id)
	for action_id: StringName in [&"act.sneak", &"act.look", &"act.light", &"act.rune", &"act.sweep_staff", &"act.slam", &"act.attack"]:
		_check(told.has(action_id), "%s is understood" % action_id)
	_check(StageActions.has_missile(&"act.attack", play.cast["Đồng"]) and not StageActions.has_missile(&"act.attack", play.cast["Tuần"]), "a wand's light flies, a torch strikes")
	_check(not ScreenplayParser.parse("Nhân vật Tí: bé trai\nCảnh: rừng trúc\nTí nện trượng").is_valid(), "a child slams nothing")


func _test_peoples() -> void:
	var play := ScreenplayParser.parse("""Nhân vật Khắc: sói, khiên, to lớn
Nhân vật Cửu: nữ, cáo, cung
Nhân vật Đình: nam, quỷ, trượng, tóc dài trắng
Nhân vật Đò: ông lão, ma
Nhân vật Lang: ông lão, sói
Nhân vật Kỵ: nam, cưỡi ngựa
Cảnh: rừng trúc
Khắc: Chào.
""")
	_check(play.is_valid(), "the peoples read: %s" % ", ".join(play.problems))
	for actor_name: String in ["Khắc", "Cửu", "Đình", "Đò", "Lang"]:
		_check(not BeastCasting.fits(play.cast[actor_name]), "%s plays on the side rig" % actor_name)
	var khac := SideCasting.make_look(play.cast["Khắc"])
	_check(khac.race == SideLook.Race.WOLF and khac.palette.colors[SidePalette.SKIN] == SideCasting.RACE_COLORS[&"race.wolf"][0], "a wolf in its fur")
	var dinh := SideCasting.make_look(play.cast["Đình"])
	_check(dinh.race == SideLook.Race.DEMON and dinh.palette.colors[SidePalette.HAIR] == play.cast["Đình"].hair_color, "a script's hair colour goes before the people's")
	_check(SideCasting.make_look(play.cast["Đò"]).has_beard and not SideCasting.make_look(play.cast["Lang"]).has_beard, "fur grows no beard")
	_check(BeastCasting.fits(play.cast["Kỵ"]) and SideCasting.get_weapon_kind(play.cast["Kỵ"]) == SideLook.Weapon.SPEAR, "a rider has a horse, and a spear when nothing is said")


# Any single word of the vocabulary, on either gender: a figure comes out.
func _test_all_words() -> void:
	var words := ScreenplayVocabulary.load_default()
	var traits: Array = words.weapons.keys() + words.races.keys() + words.builds.keys()
	for hair: String in words.hairs:
		traits.append("tóc " + hair)
	for hat: String in words.hats:
		traits.append("mũ " + hat)
	for gender: String in ["nam", "nữ"]:
		for word: String in traits:
			var play := ScreenplayParser.parse("Nhân vật Na: %s, %s\nCảnh: rừng trúc\nNa: Chào.\n" % [gender, word])
			var na: ScreenplayActor = play.cast["Na"]
			if not play.is_valid():
				continue
			var look := SideCasting.make_look(na)
			_check(SideCasting.HATS.has(na.hat_id) == (look.hat != SideLook.Hat.NONE) or na.hat_id == &"", "\"%s\" is worn" % word)


# The parser refuses just what nobody has cut, and every word dresses.
func _test_costumes() -> void:
	const BODIES: Array[String] = ["nam", "nữ", "nam, võ sĩ", "nam, thư sinh", "nam, mập", "nam, nghèo", "bé trai", "bé gái", "ông lão", "bà lão"]
	var words := ScreenplayVocabulary.load_default()
	for costume_id: StringName in SideCostume.get_all():
		var word: Variant = words.builds.find_key(costume_id)
		_check(word != null, "%s has a word" % costume_id)
		var costume := SideCostume.find(costume_id)
		_check(costume.is_modern == (costume_id in ScreenplayDresses.MODERN), "%s is of today for both" % costume_id)
		for who: String in BODIES:
			var play := ScreenplayParser.parse("Nhân vật Na: %s, %s\nCảnh: rừng trúc\nNa: Chào.\n" % [who, word])
			var na: ScreenplayActor = play.cast["Na"]
			var look := SideCasting.make_look(na)
			_check(play.is_valid() == costume.fits(look.body, na.gender), "%s in \"%s\": %s" % [who, word, play.problems])
			var is_his_own := look.body == SideBodies.Kind.FIGHTER and costume_id == &"build.bare"
			_check(look.costume == (null if is_his_own else costume), "%s wears \"%s\"" % [who, word])
			if costume.is_modern:
				_check(look.weapon in [SideLook.Weapon.NONE, SideLook.Weapon.CANE] and look.hat == SideLook.Hat.NONE, "%s in \"%s\" has no sword and no old hat" % [who, word])


# What a costume leaves bare has the wearer's own colour, light or dark.
func _test_bare_skin() -> void:
	for who: String in ["thư sinh", "mập", "nghèo", "ông lão", "võ sĩ"]:
		var play := ScreenplayParser.parse("Nhân vật Na: nam, %s, ở trần, da ngăm\nCảnh: rừng trúc\nNa: Chào.\n" % who)
		var look := SideCasting.make_look(play.cast["Na"])
		_check(play.is_valid(), "%s goes bare-chested: %s" % [who, play.problems])
		if look.costume != null:
			_check(look.palette.colors[SidePalette.COAT] == look.palette.colors[SidePalette.SKIN], "the chest of \"%s\" is his skin" % who)
	var skirt := SideCasting.make_look(ScreenplayParser.parse("Nhân vật Na: nữ, váy ngắn, da ngăm\nCảnh: rừng trúc\nNa: Chào.\n").cast["Na"])
	_check(skirt.palette.colors[SidePalette.PANTS] == skirt.palette.colors[SidePalette.SKIN], "the legs under a short skirt are her skin")
	for who: String in ["bé gái", "bà lão", "bé trai", "nam"]:
		_check(not ScreenplayParser.parse("Nhân vật Na: %s, váy ngắn\nCảnh: rừng trúc\nNa: Chào.\n" % who).is_valid(), "no short skirt for \"%s\"" % who)
	for who: String in ["bé gái", "bé trai", "nữ", "bà lão"]:
		_check(not ScreenplayParser.parse("Nhân vật Na: %s, ở trần\nCảnh: rừng trúc\nNa: Chào.\n" % who).is_valid(), "\"%s\" keeps the clothes on" % who)


func _test_emperor() -> void:
	var cast := ScreenplayParser.parse("Nhân vật Vua: nam, long bào\nNhân vật Hoàng: nam, long bào, mũ vương miện\nNhân vật Hậu: nữ, long bào\nCảnh: rừng trúc\nVua: Chào.\n").cast
	_check(SideCasting.make_look(cast["Vua"]).hat == SideLook.Hat.IMPERIAL, "an emperor's robe brings his cap")
	_check(SideCasting.make_look(cast["Hoàng"]).hat == SideLook.Hat.CROWN, "unless the script names another")
	_check(SideCasting.make_look(cast["Hậu"]).hat == SideLook.Hat.NONE, "a woman keeps her hair to be seen")


func _test_worn_things() -> void:
	var words := ScreenplayVocabulary.load_default()
	for accessory_id: StringName in SideAccessory.get_ids():
		_check(words.accessories.find_key(accessory_id) != null, "%s has a word" % accessory_id)
	for word: String in words.accessories:
		var play := ScreenplayParser.parse("Nhân vật Na: nữ, %s xanh\nCảnh: rừng trúc\nNa: Chào.\n" % word)
		_check(play.is_valid() and SideCasting.make_look(play.cast["Na"]).accessories.size() == 1, "\"%s\" is worn: %s" % [word, play.problems])
	for word: String in words.hairs:
		var id := words.hairs[word]
		var look := SideCasting.make_look(ScreenplayParser.parse("Nhân vật Na: nữ, tóc %s\nCảnh: rừng trúc\nNa: Chào.\n" % word).cast["Na"])
		_check((look.hairdo != null) == SideHairdo.get_ids().has(id), "hair \"%s\" is drawn" % word)
	for visage_id: StringName in SideVisage.get_ids():
		_check(words.visages.find_key(visage_id) != null, "%s has a word" % visage_id)
	for word: String in words.visages:
		var look := SideCasting.make_look(ScreenplayParser.parse("Nhân vật Na: nữ, %s, mắt xanh\nCảnh: rừng trúc\nNa: Chào.\n" % word).cast["Na"])
		_check(look.visage == SideVisage.find(words.visages[word]), "the face \"%s\" is drawn" % word)
		_check(look.palette.colors[SidePalette.IRIS] == words.colors["xanh"], "the script's eyes go over those of \"%s\"" % word)
		_check(look.hairdo == SideHairdo.find(look.visage.hairdo), "the hair of \"%s\" comes with the face" % word)
		look = SideCasting.make_look(ScreenplayParser.parse("Nhân vật Na: nữ, %s, áo vest, tóc búi thấp đỏ\nCảnh: rừng trúc\nNa: Chào.\n" % word).cast["Na"])
		_check(look.hairdo == SideHairdo.find(&"hair.low_bun"), "the script's hair goes over that of \"%s\"" % word)
		_check(look.palette.colors[SidePalette.HAIR] == words.colors["đỏ"] and look.palette.colors[SidePalette.HAIR_ACCENT] == look.visage.hair_accent, "\"%s\" keeps its second hair colour" % word)
	var both: ScreenplayActor = ScreenplayParser.parse("Nhân vật Na: nữ, kính cận, kính râm, khăn quàng cổ đỏ, hoa tai\nCảnh: rừng trúc\nNa: Chào.\n").cast["Na"]
	_check(both.accessories.size() == 3 and both.accessories[&"face"] == &"face.sunglasses", "one thing in each place, the last one said")


# Every mark of a blow has a word, is seen on every body from the front, half
# turned and from the side, and leaves a face without one as it was.
func _test_marks() -> void:
	const MOST_TRIANGLES: int = 950
	var words := ScreenplayVocabulary.load_default()
	_check(SideMark.find(SideMark.NONE) == null and ScreenplayVocabulary.MARK_CHANGES.all(func(id: StringName) -> bool: return words.marks.values().has(id)), "there are words to take them off")
	for word: String in words.marks:
		if not words.marks[word] in ScreenplayVocabulary.MARK_CHANGES:
			var play := ScreenplayParser.parse("Nhân vật Na: nữ, %s, mắt xanh\nCảnh: rừng trúc\nNa: Chào.\n" % word)
			_check(play.is_valid() and SideCasting.make_look(play.cast["Na"]).marks == [SideMark.find(words.marks[word])], "\"%s\" is on her face: %s" % [word, play.problems])
	for mark_id: StringName in SideMark.get_ids():
		_check(words.marks.values().has(mark_id), "%s has a word" % mark_id)
	for wardrobe: SideWardrobe in SideWardrobe.get_wardrobes():
		var body_kind := wardrobe.body
		var look := SideLook.new(wardrobe.dresses.values()[0], SideLook.Weapon.NONE)
		look.body = body_kind
		var motion := SideMotion.new(look)
		motion.step(0.2)
		for aim: float in [0.0, 45.0, 90.0]:
			var pose := motion.frame.pose.copy()
			pose.v[SidePose.AIM] = aim
			motion.frame = SideFrame.new(pose, motion.body)
			var plain := _paint(motion, look, [])
			for mark_id: StringName in SideMark.get_ids():
				var more := _paint(motion, look, [SideMark.find(mark_id)]) - plain
				# A left one is behind a head that looks right, sore skin behind an ear.
				var is_hidden := SideMark.find(mark_id).is_on_left and aim < 90.0 or mark_id == &"mark.bare_ear" and aim == 90.0
				_check((more > 0 or is_hidden) and more < MOST_TRIANGLES, "%s on %s at %d degrees is %d triangles" % [mark_id, SideBodies.Kind.find_key(body_kind), aim, more])
			_check(_paint(motion, look, []) == plain, "and is gone again")


# How many triangles that takes.
func _paint(motion: SideMotion, look: SideLook, marks: Array[SideMark]) -> int:
	var face := SideFace.new()
	face.marks = marks
	var painter := SidePainter.new()
	painter.paint(motion.frame, motion.strands.points, look, face)
	return painter.canvas.get_triangle_count()
