class_name FxPalette
extends RefCounted
## The five colours an effect is painted with, from its outline to its
## white-hot core. An effect has a set of its own; a script may ask for any
## colour instead, and the other four are made from it.
## [codeblock]
## var colors := FxPalette.make(Color.RED)
## pen.fill(points, colors[FxPalette.MAIN])
## [/codeblock]

enum { EDGE, DARK, MAIN, LIGHT, CORE }

const INK := Color("2b2038")
const SETS: Dictionary[StringName, Array] = {
	&"fire": [Color("7a1f24"), Color("e24f2a"), Color("ff962c"), Color("ffd850"), Color("fff7d6")],
	&"ice": [Color("1f4a86"), Color("3f93d8"), Color("7fd4ff"), Color("c9f1ff"), Color("ffffff")],
	&"violet": [Color("35135c"), Color("7a35c4"), Color("b765f0"), Color("e2b4ff"), Color("fff2ff")],
	&"gold": [Color("8a4b12"), Color("e39a1f"), Color("ffc83d"), Color("ffe98f"), Color("fffbe6")],
	&"green": [Color("14553f"), Color("2f9f68"), Color("63d98a"), Color("b9f7b4"), Color("f7ffe8")],
	&"jade": [Color("1f5a5c"), Color("4fa39b"), Color("9fe0d2"), Color("d6f7ee"), Color("ffffff")],
	&"red": [Color("4d0c1d"), Color("b3142f"), Color("ef3b48"), Color("ff9a94"), Color("fff0ea")],
	&"blood": [Color("3d0812"), Color("8f1022"), Color("c9202f"), Color("ec6a62"), Color("ffe3dc")],
	&"black": [Color("8d3fd1"), Color("1a1026"), Color("2f1a45"), Color("5c2f86"), Color("d59bff")],
	&"smoke": [Color("2b2038"), Color("5a5068"), Color("7d7289"), Color("a99fb0"), Color("d9d0d6")],
	&"earth": [Color("4a3038"), Color("8a6455"), Color("b98f73"), Color("dcbd9a"), Color("f6e4c8")],
	&"water": [Color("1d4c78"), Color("3d8fc4"), Color("74c6ea"), Color("c4ecfa"), Color("ffffff")],
}


static func get_set(id: StringName) -> PackedColorArray:
	return PackedColorArray(SETS[id])


## A set around one colour. What burns and shines is brighter than cloth, so
## the vocabulary's calm colours are lit up; black stays dark magic's.
static func make(color: Color) -> PackedColorArray:
	const DARKEST: float = 0.25
	const PALEST: float = 0.12
	if color.v < DARKEST:
		return get_set(&"black")
	var main := Color.from_hsv(color.h, maxf(color.s, 0.6) if color.s > PALEST else color.s, maxf(color.v, 0.95))
	var deep := Color.from_hsv(color.h, minf(main.s * 1.15, 1.0), 0.42)
	return PackedColorArray([deep, main.lerp(deep, 0.4), main, main.lerp(Color.WHITE, 0.5), main.lerp(Color.WHITE, 0.9)])
