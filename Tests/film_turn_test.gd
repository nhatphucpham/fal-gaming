extends SceneTree

# Headless test that one film is made at a time: the turn is held, says which
# film has it, passes on the wish to stop, and is free again afterwards; and
# that the export page shows the other film and asks before it loses its own.

const PORT: int = 47614
const FILM: String = """Tên: Phim này
Nhân vật Lan: nữ
Cảnh: làng quê
Lan cười"""

var _failures: int = 0


func _initialize() -> void:
	await process_frame
	FilmTurn.port = PORT
	_test_turn()
	_test_stranger()
	await _test_page()
	print("film_turn_test: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(mini(_failures, 1))


func _test_turn() -> void:
	_check(FilmTurn.look().is_empty(), "no film is made yet")
	var turn := FilmTurn.take("Phim \"một\"")
	turn.tell(0.5)
	_check(FilmTurn.look() == {"title": "Phim \"một\"", "share": 0.5}, "anyone can see which film is made: %s" % FilmTurn.look())
	_check(FilmTurn.take("Phim hai") == null, "a second film has to wait")
	_check(not turn.is_stop_asked(), "looking stops nothing")
	FilmTurn.ask_to_stop()
	# Heard by the thread, a moment later.
	OS.delay_msec(100)
	_check(turn.is_stop_asked(), "the film hears that it should stop")
	turn.release()
	var next := FilmTurn.take("Phim hai")
	_check(next != null and FilmTurn.look().get("title") == "Phim hai", "then the next one can begin")
	next.release()


func _test_stranger() -> void:
	var stranger := TCPServer.new()
	stranger.listen(PORT, FilmTurn.HOST)
	var turn := FilmTurn.take("Phim")
	_check(turn != null, "another program at the port keeps no film from being made")
	turn.release()
	stranger.stop()


func _test_page() -> void:
	var turn := FilmTurn.take("Phim kia")
	var page := ExportSheet.new(ScreenplayParser.parse(FILM))
	root.add_child(page)
	page._show_other(FilmTurn.look())
	_check(_has_text(page, "Phim kia") and not _has_text(page, "STUDIO_EXPORT_START"), "the page names the film that is being made")
	turn.release()
	await create_timer(ExportSheet.LOOK_SEC + 0.5).timeout
	_check(_has_text(page, "STUDIO_EXPORT_START"), "once it is done this one can be made")
	page._show_filming()
	page.close()
	_check(not page.is_queued_for_deletion() and _has_text(page, "FILM_WINDOW_STOP") and not auto_accept_quit, "leaving a film asks first")
	page._give_up()
	_check(not _has_text(page, "FILM_WINDOW_STOP") and auto_accept_quit, "without a film nothing is asked")
	page.close()
	_check(page.is_queued_for_deletion(), "and the page closes at once")


func _has_text(page: Control, text: String) -> bool:
	for control: Control in page.find_children("*", "Control", true, false):
		if control.get(&"text") == text:
			return true
	return false


func _check(is_met: bool, message: String) -> void:
	if not is_met:
		_failures += 1
		push_error("film_turn_test: %s" % message)
