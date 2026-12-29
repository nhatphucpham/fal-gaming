class_name SideShield
extends SideWeapon
## A round shield in the far hand and a sword or a short spear in the near
## one, always drawn: no scabbard, and neither hand helps the other. At rest
## the shield faces ahead, nearly on its edge. Slung, it hangs on the back
## and comes to the hand for a fight. Seen from another side the near arm
## holds its weapon differently (`turn`), so it is never hidden or foreshortened.

## Hand places are Vector3s of SideKeys.reach_out, as in SideShieldClips.
const _CARRIED: Dictionary = {"hB": Vector3(12.5, 16.3, 0.0), "sk": -14, "st": 3, "openB": 0}
const _RUNNING := Vector3(13.9, 10.5, -1.9)
const _WALL := Vector3(18.7, 6.7, -3.8)
## By weapon: at rest, on one knee, and lying along the way.
const _SWORD_HELD: Dictionary = {"aF": [2, 11, 1], "oF": 0, "qF": 0}
const _SPEAR_HELD: Dictionary = {"aF": [2, 82, 1], "oF": 3, "qF": 1, "sa": 180, "gF": 60}
const _SWORD_KNEELING: Dictionary = {"hF": Vector3(-5.7, 18.2, 4.8)}
const _SPEAR_KNEELING: Dictionary = {"hF": Vector3(-1.0, 16.3, 4.8), "sa": 130, "gF": 63}
const _SPEAR_LEVEL: Dictionary = {"hF": Vector3(-6.7, 27.8, 4.0), "sa": 94, "gF": 45}
## Clips that end with the near hand on the ground: from when it is put there
## or the hip is this low both go there, weapon and shield laid flat.
const _GROUND_CLIPS: Array[StringName] = [&"clip.plead", &"clip.faint", &"clip.faint_lying", &"clip.die", &"clip.wail", &"clip.lie", &"clip.lying"]
const _LOW_HIP: float = 12.0
const _LAID: Dictionary = {"sk": 0, "st": 84}
const _SPEAR_LAID: Dictionary = {"sa": 94, "gF": 45}
## The shield of who lies on the back.
const _ON_CHEST: Dictionary = {"hB": {"hip": Vector2(9, -12)}, "sk": -14, "st": 3}
const _LAID_BLADE: float = 94.0
const _REST_BLADE: float = 35.0
const _KNEELING_BLADE: float = 96.0
## What common clips say about hands and sword that does not hold here.
const _NEAR_HAND: Array[String] = ["hF", "aF", "inF", "oF", "qF"]
const _NEAR_FIELDS: Array[String] = ["open", "sketch", "prop", "duo", "sheathed", "pull", "grip", "bare", "hold", "two", "sa", "gF", "span", "plant", "kx", "ky"]
const _FAR_FIELDS: Array[String] = ["hB", "aB", "inB", "oB", "qB", "openB"]
const _BLADE_OPTIONS: Array[String] = ["aim", "blade", "sweep"]
## An upright spear by where it is seen from (degrees either way of the side
## view): what is added to upper arm, forearm, their way out and the grip.
const _UPRIGHT_TURNS: Dictionary[int, Array] = {
	0: [0.0, 0.0, 0.0, 0.0, 0.0], 45: [-34.0, -14.0, -3.0, -1.0, 5.0], 90: [-2.0, 31.0, -3.0, 32.0, 5.0], 180: [0.0, 0.0, 0.0, 0.0, 0.0],
}
const _UPRIGHT_BEHIND: Array = [-2.0, 15.0, -3.0, 32.0, 8.0]

var _has_spear: bool
var _is_slung: bool


func _init(kind: SideLook.Weapon) -> void:
	_has_spear = kind in [SideLook.Weapon.SPEAR_SHIELD, SideLook.Weapon.SLUNG_SPEAR_SHIELD]
	_is_slung = kind in [SideLook.Weapon.SLUNG_SHIELD, SideLook.Weapon.SLUNG_SPEAR_SHIELD]
	clips = {
		&"act.attack": &"clip.shield_cut", &"act.combo": &"clip.shield_cuts", &"act.critical": &"clip.shield_critical",
		&"act.block": &"clip.shield_guard", &"act.dodge": &"clip.shield_dodge", &"act.raise": &"clip.shield_raise",
		&"act.bash": &"clip.shield_bash", &"act.stab": &"clip.shield_stabs", &"act.parry": &"clip.shield_parry", &"act.brace": &"clip.shield_brace",
		&"clip.stand": &"clip.shield_stand", &"clip.stand_facing": &"clip.shield_stand", &"clip.stagger": &"clip.shield_stagger",
	}
	if _has_spear:
		clips = {
			&"act.attack": &"clip.shield_spear_thrust", &"act.combo": &"clip.shield_spear_thrusts", &"act.critical": &"clip.shield_spear_critical",
			&"act.block": &"clip.shield_spear_guard", &"act.dodge": &"clip.shield_spear_dodge", &"act.raise": &"clip.shield_spear_raise",
			&"act.bash": &"clip.shield_spear_bash", &"act.stab": &"clip.shield_spear_stabs", &"act.parry": &"clip.shield_spear_parry", &"act.brace": &"clip.shield_spear_brace",
			&"clip.stand": &"clip.shield_spear_stand", &"clip.stand_facing": &"clip.shield_spear_stand", &"clip.stagger": &"clip.shield_spear_stagger",
		}
	gap = SideClips.TARGET_X
	guarded_step = 0.73
	trail_color = Color("7fc9c0")


func mark(pose: SidePose) -> void:
	var v := pose.v
	v[SidePose.SHIELD] = 1.0
	v[SidePose.SHEATHED] = 0.0
	v[SidePose.SLUNG] = 1.0 if _is_slung else 0.0
	v[SidePose.SK] = _CARRIED["sk"]
	v[SidePose.ST] = _CARRIED["st"]
	v[SidePose.BARE] = 1.0 if _has_spear else 0.0
	if _has_spear:
		v[SidePose.HOLD] = SideShaft.SPEAR
		v[SidePose.TWO] = 0.0
		v[SidePose.SA] = _SPEAR_HELD["sa"]
		v[SidePose.GF] = _SPEAR_HELD["gF"]


## Common clips know nothing of either: the near hand keeps its weapon and
## the far one the shield, or does as the clip says when that is slung.
func adapt(clip_id: StringName, keys: Array) -> Array:
	if keys.is_empty():
		return keys
	var out := keys.duplicate(true)
	var first: Dictionary = out[0][2]
	if SideClips.SHOTS.has(clip_id):
		# Both hands are the bow's.
		first.merge({"slung": 1, "hold": 0, "sheathed": 1}, true)
		return out
	if SideRestClips.needs_hands(clip_id) and not _GROUND_CLIPS.has(clip_id):
		first.merge({"slung": 1, "sheathed": 1}, true)
		if _has_spear:
			first.merge(SideSpear.STOOD_AWAY, true)
		return out
	if SideClimbClips.clips.has(clip_id) and not _has_spear:
		first.merge({"slung": 1, "sheathed": 1, "hold": 0}, true)
		return out
	# On the back too while one hand climbs and the other has the spear.
	var is_slung := _is_slung or SideClimbClips.clips.has(clip_id)
	var is_rest := clip_id == clips[&"clip.stand"]
	if SideShieldClips.CLIPS.has(clip_id) and not (is_rest and is_slung):
		return keys
	var is_kneeling := clip_id == &"clip.kneel"
	if is_kneeling and not is_slung:
		return SideShieldClips.CLIPS[&"clip.shield_spear_kneel" if _has_spear else &"clip.shield_kneel"]
	var is_low := false
	var starts_low := _GROUND_CLIPS.has(clip_id) and _is_on_ground(first)
	for key: Array in out:
		var was_low := is_low
		is_low = is_low or _GROUND_CLIPS.has(clip_id) and _is_on_ground(key[2])
		_strip(key, is_low)
		if is_low and not was_low:
			(key[2] as Dictionary).merge(_LAID, true)
			if _has_spear and not SideFrailClips.drops_shaft(clip_id):
				(key[2] as Dictionary).merge(_SPEAR_LAID, true)
		if is_low and not _has_spear:
			_set_option(key, "blade", _LAID_BLADE)
	if _has_spear:
		SidePainClips.lay_down(clip_id, out, SideSpear.LAID)
	if not is_slung:
		SidePainClips.lay_down(clip_id, out, _ON_CHEST)
	if is_rest or not is_slung:
		first["held"] = 0.96
	if is_rest:
		first.merge({"aB": [-3, 6], "oB": 2, "qB": 5, "openB": 0.6}, true)
	first["slung"] = 1 if is_slung else 0
	if not is_slung and not starts_low:
		first.merge(_CARRIED, true)
	# On the ground already the arms lie as the clip says.
	if not starts_low:
		first.merge(_get_held(clip_id), true)
	if not _has_spear:
		if not starts_low:
			_set_option(out[0], "blade", _KNEELING_BLADE if is_kneeling else _REST_BLADE)
		return out
	return SideFrailClips.drop_shaft(clip_id, out, keys, SideRestClips.LAID_BACK)


static func _is_on_ground(fields: Dictionary) -> bool:
	var hand: Variant = fields.get("hF")
	return fields.get("hy", INF) < _LOW_HIP or hand is Dictionary and hand.has("at")


func _get_held(clip_id: StringName) -> Dictionary:
	if clip_id == &"clip.kneel":
		return _SPEAR_KNEELING if _has_spear else _SWORD_KNEELING
	if not _has_spear:
		return _SWORD_HELD
	return _SPEAR_LEVEL if SideSpear.LEVEL_CLIPS.has(clip_id) else _SPEAR_HELD


func _strip(key: Array, keeps_hands: bool) -> void:
	var fields: Dictionary = key[2]
	for field: String in _NEAR_FIELDS if keeps_hands else _NEAR_FIELDS + _NEAR_HAND:
		fields.erase(field)
	if not _is_slung and not keeps_hands:
		for field: String in _FAR_FIELDS + ["sk", "st"]:
			fields.erase(field)
	elif fields.get("hB") is Vector3:
		fields.erase("hB")
	if key.size() > 3:
		for option: String in _BLADE_OPTIONS:
			(key[3] as Dictionary).erase(option)


static func _set_option(key: Array, option: String, value: float) -> void:
	if key.size() < 4:
		key.append({})
	key[3][option] = value


func carry(pose: SidePose, body: SideBody, phase: float, is_running: bool, _low: float) -> void:
	var beat := TAU * phase
	var bob := 0.7 * cos((beat - 0.5) * 2.0)
	if not _is_slung:
		var place := _RUNNING + Vector3(1.2 * sin(beat), bob, 0.0) if is_running else (_CARRIED["hB"] as Vector3) + Vector3(0.0, bob, 0.0)
		_hold_shield(pose, body, place, (5.0 if is_running else 2.5) * sin(beat - 1.0))
	if is_running:
		_lean_ahead(pose.v, beat)
		_run_with_weapon(pose.v, beat)
	else:
		_walk_with_weapon(pose.v, beat, bob)
	if _is_slung:
		_swing_free_arm(pose.v, beat, is_running)
	pose.v[SidePose.W] = 0.0
	pose.v[SidePose.OPEN] = 0.0


## Step by step behind the shield, the weapon level at the waist.
func carry_guarded(pose: SidePose, body: SideBody, phase: float) -> void:
	const NEAR_HANDS: Array[Vector3] = [Vector3(-5.7, 22.0, 3.8), Vector3(3.8, 19.2, 2.9)]
	const AIMS: Array[float] = [91.0, 95.0]
	const GRIP: float = 40.0
	var v := pose.v
	var beat := TAU * phase
	var bob := Vector3(0.0, 0.7 * cos((beat - 0.5) * 2.0), 0.0)
	v[SidePose.SLUNG] = 0.0
	v[SidePose.FOOT_X] *= guarded_step
	v[SidePose.FOOT_X_B] *= guarded_step
	v[SidePose.MOOD] = 1.0
	v[SidePose.SP] = 9.0
	v[SidePose.BD] = 4.0
	v[SidePose.HD] = -9.0
	v[SidePose.HY] -= 3.3
	v[SidePose.TW] = -0.4 + 0.12 * sin(beat - 1.75)
	_hold_shield(pose, body, _WALL + bob, 50.0 + 2.5 * sin(beat - 1.0))
	v[SidePose.ST] = 5.0
	SideKeys.reach_out(pose, body, SideRig.trunk(pose, body), SideRig.NEAR, NEAR_HANDS[int(_has_spear)] + bob)
	v[SidePose.W] = 0.0
	v[SidePose.OPEN] = 0.0
	v[SidePose.GF] = GRIP
	_aim(v, AIMS[int(_has_spear)] + 1.5 * sin(beat))


func _hold_shield(pose: SidePose, body: SideBody, place: Vector3, turned: float) -> void:
	SideKeys.reach_out(pose, body, SideRig.trunk(pose, body), SideRig.FAR, place)
	pose.v[SidePose.W_B] = 0.0
	pose.v[SidePose.OPEN_B] = 0.0
	pose.v[SidePose.SK] += turned


# An easy run bends further ahead than one without a load, the shoulders
# stiller; a sprint does so by itself.
func _lean_ahead(v: PackedFloat32Array, beat: float) -> void:
	var share := 1.0 - v[SidePose.RUSH]
	v[SidePose.SP] += 6.0 * share
	v[SidePose.BD] += share
	v[SidePose.HD] -= 5.0 * share
	v[SidePose.TW] *= lerpf(1.0, 0.58, share)
	v[SidePose.HY] += (0.38 * cos((beat - TAU * 0.17) * 2.0) - 0.58) * share


# The far hand, with the shield on the back.
func _swing_free_arm(v: PackedFloat32Array, beat: float, is_running: bool) -> void:
	var swing := beat - (1.05 if is_running else 1.6) + PI
	if is_running:
		v[SidePose.U_B] = -4.0 + 32.0 * sin(swing)
		v[SidePose.L_B] = v[SidePose.U_B] + 40.0 + 14.0 * sin(swing - 0.6)
	else:
		v[SidePose.U_B] = -1.0 + 22.0 * sin(swing)
		v[SidePose.L_B] = v[SidePose.U_B] + 6.0 + 4.0 * sin(swing - 0.6)
	v[SidePose.O_B] = 9.0 if is_running else 5.0
	v[SidePose.Q_B] = v[SidePose.O_B] * 0.6


# Level at the waist, the point ahead; the arm swings little under it.
func _run_with_weapon(v: PackedFloat32Array, beat: float) -> void:
	var swing := beat - 1.05
	v[SidePose.U] = -20.0 + 14.0 * sin(swing)
	v[SidePose.L] = v[SidePose.U] + (26.0 + 4.0 * sin(swing - 0.6) if _has_spear else 34.0 + 6.0 * sin(swing - 0.6))
	v[SidePose.O] = 6.0
	v[SidePose.Q] = 3.6
	v[SidePose.GF] = 50.0
	_aim(v, 96.0 + 2.0 * sin(2.0 * beat) if _has_spear else 98.0 + 7.0 * sin(beat - 1.2))


func _walk_with_weapon(v: PackedFloat32Array, beat: float, bob: float) -> void:
	if _has_spear:
		v[SidePose.U] = 2.0 + 1.5 * bob
		v[SidePose.L] = 82.0 + 2.0 * bob
		v[SidePose.O] = 3.0
		v[SidePose.Q] = 1.0
		v[SidePose.GF] = 56.0
		_aim(v, 180.0 + 1.5 * sin(beat - 1.0))
		return
	var swing := beat - 1.6
	v[SidePose.U] = 17.0 * sin(swing)
	v[SidePose.L] = v[SidePose.U] + 8.0 + 3.0 * sin(swing - 0.6)
	v[SidePose.O] = 1.0
	v[SidePose.Q] = 0.6
	_aim(v, 38.0 + 0.7 * (v[SidePose.L] - 8.0))


func _aim(v: PackedFloat32Array, angle: float) -> void:
	if _has_spear:
		v[SidePose.SA] = angle
	else:
		v[SidePose.GRIP] = angle - v[SidePose.L]


func turn(pose: SidePose, going: float) -> void:
	var v := pose.v
	var angle := SideRig.wrap(v[SidePose.YAW] + v[SidePose.AIM])
	if absf(angle) < 0.5:
		return
	if v[SidePose.HOLD] > 0.0:
		_turn_upright(v, angle)
	_raise_point(v, clampf((absf(sin(deg_to_rad(angle))) - 0.7) / 0.3, 0.0, 1.0), going)
	if v[SidePose.AIM] != 0.0 and going < 1.0:
		_part_feet(v, angle, 1.0 - going)


func _turn_upright(v: PackedFloat32Array, angle: float) -> void:
	const FIELDS: Array[int] = [SidePose.U, SidePose.L, SidePose.O, SidePose.Q, SidePose.GF]
	var weight := smoothstep(140.0, 170.0, v[SidePose.SA])
	var off := absf(angle)
	var from := 0 if off < 45.0 else (45 if off < 90.0 else 90)
	var to := 45 if off < 45.0 else (90 if off < 90.0 else 180)
	var share := (off - from) / (to - from)
	for index: int in FIELDS.size():
		var start: float = _UPRIGHT_BEHIND[index] if from == 90 and angle < 0.0 else _UPRIGHT_TURNS[from][index]
		var end: float = _UPRIGHT_BEHIND[index] if to == 90 and angle < 0.0 else _UPRIGHT_TURNS[to][index]
		v[FIELDS[index]] += lerpf(start, end, share) * weight


# Pointing at us or away a level weapon would look like a stump: its point
# goes up, and a spear leans outwards.
func _raise_point(v: PackedFloat32Array, weight: float, going: float) -> void:
	const SPEAR_RISE: float = 51.0
	const SPEAR_FAN: float = 20.0
	const SWORD_RISE: float = 37.0
	const SWORD_RISE_GOING: float = 32.0
	if _has_spear:
		var level := weight * (1.0 - smoothstep(110.0, 150.0, v[SidePose.SA]))
		v[SidePose.SA] += SPEAR_RISE * level
		v[SidePose.GF] += lerpf(4.0, -8.0, going) * level
		v[SidePose.FAN] = SPEAR_FAN * level
	else:
		v[SidePose.GRIP] += lerpf(SWORD_RISE, SWORD_RISE_GOING, going) * weight * smoothstep(60.0, 85.0, v[SidePose.L] + v[SidePose.GRIP])


# In a guard one foot stays ahead of the other from every side; standing at
# ease and half turned the legs hang straight from the hips.
func _part_feet(v: PackedFloat32Array, angle: float, weight: float) -> void:
	const GUARD_HALF: float = 0.95
	const EASE_HALF: float = 0.35
	const FACING: float = 1.5
	var gap := absf(v[SidePose.FOOT_X] - v[SidePose.FOOT_X_B])
	var at_ease := 1.0 - smoothstep(8.0, 10.0, gap)
	var off := rad_to_deg(asin(absf(sin(deg_to_rad(angle)))))
	var half := minf(off, 90.0 - off) / 45.0
	var spread := lerpf(1.0 if off < 45.0 else FACING, lerpf(GUARD_HALF, EASE_HALF, at_ease), half)
	spread = lerpf(1.0, spread, weight)
	var middle := (v[SidePose.FOOT_X] + v[SidePose.FOOT_X_B]) / 2.0
	for foot: int in [SidePose.FOOT_X, SidePose.FOOT_X_B]:
		v[foot] = middle + (v[foot] - middle) * spread
	v[SidePose.HY] += 0.5 * half * at_ease * weight
	v[SidePose.APART] = weight * maxf(0.5 * half * at_ease, clampf((gap * spread - 7.7) / 19.2, 0.0, 1.0) * absf(sin(deg_to_rad(angle))))
