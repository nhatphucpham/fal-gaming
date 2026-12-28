class_name StageFades
extends RefCounted
## Changes of a property over some seconds, like tweens, but by the stage's
## own clock, so that a film made slower or faster than real time shows
## them the same.
## [codeblock]
## fades.start(self, ^"modulate:a", 0.0, 0.6)
## fades.advance(delta)
## [/codeblock]


class Fade extends RefCounted:
	var object: Object
	var property: NodePath
	var from: Variant
	var to: Variant
	var seconds: float = 0.0
	var time: float = 0.0


var _fades: Array[Fade] = []


## Takes over from a fade of the same property that still runs.
func start(object: Object, property: NodePath, to: Variant, seconds: float) -> void:
	_fades = _fades.filter(func(old: Fade) -> bool: return old.object != object or old.property != property)
	var fade := Fade.new()
	fade.object = object
	fade.property = property
	fade.from = object.get_indexed(property)
	fade.to = to
	fade.seconds = maxf(seconds, 0.001)
	_fades.append(fade)


func advance(delta: float) -> void:
	for index: int in range(_fades.size() - 1, -1, -1):
		var fade := _fades[index]
		fade.time += delta
		fade.object.set_indexed(fade.property, lerp(fade.from, fade.to, minf(fade.time / fade.seconds, 1.0)))
		if fade.time >= fade.seconds:
			_fades.remove_at(index)
