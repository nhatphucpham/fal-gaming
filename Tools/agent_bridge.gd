extends SceneTree
## Answers one request of Tools/mcp_server.py about screenplays: reads
## {"op", ...} from a JSON file, writes the answer to another and quits. The
## engine itself reads and checks the script, so what an agent is told is
## what the studio will do. See Docs/systems/screenplay_agents.md.
## [codeblock]
## godot --headless --path . --script res://Tools/agent_bridge.gd -- request.json answer.json
## [/codeblock]

const MAX_NAME_LENGTH: int = 60

var _operations: Dictionary[String, Callable] = {
	"guide": _get_guide, "catalog": _get_catalog, "schema": _get_schema, "templates": _list_templates, "template": _read_template, "check": _check,
	"list": _list_scripts, "read": _read_script, "save": _save_script, "film": _get_film,
}


func _initialize() -> void:
	# The autoloads are ready one frame later.
	await process_frame
	PropPackShelf.load_all()
	OwnSounds.load_all()
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 2:
		printerr("Screenplay: agent_bridge needs a request file and an answer file")
		quit(1)
		return
	var request: Variant = JSON.parse_string(FileAccess.get_file_as_string(arguments[0]))
	var answer := {"error": "Unknown request."}
	if request is Dictionary and _operations.has(request.get("op", "")):
		answer = _operations[request["op"]].call(request)
	var file := FileAccess.open(arguments[1], FileAccess.WRITE)
	if file == null:
		printerr("Screenplay: agent_bridge cannot write %s" % arguments[1])
		quit(1)
		return
	file.store_string(JSON.stringify(answer, "", false))
	file.close()
	quit()


func _get_guide(_request: Dictionary) -> Dictionary:
	return {"guide": ScreenplayAgentKit.make_guide()}


func _get_catalog(request: Dictionary) -> Dictionary:
	var tables: Array[String] = []
	var asked: Variant = request.get("tables")
	if asked == null:
		asked = []
	for table: Variant in asked if asked is Array else [asked]:
		if not ScreenplayCatalog.list_tables().has(str(table)):
			return {"error": "No table \"%s\". There are: %s." % [table, ", ".join(ScreenplayCatalog.list_tables())]}
		tables.append(str(table))
	return ScreenplayCatalog.describe(tables)


func _get_schema(_request: Dictionary) -> Dictionary:
	return ScreenplayCatalog.make_schema()


func _list_templates(_request: Dictionary) -> Dictionary:
	return {"templates": ScreenplayTemplates.list().map(func(template: ScreenplayTemplates.Template) -> Dictionary:
		return {"id": template.id, "title": template.title, "use_when": template.about})}


func _read_template(request: Dictionary) -> Dictionary:
	var template := ScreenplayTemplates.find(str(request.get("id", "")))
	if template == null:
		return {"error": "No template \"%s\"." % request.get("id", "")}
	return ScreenplayJsonWriter.write_data(template.text, true)


func _check(request: Dictionary) -> Dictionary:
	var reading := _read_screenplay(request)
	var answer := {"valid": reading.problems.is_empty(), "problems": reading.problems}
	if reading.problems.is_empty():
		answer.merge(_describe_length(reading.screenplay))
	return answer


# Some agents send the screenplay as JSON inside a string.
func _read_screenplay(request: Dictionary) -> ScreenplayJsonReader.Reading:
	var screenplay: Variant = request.get("screenplay")
	return ScreenplayJsonReader.read(screenplay) if screenplay is String else ScreenplayJsonReader.read_data(screenplay)


# How long the film is and when each scene begins, before it has voices.
func _describe_length(play: Screenplay) -> Dictionary:
	var plan := StageTimeline.new(play, func(_cue: ScreenplayCue) -> float: return 0.0)
	var scenes: Array[Dictionary] = []
	for cue: ScreenplayCue in plan.cues:
		if cue.kind == ScreenplayCue.SCENE:
			scenes.append({"starts_at": snappedf(cue.start, 0.1), "name": cue.text})
	return {"estimated_seconds": snappedf(plan.total_seconds, 0.1), "spoken_lines": play.get_spoken_cues().size(), "scenes": scenes}


func _list_scripts(_request: Dictionary) -> Dictionary:
	var scripts: Array[Dictionary] = []
	for file_name: String in ScreenplayShelf.list_files():
		scripts.append({"name": file_name.get_basename(), "title": ScreenplayParser.parse(ScreenplayShelf.read(file_name)).title})
	return {"screenplays": scripts}


func _read_script(request: Dictionary) -> Dictionary:
	var file_name := _get_file_name(request)
	if not ScreenplayShelf.list_files().has(file_name):
		return {"error": "No screenplay \"%s\"." % request.get("name", "")}
	return ScreenplayJsonWriter.write_data(ScreenplayShelf.read(file_name))


# The script itself, for Tools/film_job.py, once it can be performed.
func _get_film(request: Dictionary) -> Dictionary:
	var file_name := _get_file_name(request)
	if not ScreenplayShelf.list_files().has(file_name):
		return {"error": "No screenplay \"%s\"." % request.get("name", "")}
	var text := ScreenplayShelf.read(file_name)
	var screenplay := ScreenplayParser.parse(text)
	if not screenplay.is_valid():
		return {"problems": screenplay.problems}
	var answer := {"text": text}
	answer.merge(_describe_length(screenplay))
	return answer


# Only what the studio can perform is saved, and nothing is replaced unasked.
func _save_script(request: Dictionary) -> Dictionary:
	var file_name := _get_file_name(request)
	if file_name == "":
		return {"error": "\"name\" may hold only letters without marks, digits, _ and -, at most %d." % MAX_NAME_LENGTH}
	var reading := _read_screenplay(request)
	if not reading.problems.is_empty():
		return {"saved": false, "problems": reading.problems}
	if ScreenplayShelf.list_files().has(file_name) and not request.get("overwrite", false):
		return {"error": "There is a screenplay \"%s\" already. Choose another name, or overwrite if the user wants it replaced." % request["name"]}
	if not ScreenplayShelf.save(file_name, reading.text):
		return {"error": "The screenplay could not be written on this computer."}
	var answer := {"saved": true, "name": request["name"], "path": ProjectSettings.globalize_path(ScreenplayShelf.user_dir.path_join(file_name))}
	answer.merge(_describe_length(reading.screenplay))
	return answer


# "" for a name that could leave the folder or trouble a disk.
func _get_file_name(request: Dictionary) -> String:
	var script_name := str(request.get("name", ""))
	var is_safe := RegEx.create_from_string("^[A-Za-z0-9_-]+$").search(script_name) != null and script_name.length() <= MAX_NAME_LENGTH
	return "%s.%s" % [script_name, ScreenplayShelf.EXTENSION] if is_safe else ""
