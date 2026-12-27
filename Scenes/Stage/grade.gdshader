shader_type canvas_item;
// Changes the colours of the picture under it: fades them to grey, turns
// them round in hard light, tints and lifts them, and lets the rim run into
// another colour. FxFrame.Grade says how much.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float grey = 0.0;
uniform float negative = 0.0;
uniform vec4 tint = vec4(1.0);
uniform vec4 lift = vec4(0.0);
uniform vec4 rim = vec4(0.0);
uniform float rim_from = 0.5;

void fragment() {
	vec3 color = texture(screen, SCREEN_UV).rgb;
	float light = dot(color, vec3(0.3, 0.59, 0.11));
	color = mix(color, vec3(light), grey);
	color = mix(color, vec3(clamp((0.5 - light) * 3.2 + 0.5, 0.0, 1.0)), negative);
	color = color * tint.rgb + lift.rgb;
	float out_there = length((UV - 0.5) * 2.0) / 1.414;
	color = mix(color, rim.rgb, smoothstep(rim_from, 1.05, out_there) * rim.a);
	COLOR = vec4(color, 1.0);
}
