class_name FilmLibrary
extends StudioSheet
## Every film on this device and the ways to begin another one.
## [codeblock]
## var library := FilmLibrary.new(file_name)
## library.film_picked.connect(open_file)
## [/codeblock]

signal film_picked(file_name: String)
signal new_requested()
signal template_requested()
signal import_requested()


func _init(present: String) -> void:
	super("STUDIO_LIBRARY")
	head.add_child(StudioKit.make_row([
		StudioKit.make_icon_text_button(&"add", "STUDIO_NEW", _leave_with.bind(new_requested)),
		StudioKit.make_icon_text_button(&"template", "STUDIO_TEMPLATES", _leave_with.bind(template_requested)),
		StudioKit.make_icon_text_button(&"import", "STUDIO_IMPORT", _leave_with.bind(import_requested)),
	]))
	for file_name: String in ScreenplayShelf.list_files():
		body.add_child(_make_film(file_name, file_name == present))


func _make_film(file_name: String, is_present: bool) -> PressButton:
	var play := ScreenplayParser.parse(ScreenplayShelf.read(file_name))
	var scene_count := play.cues.filter(func(cue: ScreenplayCue) -> bool: return cue.kind == ScreenplayCue.SCENE).size()
	var title := play.title if play.title != "" else file_name
	var button := StudioKit.make_step_button(
		"%s\n%s" % [title, tr("STUDIO_FILM_SIZE_FORMAT") % [scene_count, play.cast.size()]], StudioTheme.LAMP if is_present else StudioTheme.LINE,
		func() -> void:
			film_picked.emit(file_name)
			close())
	StudioKit.set_icon(button, &"more", true)
	return button


func _leave_with(request: Signal) -> void:
	close()
	request.emit()
