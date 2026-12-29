shader_type canvas_item;
// A memory: the picture under it in the warm, faded colours of an old
// photograph, its lights glowing, out of focus and dissolving into light
// towards the rim. Everything that moves follows `time`, the effect's own
// clock. FxFrame.memory_grade says how much.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float strength = 1.0;
// 1: as it comes and goes, all light and blur.
uniform float veil = 0.0;
uniform float time = 0.0;
uniform float shift = 0.0;
// Of the picture, in pixels.
uniform vec2 size = vec2(1.0);

const vec3 SHADE = vec3(0.150, 0.098, 0.110);
const vec3 MIDDLE = vec3(0.640, 0.462, 0.345);
const vec3 PALE = vec3(1.0, 0.945, 0.835);
const vec3 RIM = vec3(1.0, 0.905, 0.745);
const vec3 GLOW = vec3(1.0, 0.86, 0.66);
const vec3 LEAK = vec3(1.0, 0.56, 0.30);
const int TAPS = 12;
const float GOLDEN_ANGLE = 2.39996;

float light_of(vec3 color) {
	return dot(color, vec3(0.3, 0.59, 0.11));
}

vec3 screened(vec3 color, vec3 light) {
	return 1.0 - (1.0 - color) * (1.0 - clamp(light, 0.0, 1.0));
}

float chance(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float cloud(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = smoothstep(0.0, 1.0, at - cell);
	float top = mix(chance(cell), chance(cell + vec2(1.0, 0.0)), part.x);
	float bottom = mix(chance(cell + vec2(0.0, 1.0)), chance(cell + vec2(1.0, 1.0)), part.x);
	return mix(top, bottom, part.y);
}

// Out of focus by `radius`, a part of the picture's shorter side.
vec3 blurred(vec2 uv, float radius) {
	vec2 reach = radius * min(size.x, size.y) / size;
	// Each tap covers what lies between it and its neighbours.
	float level = max(log2(radius * min(size.x, size.y) * float(textureSize(screen, 0).y) / size.y * 0.6), 0.0);
	vec3 sum = vec3(0.0);
	for (int tap = 0; tap < TAPS; tap++) {
		float turn = float(tap) * GOLDEN_ANGLE;
		sum += textureLod(screen, uv + vec2(cos(turn), sin(turn)) * reach * sqrt((float(tap) + 0.5) / float(TAPS)), level).rgb;
	}
	return sum / float(TAPS);
}

vec3 aged(vec3 color) {
	float light = pow(light_of(color), 0.82);
	vec3 photo = light < 0.5 ? mix(SHADE, MIDDLE, light * 2.0) : mix(MIDDLE, PALE, light * 2.0 - 1.0);
	// Enough of its own colour to tell whose coat is red.
	return photo + (color - light_of(color)) * vec3(0.34, 0.30, 0.25);
}

void fragment() {
	vec3 before = textureLod(screen, SCREEN_UV, 0.0).rgb;
	vec2 wide = size / min(size.x, size.y);
	// 0 in the middle, 1 at the sides, more in the corners; the border wanders.
	vec2 drift = vec2(time * 0.10, -time * 0.07) + shift;
	float wander = cloud(UV * wide * 2.1 + drift) + 0.5 * cloud(UV * wide * 4.7 - drift * 1.6) - 0.75;
	float out_there = length((UV - 0.5) * 2.0) + 0.20 * wander + 0.02 * sin(time * 0.9);

	// People often stand near the sides: their faces stay sharp.
	float unfocused = max(smoothstep(0.86, 1.4, out_there), veil);
	vec3 color = mix(before, blurred(SCREEN_UV, 0.004 + 0.020 * unfocused), smoothstep(0.0, 0.25, unfocused));
	vec3 around = blurred(SCREEN_UV, 0.055);
	color = aged(color);
	// Light spills over its edges.
	color = screened(color, GLOW * (0.10 * light_of(around) + 0.75 * pow(light_of(around), 2.2)) * 0.62);

	float rim = smoothstep(0.80, 1.52, out_there);
	color = mix(color, mix(aged(around), RIM, 0.80), rim * 0.86);
	// Sunlight that got into the camera, wandering along one corner.
	vec2 leak_at = vec2(0.96 + 0.05 * sin(time * 0.31 + shift), 0.10 + 0.10 * sin(time * 0.23 + shift * 2.0));
	float leak = exp(-dot((UV - leak_at) * wide, (UV - leak_at) * wide) * 3.2);
	color = screened(color, LEAK * leak * (0.30 + 0.05 * sin(time * 1.3)));
	color = mix(color, PALE, veil * (0.55 + 0.35 * smoothstep(0.0, 1.2, out_there)));

	// Fine grain, as large in every film, new twelve times a second. Faint: twice
	// as much makes a film twice as large.
	vec2 cell = floor(UV * wide * 540.0);
	float grain = chance(cell + floor(time * 12.0) * 17.0) + chance(cell + 91.0 + floor(time * 12.0) * 29.0) - 1.0;
	color += grain * 0.011;
	color *= 1.0 + 0.012 * sin(time * 5.3) * sin(time * 3.1 + 1.0);
	COLOR = vec4(mix(before, color, strength), 1.0);
}
