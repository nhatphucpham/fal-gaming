class_name StageEffects
extends RefCounted
## Every effect and weather by id. A new one is a painter method (in FxFire,
## FxMagic, FxFight, FxSlash, FxWound, FxPalm, FxHeaven, FxFeelings,
## FxFrame, FxSky or a new class) and an entry here; then its words go into the vocabulary,
## unless the stage plays it by itself (a bolt, a growth that drops off).
## [codeblock]
## var effect := StageEffects.find(&"fx.fire")
## [/codeblock]

## [painter, name of its methods, colours of FxPalette, seconds, the rest as
## fields of StageEffect].
static var table: Dictionary[StringName, Array] = {
	&"fx.fire": [FxFire, &"fire", &"fire", 2.6, {"scale": 0.82, "is_loop": true, "follows": true, "mood": &"mood.hurt"}],
	&"fx.campfire": [FxFire, &"campfire", &"fire", 6.0, {"is_loop": true, "stays": true}],
	&"fx.fire_trail": [FxFire, &"fire_trail", &"fire", 3.4, {"scale": 0.8, "approach": 100.0, "mood": &"mood.hurt"}],
	&"fx.explosion": [FxFire, &"explosion", &"fire", 2.2, {"scale": 0.72, "shakes": [[0.0, 1.1]], "flash": 0.2, "mood": &"mood.hurt"}],
	&"fx.smoke": [FxFire, &"smoke", &"smoke", 4.0, {"is_loop": true}],
	&"fx.thin_smoke": [FxFire, &"thin_smoke", &"smoke", 5.0, {"is_loop": true, "is_on_carried": true}],
	&"fx.sigil": [FxMagic, &"sigil", &"gold", 3.4, {"scale": 0.9, "strength": 0.85, "mood": &"mood.cold"}],
	&"fx.aura": [FxMagic, &"aura", &"gold", 2.4, {"scale": 0.85, "strength": 0.7, "is_loop": true, "follows": true, "mood": &"mood.cold"}],
	&"fx.dark_aura": [FxMagic, &"dark_aura", &"black", 3.0, {"scale": 0.85, "strength": 0.8, "is_loop": true, "follows": true, "mood": &"mood.angry"}],
	&"fx.lightning": [FxMagic, &"lightning", &"ice", 1.3, {"scale": 0.85, "shakes": [[0.0, 0.98]], "flash": 0.3, "mood": &"mood.hurt"}],
	&"fx.ice": [FxMagic, &"ice", &"ice", 2.8, {"approach": 95.0, "shakes": [[0.05, 0.59], [2.05, 0.72]], "mood": &"mood.hurt"}],
	&"fx.orb": [FxMagic, &"orb", &"violet", 2.1, {"lift": 52.0, "travels": true, "shakes": [[1.05, 0.91]], "mood": &"mood.angry"}],
	&"fx.barrier": [FxMagic, &"barrier", &"ice", 3.2, {"mood": &"mood.cold"}],
	&"fx.heal": [FxMagic, &"heal", &"green", 3.0, {"scale": 0.9, "strength": 0.8, "follows": true, "mood": &"mood.happy"}],
	&"fx.dissolve": [FxMagic, &"dissolve", &"violet", 3.6, {"cue_sec": 3.3, "dissolves": true}],
	&"fx.ashes": [FxMagic, &"ashes", &"violet", 2.5, {"cue_sec": 1.6, "dissolves": true, "is_final": true, "mood": &"mood.hurt"}],
	&"fx.rays": [FxMagic, &"rays", &"gold", 2.6, {"strength": 0.8, "is_loop": true, "mood": &"mood.happy"}],
	&"fx.slash": [FxSlash, &"slash", &"ice", 0.5, {"scale": 0.8, "strength": 0.9, "lift": 56.0, "mood": &"mood.angry"}],
	&"fx.sword_wave": [FxFight, &"sword_wave", &"ice", 0.95, {"lift": 56.0, "reach": 190.0, "travels": true}],
	&"fx.palm": [FxPalm, &"palm", &"ice", 1.3, {"scale": 0.85, "reach": 150.0, "is_flying": true}],
	&"fx.heaven": [FxHeaven, &"heaven", &"gold", 1.7, {"scale": 0.9, "shakes": [[FxHeaven.FALL_SEC, 0.8]], "mood": &"mood.hurt"}],
	&"fx.hit": [FxFight, &"hit", &"gold", 0.55, {"scale": 0.6, "lift": 54.0, "shakes": [[0.0, 0.65]], "mood": &"mood.hurt"}],
	&"fx.wound": [FxWound, &"wound", &"blood", 1.25, {"scale": 0.8, "lift": 54.0, "mood": &"mood.hurt"}],
	&"fx.sparks": [FxFight, &"sparks", &"gold", 0.95, {"scale": 0.75, "lift": 56.0, "shakes": [[0.0, 0.52]], "mood": &"mood.angry"}],
	&"fx.quake": [FxFight, &"quake", &"earth", 2.2, {"scale": 0.8, "shakes": [[0.0, 1.1]], "mood": &"mood.angry"}],
	&"fx.root_grab": [FxRoots, &"root_grab", &"earth", 4.2, {"cue_sec": 3.4, "seizes_sec": 0.12, "kills_sec": StageRoots.KILL_SEC, "shakes": [[0.0, 0.9], [StageRoots.KILL_SEC, 0.6]], "mood": &"mood.hurt"}],
	&"fx.shockwave": [FxFight, &"shockwave", &"earth", 1.4, {"scale": 0.72, "shakes": [[0.0, 0.98]], "flash": 0.18, "mood": &"mood.angry"}],
	&"fx.dust": [FxFight, &"dust", &"earth", 1.4, {"scale": 0.75}],
	&"fx.kicked_dust": [FxFight, &"kicked_dust", &"earth", 0.95, {}],
	&"fx.glint": [FxFight, &"glint", &"ice", 0.75, {"scale": 0.8, "lift": 60.0, "mood": &"mood.cold"}],
	&"fx.splash": [FxFight, &"splash", &"water", 1.5, {"scale": 0.85, "mood": &"mood.surprise"}],
	&"fx.falling_growth": [FxGrowth, &"falling_growth", &"earth", 60.0, {"stays": true}],
	&"fx.petals": [FxFight, &"petals", &"red", 3.0, {"is_loop": true, "follows": true, "mood": &"mood.happy"}],
	&"fx.arrow": [FxFight, &"arrow", &"earth", 0.22, {"is_flying": true}],
	&"fx.bolt": [FxFight, &"bolt", &"ice", 0.22, {"is_flying": true}],
	&"fx.beam": [FxFight, &"beam", &"ice", 0.8, {"is_flying": true}],
	&"fx.anger": [FxFeelings, &"anger", &"red", 1.8, {"scale": 0.7, "is_on_head": true, "follows": true, "flushes": true, "mood": &"mood.angry"}],
	&"fx.startle": [FxFeelings, &"startle", &"gold", 1.3, {"scale": 0.75, "is_on_head": true, "follows": true, "mood": &"mood.surprise"}],
	&"fx.sweat": [FxFeelings, &"sweat", &"water", 2.2, {"scale": 0.8, "is_on_head": true, "follows": true, "mood": &"mood.fear"}],
	&"fx.dread": [FxFeelings, &"dread", &"water", 3.2, {"is_on_head": true, "follows": true, "dreads": true, "mood": &"mood.fear"}],
	&"fx.hearts": [FxFeelings, &"hearts", &"red", 3.0, {"scale": 0.75, "is_on_head": true, "follows": true, "mood": &"mood.happy"}],
	&"fx.gloom": [FxFeelings, &"gloom", &"violet", 3.0, {"scale": 0.7, "strength": 0.85, "is_on_head": true, "follows": true, "is_loop": true, "mood": &"mood.sad"}],
	&"fx.eyes_beast": [FxEyes, &"eyes", &"gold", 6.2, {"eyes_id": &"eyes.beast", "cue_sec": 5.4, "mood": &"mood.angry"}],
	&"fx.eyes_demon": [FxEyes, &"eyes", &"red", 6.2, {"eyes_id": &"eyes.demon", "cue_sec": 5.4, "mood": &"mood.smirk"}],
	&"fx.eyes_fire": [FxEyes, &"eyes", &"fire", 6.2, {"eyes_id": &"eyes.fire", "cue_sec": 5.4, "mood": &"mood.angry"}],
	&"fx.eyes_trigrams": [FxEyes, &"eyes", &"gold", 6.2, {"eyes_id": &"eyes.trigrams", "cue_sec": 5.4, "mood": &"mood.cold"}],
	&"fx.eyes_blossom": [FxEyes, &"eyes", &"red", 6.2, {"eyes_id": &"eyes.blossom", "cue_sec": 5.4, "mood": &"mood.happy"}],
	&"fx.eyes_magic": [FxEyes, &"eyes", &"ice", 6.2, {"eyes_id": &"eyes.magic", "cue_sec": 5.4, "mood": &"mood.cold"}],
	&"fx.eyes_soulless": [FxEyes, &"eyes", &"smoke", 6.2, {"eyes_id": &"eyes.soulless", "cue_sec": 5.4, "mood": &"mood.neutral"}],
	&"fx.speed_lines": [FxFrame, &"speed_lines", &"ice", 1.6, {"strength": 0.7, "is_loop": true}],
	&"fx.focus_lines": [FxFrame, &"focus_lines", &"ice", 1.4, {"strength": 0.7, "is_loop": true, "mood": &"mood.surprise"}],
	&"fx.impact_frame": [FxFrame, &"impact_frame", &"ice", 0.6, {"shakes": [[0.1, 0.98]], "mood": &"mood.surprise"}],
	&"fx.ink": [FxFrame, &"ink", &"black", 2.4, {"cue_sec": FxFrame.INK_FULL_SEC, "covers": true}],
	&"fx.whip_pan": [FxFrame, &"whip_pan", &"fire", 0.8, {"cue_sec": FxFrame.WHIP_FULL_SEC, "covers": true}],
	&"fx.memory": [FxFrame, &"memory", &"earth", 6.0, {"is_loop": true, "stays": true, "mood": &"mood.sad"}],
	&"fx.danger": [FxFrame, &"danger", &"red", 6.0, {"is_loop": true, "stays": true, "mood": &"mood.fear"}],
	&"weather.rain": [FxSky, &"rain", &"ice", 0.0, {}],
	&"weather.storm": [FxSky, &"storm", &"ice", 0.0, {}],
	&"weather.snow": [FxSky, &"snow", &"ice", 0.0, {}],
	&"weather.fog": [FxSky, &"fog", &"ice", 0.0, {}],
	&"weather.petals": [FxSky, &"falling_petals", &"red", 0.0, {}],
	&"weather.leaves": [FxSky, &"falling_leaves", &"fire", 0.0, {}],
	&"weather.embers": [FxSky, &"embers", &"fire", 0.0, {}],
	&"weather.fireflies": [FxSky, &"fireflies", &"green", 0.0, {}],
	&"weather.sunbeams": [FxSky, &"sunbeams", &"gold", 0.0, {}],
}

static var _effects: Dictionary[StringName, StageEffect] = {}
static var _painters: Dictionary[GDScript, RefCounted] = {}


static func has(id: StringName) -> bool:
	return table.has(id)


static func find(id: StringName) -> StageEffect:
	if not _effects.has(id):
		_effects[id] = _make(id)
	return _effects[id]


## How long the script waits for `id`; `usual` when it has no time of its
## own.
static func get_cue_sec(id: StringName, usual: float) -> float:
	return find(id).cue_sec if has(id) and find(id).cue_sec > 0.0 else usual


static func _make(id: StringName) -> StageEffect:
	var entry := table[id]
	var script: GDScript = entry[0]
	if not _painters.has(script):
		_painters[script] = script.new()
	var painter := _painters[script]
	var effect := StageEffect.new()
	effect.id = id
	var name: String = entry[1]
	for part: String in ["behind", "front", "over", "grade"]:
		var method := name if part == "front" else "%s_%s" % [name, part]
		if painter.has_method(method):
			effect.set(part, Callable(painter, method))
	assert(effect.behind.is_valid() or effect.front.is_valid() or effect.over.is_valid() or effect.grade.is_valid(), "StageEffects: %s has no painter named %s" % [id, name])
	effect.colors = FxPalette.get_set(entry[2])
	effect.seconds = entry[3]
	var rest: Dictionary = entry[4]
	for field: String in rest:
		assert(field in effect, "StageEffects: %s has an unknown field %s" % [id, field])
		effect.set(field, PackedVector2Array(rest[field].map(func(shake: Array) -> Vector2: return Vector2(shake[0], shake[1]))) if field == "shakes" else rest[field])
	return effect
