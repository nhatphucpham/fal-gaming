class_name Main
extends Node
## Root of the app: sets the language and opens the studio, the only screen
## (see Docs/systems/studio.md).

const LOCALE: String = "vi"

## The studio, once ready.
var studio: StudioScreen

@onready var _ui: CanvasLayer = $UI


func _enter_tree() -> void:
	# Vietnamese is the only language for now, whatever the OS uses. Set
	# before the studio's _ready so its texts are translated in it.
	TranslationServer.set_locale(LOCALE)
	# Before the first film, which may use them.
	PropPackShelf.load_all()
	OwnSounds.load_all()


func _ready() -> void:
	studio = StudioScreen.new()
	studio.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.add_child(studio)
