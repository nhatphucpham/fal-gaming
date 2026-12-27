class_name BootScreen
extends Control
## The first scene: shows how far the tool has loaded, opens Main under
## itself and leaves once the first film is ready. It must load fast, so it
## names nothing of the stage, the studio or the games as a type.

const MAIN_SCENE: String = "res://Scenes/main.tscn"
## What takes time to load, in order, with what to say meanwhile and the
## share of the whole each took when measured.
const STEPS: Array[Array] = [
	["res://Scenes/Stage/side_puppet.gd", "BOOT_CAST", 0.35],
	["res://Scenes/Stage/stage_view.gd", "BOOT_STAGE", 0.15],
	["res://Scenes/Studio/studio_screen.gd", "BOOT_STUDIO", 0.1],
	["res://Data/catalog.tres", "BOOT_GAMES", 0.05],
	["res://Scenes/Tactics/tactics_screen.gd", "BOOT_GAMES", 0.15],
	[MAIN_SCENE, "BOOT_GAMES", 0.15],
]
## The first film may wait for voices from the network; the studio says so
## itself, so the loading screen does not wait longer than this.
const MAX_FILM_WAIT_SEC: float = 3.0
const FADE_SEC: float = 0.3

var _leader := FilmLeader.new()
var _step_label := Label.new()
## Kept until Main holds them.
var _loaded: Array[Resource] = []


func _enter_tree() -> void:
	# As Main does, for the texts shown before it.
	TranslationServer.set_locale("vi")


func _ready() -> void:
	theme = StudioTheme.create()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var ground := ColorRect.new()
	ground.color = StudioTheme.GROUND
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	_leader.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_leader)
	_step_label.theme_type_variation = &"DimLabel"
	_step_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_step_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_step_label.offset_top = -110
	_step_label.offset_bottom = -60
	add_child(_step_label)
	_load()


func _load() -> void:
	for step: Array in STEPS:
		_step_label.text = step[1]
		await _show_frame()
		var resource := load(step[0])
		if resource == null:
			push_error("Boot: cannot load %s" % step[0])
			_step_label.text = "BOOT_FAILED"
			return
		_loaded.append(resource)
		_leader.progress += step[2]
	_step_label.text = "BOOT_FILM"
	await _show_frame()
	var main := (_loaded[-1] as PackedScene).instantiate()
	get_tree().root.add_child(main)
	get_tree().current_scene = main
	_move_on_top()
	await _wait_for_film(main)
	_leave()


# Loading blocks: what was changed must reach the screen before it.
func _show_frame() -> void:
	for frame: int in 2:
		await get_tree().process_frame


# Main's screens are on a CanvasLayer; this one goes above it.
func _move_on_top() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	get_tree().root.add_child(layer)
	reparent(layer)


func _wait_for_film(main: Node) -> void:
	var studio: Object = main.get(&"current_screen")
	var deadline := Time.get_ticks_msec() + int(MAX_FILM_WAIT_SEC * 1000.0)
	while is_instance_valid(studio) and studio.get(&"is_opening") == true and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame


func _leave() -> void:
	# The studio is already there for the first tap.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	var tween := create_tween()
	tween.tween_property(_leader, ^"progress", 1.0, FADE_SEC)
	tween.tween_property(self, ^"modulate:a", 0.0, FADE_SEC)
	tween.tween_callback(get_parent().queue_free)
