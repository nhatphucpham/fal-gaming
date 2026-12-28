class_name StageRedraws
extends RefCounted
## When a stage character redraws and blinks, by the stage's own clock of
## seconds, so a film renders the same however long it takes. Everything
## goes on the shared steps of IdleTicks, breathing too, since a video shows
## a figure large; blinks of BLINK_SEC come every BLINK_PERIOD_SEC.

const BLINK_PERIOD_SEC: float = 3.4
const BLINK_SEC: float = 0.12

## func() -> float: seconds on the stage's clock.
var now: Callable
var _blink_offset: float = randf() * BLINK_PERIOD_SEC
var _idle_slot: int = -1
var _action_slot: int = -1
var _was_active: bool = false


func _init(clock: Callable) -> void:
	now = clock


## True on the frame an idle figure should breathe again.
func is_idle_due() -> bool:
	var slot := IdleTicks.step_at(now.call())
	if slot == _idle_slot:
		return false
	_idle_slot = slot
	return true


## Whether a figure whose clip is `is_active` (or just stopped) redraws on
## this frame; once it has stopped, false and `was_active()` turns false.
func is_action_due(is_active: bool) -> bool:
	var due := false
	if is_active:
		var slot := IdleTicks.step_at(now.call())
		due = slot != _action_slot or not _was_active
		if due:
			_action_slot = slot
	else:
		due = _was_active
	_was_active = is_active
	return due


## True while the last frame still had something playing.
func was_active() -> bool:
	return _was_active


## 1 (shut) during a blink, else 0 (open).
func get_blink() -> int:
	return 1 if fmod(now.call() + _blink_offset, BLINK_PERIOD_SEC) < BLINK_SEC else 0
