class_name SideWeapon
extends RefCounted
## What a figure fights with, and the standard that lets any weapon go with
## any body: a set names a clip for every action of REQUIRED and for the
## resting pose, how the arms carry the weapon on the way, and how both hands
## stay on it. Clips are written at the clips' size; bodies stretch them.
## This class itself is bare fists; a new weapon extends it and gets one
## entry in `get_weapon`. See Docs/systems/side_rig.md.
## [codeblock]
## var weapon := SideWeapon.get_weapon(SideLook.Weapon.SPEAR)
## motion.play(weapon.get_clip(&"act.attack", body))
## [/codeblock]

## Every set has a clip of its own for these.
const REQUIRED: Array[StringName] = [&"act.attack", &"act.combo", &"act.critical", &"act.block", &"act.dodge"]

## Shield moves, as any other weapon makes them.
const STAND_INS: Dictionary[StringName, StringName] = {
	&"act.bash": &"act.attack", &"act.stab": &"act.attack", &"act.parry": &"act.block", &"act.brace": &"clip.kneel",
}

static var _sets: Dictionary[SideLook.Weapon, SideWeapon] = {}

## Clip by action, or instead of a common clip.
var clips: Dictionary[StringName, StringName] = {
	&"act.attack": &"clip.punch", &"act.combo": &"clip.punches", &"act.critical": &"clip.fist_critical",
	&"act.block": &"clip.guard_fists", &"act.dodge": &"clip.slip", &"act.raise": &"clip.cheer",
	&"clip.stagger": &"clip.hit",
}
## A scabbard hangs at the hip, and a hand may rest on it.
var is_worn: bool = false
## Blows keep the arm stiff, see SideArms.
var is_firm: bool = true
## Strikes from where it stands: what it lets go is the stage's to fly.
var is_ranged: bool = false
## Where fights are made to start from, in rig units.
var gap: float = 100.0
## Steps of a walk out of a guard, against easy ones.
var guarded_step: float = 1.0
## Inside of the crescent a cut leaves.
var trail_color: Color = Color("a9c8f6")


static func get_weapon(kind: SideLook.Weapon) -> SideWeapon:
	if not _sets.has(kind):
		var scripts: Dictionary[SideLook.Weapon, GDScript] = {
			SideLook.Weapon.NONE: SideWeapon, SideLook.Weapon.SWORD: SideSword, SideLook.Weapon.SPEAR: SideSpear,
			SideLook.Weapon.CANE: SideCane, SideLook.Weapon.BROOM: SideBroom,
			SideLook.Weapon.BOW: SideBow, SideLook.Weapon.STAFF: SideStaff,
			SideLook.Weapon.TORCH: SideTorch, SideLook.Weapon.WAND: SideWand,
		}
		_sets[kind] = SideShield.new(kind) if SideLook.SHIELDS.has(kind) else scripts[kind].new()
	return _sets[kind]


## The clip that is really played: this weapon's own, then the body's.
func get_clip(id: StringName, body: SideBody) -> StringName:
	var own_id: StringName = id if clips.has(id) else STAND_INS.get(id, id)
	var clip_id: StringName = clips.get(own_id, own_id)
	return body.manners.get(clip_id, clip_id)


## Makes a common clip one that is played with this weapon in the hand.
func adapt(_clip_id: StringName, keys: Array) -> Array:
	return keys


## How `body` walks and runs with it.
func get_gait(body: SideBody) -> SideGait:
	return body.gait


## Writes what every pose with this weapon has in common.
func mark(pose: SidePose) -> void:
	pose.v[SidePose.BARE] = 0.0 if is_worn else 1.0


## Changes a finished pose by where it is seen from; `going` is 1 on the way
## and 0 in a clip.
func turn(_pose: SidePose, _going: float) -> void:
	pass


## Changes the arms of a step; `low` is the push off of a sprint, 0..1.
func carry(_pose: SidePose, _body: SideBody, _phase: float, _is_running: bool, _low: float) -> void:
	pass


## The same for a walk that starts out of a guard.
func carry_guarded(pose: SidePose, body: SideBody, phase: float) -> void:
	carry(pose, body, phase, false, 0.0)
