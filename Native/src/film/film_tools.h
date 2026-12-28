#pragma once

#include <godot_cpp/classes/object.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/typed_array.hpp>

namespace godot {

// The per-pixel and per-sample work of filming inside the app, which is too
// slow in GDScript. Static only; see Docs/systems/film_export.md.
class FilmTools : public Object {
	GDCLASS(FilmTools, Object)

public:
	// Averages every `scale` x `scale` pixels of an RGBA8 picture into one,
	// which smooths the outlines; `width` and `height` are the result's.
	static PackedByteArray shrink(const PackedByteArray &p_rgba, int p_width, int p_height, int p_scale);

	// An RGBA8 picture as planar YUV 4:2:0 (I420), BT.709 limited range:
	// what every H.264 encoder takes. Even sizes only.
	static PackedByteArray to_i420(const PackedByteArray &p_rgba, int p_width, int p_height);

	// Adds up `parts` (one piece of sound each, maybe shorter than `frames`),
	// each going from its gain in `from` to that in `to`, as 16-bit stereo.
	// Peaks are rounded off instead of clipped.
	static PackedByteArray mix(const TypedArray<PackedVector2Array> &p_parts, const PackedFloat32Array &p_from, const PackedFloat32Array &p_to, int p_frames);

	// Web only: calls `window.falemagFilm[method](bytes)`, since
	// JavaScriptBridge cannot pass bytes. The page must copy them at once.
	static void give_page(const String &p_method, const PackedByteArray &p_bytes);

protected:
	static void _bind_methods();
};

} // namespace godot
