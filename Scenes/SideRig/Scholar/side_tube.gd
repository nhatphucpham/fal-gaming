class_name SideTube
extends RefCounted
## Limbs drawn as one bent hose: through elbow or knee the outline curves
## instead of breaking, as cloth does. Widths are half widths at the start,
## the joint and the end. `firm` 1 keeps the curve close to the joint, as a
## tight sleeve shows the bones: a soft one makes the arm look limp.
## `swell` rounds the muscles below shoulder and elbow, or hip and knee.
## [codeblock]
## brush.draw(SideTube.make(shoulder, elbow, wrist, Vector3(3.7, 3.9, 2.9)), coat)
## [/codeblock]

const _CURVE: int = 14
const _CAP: int = 12


static func make(from: Vector2, joint: Vector2, to: Vector2, widths: Vector3, firm: float = 0.0, swell := Vector2.ZERO) -> PackedVector2Array:
	var bend := absf((joint - from).angle_to(to - joint))
	var cut := 0.5 - 0.16 * minf(1.0, bend / 1.6)
	cut *= 1.0 - 0.52 * firm
	var start := joint.lerp(from, cut)
	var end := joint.lerp(to, cut)
	var control := joint + (joint - start.lerp(end, 0.5)) * 0.3
	var spine := PackedVector2Array([from, from.lerp(start, 0.5)])
	var half := PackedFloat32Array([widths.x, lerpf(widths.x, widths.y, 0.5)])
	for index: int in _CURVE + 1:
		var t := float(index) / _CURVE
		spine.append(start.lerp(control, t).lerp(control.lerp(end, t), t))
		var along := 0.5 + 1.0 * t
		half.append(lerpf(widths.x, widths.y, along) if along < 1.0 else lerpf(widths.y, widths.z, along - 1.0))
	if swell != Vector2.ZERO:
		half[1] += swell.x
		half[2] += swell.x * 0.7
		half[-1] += swell.y
	spine.append_array([end.lerp(to, 0.5), to])
	half.append_array([lerpf(widths.y, widths.z, 0.75) + swell.y * 0.8, widths.z])
	return _close(spine, half)


# Both sides of the spine, with round ends.
static func _close(spine: PackedVector2Array, half: PackedFloat32Array) -> PackedVector2Array:
	var other := PackedFloat32Array()
	for width: float in half:
		other.append(-width)
	var out := ShapeCanvas.offset(spine, half)
	var back := ShapeCanvas.offset(spine, other)
	out.append_array(_cap(out[-1], back[-1], spine[-1], spine[-1] - spine[-2]))
	back.reverse()
	out.append_array(back)
	out.append_array(_cap(back[-1], out[0], spine[0], spine[0] - spine[1]))
	return out


static func _cap(from: Vector2, to: Vector2, center: Vector2, outward: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var radius := from.distance_to(center)
	var side := (from - center).normalized() * radius
	var tip := outward.normalized() * radius
	for index: int in range(1, _CAP):
		var angle := PI * index / _CAP
		out.append(center + side * cos(angle) + tip * sin(angle))
	return out if to != from else PackedVector2Array()
