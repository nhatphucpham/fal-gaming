class_name StageCameraMove
extends RefCounted
## One move of the camera on a shot: from where it starts to where it ends
## over some seconds, then held. A new move is a row in MOVES and its word
## in the vocabulary.
## [codeblock]
## var move := StageCameraMove.new(&"move.push", 4.0)
## move.advance(delta)
## zoom *= move.get_zoom()
## [/codeblock]

const FOLLOW: StringName = &"move.follow"
const GLIDE: StringName = &"move.glide"
## From and to. `zoom`: times the shot's own closeness; `pan`: beside the
## shot, in widths of the frame; `tilt`: 0 the shot, 1 the sky above it.
## `sway`: how much it trembles in the hand.
const MOVES: Dictionary[StringName, Dictionary] = {
	&"move.push": {"zoom": Vector2(1.0, 1.5)},
	&"move.pull": {"zoom": Vector2(1.0, 0.62)},
	&"move.left": {"pan": Vector2(0.62, 0.0)},
	&"move.right": {"pan": Vector2(-0.62, 0.0)},
	&"move.up": {"tilt": Vector2(0.0, 1.0)},
	&"move.down": {"tilt": Vector2(1.0, 0.0)},
	FOLLOW: {},
	GLIDE: {},
	&"move.shake": {"sway": 1.0},
}
## How long one takes that the script gives no time.
const USUAL_SEC: float = 4.0

var id: StringName
var time: float = 0.0
var seconds: float = USUAL_SEC

var _zoom := Vector2.ONE
var _pan := Vector2.ZERO
var _tilt := Vector2.ZERO
var _sway: float = 0.0


func _init(move_id: StringName, move_seconds: float) -> void:
	assert(MOVES.has(move_id), "StageCameraMove: there is no move %s" % move_id)
	id = move_id
	seconds = move_seconds if move_seconds > 0.0 else USUAL_SEC
	var row := MOVES[move_id]
	_zoom = row.get("zoom", Vector2.ONE)
	_pan = row.get("pan", Vector2.ZERO)
	_tilt = row.get("tilt", Vector2.ZERO)
	_sway = row.get("sway", 0.0)


## Goes no closer than this many times the shot.
func stop_at(most: float) -> void:
	_zoom.y = minf(_zoom.y, most)


## Pulls back until the shot is `zoom_share` of what it was: from a face
## that is farther than from a whole figure.
func pull_to(zoom_share: float) -> void:
	if _zoom.y < 1.0:
		_zoom.y = minf(_zoom.y, zoom_share)


## Begins elsewhere than on the shot, so the camera cannot ease into it.
## `tilt`: how far up it looks now.
func starts_apart(tilt: float) -> bool:
	return _pan.x != 0.0 or (is_tilting() and absf(_tilt.x - tilt) > 0.02)


func is_tilting() -> bool:
	return _tilt != Vector2.ZERO


func advance(delta: float) -> void:
	time += delta


## 0 at its start to 1 at its end, softly at both.
func get_part() -> float:
	return smoothstep(0.0, seconds, time)


func get_zoom() -> float:
	# In equal steps to the eye, not to the ruler.
	return _zoom.x * pow(_zoom.y / _zoom.x, get_part())


func get_pan() -> float:
	return lerpf(_pan.x, _pan.y, get_part())


func get_tilt() -> float:
	return lerpf(_tilt.x, _tilt.y, get_part())


## In heights of the frame.
func get_sway() -> Vector2:
	const REACH: float = 0.006
	return Vector2(sin(time * 2.3) + 0.6 * sin(time * 3.7 + 1.0), cos(time * 1.9) + 0.6 * sin(time * 4.3)) * _sway * REACH
