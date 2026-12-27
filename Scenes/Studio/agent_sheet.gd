class_name AgentSheet
extends StudioSheet
## Hands the studio's work to AI agents and other programs: this script as
## JSON, and the files that teach an agent to write one.
## [codeblock]
## add_child(AgentSheet.new(source, "phim_cua_toi"))
## [/codeblock]

var _source: String
var _script_name: String
var _notice := StudioKit.make_label("")


## `script_name` names the file, without its ending.
func _init(source: String, script_name: String = "kich_ban") -> void:
	super("STUDIO_AGENT")
	_source = source
	_script_name = script_name
	body.add_child(StudioKit.make_label("STUDIO_AGENT_SCRIPT", &"Label"))
	body.add_child(StudioKit.make_row([
		StudioKit.make_icon_text_button(&"copy", "STUDIO_AGENT_SHOW", _show.bind(func() -> String: return ScreenplayJsonWriter.write(_source))), StudioKit.make_icon_text_button(&"import", "STUDIO_AGENT_SAVE_JSON", _save_script),
	]))
	body.add_child(StudioKit.make_label("STUDIO_AGENT_KIT", &"Label"))
	body.add_child(StudioKit.make_label("STUDIO_AGENT_KIT_ABOUT"))
	body.add_child(StudioKit.make_row([
		StudioKit.make_icon_text_button(&"copy", "STUDIO_AGENT_GUIDE", _show.bind(ScreenplayAgentKit.make_guide)), StudioKit.make_icon_text_button(&"import", "STUDIO_AGENT_SAVE_KIT", _save_kit),
	]))
	body.add_child(StudioKit.make_label("STUDIO_AGENT_MCP"))
	foot.add_child(_notice)


# A page to read and copy from; changes there go nowhere.
func _show(make_text: Callable) -> void:
	var page := ScreenplayEditor.new()
	page.text = make_text.call()
	add_child(page)


func _save_script() -> void:
	TextFiles.save(self, _script_name + ".json", ScreenplayJsonWriter.write(_source).to_utf8_buffer(), _tell)


func _save_kit() -> void:
	var bytes := ScreenplayAgentKit.make_zip()
	if bytes.is_empty():
		_tell(false)
		return
	TextFiles.save(self, ScreenplayAgentKit.ZIP_NAME, bytes, _tell)


func _tell(is_saved: bool) -> void:
	_notice.text = "STUDIO_SAVED" if is_saved else "STUDIO_NOT_SAVED"
