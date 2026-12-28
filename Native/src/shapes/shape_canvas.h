#pragma once

#include <vector>

#include <godot_cpp/classes/array_mesh.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_color_array.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/packed_vector2_array.hpp>
#include <godot_cpp/variant/transform2d.hpp>
#include <godot_cpp/variant/typed_array.hpp>

namespace godot {

// Records vector shapes (fills, strokes, clips, gradients) into one triangle
// array and adds it to a canvas item as a single draw call. For figures that
// change shape on every redraw, where building meshes in GDScript is too
// slow. Edges are softened by `feather`, so no MSAA is needed.
class ShapeCanvas : public RefCounted {
	GDCLASS(ShapeCanvas, RefCounted)

public:
	// Width of the soft edge, in the units of the recorded points.
	void set_feather(float p_feather);
	float get_feather() const;

	// How far a curve may stray from its points to save triangles.
	void set_tolerance(float p_tolerance);
	float get_tolerance() const;

	// Where shapes and clips added from now on go.
	void set_transform(const Transform2D &p_transform);
	Transform2D get_transform() const;

	// A closed shape; one that crosses itself is filled as its union.
	void fill(const PackedVector2Array &p_points, const Color &p_color);
	// The ribbon between two edges with the same number of points.
	void fill_strip(const PackedVector2Array &p_left, const PackedVector2Array &p_right, const Color &p_color);
	// Colours run along `from` to `to`, at `offsets` (0 to 1, rising).
	void fill_gradient(const PackedVector2Array &p_points, const Vector2 &p_from, const Vector2 &p_to, const PackedFloat32Array &p_offsets, const PackedColorArray &p_colors);
	// A disc fading from its centre to nothing at `radius`.
	void fill_glow(const Vector2 &p_center, float p_radius, const Color &p_color);
	// Round joints and ends.
	void stroke(const PackedVector2Array &p_points, bool p_closed, const Color &p_color, float p_width);
	// A closed line for a shape that is filled over it next: only its outer
	// edge is soft, which saves a third of the triangles.
	void stroke_behind(const PackedVector2Array &p_points, const Color &p_color, float p_width);
	// The same, its width growing from nothing at `from` to all of it at
	// `to`.
	void stroke_growing(const PackedVector2Array &p_points, const Color &p_color, float p_width, const Vector2 &p_from, const Vector2 &p_to);
	void stroke_gradient(const PackedVector2Array &p_points, bool p_closed, float p_width, const Vector2 &p_from, const Vector2 &p_to, const PackedFloat32Array &p_offsets, const PackedColorArray &p_colors);

	// Shapes added later show only inside (push_clip) or outside (push_cut)
	// `points`, until pop_clip. Clips nest.
	void push_clip(const PackedVector2Array &p_points);
	void push_cut(const PackedVector2Array &p_points);
	void pop_clip(int p_count);

	// Adds the recording to `item` as one triangle array and clears it.
	void commit(const RID &p_item);
	// The recording as a mesh to be drawn many times; clears it.
	Ref<ArrayMesh> make_mesh();
	void clear();
	int get_triangle_count() const;
	PackedVector2Array get_points() const;
	// Three per triangle, into get_points().
	PackedInt32Array get_indices() const;

	// A bone's outline: round ends of radius `ra` and `rb`, `bulge` thicker
	// near the start.
	static PackedVector2Array limb(const Vector2 &p_a, const Vector2 &p_b, float p_ra, float p_rb, float p_bulge);
	// A curve through `points`, `steps` pieces per span.
	static PackedVector2Array smooth(const PackedVector2Array &p_points, int p_steps);
	// `points` moved sideways by `widths` (one per point; negative: the
	// other side).
	static PackedVector2Array offset(const PackedVector2Array &p_points, const PackedFloat32Array &p_widths);

protected:
	static void _bind_methods();

private:
	struct Vertex {
		Vector2 at;
		Color color;
	};
	using Shape = std::vector<Vertex>;
	using Line = std::vector<Vector2>;
	struct Clip {
		// Convex, turning from +x to +y.
		std::vector<std::vector<Vector2>> parts;
		// One per part.
		std::vector<Rect2> part_bounds;
		// Pairs of points: the border.
		std::vector<Vector2> edges;
		Rect2 bounds;
		bool is_cut = false;
	};
	struct Gradient {
		Vector2 from;
		Vector2 axis;
		PackedFloat32Array offsets;
		PackedColorArray colors;
	};

	float feather = 0.3f;
	float tolerance = 0.05f;
	Transform2D transform;
	std::vector<Clip> clips;
	const Gradient *gradient = nullptr;
	// Along which strokes grow; null: full width all along.
	const Gradient *growth = nullptr;
	std::vector<Vector2> points;
	std::vector<Color> colors;
	std::vector<int32_t> indices;

	Clip make_clip(const PackedVector2Array &p_points, bool p_is_cut) const;
	bool fill_simple(const Line &p_outline, const Color &p_color);
	enum SoftSides { BOTH_SIDES, OUTSIDE };
	void add_stroke(const PackedVector2Array &p_points, bool p_closed, const Color &p_color, float p_width, SoftSides p_soft);
	void add_ring(const Line &p_points, const Color &p_color);
	void add_triangle(const Vertex &p_a, const Vertex &p_b, const Vertex &p_c);
	void add_quad(const Vertex &p_a, const Vertex &p_b, const Vertex &p_c, const Vertex &p_d);
	void add_fan(const Vector2 &p_center, float p_radius, const Vector2 &p_from, float p_span, const Color &p_color);
	// Where a convex shape lies: SHOWN and HIDDEN need no cutting.
	enum Place { SHOWN, HIDDEN, CROSSING };
	static Place find_place(const Clip &p_clip, const Vertex *p_corners, int p_count);
	void emit(const Shape &p_shape, size_t p_clip);
	void emit_shaded(const Shape &p_shape);
	void append(const Vertex *p_corners, int p_count);
	Color sample(const Vector2 &p_at) const;
	// Without repeated points and those the eye would not miss.
	Line thinned(const Line &p_points, bool p_closed) const;
	// The same for both edges of a strip, which keep their points in pairs.
	void thin_strip(Line &p_left, Line &p_right) const;
	bool lies_between(const Line &p_points, int p_kept, int p_last) const;
	static Line grown(const Line &p_points, float p_by);
	Line placed(const PackedVector2Array &p_points) const;
	static Shape cut_half(const Shape &p_shape, const Vector2 &p_origin, const Vector2 &p_normal);
};

} // namespace godot
