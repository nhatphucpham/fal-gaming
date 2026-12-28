class_name LibraryItem
extends RefCounted
## One thing of the library that can be put into the film: what it is
## called, how it looks and the line of a script it stands for.

enum Kind {
	## `line` is a "Nhân vật" line.
	ACTOR,
	## `line` is a place's words.
	PLACE,
	## `line` is a step; "%s" in it is whoever does it or is near.
	STEP,
	## `line` is a whole little scene with its characters.
	SCENE,
}

var kind: Kind
var title: String
var line: String
## Null for one shown as a row with an icon.
var still: StillPainter.Order
var icon: StringName
var color: Color
## Already so in the film.
var is_chosen: bool = false


func _init(new_kind: Kind, new_title: String, new_line: String) -> void:
	kind = new_kind
	title = new_title
	line = new_line


static func make_pictured(new_kind: Kind, new_title: String, new_line: String, order: StillPainter.Order) -> LibraryItem:
	var item := LibraryItem.new(new_kind, new_title, new_line)
	item.still = order
	return item


static func make_step(new_title: String, new_line: String, icon_id: StringName, new_color: Color) -> LibraryItem:
	var item := LibraryItem.new(Kind.STEP, new_title, new_line)
	item.icon = icon_id
	item.color = new_color
	return item
