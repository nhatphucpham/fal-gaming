extends SceneTree
## Writes the agent kit's files and its .zip into a folder. The guide's web
## page is made from them (Tools/make_guide_site.py). See
## Docs/systems/screenplay_agents.md.
## [codeblock]
## godot --headless --path . --script res://Tools/export_agent_kit.gd -- build/site
## [/codeblock]


func _initialize() -> void:
	# The autoloads are ready one frame later.
	await process_frame
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1:
		printerr("Screenplay: export_agent_kit needs a folder")
		quit(1)
		return
	var files := ScreenplayAgentKit.make_files()
	var saved := _save(arguments[0].path_join(ScreenplayAgentKit.ZIP_NAME), ScreenplayAgentKit.make_zip())
	for file_name: String in files:
		saved = _save(arguments[0].path_join(file_name), files[file_name].to_utf8_buffer()) and saved
	quit(0 if saved else 1)


func _save(path: String, bytes: PackedByteArray) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null or bytes.is_empty():
		printerr("Screenplay: export_agent_kit cannot write %s" % path)
		return false
	file.store_buffer(bytes)
	return true
