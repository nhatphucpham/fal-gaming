class_name ChoiceSheet
extends StudioSheet
## Pick one word: buttons in groups, the present choice marked. A colour's
## button wears it.
## [codeblock]
## var sheet := ChoiceSheet.new("STUDIO_MOOD", [ChoiceSheet.Group.new("", {"vui": &"mood.happy"})], &"mood.happy")
## sheet.chosen.connect(func(value: Variant) -> void: ...)
## [/codeblock]

signal chosen(value: Variant)


class Group:
	extends RefCounted
	## A translation key, or "" for none.
	var title: String
	## What each choice is called and stands for.
	var choices: Dictionary[String, Variant] = {}

	func _init(new_title: String, new_choices: Dictionary) -> void:
		title = new_title
		choices.assign(new_choices)


func _init(title: String, groups: Array[Group], selected: Variant) -> void:
	super(title)
	for group: Group in groups:
		if group.choices.is_empty():
			continue
		if group.title != "":
			body.add_child(StudioKit.make_label(group.title))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override(&"h_separation", StudioKit.GAP)
		flow.add_theme_constant_override(&"v_separation", StudioKit.GAP)
		body.add_child(flow)
		for phrase: String in group.choices:
			flow.add_child(_make_choice(phrase, group.choices[phrase], selected))


func _make_choice(phrase: String, value: Variant, selected: Variant) -> PressButton:
	var button := StudioKit.make_chip(phrase, typeof(value) == typeof(selected) and value == selected, _choose.bind(value))
	if value is Color and (value as Color).a > 0.0:
		var box := StudioTheme.make_box(value, 38, 24)
		if button.theme_type_variation == &"ChosenChip":
			box.set_border_width_all(4)
			box.border_color = StudioTheme.TEXT
		var ink := StudioTheme.ON_LAMP if (value as Color).get_luminance() > 0.45 else StudioTheme.PANEL
		for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
			button.add_theme_stylebox_override(state, box)
		for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color"]:
			button.add_theme_color_override(state, ink)
	return button


func _choose(value: Variant) -> void:
	chosen.emit(value)
	close()
