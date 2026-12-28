class_name LibraryCard
extends PressButton
## Something to press, with a still above its name or an icon beside it.
## Its press goes to `action`; what drags it listens to its `gui_input`.

const NAME_HEIGHT: float = 40.0
const ROW_HEIGHT: float = 60.0
const ICON_BOX: float = 44.0
const RING: float = 3.0
const DIMMED: float = 0.3

static var _bare := StyleBoxEmpty.new()
static var _chosen_ring := StudioTheme.make_box(StudioTheme.LAMP, 13)
static var _hover_ring := StudioTheme.make_box(StudioTheme.LINE, 13)

var is_chosen: bool = false:
	set(value):
		is_chosen = value
		queue_redraw()

## For what is no longer there.
var is_dimmed: bool = false:
	set(value):
		is_dimmed = value
		_picture.modulate.a = DIMMED if value else 1.0
		_label.modulate.a = DIMMED if value else 1.0
		queue_redraw()

var _picture: StillPicture
var _label: Label


## `shape`: the still's width by its height.
static func make_pictured(title: String, order: StillPainter.Order, shape: float, action: Callable, ground: Color = StudioTheme.GROUND) -> LibraryCard:
	var card := LibraryCard.new()
	card._set_up(action)
	card.tooltip_text = title
	card._picture = StillPicture.new(order, ground)
	card.add_child(card._picture)
	card._picture.set_anchors_preset(Control.PRESET_TOP_WIDE)
	var label := card._make_name(title)
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	label.offset_top = -NAME_HEIGHT
	card.resized.connect(card._fit.bind(shape))
	return card


static func make_row(title: String, icon_id: StringName, color: Color, action: Callable) -> LibraryCard:
	var card := LibraryCard.new()
	card._set_up(action)
	card.custom_minimum_size.y = ROW_HEIGHT
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override(&"panel", StudioTheme.make_box(color, 10, 7, 7))
	box.position = Vector2(4, (ROW_HEIGHT - ICON_BOX) / 2.0)
	box.size = Vector2(ICON_BOX, ICON_BOX)
	var icon_view := TextureRect.new()
	icon_view.texture = StudioIcons.get_icon(icon_id)
	icon_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon_view)
	card.add_child(box)
	var label := card._make_name(title)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_left = ICON_BOX + 18.0
	return card


func _set_up(action: Callable) -> void:
	focus_mode = Control.FOCUS_NONE
	# So that a drag begun on the card scrolls the panel.
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	theme_type_variation = &"QuietButton"
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		add_theme_stylebox_override(state, _bare)
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	pressed.connect(func() -> void: action.call())


func _make_name(title: String) -> Label:
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override(&"font_size", StudioTheme.SMALL_FONT_SIZE)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	_label = label
	return label


func _fit(shape: float) -> void:
	var tall := roundf(size.x / shape)
	_picture.offset_bottom = tall
	custom_minimum_size.y = tall + NAME_HEIGHT


# A ring around the picture: lit when chosen, faint under the mouse.
func _draw() -> void:
	if is_dimmed or not is_chosen and not is_hovered():
		return
	var around := Rect2(Vector2.ZERO, Vector2(size.x, _picture.size.y if _picture != null else size.y)).grow(RING)
	draw_style_box(_chosen_ring if is_chosen else _hover_ring, around)
