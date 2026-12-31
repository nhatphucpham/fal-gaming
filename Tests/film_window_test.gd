extends SceneTree

# Headless test of the window Tools/export_film.gd films in: it names the film
# and how far it is, and closing it asks before the film stops.

const FilmWindow := preload("res://Tools/film_window.gd")

var _stops: int = 0


func _initialize() -> void:
	await process_frame
	var window := FilmWindow.new("Rễ biết tên")
	root.add_child(window)
	window.stopped.connect(func() -> void: _stops += 1)
	window.show_progress(0.5, "50%")
	var ok := _expect(root.title == "50% · Rễ biết tên", "the title should say how far which film is, not %s" % root.title)
	ok = _expect(not auto_accept_quit, "closing should not end the app by itself") and ok
	ok = _expect(_find_button(window, "FILM_WINDOW_STOP") == null, "nothing should be asked yet") and ok
	root.close_requested.emit()
	ok = _expect(_stops == 0 and _find_button(window, "FILM_WINDOW_STOP") != null, "closing should ask first") and ok
	_find_button(window, "FILM_WINDOW_GO_ON").pressed.emit()
	ok = _expect(_stops == 0 and _find_button(window, "FILM_WINDOW_STOP") == null, "going on should put the question away") and ok
	root.close_requested.emit()
	_find_button(window, "FILM_WINDOW_STOP").pressed.emit()
	ok = _expect(_stops == 1, "stopping should be told once, not %d times" % _stops) and ok
	if ok:
		print("Film window test passed")
	quit(0 if ok else 1)


# The button the person sees with this text, or null.
func _find_button(window: Control, text: String) -> Button:
	for button: Button in window.find_children("*", "Button", true, false):
		if button.text == text and button.is_visible_in_tree():
			return button
	return null


func _expect(is_met: bool, message: String) -> bool:
	if not is_met:
		push_error("Film window test: %s" % message)
	return is_met
