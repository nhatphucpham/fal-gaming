class_name FxGrowth
extends RefCounted
## Paints a growth that has dropped off a head: it falls, bounces twice, rolls
## a little and lies there. It looks as SideMarkPainter shows it on the head.

const GRAVITY: float = 330.0
## How much of its speed is left after each bounce.
const BOUNCE: float = 0.34
const BOUNCES: int = 2
const ROLL: float = 13.0
const ROLL_SEC: float = 1.1
const RINGS: Array[Vector2] = [Vector2(0.78, 0.6), Vector2(0.54, 0.38), Vector2(0.3, 0.19)]


func falling_growth(pen: FxPen, p: FxShot) -> void:
	var size := p.mark.lump_size
	var deepest := maxf(p.ground - size, 0.0)
	var landed := sqrt(2.0 * deepest / GRAVITY)
	var rolled := FxPen.out(FxPen.part(p.time, landed, landed + ROLL_SEC))
	var at := Vector2(-ROLL * rolled, deepest - _get_height(p.time, landed))
	if p.time >= landed:
		pen.oval(Vector2(at.x, deepest + size), Vector2(size * 1.1, size * 0.25), Color(FxPen.INK, 0.25))
	pen.at(at, -rolled * ROLL / size)
	var light := p.mark.growth_colors[0]
	var dark := p.mark.growth_colors[1]
	pen.dot(Vector2.ZERO, size + 0.35, FxPen.INK)
	pen.dot(Vector2.ZERO, size, dark.lerp(light, 0.35))
	pen.dot(Vector2(-0.12, -0.14) * size, size * 0.82, light)
	if p.mark.has_grain:
		for ring: Vector2 in RINGS:
			pen.hoop(Vector2.ZERO, ring * size, 0.3, dark.darkened(0.2))
	pen.home()


# Above where it comes to lie; it starts there at time 0.
func _get_height(time: float, landed: float) -> float:
	if time < landed:
		return GRAVITY / 2.0 * (landed * landed - time * time)
	var since := time - landed
	var speed := GRAVITY * landed
	for _bounce: int in BOUNCES:
		speed *= BOUNCE
		var lasts := 2.0 * speed / GRAVITY
		if since < lasts:
			return speed * since - GRAVITY / 2.0 * since * since
		since -= lasts
	return 0.0
