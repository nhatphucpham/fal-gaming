class_name SideCross
extends RefCounted
## The sword arm reaching across the body to the scabbard at the other hip.
## An arm kept in its own plane would have to fold its wrist right back and
## would miss the hilt from every side but one; so the elbow comes out
## towards its own side and the forearm goes in to the hilt.

## Where the elbow goes, of ahead, down and out to its own side.
const _ELBOW_WAY := Vector3(-0.6, -0.1, 1.0)
## The same for an arm that goes round the waist: well back, so that the
## forearm lies across the belly.
const _ELBOW_BACK := Vector3(-1.0, -0.1, 0.6)
## The hand is never further from the shoulder than this share of the arm,
## so the elbow stays bent.
const _MOST_REACH: float = 0.96
## From the scabbard's mouth to the hand on the hilt of a sword put away.
const _ON_HILT: float = 5.5
## The shoulder comes along: this share of the way across is not the arm's.
const _SHOULDER_GIVE: float = 0.4


## Elbow, wrist, hand and fingertips, with z out to the arm's own side.
## `hand` is where the hand is asked to be; a blade that `slides` in the
## scabbard keeps it on the line of the scabbard, however far it gets.
static func reach(shoulder: Vector3, hand: Vector3, mouth: Vector3, axis: Vector3, slides: bool, body: SideBody) -> PackedVector3Array:
	var goal := hand
	if slides:
		goal = mouth - axis * maxf((mouth - hand).dot(axis), 0.0)
	shoulder.z = lerpf(shoulder.z, mouth.z, _SHOULDER_GIVE)
	var palm := SideRig.HAND * body.hand_scale
	goal = _come_near(shoulder, goal, mouth - axis * _ON_HILT, (body.upper_arm + body.forearm) * _MOST_REACH + palm)
	var way := goal - shoulder
	var wrist := goal - way.normalized() * palm
	var step := wrist - shoulder
	var dist := clampf(step.length(), absf(body.upper_arm - body.forearm) + 0.5, body.upper_arm + body.forearm - 0.05)
	var ahead := step.normalized()
	var aim := _ELBOW_WAY if body.scabbard_rise == Vector2.ZERO else _ELBOW_BACK
	var out := (aim - ahead * aim.dot(ahead)).normalized()
	var along := (dist * dist + body.upper_arm * body.upper_arm - body.forearm * body.forearm) / (2.0 * dist)
	var elbow := shoulder + ahead * along + out * sqrt(maxf(body.upper_arm * body.upper_arm - along * along, 0.0))
	return PackedVector3Array([elbow, wrist, goal, goal + (wrist - elbow).normalized() * SideRig.FINGERS * body.hand_scale])


# The first point on the way from `goal` to the hilt that the arm gets to. An
# arm too short for all of it stays on that line as seen from the side and
# does not come all the way across.
static func _come_near(shoulder: Vector3, goal: Vector3, hilt: Vector3, most: float) -> Vector3:
	var from := goal - shoulder
	if from.length() <= most:
		return goal
	var line := hilt - goal
	var length := line.length_squared()
	var nearest := clampf(-from.dot(line) / length, 0.0, 1.0) if length > 0.01 else 0.0
	var place := from + line * nearest
	if place.length() > most:
		var flat := Vector2(place.x, place.y).limit_length(most)
		return shoulder + Vector3(flat.x, flat.y, signf(place.z) * sqrt(maxf(most * most - flat.length_squared(), 0.0)))
	var back := sqrt((most * most - place.length_squared()) / length)
	return goal + line * maxf(nearest - back, 0.0)
