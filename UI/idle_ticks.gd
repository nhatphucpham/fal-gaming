class_name IdleTicks
extends RefCounted
## The shared clock of everything that animates on the stage (figures,
## weather, effects), so their redraws fall on the same few frames and low
## processor mode can skip the others. Time is cut into steps of
## 1/STEPS_PER_SEC s. The engine's clock is read once per process frame
## (engine_seconds), so every node sees the same step in a frame. See
## Docs/systems/performance.md.
## [codeblock]
## var step := IdleTicks.current_step()
## if step != _last_step: _last_step = step; queue_redraw()
## [/codeblock]

## Steps a second: the most distinct frames redraws use.
const STEPS_PER_SEC: float = 30.0

## The picture being filmed, while a film moves its stage; -1 otherwise. Each
## one is a step of its own, so nothing on it stays as in the one before.
static var film_picture: int = -1

static var _cached_frame: int = -1
static var _cached_seconds: float = 0.0


## The engine's real time in seconds, the default clock. It is read once
## per process frame and the same value is returned for the rest of that
## frame, so a step boundary never falls between two nodes of one frame.
static func engine_seconds() -> float:
	var frame := Engine.get_process_frames()
	if frame != _cached_frame:
		_cached_frame = frame
		_cached_seconds = Time.get_ticks_msec() * 0.001
	return _cached_seconds


## The shared step of the current process frame.
static func current_step() -> int:
	return step_at(engine_seconds())


## The shared step at `seconds` of real time.
static func step_at(seconds: float) -> int:
	if film_picture >= 0:
		return film_picture
	return floori(seconds * STEPS_PER_SEC)
