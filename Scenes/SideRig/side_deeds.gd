class_name SideDeeds
extends RefCounted
## Things that come and go with a clip and that both hands work on: a sheet
## that is torn, a strip of cloth wound round the shin, a rope one hangs on.
## They go from hand to hand on the picture, so they fit every view.
## [codeblock]
## SideDeeds.paint(brush, subject, SideProps.Held.ROPE)
## [/codeblock]

const _PAPER := Color("f6ecd2")
const _PAPER_DARK := Color("d9c9a3")
const _WRITING := Color("5b4152")
const _CLOTH := Color("efe6d6")
const _CLOTH_DARK := Color("c3b39c")
const _BLOOD := Color("b03a34")
const _ROPE := Color("b98a52")
const _ROPE_DARK := Color("7d5830")
const _BARK := Color("6b4a38")
const _BARK_DARK := Color("3f2b26")
const _LINE: float = 2.0


static func paint(brush: SideBrush, s: SideSubject, prop: int) -> void:
	match prop:
		SideProps.Held.PAPER:
			_paint_paper(brush, s)
		SideProps.Held.CLOTH:
			_paint_strip(brush, s)
		SideProps.Held.ROPE:
			_paint_rope(brush, s)
		SideProps.Held.ROOT:
			_paint_root(brush, s)


static func _get_hand(s: SideSubject, side: int) -> Vector2:
	return s.at[SideRig.HA + side].lerp(s.at[SideRig.FI + side], 0.5)


# One half hangs from each hand; up to `use` 1 they are still joined at the
# lower edge, so they lean together there. After it they go down in scraps.
static func _paint_paper(brush: SideBrush, s: SideSubject) -> void:
	const HALF: float = 6.6
	const TALL: float = 17.0
	const OVER_HAND: float = 1.4
	var size := s.frame.body.arm_scale
	var use := s.v[SidePose.USE]
	var hands: Array[Vector2] = [_get_hand(s, SideRig.NEAR), _get_hand(s, SideRig.FAR)]
	if hands[0].x > hands[1].x:
		hands.reverse()
	if use > 1.02:
		_paint_scraps(brush, s, hands, use - 1.0, size)
		return
	var apart := hands[1].x - hands[0].x
	var wide := maxf(minf(HALF * size, apart / 2.0) if use < 0.05 else HALF * size, 2.0)
	var tall := TALL * size
	for index: int in 2:
		var inward := 1.0 if index == 0 else -1.0
		var lean := asin(clampf((apart / 2.0 - wide) / tall, -0.5, 0.7)) * (1.0 - smoothstep(0.93, 1.0, use))
		# A half that is free swings out a little.
		lean -= 0.12 * smoothstep(0.93, 1.0, use)
		var across := Vector2(inward, 0.0).rotated(-inward * lean * 0.5)
		var down := Vector2(0.0, 1.0).rotated(-inward * lean)
		var top := hands[index] - across * OVER_HAND * size - down * OVER_HAND * size
		var seam := PackedVector2Array()
		var outer := top + down * tall
		for step: int in 10:
			var share := step / 9.0
			var jag := (1.0 if step % 2 == 0 else -1.0) * (0.35 + 0.5 * float((step * 5) % 3)) * float(share < use) * size
			seam.append(top + across * (wide + OVER_HAND * size + jag * inward * inward) + down * tall * share)
		var half := PackedVector2Array([outer, top])
		half.append_array(seam)
		brush.draw(half, _PAPER, _LINE)
		if brush.is_plain:
			continue
		for column: int in 3:
			var from := top + across * wide * (0.3 + 0.27 * column) + down * tall * 0.16
			brush.trim(PackedVector2Array([from, from + down * tall * (0.66 if column != 1 else 0.44)]), Color(_WRITING, 0.75), 0.5)


static func _paint_scraps(brush: SideBrush, s: SideSubject, hands: Array[Vector2], gone: float, size: float) -> void:
	const COUNT: int = 6
	const FLUTTER: float = 5.0
	var ground := s.frame.ground_y - 0.6
	for index: int in COUNT * 2:
		var hand := hands[index % 2]
		var seed_at := fposmod(index * 0.618, 1.0)
		var fall := maxf(gone * (1.25 + 0.5 * seed_at) - 0.25 * seed_at, 0.0)
		var y := minf(lerpf(hand.y + 6.0 * seed_at, ground, minf(fall * (0.4 + 0.6 * fall), 1.0)), ground)
		var is_down := y >= ground - 0.1
		var x := hand.x + (seed_at - 0.5) * 16.0 * minf(gone * 1.6, 1.0) + sin(gone * 9.0 + index * 1.7) * FLUTTER * float(not is_down) * minf(gone * 3.0, 1.0)
		var turn := gone * 6.0 * (seed_at - 0.4) + index
		var flat := 0.35 if is_down else 0.45 + 0.55 * absf(cos(gone * 8.0 + index))
		var scrap := PackedVector2Array()
		for corner: Vector2 in [Vector2(-2.6, -1.8), Vector2(1.2, -2.4), Vector2(2.8, 0.2), Vector2(1.0, 2.3), Vector2(-2.2, 1.5)]:
			scrap.append(Vector2(x, y) + corner.rotated(turn) * Vector2(1.0, flat) * size)
		brush.draw(scrap, _PAPER if index % 3 != 0 else _PAPER_DARK, _LINE * 0.8)


# What is not wound yet, from hand to hand and down.
static func _paint_strip(brush: SideBrush, s: SideSubject) -> void:
	const HANGS: float = 13.0
	var near := _get_hand(s, SideRig.NEAR)
	var far := _get_hand(s, SideRig.FAR)
	var left := 1.0 - s.v[SidePose.WRAP]
	var way := Vector2(0.6 * s.frame.face, 1.0)
	var line := ShapeCanvas.smooth(PackedVector2Array([near, near.lerp(far, 0.5) + Vector2(0, 1.6 * left), far, far + way * HANGS * 0.5 * left + Vector2(1.2 * left, 0), far + way * HANGS * left]), 6)
	brush.line_around(line, 3.0, _LINE)
	brush.line(line, _CLOTH, 3.0)
	brush.trim(line, _CLOTH_DARK, 0.6)


## The strip on the near shin, over whatever is worn there. It stays on.
static func paint_bandage(brush: SideBrush, s: SideSubject) -> void:
	const TURNS: int = 5
	const FROM: float = 0.24
	const TO: float = 0.66
	const WIDE: float = 4.6
	const STRIP: float = 3.4
	var wound := s.v[SidePose.WRAP]
	if wound <= 0.0 or s.is_plain or _is_covered(s):
		return
	var knee := s.at[SideRig.KN]
	var ankle := s.at[SideRig.AN]
	var along := (ankle - knee).normalized()
	var across := along.orthogonal()
	var size := s.frame.body.leg_scale
	var shown := ceili(wound * TURNS)
	for turn: int in shown:
		var share := lerpf(TO, FROM, float(turn) / (TURNS - 1))
		var middle := knee.lerp(ankle, share)
		var slant := along * (0.9 if turn % 2 == 0 else -0.9) * size
		var half := across * WIDE * size * lerpf(1.08, 0.9, share)
		brush.add(SideBrush.limb(middle - half + slant, middle + half - slant, STRIP * 0.5 * size, STRIP * 0.5 * size), _CLOTH)
	brush.flush(_LINE)
	if shown >= 3:
		# The wound comes through.
		var spot := knee.lerp(ankle, (FROM + TO) / 2.0)
		brush.fill(SideBrush.ellipse(spot, Vector2(2.1, 1.5) * size, along.angle()), Color(_BLOOD, 0.8))
	for turn: int in shown - 1:
		var share := lerpf(TO, FROM, (turn + 0.5) / (TURNS - 1))
		var middle := knee.lerp(ankle, share)
		var half := across * WIDE * 0.9 * size
		brush.trim(PackedVector2Array([middle - half, middle + half]), _CLOTH_DARK, 0.5)


# From above the picture through both hands and on down; at `use` 1 it is cut
# over the far hand: the upper end springs away, the lower one falls along.
static func _paint_rope(brush: SideBrush, s: SideSubject) -> void:
	const ABOVE: float = 190.0
	const BELOW: float = 46.0
	const CUT_OVER: float = 7.0
	const SWAY: float = 0.35
	var use := s.v[SidePose.USE]
	var hands: Array[Vector2] = [_get_hand(s, SideRig.NEAR), _get_hand(s, SideRig.FAR)]
	# To cut, only the far hand is on it.
	var is_cutting := use > 0.0
	var top := hands[SideRig.FAR] if is_cutting or hands[1].y < hands[0].y else hands[0]
	var other := hands[SideRig.NEAR] if top == hands[1] else hands[1]
	var above := Vector2(lerpf(top.x, s.frame.at[SideRig.PELVIS].x + 9.0 * s.frame.face, SWAY), top.y - ABOVE)
	var tail := PackedVector2Array([top])
	if not is_cutting:
		tail.append(other)
	var last := tail[-1]
	var ground := s.frame.ground_y - 1.0
	for step: int in 4:
		var share := (step + 1) / 4.0
		tail.append(Vector2(last.x + sin(share * 4.0 + use * 5.0) * 1.8 * share, minf(last.y + BELOW * share, maxf(ground, last.y + 2.0))))
	if is_cutting:
		# A turn of it round the palm.
		tail.insert(0, top - Vector2(0, CUT_OVER))
	_lay_rope(brush, ShapeCanvas.smooth(tail, 6), 0.0)
	if is_cutting:
		for loop: float in [-1.3, 1.3]:
			var turn := PackedVector2Array([top + Vector2(-3.0, loop - 0.8), top + Vector2(3.0, loop + 0.8)])
			brush.line_around(turn, 1.8, 1.4)
			brush.line(turn, _ROPE, 1.8)
	var cut := top - Vector2(0, CUT_OVER if is_cutting else 0.0)
	if use < 1.0:
		_lay_rope(brush, PackedVector2Array([above, cut]), use)
	if use > 0.08:
		_fray(brush, cut, use)


static func _lay_rope(brush: SideBrush, line: PackedVector2Array, cut: float) -> void:
	const WIDE: float = 2.6
	const TWIST: float = 3.2
	brush.line_around(line, WIDE, _LINE)
	brush.line(line, _ROPE, WIDE)
	if brush.is_plain:
		return
	var gone := 0.0
	for index: int in line.size() - 1:
		var step := line[index + 1] - line[index]
		var length := step.length()
		if length < 0.01:
			continue
		var way := step / length
		var side := way.orthogonal() * WIDE * 0.5
		while gone < length:
			var at := line[index] + way * gone
			brush.trim(PackedVector2Array([at - side - way, at + side + way]), _ROPE_DARK, 0.55)
			gone += TWIST
		gone -= length
	if cut > 0.0:
		# Notched where the blade goes.
		var end := line[-1]
		brush.fill(SideBrush.dot(end + Vector2(WIDE * (0.7 - cut * 0.5), -0.4), WIDE * 0.5 * cut, 8), _ROPE_DARK)


# Broken strands stand off the cut.
static func _fray(brush: SideBrush, at: Vector2, use: float) -> void:
	for index: int in 6:
		var way := Vector2.from_angle(-PI / 2.0 + (index - 2.5) * 0.42) * (1.5 + 3.0 * use * (0.6 + 0.4 * (index % 2)))
		brush.trim(PackedVector2Array([at, at + way]), _ROPE if index % 2 == 0 else _ROPE_DARK, 0.6)


# Along the ground from behind, twice round the near shin and up the calf.
static func _paint_root(brush: SideBrush, s: SideSubject) -> void:
	const FROM_BEHIND: float = 230.0
	const COILS: int = 3
	var knee := s.at[SideRig.KN]
	var ankle := s.at[SideRig.AN]
	var along := (knee - ankle).normalized()
	var across := along.orthogonal()
	var ground := s.frame.ground_y
	var way := -s.frame.face
	var line := PackedVector2Array()
	for step: int in 7:
		var share := step / 6.0
		line.append(Vector2(ankle.x + way * lerpf(FROM_BEHIND, 0.0, 1.0 - pow(1.0 - share, 1.6)), lerpf(ground - 1.5, ankle.y - 1.0, smoothstep(0.6, 1.0, share)) - (1.0 + sin(step * 2.1)) * 2.6 * (1.0 - share)))
	brush.draw(SideBrush.band(line, func(t: float) -> float: return lerpf(5.2, 1.9, t) + 0.5 * sin(t * 31.0), func(t: float) -> float: return lerpf(5.2, 1.9, t) + 0.6 * sin(t * 23.0 + 1.0)).get_outline(), _BARK, _LINE)
	brush.trim(ShapeCanvas.smooth(line, 5), _BARK_DARK, 0.8)
	for step: int in [1, 2, 4, 5]:
		var at := line[step]
		var twig := PackedVector2Array([at, at + Vector2(-way * 6.0, -5.0), at + Vector2(-way * 13.0, -6.5 - step)])
		brush.draw(SideBrush.band(twig, func(t: float) -> float: return lerpf(1.5, 0.2, t), func(t: float) -> float: return lerpf(1.5, 0.2, t)).get_outline(), _BARK, _LINE * 0.8)
	for coil: int in COILS:
		var middle := ankle + along * (3.0 + coil * 5.2)
		var half := across * lerpf(5.6, 6.6, coil / 2.0)
		brush.draw(SideBrush.limb(middle - half - along * 1.6, middle + half + along * 1.6, 1.9, 1.7), _BARK, _LINE)
		brush.trim(PackedVector2Array([middle - half * 0.7 - along * 1.4, middle + half * 0.6 + along * 0.8]), _BARK_DARK, 0.6)


# A long gown is pulled up over the shin to bandage it, and falls over it
# again when its wearer stands.
static func _is_covered(s: SideSubject) -> bool:
	const LONG: float = 0.6
	const UPRIGHT: float = 34.0
	var hem: float = AboveDress.CUTS.get(s.look.outfit, {}).get("hem", 0.0)
	if s.look.costume != null:
		hem = s.look.costume.get_above_hem(hem)
	return hem > LONG and s.v[SidePose.HY] > UPRIGHT
