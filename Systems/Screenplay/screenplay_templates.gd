class_name ScreenplayTemplates
extends RefCounted
## Finished little films to start a new one from (Screenplays/Templates).
## Each begins with "# Template: <name>" and "# Use when: <what for>"; the
## remarks inside say what to change. A new template is a new file there.
## [codeblock]
## for template: ScreenplayTemplates.Template in ScreenplayTemplates.list():
##     print(template.title)
## [/codeblock]

const DIR: String = "res://Screenplays/Templates"
const TITLE_MARK: String = "# Template:"
const ABOUT_MARK: String = "# Use when:"


class Template:
	extends RefCounted
	## The file's name without its ending; never changes once shipped.
	var id: String = ""
	var title: String = ""
	var about: String = ""
	## The script itself, without the two lines above.
	var text: String = ""


## Every template, by file name.
static func list() -> Array[Template]:
	var templates: Array[Template] = []
	for file_name: String in DirAccess.get_files_at(DIR):
		if file_name.get_extension() == ScreenplayShelf.EXTENSION:
			templates.append(_read(file_name))
	return templates


## The template with that id, or null.
static func find(id: String) -> Template:
	for template: Template in list():
		if template.id == id:
			return template
	return null


static func _read(file_name: String) -> Template:
	var template := Template.new()
	template.id = file_name.get_basename()
	template.title = template.id
	var kept: PackedStringArray = []
	for line: String in FileAccess.get_file_as_string(DIR.path_join(file_name)).split("\n"):
		if line.begins_with(TITLE_MARK):
			template.title = line.trim_prefix(TITLE_MARK).strip_edges()
		elif line.begins_with(ABOUT_MARK):
			template.about = line.trim_prefix(ABOUT_MARK).strip_edges()
		else:
			kept.append(line)
	template.text = "\n".join(kept).strip_edges() + "\n"
	return template
