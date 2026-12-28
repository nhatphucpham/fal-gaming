class_name ScreenplayAgentKit
extends RefCounted
## The files an AI agent needs to write screenplays without the engine at
## hand: a guide with every word, the catalog, the JSON Schema and the
## templates as JSON. Made anew from the engine each time.
## [codeblock]
## var files := ScreenplayAgentKit.make_files()   # {"agent_guide.md": "..."}
## var zip := ScreenplayAgentKit.make_zip()
## [/codeblock]

const GUIDE_PATH: String = "res://Data/Screenplay/agent_guide.md"
const GUIDE_FILE: String = "agent_guide.md"
const CATALOG_FILE: String = "catalog.json"
const SCHEMA_FILE: String = "screenplay.schema.json"
const TEMPLATE_DIR: String = "templates"
const ZIP_NAME: String = "falemag_agent_kit.zip"
## The shortest template: enough to show the form.
const EXAMPLE_ID: String = "short_dialogue"
const TEMP_PATH: String = "user://agent_kit.zip"


## Text by file name.
static func make_files() -> Dictionary[String, String]:
	var files: Dictionary[String, String] = {
		GUIDE_FILE: make_guide(), CATALOG_FILE: JSON.stringify(ScreenplayCatalog.describe(), "\t", false) + "\n",
		SCHEMA_FILE: JSON.stringify(ScreenplayCatalog.make_schema(), "\t", false) + "\n",
	}
	for template: ScreenplayTemplates.Template in ScreenplayTemplates.list():
		files["%s/%s.json" % [TEMPLATE_DIR, template.id]] = ScreenplayJsonWriter.write(template.text, true)
	return files


## The guide alone is enough for an agent that takes one text.
static func make_guide() -> String:
	var example := ScreenplayTemplates.find(EXAMPLE_ID)
	return FileAccess.get_file_as_string(GUIDE_PATH).format({
		"example": ScreenplayJsonWriter.write(example.text, true).strip_edges() if example != null else "", "words": _list_words(), "animal_actions": ", ".join(ScreenplayBeasts.COMMON.map(func(id: StringName) -> String: return "`%s`" % id)),
	}, "{{_}}")


## All files as one .zip; empty when the device refuses.
static func make_zip() -> PackedByteArray:
	var packer := ZIPPacker.new()
	var error := packer.open(TEMP_PATH)
	var files := make_files()
	for file_name: String in files:
		if error == OK:
			error = packer.start_file(file_name)
		if error == OK:
			error = packer.write_file(files[file_name].to_utf8_buffer())
		if error == OK:
			error = packer.close_file()
	packer.close()
	if error != OK:
		push_warning("Screenplay: cannot pack the agent kit: %s" % error_string(error))
		return PackedByteArray()
	var bytes := FileAccess.get_file_as_bytes(TEMP_PATH)
	DirAccess.remove_absolute(TEMP_PATH)
	return bytes


static func _list_words() -> String:
	var parts: PackedStringArray = []
	var catalog := ScreenplayCatalog.describe()
	for table: String in catalog:
		parts.append("### %s\n\nGoes in: %s\n\n%s" % [table, catalog[table]["use"], "\n".join(catalog[table]["words"].map(_name_word))])
	return "\n\n".join(parts)


# "- `act.attack`: chém, đánh"; voices and colours go by their word alone.
static func _name_word(word: Dictionary) -> String:
	if word.has("gender"):
		return "- %s (%s)" % [word["word"], "female" if word["gender"] == "gender.female" else "male"]
	var words := ", ".join([word["word"]] + word["also"])
	if word.has("needs_target"):
		words += "; needs a `target`"
	if word.has("can_do"):
		var own: Array = word["can_do"].filter(func(id: StringName) -> bool: return not ScreenplayBeasts.COMMON.has(id))
		words += "; also does %s" % ", ".join(own.map(func(id: StringName) -> String: return "`%s`" % id))
	var has_id: bool = word["id"] != "" and not (word["id"] as String).begins_with("#")
	return "- `%s`: %s" % [word["id"], words] if has_id else "- " + words
