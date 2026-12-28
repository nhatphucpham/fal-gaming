shader_type canvas_item;
// Distance before a lane of the crowd: colours lose their hue and sink into
// the haze's dark grey.

// `a`: how much of it.
uniform vec4 haze : source_color = vec4(0.0);

void fragment() {
	vec3 grey = vec3(dot(COLOR.rgb, vec3(0.3, 0.59, 0.11)));
	COLOR.rgb = mix(mix(COLOR.rgb, grey, haze.a * 0.7), haze.rgb, haze.a);
}
