class_name StageMoment
extends RefCounted
## Finds the moment a film showed again after its script was changed: as far
## into the same step, though it may begin earlier or later now.
## [codeblock]
## var moment := StageMoment.new(source, stage.timeline, stage.time)
## stage.seek(moment.find_in(new_source, stage.timeline))
## [/codeblock]

const EDGE_SEC: float = 0.02

var _lines: PackedStringArray
var _cue: ScreenplayCue
## From the beginning of the step, and whether it was still going on.
var _offset: float = 0.0
var _is_within: bool = false


func _init(source: String, plan: StageTimeline, time: float) -> void:
	_lines = source.split("\n")
	for cue: ScreenplayCue in plan.cues:
		var is_within := time < cue.get_end()
		if cue.start <= time and (_cue == null or is_within or not _is_within):
			_cue = cue
			_is_within = is_within
	if _cue != null:
		_offset = time - _cue.start


## The moment in the changed script, not before `earliest` but always in the
## same scene.
func find_in(source: String, plan: StageTimeline, earliest: float = 0.0) -> float:
	if _cue == null:
		return 0.0
	var number := _find_line(source.split("\n"), _cue.line_number - 1) + 1
	var cue: ScreenplayCue
	for each: ScreenplayCue in plan.cues:
		if cue == null or each.line_number <= number:
			cue = each
	if cue == null:
		return 0.0
	var time := cue.start + _offset
	if _is_within:
		time = minf(time, cue.get_end() - EDGE_SEC)
	return clampf(maxf(time, earliest), cue.start, _find_scene_end(plan, cue) - EDGE_SEC)


static func _find_scene_end(plan: StageTimeline, cue: ScreenplayCue) -> float:
	for next: ScreenplayCue in plan.cues.slice(plan.cues.find(cue) + 1):
		if next.kind == ScreenplayCue.SCENE:
			return maxf(next.start, cue.start + EDGE_SEC)
	return plan.total_seconds


# Where a line is now. Between the lines that stayed the same, from the end:
# a step that was added comes before the one it belongs to.
func _find_line(next: PackedStringArray, line: int) -> int:
	var first := 0
	while first < mini(_lines.size(), next.size()) and _lines[first] == next[first]:
		first += 1
	if line < first:
		return line
	var same_after := 0
	while same_after < mini(_lines.size(), next.size()) - first and _lines[-1 - same_after] == next[-1 - same_after]:
		same_after += 1
	var from_end := _lines.size() - 1 - line
	if from_end < same_after:
		return next.size() - 1 - from_end
	# A line that stayed as it was, between two that changed.
	var kept := next.find(_lines[line], first)
	if kept >= 0 and _lines.count(_lines[line]) == 1:
		return kept
	return maxi(first, next.size() - 1 - from_end)
