shader_type canvas_item;
// The air before a lane of the crowd: colours fade towards the haze's.

// `a`: how much of it.
uniform vec4 haze : source_color = vec4(0.0);

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, haze.rgb, haze.a);
}
