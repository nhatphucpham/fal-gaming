class_name ActorForm
extends StudioForm
## A character as fields: name, body, clothes, hair, weapon and voice, with
## the figure on the stage above.
## [codeblock]
## var form := ActorForm.new(actor, line, other_names)
## form.done.connect(func(_line: String) -> void: draft.set_actor(form.actor, old_name))
## [/codeblock]

## As the fields have it now.
var actor: ScreenplayActor:
	get: return (fields as ActorFields).actor

var _original: String
var _taken: Array[String]


func _init(edited: ScreenplayActor, original: String, taken_names: Array[String]) -> void:
	_original = original
	_taken = taken_names
	super("STUDIO_CHARACTER", ActorFields.new(edited, original))


func _write() -> String:
	return ScreenplayWriter.write_actor(actor, _original)


func _get_preview(line: String) -> String:
	if _taken.has(actor.name) or ScreenplayWriter.clean_name(actor.name) == "":
		# The parser finds the same fault in the whole script; say it here.
		return "%s\n%s\nChờ: 1" % [line, line]
	return "%s\nCảnh: phông trắng\n%s đứng sẵn ở giữa\n%s nhìn\nChờ: 1.5\n%s %s" % [line, actor.name, actor.name, actor.name, "kêu" if actor.is_beast() else "cúi chào"]
