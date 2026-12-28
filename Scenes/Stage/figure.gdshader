shader_type canvas_item;
// What may happen to a whole figure. Stone: its colours fade to
// one grey, light and dark kept. Gone: it dissolves from the feet up.

uniform float stone : hint_range(0.0, 1.0) = 0.0;
uniform float gone : hint_range(0.0, 1.0) = 0.0;
// From the feet to the crown, in rig units.
uniform float tall = 100.0;
// Seen from above or below: how much wider the crown is than the feet.
uniform float taper = 0.0;
// In a hole from x to y, seen only above z; beside it only above w.
uniform vec4 pit = vec4(0.0);

// In rig units: the feet at 0, the crown near -tall.
varying vec2 place;

void vertex() {
	place = VERTEX;
	VERTEX.x *= 1.0 + taper * clamp(-VERTEX.y / tall, 0.0, 1.2);
}

void fragment() {
	float light = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	vec3 grey = mix(vec3(0.2, 0.21, 0.24), vec3(0.8, 0.82, 0.84), sqrt(light));
	COLOR.rgb = mix(COLOR.rgb, grey, stone);
	if (pit.x < pit.y && place.y > (place.x > pit.x && place.x < pit.y ? pit.z : pit.w)) {
		COLOR.a = 0.0;
	}
	if (gone > 0.0) {
		float crumb = fract(sin(dot(floor(place / 1.6), vec2(12.99, 78.23))) * 43758.5);
		float edge = 6.0 - (tall + 26.0) * gone + (crumb - 0.5) * 9.0 + 4.0 * sin(place.x * 0.45 + gone * 40.0);
		COLOR.a *= 1.0 - smoothstep(edge - 0.8, edge, place.y);
	}
}
