class_name StillPainter
extends Node
## Paints small still pictures of little films, one after another, for the
## cards of the studio (StillPicture): a place, a character, an action at
## its height, a film's poster. One hidden stage serves them all, only
## pictures in sight are painted, and none while the film plays.
## [codeblock]
## var order := StillPainter.Order.new("Cảnh: rừng trúc\nChờ: 2", StillPainter.Moment.SCENE)
## card.add_child(StillPicture.new(order))
## [/codeblock]

enum Moment {
	## Everyone side by side in the first place, as before a film.
	POSTER,
	## The first scene, once it is bright.
	SCENE,
	## The last step that is not a pause: where it strikes, else half-way.
	STEP,
}

const BUDGET_MSEC: float = 6.0
## Kept painted, the latest used last.
const MAX_KEPT: int = 400
## Painted larger than shown, for smooth edges.
const SHARPNESS: float = 2.0
const MAX_SIDE: int = 1024
## A camera has come to rest by then.
const SHOT_SEC: float = 1.5
const LOOK_SEC: float = StageView.SCENE_FADE_SEC + 0.1

static var instance: StillPainter

static var _kept: Dictionary[String, Texture2D] = {}


class Order:
	extends RefCounted
	var film_text: String
	var moment: Moment
	var key: String

	func _init(new_text: String, new_moment: Moment) -> void:
		film_text = new_text
		moment = new_moment
		key = "%d %s" % [moment, film_text]


## Nothing is painted meanwhile.
var is_held: bool = false:
	set(value):
		is_held = value
		_wake()

var _waiting: Array[StillPicture] = []
var _current: StillPicture
var _is_shot: bool = false
## Who is walking or acting by themselves in the current one.
var _alone: String = ""
var _stage: StageView
var _viewport: SubViewport


func _init() -> void:
	set_process(false)


# Not before a picture is asked for: a phone may never open the library.
func _set_up() -> void:
	_stage = StageView.new()
	_viewport = SubViewport.new()
	_viewport.disable_3d = true
	_viewport.gui_disable_input = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_viewport.size_2d_override_stretch = true
	_stage.theme = StudioTheme.make_film_theme()
	_stage.set_process(false)
	_viewport.add_child(_stage)
	add_child(_viewport)


func _enter_tree() -> void:
	instance = self


func _exit_tree() -> void:
	if instance == self:
		instance = null


## The picture of `order` if it is painted already, else null.
static func find(order: Order) -> Texture2D:
	var picture: Texture2D = _kept.get(order.key)
	if picture != null:
		# Used last, forgotten last.
		_kept.erase(order.key)
		_kept[order.key] = picture
	return picture


## Paints what `picture` asks for as soon as it is in sight.
func ask(picture: StillPicture) -> void:
	# Without a renderer there is nothing to see.
	if DisplayServer.get_name() == "headless" or _waiting.has(picture) or _current == picture:
		return
	_waiting.append(picture)
	_wake()


func forget(picture: StillPicture) -> void:
	_waiting.erase(picture)
	if _current == picture:
		_current = null


func _wake() -> void:
	set_process(not is_held and (_current != null or not _waiting.is_empty()))


func _process(_delta: float) -> void:
	# A film being made must not hear this stage.
	if Sound.get_film() != null:
		return
	if _current == null:
		_begin_next()
	elif not _is_shot and _stage.go_on_seeking(BUDGET_MSEC):
		_is_shot = true
		if _alone != "" and _stage.has_actor(_alone):
			_stage.centre_on(_alone)
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		RenderingServer.frame_post_draw.connect(_keep, CONNECT_ONE_SHOT)
	_wake()


func _begin_next() -> void:
	_is_shot = false
	_alone = ""
	for picture: StillPicture in _waiting:
		if not picture.is_in_sight():
			continue
		_waiting.erase(picture)
		if find(picture.order) != null:
			picture.show_picture(find(picture.order))
			return
		_current = picture
		_open(picture)
		return


func _open(picture: StillPicture) -> void:
	if _stage == null:
		_set_up()
	var shown := picture.size * picture.get_viewport().get_final_transform().get_scale().x
	var sharpness := minf(SHARPNESS, MAX_SIDE / maxf(shown.x, shown.y))
	_viewport.size = Vector2i((shown * sharpness).round()).max(Vector2i.ONE)
	_viewport.size_2d_override = Vector2i(picture.size)
	_stage.size = picture.size
	var play := ScreenplayParser.parse(picture.order.film_text)
	if not play.is_valid():
		_current = null
		return
	if picture.order.moment == Moment.POSTER:
		# The card has the title below.
		play.title = ""
	play.has_subtitles = false
	_stage.open(play)
	if picture.order.moment == Moment.POSTER:
		_stage.show_poster()
	else:
		_stage.start_seek(_find_moment(picture.order.moment))


func _find_moment(moment: Moment) -> float:
	var found := LOOK_SEC
	if moment == Moment.STEP:
		for cue: ScreenplayCue in _stage.timeline.cues:
			if cue.kind == ScreenplayCue.WAIT:
				continue
			_alone = cue.actor if cue.kind == ScreenplayCue.ACT and cue.target == "" else ""
			found = cue.start + (cue.impacts[0] if not cue.impacts.is_empty() else cue.seconds * 0.5)
			if cue.kind == ScreenplayCue.CAMERA:
				found = minf(cue.start + SHOT_SEC, _stage.timeline.total_seconds)
	return found


func _keep() -> void:
	var image := _viewport.get_texture().get_image()
	if _current == null or image == null or image.is_empty():
		_current = null
		_wake()
		return
	image.generate_mipmaps()
	var picture := ImageTexture.create_from_image(image)
	_kept[_current.order.key] = picture
	while _kept.size() > MAX_KEPT:
		_kept.erase(_kept.keys()[0])
	_current.show_picture(picture)
	_current = null
	_wake()
