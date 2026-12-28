class_name BladeSwing
extends RefCounted
## The way a blade went on one cut: where its tip and its middle were, step by
## step. The light of a slash is laid along it, so that it hangs on the blade
## whatever the move and from wherever it is seen.
## [codeblock]
## var swing := actor.get_swing()
## swing.is_thrust()
## [/codeblock]

## Which cut of its figure it is.
var number: int
var tips := PackedVector2Array()
var middles := PackedVector2Array()
## The move paints its own way in ink.
var is_inked: bool = false


## Null when no blade has cut just now. `place` leads from the rig to where the figure is wanted.
static func of(motion: SideMotion, place: Transform2D) -> BladeSwing:
	if not motion.trail.any(func(point: SideMotion.TrailPoint) -> bool: return point.is_cutting):
		return null
	var swing := BladeSwing.new()
	swing.is_inked = motion.fx.ink != null
	swing.number = motion.swing_number
	for point: SideMotion.TrailPoint in motion.swing:
		swing.tips.append(place * point.tip)
		swing.middles.append(place * point.middle)
	return swing


func move(by: Vector2) -> void:
	var way := Transform2D(0.0, by)
	tips = way * tips
	middles = way * middles


## What `later` knows of the same cut beyond this. The rest stays where it was,
## though its figure may have turned round since.
func go_on(later: BladeSwing) -> void:
	if later.number == number:
		tips.append_array(later.tips.slice(tips.size()))
		middles.append_array(later.middles.slice(middles.size()))


## Where the blade points in the end.
func get_direction() -> Vector2:
	return (tips[-1] - middles[-1]).normalized()


## The point went ahead and the blade did not turn.
func is_thrust() -> bool:
	const LEAST_SHARE: float = 0.8
	const MOST_TURN: float = 0.6
	var way := tips[-1] - tips[0]
	var turned := absf((tips[0] - middles[0]).angle_to(tips[-1] - middles[-1]))
	return turned < MOST_TURN and way.dot(get_direction()) > LEAST_SHARE * get_length()


## How far the tip went.
func get_length() -> float:
	var length := 0.0
	for index: int in range(1, tips.size()):
		length += tips[index].distance_to(tips[index - 1])
	return length
