class_name SideCouchPainter
extends RefCounted
## The near hand on a level spear that runs back under the forearm: its back
## is towards us, the thumb lies along the top of the shaft towards the
## point, and the four fingers go down over it and curl out of sight.

## With forearm and shaft further apart than this (a cosine) it is a fist
## like on a sword.
const STRAIGHTEST: float = 0.3
## Along the shaft, and how far down each finger reaches.
const _FINGERS: Array[Vector2] = [Vector2(3.1, 2.5), Vector2(1.45, 2.75), Vector2(-0.15, 2.6), Vector2(-1.65, 2.15)]


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var way := (s.at[SideRig.TIP] - s.at[SideRig.BUTT]).normalized()
	var down := way.orthogonal() * (-1.0 if way.x >= 0.0 else 1.0)
	var place := Transform2D(way, down, s.at[SideRig.HA])
	var skin := s.colors[SidePalette.SKIN]
	brush.add(SideBrush.limb(place * Vector2(-0.6, -1.5), place * Vector2(2.6, -2.2), 1.45, 1.15), skin)
	brush.add(SideBrush.limb(place * Vector2(2.6, -2.2), place * Vector2(5.3, -1.9), 1.15, 0.95), skin)
	brush.add(SideBrush.limb(s.at[SideRig.WR], place * Vector2(-0.9, -0.5), 2.0, 2.5), skin)
	brush.add(SideBrush.blob(place * PackedVector2Array([Vector2(-2.9, -1.5), Vector2(-0.6, -2.3), Vector2(2.2, -1.7), Vector2(4.0, -0.5), Vector2(4.1, 0.9), Vector2(1.4, 1.3), Vector2(-2.2, 1.2)])), skin)
	var tips := PackedVector2Array()
	for finger: Vector2 in _FINGERS:
		tips.append(Vector2(finger.x - 0.35, finger.y))
		brush.add(SideBrush.limb(place * Vector2(finger.x, 0.5), place * tips[-1], 1.12, 1.0), skin)
	brush.flush()
	for index: int in 3:
		var from := Vector2((_FINGERS[index].x + _FINGERS[index + 1].x) / 2.0, 0.5)
		var to := (tips[index] + tips[index + 1]) / 2.0
		brush.trim(place * PackedVector2Array([from.lerp(to, 0.35), from.lerp(to, 1.5)]), SideBrush.INK, 0.42)
	brush.trim(SideBrush.curve(place * PackedVector2Array([Vector2(0.6, -1.0), Vector2(2.2, -1.25), Vector2(3.7, -1.15)])), SideBrush.INK, 0.38)
