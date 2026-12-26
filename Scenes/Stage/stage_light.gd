class_name StageLight
extends RefCounted
## The colours of a time of day on the stage: the sky, the ridges, the
## ground, the sun or moon and the tint on the characters. Backdrops paint
## with these, so every place works at every hour.

const TIMES: Dictionary[StringName, Dictionary] = {
	&"time.dawn": {"sky_top": Color("5d6f9c"), "sky_low": Color("f6cda0"), "far": Color("9a94b0"), "mid": Color("6f6f8c"), "near": Color("4a5368"),
		"ground": Color("8a8360"), "disc": Color("ffe2ac"), "disc_at": Vector2(-34, -62), "disc_size": 15.0, "tint": Color(1.0, 0.95, 0.9), "stars": 0.0},
	&"time.day": {"sky_top": Color("6fa6c9"), "sky_low": Color("f0e7c9"), "far": Color("9db4bb"), "mid": Color("6f9089"), "near": Color("47685a"),
		"ground": Color("8f9160"), "disc": Color("fff6da"), "disc_at": Vector2(44, -92), "disc_size": 12.0, "tint": Color(1, 1, 1), "stars": 0.0},
	&"time.dusk": {"sky_top": Color("4a3a66"), "sky_low": Color("ee8f55"), "far": Color("8c5a72"), "mid": Color("5c3d5c"), "near": Color("382a44"),
		"ground": Color("6d5548"), "disc": Color("ffb45e"), "disc_at": Vector2(30, -48), "disc_size": 20.0, "tint": Color(1.0, 0.88, 0.8), "stars": 0.25},
	&"time.night": {"sky_top": Color("101a33"), "sky_low": Color("41577f"), "far": Color("34476b"), "mid": Color("24324f"), "near": Color("162036"),
		"ground": Color("3a4257"), "disc": Color("f4efd6"), "disc_at": Vector2(34, -90), "disc_size": 14.0, "tint": Color(0.8, 0.85, 1.0), "stars": 1.0},
	&"time.blood": {"sky_top": Color("1c0a14"), "sky_low": Color("8d2a2a"), "far": Color("5e2230"), "mid": Color("3c1622"), "near": Color("230d18"),
		"ground": Color("4b2c2c"), "disc": Color("e0452f"), "disc_at": Vector2(-30, -84), "disc_size": 24.0, "tint": Color(1.0, 0.82, 0.8), "stars": 0.4},
}

var sky_top: Color
var sky_low: Color
var far: Color
var mid: Color
var near: Color
var ground: Color
var disc: Color
var disc_at: Vector2
var disc_size: float
var tint: Color
var stars: float


func _init(time_id: StringName) -> void:
	var colors: Dictionary = TIMES.get(time_id, TIMES[&"time.day"])
	for field: String in colors:
		set(field, colors[field])


## A thing's own colour under this light.
func lit(color: Color) -> Color:
	return color * tint if stars < 0.9 else (color * tint).lerp(near, 0.35)
