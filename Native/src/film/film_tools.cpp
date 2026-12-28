#include "film_tools.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/char_string.hpp>

#ifdef WEB_ENABLED
#include <emscripten/em_js.h>

// clang-format off
EM_JS(void, falemag_give_page, (const char *method, const uint8_t *bytes, int size), {
	window.falemagFilm[UTF8ToString(method)](HEAPU8.subarray(bytes, bytes + size));
});
// clang-format on
#endif

namespace godot {

namespace {

// BT.709 limited range, in 1/65536.
constexpr int SHIFT = 16;
constexpr int HALF = 1 << (SHIFT - 1);
constexpr int Y_R = 11966, Y_G = 40254, Y_B = 4064;
constexpr int U_R = -6596, U_G = -22189, U_B = 28785;
constexpr int V_R = 28784, V_G = -26145, V_B = -2639;

// Louder than KNEE is rounded off toward CEILING (-1 dBFS), which leaves a
// lossy encoder room not to clip.
constexpr float KNEE = 0.7f;
constexpr float CEILING = 0.89f;

inline uint8_t luma(const uint8_t *p_pixel) {
	return uint8_t(16 + ((Y_R * p_pixel[0] + Y_G * p_pixel[1] + Y_B * p_pixel[2] + HALF) >> SHIFT));
}

inline float soften(float p_level) {
	const float loud = std::fabs(p_level);
	if (loud <= KNEE) {
		return p_level;
	}
	const float room = CEILING - KNEE;
	return std::copysign(KNEE + room * std::tanh((loud - KNEE) / room), p_level);
}

} // namespace

PackedByteArray FilmTools::shrink(const PackedByteArray &p_rgba, int p_width, int p_height, int p_scale) {
	PackedByteArray small;
	ERR_FAIL_COND_V_MSG(p_width <= 0 || p_height <= 0 || p_scale <= 0, small, vformat("Film: cannot shrink to %dx%d by %d", p_width, p_height, p_scale));
	const int64_t row_values = int64_t(p_width) * 4;
	const int64_t stride = row_values * p_scale;
	ERR_FAIL_COND_V_MSG(p_rgba.size() != stride * p_height * p_scale, small, vformat("Film: %d bytes are not %d times a %dx%d RGBA8 picture", p_rgba.size(), p_scale, p_width, p_height));
	small.resize(row_values * p_height);
	const uint8_t *source = p_rgba.ptr();
	uint8_t *out = small.ptrw();
	const uint32_t count = uint32_t(p_scale) * p_scale;
	std::vector<uint32_t> sums(row_values);
	for (int row = 0; row < p_height; row++) {
		std::fill(sums.begin(), sums.end(), count / 2);
		for (int line = 0; line < p_scale; line++) {
			for (int column = 0; column < p_width; column++) {
				for (int part = 0; part < p_scale; part++) {
					for (int channel = 0; channel < 4; channel++) {
						sums[column * 4 + channel] += source[channel];
					}
					source += 4;
				}
			}
		}
		for (const uint32_t sum : sums) {
			*out++ = uint8_t(sum / count);
		}
	}
	return small;
}

PackedByteArray FilmTools::to_i420(const PackedByteArray &p_rgba, int p_width, int p_height) {
	PackedByteArray planes;
	ERR_FAIL_COND_V_MSG(p_width <= 0 || p_height <= 0 || p_width % 2 != 0 || p_height % 2 != 0, planes, vformat("Film: odd picture size %dx%d", p_width, p_height));
	const int64_t pixels = int64_t(p_width) * p_height;
	ERR_FAIL_COND_V_MSG(p_rgba.size() != pixels * 4, planes, vformat("Film: %d bytes are not a %dx%d RGBA8 picture", p_rgba.size(), p_width, p_height));
	planes.resize(pixels * 3 / 2);
	const uint8_t *rgba = p_rgba.ptr();
	uint8_t *y_plane = planes.ptrw();
	uint8_t *u_plane = y_plane + pixels;
	uint8_t *v_plane = u_plane + pixels / 4;
	const int64_t stride = int64_t(p_width) * 4;
	for (int row = 0; row < p_height; row += 2) {
		const uint8_t *top = rgba + row * stride;
		const uint8_t *bottom = top + stride;
		uint8_t *y_top = y_plane + int64_t(row) * p_width;
		uint8_t *y_bottom = y_top + p_width;
		for (int column = 0; column < p_width; column++) {
			y_top[column] = luma(top + column * 4);
			y_bottom[column] = luma(bottom + column * 4);
		}
		for (int column = 0; column < p_width / 2; column++) {
			const uint8_t *a = top + column * 8;
			const uint8_t *b = bottom + column * 8;
			// Sums of four pixels, so two more bits to shift away.
			const int red = a[0] + a[4] + b[0] + b[4];
			const int green = a[1] + a[5] + b[1] + b[5];
			const int blue = a[2] + a[6] + b[2] + b[6];
			*u_plane++ = uint8_t(128 + ((U_R * red + U_G * green + U_B * blue + HALF * 4) >> (SHIFT + 2)));
			*v_plane++ = uint8_t(128 + ((V_R * red + V_G * green + V_B * blue + HALF * 4) >> (SHIFT + 2)));
		}
	}
	return planes;
}

PackedByteArray FilmTools::mix(const TypedArray<PackedVector2Array> &p_parts, const PackedFloat32Array &p_from, const PackedFloat32Array &p_to, int p_frames) {
	PackedByteArray sound;
	ERR_FAIL_COND_V_MSG(p_frames < 0 || p_from.size() != p_parts.size() || p_to.size() != p_parts.size(), sound, "Film: every part of a mix needs its two gains");
	std::vector<float> sum(size_t(p_frames) * 2, 0.0f);
	for (int64_t index = 0; index < p_parts.size(); index++) {
		const PackedVector2Array part = p_parts[index];
		const int count = int(std::min<int64_t>(part.size(), p_frames));
		const Vector2 *samples = part.ptr();
		const float step = (p_to[index] - p_from[index]) / float(std::max(p_frames, 1));
		float gain = p_from[index];
		for (int frame = 0; frame < count; frame++) {
			sum[frame * 2] += float(samples[frame].x) * gain;
			sum[frame * 2 + 1] += float(samples[frame].y) * gain;
			gain += step;
		}
	}
	sound.resize(int64_t(p_frames) * 4);
	uint8_t *out = sound.ptrw();
	for (const float level : sum) {
		const uint16_t value = uint16_t(int16_t(std::lround(soften(level) * 32767.0f)));
		*out++ = uint8_t(value & 0xff);
		*out++ = uint8_t(value >> 8);
	}
	return sound;
}

void FilmTools::give_page(const String &p_method, const PackedByteArray &p_bytes) {
#ifdef WEB_ENABLED
	falemag_give_page(p_method.utf8().get_data(), p_bytes.ptr(), int(p_bytes.size()));
#else
	ERR_FAIL_MSG("Film: there is no page to give '" + p_method + "' to");
#endif
}

void FilmTools::_bind_methods() {
	ClassDB::bind_static_method("FilmTools", D_METHOD("shrink", "rgba", "width", "height", "scale"), &FilmTools::shrink);
	ClassDB::bind_static_method("FilmTools", D_METHOD("to_i420", "rgba", "width", "height"), &FilmTools::to_i420);
	ClassDB::bind_static_method("FilmTools", D_METHOD("mix", "parts", "from", "to", "frames"), &FilmTools::mix);
	ClassDB::bind_static_method("FilmTools", D_METHOD("give_page", "method", "bytes"), &FilmTools::give_page);
}

} // namespace godot
