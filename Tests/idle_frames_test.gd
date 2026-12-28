extends SceneTree

# Headless test that the studio at rest leaves frames undrawn, so low
# processor mode can skip them (Docs/systems/performance.md). A frame
# "changes" when RenderingServer.has_changed() says it would have to be
# drawn: the test draws by hand (force_draw) before each frame and asks
# after it.

const SETTLE_SEC: float = 2.0
const WATCHED_SEC: float = 1.0
## Changed frames allowed while nothing plays.
const MAX_CHANGED: int = 2


func _initialize() -> void:
	var main := (load("res://Scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await create_timer(SETTLE_SEC).timeout
	var counts := await count_changed_frames(WATCHED_SEC)
	main.queue_free()
	await process_frame
	var ok := counts[0] <= MAX_CHANGED and counts[1] > 0
	if ok:
		print("Idle frames test passed")
	else:
		push_error("The studio at rest changed %d of %d frames" % counts)
	quit(0 if ok else 1)


## Frames over `seconds` of real time that changed what would be drawn,
## and how many frames ran: [changed, frames].
func count_changed_frames(seconds: float) -> Array[int]:
	var changed := 0
	var frames := 0
	var end_msec := Time.get_ticks_msec() + roundi(seconds * 1000.0)
	RenderingServer.force_draw(false)
	while Time.get_ticks_msec() < end_msec:
		await process_frame
		frames += 1
		if RenderingServer.has_changed():
			changed += 1
			RenderingServer.force_draw(false)
	return [changed, frames]
