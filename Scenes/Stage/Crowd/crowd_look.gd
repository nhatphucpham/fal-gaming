class_name CrowdLook
extends RefCounted
## One look that some of a crowd share, person or animal, and how it does
## each thing a crowd may do. CrowdPerson and CrowdAnimal know their figures.

enum Act {STAND, GESTURE, SHOCK, WALK, RUN, FALL}

## Tells it from every other look.
var id: String = ""
## Of a wanderer's legs this many are a stop, and of stops a gesture.
var stop_share: float = 0.4
var gesture_share: float = 0.45
## Shortest and longest stop, in seconds.
var stop_sec := Vector2(1.2, 4.0)
## How unlike in pace two of them are.
var pace_spread: float = 0.15
## In the air all the time: it never stops.
var is_flying: bool = false
## The roots leave it alone.
var is_child: bool = false


## `pixels`: how many a rig unit will have.
func make_reel(_act: Act, _pixels: float) -> CrowdReel:
	return null
