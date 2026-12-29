class_name SettingsSheet
extends StudioSheet
## The settings of the studio: here the person gives the key of the voice
## service, once per device, and hears whether it works, and sees which
## version of the app this is.
## [codeblock]
## var sheet := SettingsSheet.new()
## sheet.closed.connect(func() -> void: if sheet.has_spoken: open_again())
## add_child(sheet)
## [/codeblock]

## The person wants to know whether there is a newer version.
signal update_requested()

## Why a line is silent, by [member VoiceLine.error].
const PROBLEMS: Dictionary[String, String] = {
	"no_key": "STUDIO_VOICE_NO_KEY", "unauthorized": "STUDIO_VOICE_BAD_KEY", "offline": "STUDIO_VOICE_OFFLINE", "disabled": "STUDIO_VOICE_DISABLED",
	"no_studio_key": "STUDIO_ELEVENLABS_NO_KEY", "studio_unauthorized": "STUDIO_ELEVENLABS_BAD_KEY", "studio_limit": "STUDIO_ELEVENLABS_LIMIT",
	"studio_failed": "STUDIO_ELEVENLABS_REFUSED", "studio_off": "STUDIO_ELEVENLABS_OFF", "studio_lost": "STUDIO_ELEVENLABS_LOST",
}
const OTHER_PROBLEM: String = "STUDIO_VOICE_FAILED"

## A voice was fetched here, so silent lines are worth asking for again.
var has_spoken: bool = false

var _result := StudioKit.make_label("", &"Label", true)
var _player := AudioStreamPlayer.new()
var _try := StudioKit.make_icon_text_button(&"sound", "STUDIO_VOICE_TRY", try_voice)


## `installed_version` is "" where the app cannot be updated from within.
func _init(installed_version: String = "") -> void:
	super("STUDIO_SETTINGS")
	body.add_child(StudioKit.make_label("STUDIO_VOICE_PAGE", &"Label"))
	body.add_child(StudioKit.make_label("STUDIO_VOICE_ABOUT"))
	body.add_child(StudioKit.make_row([StudioKit.make_icon_text_button(&"edit", "STUDIO_VOICE_ENTER_KEY", _ask_key), _try]))
	body.add_child(_result)
	if installed_version != "":
		body.add_child(StudioKit.make_label(tr("STUDIO_VERSION_FORMAT") % installed_version, &"Label", true))
		body.add_child(StudioKit.make_icon_text_button(&"import", "STUDIO_UPDATE_CHECK", update_requested.emit))
	_player.bus = StageAudio.VOICE_BUS
	add_child(_player)


func _ready() -> void:
	var service := _find_service()
	if service == null:
		return
	if service.get_problem() != "":
		_tell(describe_problem(service), true)
	else:
		_tell(tr("STUDIO_VOICE_HAS_KEY"))


## What keeps `service` from voicing a line now, for the person to read.
static func describe_problem(service: VoiceService) -> String:
	return _describe(service.get_problem() if service != null else "disabled")


## What kept it from having ElevenLabs read a line.
static func describe_studio_problem(service: VoiceService) -> String:
	var problem := service.get_problem() if service.get_problem() != "" else service.get_studio_problem()
	return ("%s %s" % [_describe(problem), service.get_studio_message()]).strip_edges()


## The same for a line of text that opens this page when tapped.
static func invite(service: VoiceService) -> String:
	return "%s %s" % [describe_problem(service), TranslationServer.translate("STUDIO_VOICE_TAP")]


## Keeps the key and says a line with it.
func take_key(key: String) -> void:
	var service := _find_service()
	if service == null or key.strip_edges() == "":
		return
	if service.save_api_key(key):
		try_voice()
	else:
		_tell(tr("STUDIO_NOT_SAVED"), true)


## Asks the service itself for a line, never the cache.
func try_voice() -> void:
	var service := _find_service()
	if service == null:
		return
	# After a refusal or an outage it is asked again.
	service.load_config()
	_try.disabled = true
	_tell(tr("STUDIO_LOADING"))
	# A new text each time: one said before would prove nothing.
	var line := service.get_line(tr("STUDIO_VOICE_TEST_FORMAT") % _name_time(), ScreenplayActor.DEFAULT_VOICES[&"gender.female"])
	var stream := await line.wait()
	if not is_inside_tree():
		return
	_try.disabled = false
	if stream == null:
		_tell(_describe(line.error), true)
		return
	has_spoken = true
	_player.stream = stream
	_player.play()
	_tell(tr("STUDIO_VOICE_WORKS"))


# "14 giờ 5 phút 9 giây", as it is said.
func _name_time() -> String:
	var now := Time.get_time_dict_from_system()
	return "%d giờ %d phút %d giây" % [now["hour"], now["minute"], now["second"]]


static func _describe(error: String) -> String:
	return TranslationServer.translate(PROBLEMS.get(error, OTHER_PROBLEM))


func _ask_key() -> void:
	var editor := ScreenplayEditor.new()
	editor.heading = tr("STUDIO_VOICE_KEY_HERE")
	editor.closed.connect(take_key)
	add_child(editor)


func _tell(text: String, is_problem: bool = false) -> void:
	_result.text = text
	_result.theme_type_variation = &"ProblemLabel" if is_problem else &"Label"


func _find_service() -> VoiceService:
	return get_node_or_null(^"/root/Voice")
