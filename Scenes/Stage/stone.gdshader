shader_type canvas_item;
// Turns a figure to stone: its colours fade to one grey, light and dark kept.

uniform float amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float light = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	vec3 stone = mix(vec3(0.2, 0.21, 0.24), vec3(0.8, 0.82, 0.84), sqrt(light));
	COLOR.rgb = mix(COLOR.rgb, stone, amount);
}
