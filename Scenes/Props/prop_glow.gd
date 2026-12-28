class_name PropGlow
extends RefCounted
## The light a prop throws on what is near it. It flickers on the stage's
## clock.


static func paint(canvas: ShapeCanvas, at: Vector2, row: PropCatalog.Row, seconds: float) -> void:
	const WIDE: float = 0.26
	const NEAR: float = 0.34
	var flicker := 1.0 + 0.04 * sin(seconds * 9.0) + 0.03 * sin(seconds * 23.0 + 1.0)
	canvas.fill_glow(at, row.glow_radius * flicker, Color(row.glow, WIDE))
	canvas.fill_glow(at, row.glow_radius * 0.38 * flicker, Color(row.glow.lightened(0.3), NEAR))
