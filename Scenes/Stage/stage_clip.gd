class_name StageClip
extends ColorRect
## A finished video shown over the whole stage: the intro before a film's
## first scene, the outro after its last. It has no clock of its own and
## shows the moment it is told, so a film made slowly has every picture.
## `intro.tenth_house_1` is `Assets/Clips/intro_tenth_house_1.ogv` with its
## sound beside it in an .ogg of the same length, which StageAudio plays.
## A clip made for each shape of film has a video for each instead, such as
## `intro_falevon_tall.ogv` for `ratio.tall`, and one sound.
## [codeblock]
## clip.open(&"intro.falevon", &"ratio.tall")
## clip.show_at(2.5)
## [/codeblock]

const FOLDER: String = "res://Assets/Clips/"
## The middle of a picture is asked for, so that no rounding shows the one beside it.
const HALF_PICTURE_SEC: float = 0.5 / 30.0
## A longer step than this is a jump.
const MAX_STEP_SEC: float = 0.25

## Empty while no clip is open.
var id: StringName = &""

var _player := VideoStreamPlayer.new()
var _picture := TextureRect.new()
var _shown: float = 0.0


func _init() -> void:
	color = Color.BLACK
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_player.visible = false
	add_child(_player)
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_picture)


## How long a clip is; 0 for none, and where this app came without it.
static func get_seconds(clip_id: StringName) -> float:
	var sound := load_sound(clip_id)
	return sound.get_length() if sound != null else 0.0


static func load_sound(clip_id: StringName) -> AudioStream:
	var path := _get_path(clip_id) + ".ogg"
	return load(path) as AudioStream if clip_id != &"" and ResourceLoader.exists(path) else null


static func _get_path(clip_id: StringName) -> String:
	return FOLDER + String(clip_id).replace(".", "_")


## The video of a clip for a film of that shape.
static func find_video(clip_id: StringName, ratio_id: StringName) -> String:
	var own := "%s_%s.ogv" % [_get_path(clip_id), String(ratio_id).get_slice(".", 1)]
	return own if ResourceLoader.exists(own) else _get_path(clip_id) + ".ogv"


func open(clip_id: StringName, ratio_id: StringName) -> void:
	id = clip_id
	visible = true
	_shown = -INF
	_player.stream = load(find_video(clip_id, ratio_id)) as VideoStream
	if _player.stream == null:
		push_error("Stage: no video for %s" % clip_id)
		return
	_play()
	_picture.texture = _player.get_video_texture()


func close() -> void:
	if id == &"":
		return
	id = &""
	visible = false
	_picture.texture = null
	_player.stop()
	_player.stream = null


## Shows the picture `seconds` into the clip. Going on by small steps is
## cheap, any other moment is looked for in the file.
func show_at(seconds: float) -> void:
	if _player.stream == null:
		return
	var wanted := clampf(seconds, HALF_PICTURE_SEC, _player.get_stream_length()) - HALF_PICTURE_SEC
	var step := wanted - _shown
	var frame_sec := get_process_delta_time()
	if step < 0.0 or step > MAX_STEP_SEC or frame_sec <= 0.0:
		# It stops by itself on the last picture.
		_play()
		_player.stream_position = wanted
		# The first step after a jump does not move the player.
		_step_player(0.0)
	elif step > 0.0:
		_step_player(step / frame_sec)
	_shown = wanted
	_choose_filter()


func _play() -> void:
	_player.play()
	# Moved on by show_at() alone.
	_player.set_process_internal(false)


# The player moves by the length of the app's frame times its speed.
func _step_player(speed: float) -> void:
	_player.speed_scale = speed
	_player.notification(NOTIFICATION_INTERNAL_PROCESS)


# Drawn a whole number of times as large, each of the video's pixels stays
# as sharp as it is.
func _choose_filter() -> void:
	var video := _picture.texture.get_size() if _picture.texture != null else Vector2.ZERO
	if video.x <= 0.0 or video.y <= 0.0:
		return
	var times := minf(size.x / video.x, size.y / video.y) * get_viewport().get_stretch_transform().get_scale().x
	var is_whole := times >= 0.99 and absf(times - roundf(times)) < 0.001
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if is_whole else CanvasItem.TEXTURE_FILTER_LINEAR
