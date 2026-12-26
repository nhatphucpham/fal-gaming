class_name StageRedraws
extends PoseRedraws
## Redraw times of a stage character: everything on every shared step (30 a
## second), breathing too, since a video shows a figure large, on the
## stage's own clock, so a film renders the same however long it takes.


func _init(clock: Callable) -> void:
	now = clock


func is_idle_due() -> bool:
	var slot := IdleTicks.step_at(now.call())
	if slot == _idle_slot:
		return false
	_idle_slot = slot
	return true
