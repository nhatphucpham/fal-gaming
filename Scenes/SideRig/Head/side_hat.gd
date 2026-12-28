class_name SideHat
extends RefCounted
## The hats that go on any head, since all heads share their landmarks. A
## head hides its knots and ribbons under them (`SideHead._hides_top`); hats
## cut for one head only are that head's: an old man's turban is.
## [codeblock]
## SideHat.paint(head)
## [/codeblock]

const _STRAW := Color("e2bf78")
const _IRON := Color("8f9bb0")
const _LACQUER := Color("5d3340")
const _FEATHER := Color("c9793a")
const _FEATHER_TIP := Color("f3e3bd")
const _RUBY := Color("d8452f")
## Its wearer's hair and ears are out of sight.
const _HIDING: Array[SideLook.Hat] = [SideLook.Hat.KERCHIEF, SideLook.Hat.HOOD, SideLook.Hat.IRON]
const _PAINTERS: Dictionary[SideLook.Hat, StringName] = {
	SideLook.Hat.CAP: &"_paint_cloth", SideLook.Hat.TURBAN: &"_paint_cloth", SideLook.Hat.RICH_CAP: &"_paint_rich_cap", SideLook.Hat.KERCHIEF: &"_paint_kerchief",
	SideLook.Hat.CONE: &"_paint_cone", SideLook.Hat.CROWN: &"_paint_crown", SideLook.Hat.FEATHER: &"_paint_helm", SideLook.Hat.HELM: &"_paint_helm",
	SideLook.Hat.HOOD: &"_paint_hood", SideLook.Hat.IRON: &"_paint_iron", SideLook.Hat.WIZARD: &"_paint_wizard",
}

static var _painter := SideHat.new()


static func hides_hair(hat: SideLook.Hat) -> bool:
	return _HIDING.has(hat)


## It leaves the top of the head to be seen, knots and all.
static func is_bare_topped(hat: SideLook.Hat) -> bool:
	var turned := SideTurnedHat.find(hat)
	return hat == SideLook.Hat.NONE or hat == SideLook.Hat.CROWN or (turned != null and turned.is_bare_topped)


## What stands behind the head: plumes and feathers.
static func paint_under(head: SideHead) -> void:
	head.paint_turned_hat(false)
	if head.view == SideHead.View.BACK:
		return
	_paint_plumes(head)


static func paint(head: SideHead) -> void:
	var hat := head.get_hat()
	if hat == SideLook.Hat.NONE:
		return
	head.paint_turned_hat(true)
	if _PAINTERS.has(hat):
		_painter.call(_PAINTERS[hat], head)
	if head.view == SideHead.View.BACK:
		_paint_plumes(head)


static func _is_turned(head: SideHead) -> bool:
	return head.view == SideHead.View.FRONT or head.view == SideHead.View.BACK


# From the side, bent for the half-turned head, or drawn for this view.
static func _pick(head: SideHead, table: Dictionary[SideHead.View, String]) -> String:
	return table.get(SideHead.View.SIDE if head.view == SideHead.View.QUARTER else head.view, "")


static func _paint_plumes(head: SideHead) -> void:
	var is_turned := _is_turned(head)
	if head.get_hat() == SideLook.Hat.HELM:
		head.put_piece(SideOutline.read_shape(SideHatLines.PLUME_FRONT if is_turned else SideHatLines.PLUME_SIDE), _RUBY)
	elif head.get_hat() == SideLook.Hat.FEATHER:
		for path: String in SideHatLines.FEATHERS_FRONT if is_turned else SideHatLines.FEATHERS_SIDE:
			_paint_feather(head, SideOutline.read_shape(path))


static func _paint_feather(head: SideHead, shaft: PackedVector2Array) -> void:
	const TIP: float = 0.72
	const BARS: int = 5
	var half := func(t: float) -> float: return 0.7 + 1.5 * sin(PI * minf(1.0, t * 0.9 + 0.05))
	head.put_piece(SideBrush.band(shaft, half, half).get_outline(), _FEATHER)
	var last := shaft.size() - 1
	head.put_line(shaft.slice(int(last * TIP)), _FEATHER_TIP, 2.2)
	for bar: int in BARS:
		var index := int(last * (0.16 + 0.12 * bar))
		head.put_line(SideBrush.across(shaft[index], shaft[index], shaft[index + 1], 1.5), _LACQUER, 0.8)


func _paint_cloth(head: SideHead) -> void:
	var paths: Array = SideHatLines.CLOTH[head.get_hat()]
	var from := 4 if _is_turned(head) else 0
	var color := head.get_color(SidePalette.HAT)
	head.put_shaded(paths[from], color, paths[from + 3])
	head.put_light(paths[from + 1], SideStoutTones.deepen(color, 0.32), 1.0)
	head.put_light(paths[from + 2], head.get_color(SidePalette.HAT_LIGHT), 1.2)
	if head.get_hat() != SideLook.Hat.CAP or head.view == SideHead.View.SIDE:
		return
	if head.view == SideHead.View.BACK:
		head.put_piece(SideBrush.ellipse(Vector2(0.0, -16.2), Vector2(2.5, 1.7)), head.get_color(SidePalette.RIBBON))
		return
	var jade := SideOutline.read_shape("M0-22.2L1.8-19.6L0-17L-1.8-19.6Z")
	head.put_piece(SideBrush.shifted(jade, Vector2(6.0 if head.view == SideHead.View.QUARTER else 0.0, 0.0)), head.get_color(SidePalette.JADE))


func _paint_rich_cap(head: SideHead) -> void:
	SideStoutHat.paint_cap(head)


func _paint_kerchief(head: SideHead) -> void:
	SideElderHat.paint_kerchief(head)


# A wide brim is as wide from anywhere, so it does not bend with the head.
func _paint_cone(head: SideHead) -> void:
	var is_turned := _is_turned(head)
	var paths := SideHatLines.CONE_FRONT if is_turned else SideHatLines.CONE_SIDE
	if head.view != SideHead.View.BACK:
		head.put_light(SideHatLines.STRAP_FRONT if is_turned else SideHatLines.STRAP_SIDE, _LACQUER, 0.9)
	var outline := SideOutline.read_shape(paths[0])
	head.put_piece(outline, _STRAW)
	for index: int in [1, 2]:
		for line: PackedVector2Array in SideOutline.read(paths[index]):
			head.put_line(line, SideStoutTones.deepen(_STRAW, 0.24), 0.8 if index == 1 else 0.6)


func _paint_helm(head: SideHead) -> void:
	const JEWEL := Vector2(1.5, 1.9)
	var gold := head.get_color(SidePalette.GOLD)
	head.put_shaded(_pick(head, SideHatLines.DOME), _IRON, _pick(head, SideHatLines.DOME_SHADES))
	head.put_light(_pick(head, SideHatLines.DOME_LIGHTS), _IRON.lerp(Color.WHITE, 0.6), 1.3)
	head.put_piece(head.turn_path(_pick(head, SideHatLines.BORDERS))[0], gold)
	var is_turned := _is_turned(head)
	head.put_piece(SideBrush.ellipse(Vector2(0.0 if is_turned else -2.0, -29.4), Vector2(2.6, 1.6)), gold)
	if head.view != SideHead.View.BACK:
		head.put_piece(SideBrush.ellipse({SideHead.View.SIDE: Vector2(9.0, -17.2), SideHead.View.QUARTER: Vector2(6.4, -17.8)}.get(head.view, Vector2(0.0, -18.4)), JEWEL), _RUBY)


func _paint_iron(head: SideHead) -> void:
	var dark := SideStoutTones.deepen(_IRON, 0.3)
	if head.view == SideHead.View.FRONT:
		for part: PackedVector2Array in SideOutline.read(SideHatLines.CHEEK_GUARDS_FRONT):
			head.put_piece(part, dark)
	else:
		head.put_piece(head.turn_path(_pick(head, SideHatLines.NAPE_GUARDS))[0], dark)
		head.put_light(_pick(head, SideHatLines.GUARD_ROWS), _IRON.lerp(Color.WHITE, 0.25), 0.8)
	_paint_helm(head)


func _paint_hood(head: SideHead) -> void:
	var color := head.get_color(SidePalette.COAT_DARK)
	head.put_piece(head.turn_path(_pick(head, SideHatLines.HOOD))[0], color)
	head.put_light(_pick(head, SideHatLines.HOOD_FOLDS), color.lerp(head.get_color(SidePalette.COAT_LIGHT), 0.4), 0.9)


func _paint_wizard(head: SideHead) -> void:
	var is_turned := _is_turned(head)
	var color := head.get_color(SidePalette.HAT)
	head.put_piece(SideOutline.read_shape(SideHatLines.BRIM_FRONT if is_turned else SideHatLines.BRIM_SIDE), color)
	head.put_piece(SideOutline.read_shape(SideHatLines.POINT_FRONT if is_turned else SideHatLines.POINT_SIDE), color)
	head.put_piece(SideOutline.read_shape(SideHatLines.HATBAND_FRONT if is_turned else SideHatLines.HATBAND_SIDE), head.get_color(SidePalette.GOLD))
	for fold: PackedVector2Array in SideOutline.read("M-3-34Q-6-28-6.6-22M4-34Q5.6-29 6.4-22.6" if is_turned else "M-2-35Q-6-31-7-23.4M2-31Q4.6-27 5.8-22.6"):
		head.put_line(fold, head.get_color(SidePalette.HAT_LIGHT), 1.0)


func _paint_crown(head: SideHead) -> void:
	const JEWELS: Dictionary[SideHead.View, Array] = {
		SideHead.View.SIDE: [Vector2(7.6, -19.4), Vector2(-2.0, -18.2)], SideHead.View.QUARTER: [Vector2(6.0, -19.8), Vector2(-2.0, -18.6)], SideHead.View.FRONT: [Vector2(0.0, -21.6), Vector2(-7.4, -19.4), Vector2(7.4, -19.4)],
	}
	const TIPS: Dictionary[SideHead.View, Array] = {
		SideHead.View.FRONT: [Vector2(-12.4, -26.4), Vector2(-4.6, -28.6), Vector2(0.0, -32.0), Vector2(4.6, -28.6), Vector2(12.4, -26.4)],
		SideHead.View.BACK: [Vector2(-12.4, -25.0), Vector2(-4.2, -27.4), Vector2(4.2, -27.4), Vector2(12.4, -25.0)],
	}
	const SIDE_TIPS: Array = [Vector2(12.4, -27.0), Vector2(3.8, -30.0), Vector2(-6.6, -29.4), Vector2(-14.6, -25.6)]
	var path: String = {SideHead.View.FRONT: SideHatLines.CROWN_FRONT, SideHead.View.BACK: SideHatLines.CROWN_BACK}.get(head.view, SideHatLines.CROWN_SIDE)
	head.put_shaded(path, SideTrims.GOLD, "M-17-34L-8-34L-9-12L-17-12Z")
	for at: Vector2 in TIPS.get(head.view, SIDE_TIPS):
		head.put_piece(SideBrush.dot(at, 1.2), SideTrims.WHITE)
	for at: Vector2 in JEWELS.get(head.view, []):
		head.put_piece(SideBrush.dot(at, 1.3), _RUBY)
