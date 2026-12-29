class_name StageCaptions
extends Control
## The words on the stage: subtitles with the speaker's name, shown a piece
## at a time as they are spoken, and title cards in the middle. Sizes
## follow the frame, so a film at any resolution reads the same.

const MAX_CHARS: int = 46
## A sentence or a clause shorter than this stays with the next one.
const MIN_SENTENCE: int = 14
const MIN_CLAUSE: int = 24
## A card stands above the faces, from here down.
const CARD_TOP: float = 0.1
const TEXT_SIZE: float = 0.033
const NAME_SIZE: float = 0.026
## From one line of words to the next, in type sizes.
const LINE: float = 1.4
## How far the name reaches into the empty top of the words' first line.
const NAME_DROP: float = 0.12
const CARD_SIZE: float = 0.085
const MARGIN: float = 0.07
const OUTLINE: float = 0.28
const CARD_FADE_SEC: float = 0.45
## Where the subtitles are centred, by the frame's shape.
const TALL_Y: float = 0.81
const WIDE_Y: float = 0.875

var _text := Label.new()
var _name := Label.new()
var _card := Label.new()
var _pieces: PackedStringArray = []
var _line_time: float = 0.0
var _line_seconds: float = 0.0
var _card_time: float = 0.0
var _card_seconds: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for label: Label in [_text, _name, _card]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		label.add_theme_color_override(&"font_color", Color("fffaf0"))
		label.add_theme_color_override(&"font_outline_color", Color("14101a"))
		label.visible = false
		add_child(label)
	# The first line stays right under the name, however many there are.
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_name.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_card.add_theme_color_override(&"font_color", Palette.GOLD)
	resized.connect(_lay_out)


## Shows `text` over `seconds`; `speaker` empty for the narrator.
func show_line(text: String, speaker: String, name_color: Color, seconds: float) -> void:
	_pieces = split_pieces(text)
	_line_time = 0.0
	_line_seconds = seconds
	_name.text = speaker
	_name.add_theme_color_override(&"font_color", name_color)
	_name.visible = speaker != ""
	_text.visible = not _pieces.is_empty()
	_update_line()


func hide_line() -> void:
	_line_seconds = 0.0
	_text.visible = false
	_name.visible = false


func show_card(text: String, seconds: float) -> void:
	_card.text = text
	_card_time = 0.0
	_card_seconds = seconds
	_card.modulate.a = 0.0
	_card.visible = true


func clear() -> void:
	hide_line()
	_card_seconds = 0.0
	_card.visible = false


func advance(delta: float) -> void:
	if _line_seconds > 0.0:
		_line_time += delta
		if _line_time >= _line_seconds:
			hide_line()
		else:
			_update_line()
	if _card_seconds > 0.0:
		_card_time += delta
		_card.modulate.a = clampf(minf(_card_time, _card_seconds - _card_time) / CARD_FADE_SEC, 0.0, 1.0)
		if _card_time >= _card_seconds:
			_card_seconds = 0.0
			_card.visible = false


## `text` cut into pieces of at most MAX_CHARS: after a sentence or a comma,
## and a longer clause into parts of about the same length, so no word is
## left alone.
static func split_pieces(text: String) -> PackedStringArray:
	var pieces: PackedStringArray = []
	var piece := ""
	for word: String in text.split(" ", false):
		piece = word if piece == "" else piece + " " + word
		var ends_sentence := word.right(1) in [".", "!", "?", "…"]
		if (ends_sentence and piece.length() >= MIN_SENTENCE) or (word.right(1) in [",", ";", ":"] and piece.length() >= MIN_CLAUSE):
			pieces.append_array(_split_evenly(piece))
			piece = ""
	if piece != "":
		pieces.append_array(_split_evenly(piece))
	return pieces


static func _split_evenly(clause: String) -> PackedStringArray:
	var parts := ceili(float(clause.length()) / MAX_CHARS)
	var pieces: PackedStringArray = []
	var piece := ""
	var left := clause.length()
	for word: String in clause.split(" ", false):
		var joined := word if piece == "" else piece + " " + word
		# The word goes where the piece ends nearer to an even share.
		var share := float(left) / maxi(parts - pieces.size(), 1)
		if piece != "" and pieces.size() < parts - 1 and joined.length() - share > share - piece.length():
			pieces.append(piece)
			left -= piece.length() + 1
			piece = word
		else:
			piece = joined
	pieces.append(piece)
	return pieces


func _update_line() -> void:
	# Each piece stays as long as its share of the letters.
	var total := 0
	for piece: String in _pieces:
		total += piece.length()
	var spoken := _line_time / _line_seconds * total
	var shown := _pieces[-1]
	for piece: String in _pieces:
		if spoken < piece.length():
			shown = piece
			break
		spoken -= piece.length()
	if _text.text != shown:
		_text.text = shown


func _lay_out() -> void:
	# The shorter side sets the type size, so it reads alike in every shape.
	var unit := minf(size.x * 1.6, size.y)
	for entry: Array in [[_text, TEXT_SIZE], [_name, NAME_SIZE], [_card, CARD_SIZE]]:
		var label: Label = entry[0]
		var font_size := roundi(unit * entry[1])
		label.add_theme_font_size_override(&"font_size", font_size)
		label.add_theme_constant_override(&"outline_size", roundi(font_size * OUTLINE))
	var is_tall := size.y > size.x
	var center := size.y * (TALL_Y if is_tall else WIDE_Y)
	# A narrow frame mostly has two lines, a wide one a single line.
	var line := unit * TEXT_SIZE * LINE
	var top := center - line * (1.0 if is_tall else 0.5)
	var name_height := unit * NAME_SIZE * LINE
	var left := size.x * MARGIN
	var wide := size.x - left * 2.0
	_text.position = Vector2(left, top)
	_give_size(_text, Vector2(wide, line * 2.0))
	_name.position = Vector2(left, top + unit * TEXT_SIZE * NAME_DROP - name_height)
	_give_size(_name, Vector2(wide, name_height))
	_card.position = Vector2(left, size.y * CARD_TOP)
	_give_size(_card, Vector2(wide, size.y * 0.26))


# A label that was narrow is still as tall as its words were then, and
# shrinks only once it has wrapped them anew.
static func _give_size(label: Label, wanted: Vector2) -> void:
	label.size = wanted
	if label.size != wanted:
		label.set_size.call_deferred(wanted)
