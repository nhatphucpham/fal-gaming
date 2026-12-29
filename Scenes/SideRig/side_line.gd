class_name SideLine
extends RefCounted
## How thick the lines of figures, animals and props are. Painters give the
## widths of the first drawings; what is drawn is far finer: an outline a
## quarter of that, but never so fine that it is lost on the screen when the
## figure stands far away. Whoever starts a drawing says how large it will be
## seen, the brushes do the rest.
## [codeblock]
## SideLine.set_pixel(1.0 / pixels_per_unit)
## canvas.stroke_behind(points, INK, SideLine.outline(3.0))
## [/codeblock]

## Of the width painters give, how much of an outline is drawn.
const WEIGHT: float = 0.25
## The finest outline in pixels of the picture painted, which a film shows at
## half its size.
const LEAST_PX: float = 1.5
## An outline of the first drawings, as wide as it shows outside the fill.
const FULL: float = 1.5
## Up to here a line is a drawing of its own (a lid, a mouth, a fold) and
## thins less than an outline, or faces would fade.
const FINE_INK: float = 1.6
const FINE_COLOR: float = 0.9

static var share: float = WEIGHT


## `pixel`: how many units one pixel covers.
static func set_pixel(pixel: float) -> void:
	share = clampf(LEAST_PX * pixel / FULL, WEIGHT, 1.0)


static func outline(width: float) -> float:
	return width * share


## Of an ink line inside a shape: no bolder than the outline round it, of
## which only half shows.
static func seam(width: float) -> float:
	return width * minf(1.0, share * 1.5)


## Of an ink line under a coloured one `core` wide, `edge` wider in all.
static func around(core: float, edge: float) -> float:
	return core + edge * share


## Of a line drawn as such. Thick ink has a coloured line on top: only the
## ink that shows beside it is thinned.
static func line(color: Color, width: float) -> float:
	var is_ink := Color(color, 1.0) == SidePalette.INK
	if width <= (FINE_INK if is_ink else FINE_COLOR):
		return width * sqrt(share)
	return width - FULL * (1.0 - share) if is_ink else width
