extends SceneTree

# Draws the engine's splash (Assets/Boot/boot_splash.png) from the loading
# screen's own mark at progress 0. Run it again when FilmLeader or
# StudioTheme changes; the window must have the design's 9:16 shape:
#   xvfb-run -a -s "-screen 0 1200x2000x24" godot --rendering-driver opengl3 --resolution 1080x1920 --path . --script res://Tools/make_boot_splash.gd

const OUTPUT: String = "res://Assets/Boot/boot_splash.png"


func _initialize() -> void:
	TranslationServer.set_locale("vi")
	RenderingServer.set_default_clear_color(StudioTheme.GROUND)
	var leader := FilmLeader.new()
	root.add_child(leader)
	leader.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for frame: int in 3:
		await process_frame
		RenderingServer.force_draw()
	var picture := root.get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	var problem := picture.save_png(OUTPUT)
	print("%s %s: %s" % [OUTPUT, picture.get_size(), error_string(problem)])
	quit(0 if problem == OK else 1)
