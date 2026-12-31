class_name StudioChoices
extends RefCounted
## What the studio's forms offer: one word per id of the vocabulary, the
## many actions and effects sorted into groups.

## The order of the groups is the order they are shown in.
const ACTION_GROUPS: Dictionary[String, Array] = {
	"STUDIO_ACTIONS_COME": [
		&"act.stand", &"act.enter", &"act.run_in", &"act.appear", &"act.walk", &"act.run", &"act.dash", &"act.travel", &"act.travel_run", &"act.skip", &"act.sneak", &"act.limp", &"act.crawl", &"act.exit", &"act.run_out", &"act.vanish",
	],
	"STUDIO_ACTIONS_MEET": [
		&"act.look", &"act.bow", &"act.nod", &"act.shake_head", &"act.point", &"act.wave", &"act.thank", &"act.call", &"act.scold", &"act.beg", &"act.plead", &"act.tell",
		&"act.give", &"act.take", &"act.hold_hands", &"act.carry_back", &"act.carrying", &"act.set_down", &"act.knock", &"act.pound",
		&"act.turn_left", &"act.turn_right", &"act.turn_back", &"act.turn_front", &"act.face_us",
	],
	"STUDIO_ACTIONS_FEEL": [
		&"act.face", &"act.laugh", &"act.cry", &"act.cheer", &"act.clap", &"act.rage", &"act.tremble", &"act.think", &"act.shy", &"act.sulk", &"act.hungry", &"act.thirsty", &"act.shiver", &"act.cough", &"act.back_ache",
		&"act.shock", &"act.gasp", &"act.grieve", &"act.clutch_head", &"act.collapse", &"act.wail",
	],
	"STUDIO_ACTIONS_FIGHT": [
		&"act.attack", &"act.combo", &"act.critical", &"act.sword_wave", &"act.palm", &"act.chant", &"act.shoot", &"act.skill", &"act.slam", &"act.sweep_staff", &"act.rune", &"act.gather", &"act.raise", &"act.block", &"act.bash", &"act.stab", &"act.parry", &"act.brace", &"act.dodge", &"act.roll", &"act.hit", &"act.hit_face", &"act.hit_belly", &"act.hit_back", &"act.knocked_back", &"act.wounded", &"act.hit_leg", &"act.dragged", &"act.root_dragged", &"act.petrify", &"act.thaw",
	],
	"STUDIO_ACTIONS_BODY": [
		&"act.kneel_both", &"act.kneel", &"act.sit", &"act.sit_table", &"act.huddle", &"act.lie", &"act.rise", &"act.jump", &"act.fall", &"act.faint", &"act.die", &"act.trip",
		&"act.climb_on", &"act.climb_over", &"act.climb_down", &"act.climb_out", &"act.mount", &"act.dismount",
		&"act.rope_down", &"act.rope_hang", &"act.cut_rope", &"act.climb_rock", &"act.cling", &"act.lifted",
	],
	"STUDIO_ACTIONS_LIFE": [
		&"act.read", &"act.read_letter", &"act.write", &"act.fan", &"act.drink", &"act.recite", &"act.eat", &"act.dine", &"act.chew", &"act.thread", &"act.sweep", &"act.pray", &"act.stroke_beard",
		&"act.spin", &"act.hop", &"act.hide", &"act.draw", &"act.pinwheel", &"act.light",
		&"act.pick_up", &"act.put_down", &"act.take_out", &"act.put_away", &"act.tear", &"act.tear_out", &"act.fold", &"act.pry", &"act.knock_over", &"act.trace", &"act.touch_temple", &"act.close_door", &"act.bandage",
	],
	"STUDIO_ACTIONS_BEAST": [
		&"act.voice", &"act.graze", &"act.trot", &"act.creep", &"act.pounce", &"act.rear", &"act.fly", &"act.flap",
	],
}
const EFFECT_GROUPS: Dictionary[String, Array] = {
	"STUDIO_EFFECTS_FIRE": [&"fx.fire", &"fx.campfire", &"fx.fire_trail", &"fx.explosion", &"fx.smoke", &"fx.thin_smoke"],
	"STUDIO_EFFECTS_MAGIC": [
		&"fx.lightning", &"fx.ice", &"fx.sigil", &"fx.aura", &"fx.dark_aura", &"fx.orb", &"fx.barrier", &"fx.heal", &"fx.rays", &"fx.petals", &"fx.dissolve", &"fx.ashes",
	],
	"STUDIO_ACTIONS_FIGHT": [
		&"fx.sword_wave", &"fx.palm", &"fx.heaven", &"fx.slash", &"fx.hit", &"fx.wound", &"fx.sparks", &"fx.glint", &"fx.shockwave", &"fx.quake", &"fx.root_grab", &"fx.dust", &"fx.kicked_dust", &"fx.splash",
	],
	"STUDIO_EFFECTS_DISASTER": [&"fx.house_fire", &"fx.forest_fire", &"fx.tide", &"fx.flood", &"fx.tsunami", &"fx.earthquake", &"fx.landslide", &"fx.roots", &"fx.calm_down"],
	"STUDIO_EFFECTS_EYES": [
		&"fx.eyes_beast", &"fx.eyes_demon", &"fx.eyes_fire", &"fx.eyes_trigrams", &"fx.eyes_blossom", &"fx.eyes_magic", &"fx.eyes_soulless", &"fx.eyes_normal",
	],
	"STUDIO_EFFECTS_MARKS": [
		&"mark.lump", &"mark.lump_head", &"mark.swollen_cheek", &"mark.black_eye", &"mark.bruise", &"mark.slap", &"mark.split_lip", &"mark.nosebleed", &"mark.bleeding_head", &"mark.cut", &"mark.scrape", &"mark.scar", &"mark.scar_eye", &"mark.plaster",
		&"mark.growth_ear", &"mark.growth_temple", &"mark.growth_temple_left", &"mark.shed", &"mark.bare_ear", &"mark.bare_temple", &"mark.bare_temple_left", &"mark.none",
	],
	"STUDIO_ACTIONS_FEEL": [&"fx.anger", &"fx.startle", &"fx.sweat", &"fx.hearts", &"fx.gloom"],
	"STUDIO_EFFECTS_FRAME": [
		&"fx.speed_lines", &"fx.focus_lines", &"fx.impact_frame", &"fx.ink", &"fx.whip_pan", &"fx.memory", &"fx.danger",
		&"fx.flash", &"fx.shake", &"fx.fade_out", &"fx.fade_in", &"fx.blood_moon",
	],
}
const NONE: String = "không"


static func from_table(table: Dictionary) -> Array[ChoiceSheet.Group]:
	return [ChoiceSheet.Group.new("", name_ids(table))]


## A first choice for "none", then one word per id. `none` is its value.
static func from_optional(table: Dictionary, none: Variant) -> Array[ChoiceSheet.Group]:
	var choices: Dictionary[String, Variant] = {NONE: none}
	for phrase: String in name_ids(table):
		if table[phrase] != none:
			choices[phrase] = table[phrase]
	return [ChoiceSheet.Group.new("", choices)]


## The actions `actor` can be told to do.
static func get_actions(words: ScreenplayVocabulary, actor: ScreenplayActor) -> Array[ChoiceSheet.Group]:
	var groups: Array[ChoiceSheet.Group] = []
	for title: String in ACTION_GROUPS:
		var choices: Dictionary[String, Variant] = {}
		for action_id: StringName in ACTION_GROUPS[title]:
			if can_do(actor, action_id):
				choices[words.actions.find_key(action_id)] = action_id
		if not choices.is_empty():
			groups.append(ChoiceSheet.Group.new(title, choices))
	return groups


static func get_effects(words: ScreenplayVocabulary) -> Array[ChoiceSheet.Group]:
	var groups: Array[ChoiceSheet.Group] = []
	for title: String in EFFECT_GROUPS:
		var choices: Dictionary[String, Variant] = {}
		for effect_id: StringName in EFFECT_GROUPS[title]:
			choices[words.get_effects().find_key(effect_id)] = effect_id
		groups.append(ChoiceSheet.Group.new(title, choices))
	return groups


## Whether `actor` can be told to do it; null is nobody in particular.
static func can_do(actor: ScreenplayActor, action_id: StringName) -> bool:
	if actor == null:
		return true
	if actor.body_id == &"body.child" and ScreenplayParser.VIOLENT_ACTIONS.has(action_id):
		return false
	return ScreenplayBeasts.find_problem(actor, action_id, "") == ""


static func get_voices(words: ScreenplayVocabulary) -> Array[ChoiceSheet.Group]:
	var by_gender: Dictionary[StringName, Dictionary] = {&"gender.female": {}, &"gender.male": {}}
	for voice: String in words.voices:
		by_gender[words.voices[voice]][voice] = voice
	return [
		ChoiceSheet.Group.new("", {"mặc định": ""}), ChoiceSheet.Group.new("STUDIO_VOICES_FEMALE", by_gender[&"gender.female"]),
		ChoiceSheet.Group.new("STUDIO_VOICES_MALE", by_gender[&"gender.male"]),
	]


## The first phrase of each id with the id.
static func name_ids(table: Dictionary) -> Dictionary[String, Variant]:
	var choices: Dictionary[String, Variant] = {}
	for phrase: String in ScreenplayVocabulary.first_phrases(table):
		choices[phrase] = table[phrase]
	return choices


## What `value` is called among `groups`, or "" when it is none of them.
static func find_phrase(groups: Array[ChoiceSheet.Group], value: Variant) -> String:
	for group: ChoiceSheet.Group in groups:
		for phrase: String in group.choices:
			if typeof(group.choices[phrase]) == typeof(value) and group.choices[phrase] == value:
				return phrase
	return ""
