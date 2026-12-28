extends SceneTree

# The extension is loaded and draws, and the main scene opens the studio.


func _initialize() -> void:
	if await _run():
		print("Falemag smoke test passed")
		quit(0)
	else:
		quit(1)


func _run() -> bool:
	for native: StringName in [&"ShapeCanvas", &"FilmTools", &"WindowsFilmWriter"]:
		if not ClassDB.class_exists(native):
			push_error("%s is missing: build the GDExtension (scons) before importing" % native)
			return false
	var scene := load("res://Scenes/main.tscn") as PackedScene
	if scene == null:
		push_error("Main scene failed to load")
		return false
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	var is_open: bool = main.get(&"studio") is StudioScreen
	if not is_open:
		push_error("The main scene did not open the studio")
	main.queue_free()
	await process_frame
	return is_open
