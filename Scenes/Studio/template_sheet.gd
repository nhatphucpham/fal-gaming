class_name TemplateSheet
extends StudioSheet
## Pick a finished little film to start a new script from.
## [codeblock]
## var sheet := TemplateSheet.new()
## sheet.chosen.connect(add_script)
## add_child(sheet)
## [/codeblock]

signal chosen(text: String)


func _init() -> void:
	super("STUDIO_TEMPLATES")
	body.add_child(StudioKit.make_label("STUDIO_TEMPLATES_ABOUT"))
	for template: ScreenplayTemplates.Template in ScreenplayTemplates.list():
		var card := StudioKit.make_step_button("%s\n%s" % [template.title, template.about.left(1).to_upper() + template.about.substr(1)], StudioTheme.LAMP, _choose.bind(template.text))
		card.name = template.id
		body.add_child(card)


func _choose(text: String) -> void:
	chosen.emit(text)
	close()
