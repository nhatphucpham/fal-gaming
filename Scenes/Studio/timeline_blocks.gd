class_name TimelineBlocks
extends RefCounted
## Where each step of a film lies on the timeline's tracks, and which one a
## finger means. Steps of a track that go on together share its height.
## [codeblock]
## blocks.lay_out(plan, lines, px_per_sec, track_tops, track_height)
## var block := blocks.find_at(point)
## [/codeblock]

const MIN_PX: float = 9.0
const MAX_LANES: int = 3
const INSET: float = 2.0
## How far beside a block a finger still means it.
const REACH_PX: float = 12.0


class Block:
	extends RefCounted
	var cue: ScreenplayCue
	var track: int
	var rect: Rect2
	## What it says, without what its track already tells.
	var label: String
	## When a piece of music is over; for others the end of the step.
	var end: float


var all: Array[Block] = []


## `tracks`: the kinds of step on each track. `lines`: the script's.
func lay_out(plan: StageTimeline, lines: PackedStringArray, tracks: Array, px_per_sec: float, tops: Array[float], height: float) -> void:
	all.clear()
	for track: int in tracks.size():
		var row: Array[Block] = []
		for cue: ScreenplayCue in plan.cues:
			# "Nhạc: tắt" is seen as the end of the music before.
			if not tracks[track].has(cue.kind) or cue.kind == ScreenplayCue.MUSIC and cue.id == &"":
				continue
			var block := Block.new()
			block.cue = cue
			block.track = track
			block.end = find_music_end(plan, cue) if cue.kind == ScreenplayCue.MUSIC else cue.get_end()
			block.label = _make_label(cue, lines)
			block.rect = Rect2(cue.start * px_per_sec, tops[track] + INSET, maxf(MIN_PX, (block.end - cue.start) * px_per_sec - 2.0), height - INSET * 2.0)
			row.append(block)
		_share_height(row)
		all.append_array(row)


func find(cue: ScreenplayCue) -> Block:
	for block: Block in all:
		if block.cue == cue:
			return block
	return null


## The step on line `line_number` of the script, or null.
func find_line(line_number: int) -> Block:
	for block: Block in all:
		if block.cue.line_number == line_number:
			return block
	return null


## The block at `point` or, if none, the nearest one a finger can mean.
## `preferred` wins where it is as near.
func find_at(point: Vector2, preferred: ScreenplayCue = null) -> Block:
	var found: Block
	var nearest := INF
	for block: Block in all:
		var by := maxf(maxf(block.rect.position.x - point.x, point.x - block.rect.end.x), 0.0)
		var up := maxf(maxf(block.rect.position.y - point.y, point.y - block.rect.end.y), 0.0)
		var far := by + up
		if by <= REACH_PX and up <= INSET * 2.0 and (far < nearest or far == nearest and block.cue == preferred):
			found = block
			nearest = far
	return found


## A block for a step that is not in the film yet, at its beginning; null for
## a kind no track shows.
static func make_new(cue: ScreenplayCue, tracks: Array, px_per_sec: float, tops: Array[float], height: float) -> Block:
	for track: int in tracks.size():
		if tracks[track].has(cue.kind):
			var block := Block.new()
			block.cue = cue
			block.track = track
			block.end = cue.get_end()
			block.rect = Rect2(0, tops[track] + INSET, maxf(MIN_PX, cue.seconds * px_per_sec - 2.0), height - INSET * 2.0)
			return block
	return null


static func find_music_end(plan: StageTimeline, music: ScreenplayCue) -> float:
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.MUSIC and cue.line_number > music.line_number:
			return cue.start
	return plan.total_seconds


static func _make_label(cue: ScreenplayCue, lines: PackedStringArray) -> String:
	if cue.line_number > lines.size():
		return ""
	var line := ScreenplayParser.strip_mark(lines[cue.line_number - 1])
	return line if cue.kind == ScreenplayCue.ACT or cue.kind == ScreenplayCue.SAY or cue.kind == ScreenplayCue.WAIT else line.substr(line.find(":") + 1).strip_edges()


# Each run of blocks that touch one another gets as many lanes as it needs.
static func _share_height(row: Array[Block]) -> void:
	row.sort_custom(func(a: Block, b: Block) -> bool: return a.rect.position.x < b.rect.position.x if a.rect.position.x != b.rect.position.x else a.cue.line_number < b.cue.line_number)
	var run: Array[Block] = []
	var lanes: Array[int] = []
	var ends: Array[float] = []
	for block: Block in row:
		if not ends.is_empty() and block.rect.position.x >= ends.max() - 1.0:
			_set_lanes(run, lanes, ends.size())
			run.clear()
			lanes.clear()
			ends.clear()
		var lane := 0
		while lane < ends.size() and block.rect.position.x < ends[lane] - 1.0:
			lane += 1
		if lane == MAX_LANES:
			lane = ends.find(ends.min())
		if lane == ends.size():
			ends.append(0.0)
		ends[lane] = maxf(ends[lane], block.rect.end.x)
		run.append(block)
		lanes.append(lane)
	_set_lanes(run, lanes, ends.size())


static func _set_lanes(run: Array[Block], lanes: Array[int], count: int) -> void:
	for index: int in run.size():
		var tall := run[index].rect.size.y / count
		run[index].rect.position.y += tall * lanes[index]
		run[index].rect.size.y = tall - (1.0 if count > 1 else 0.0)
