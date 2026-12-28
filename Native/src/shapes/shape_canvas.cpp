#include "shapes/shape_canvas.h"

#include <algorithm>
#include <cmath>

#include <godot_cpp/classes/geometry2d.hpp>
#include <godot_cpp/classes/rendering_server.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/math.hpp>

namespace godot {

namespace {

constexpr float MERGE_DISTANCE = 0.0005f;
// Below this turn (cosine) a joint is mitred; sharper ones get a disc.
constexpr float MITER_COSINE = 0.5f;
// Points in a row that thinning may leave out.
constexpr int LONGEST_THINNED = 6;
constexpr int GLOW_SIDES = 28;
// Radians a side of a round corner may turn.
constexpr float SMALLEST_FAN_STEP = 0.45f;
constexpr float LARGEST_FAN_STEP = 1.05f;
constexpr int LIMB_ARC_STEPS = 14;
constexpr int LIMB_SIDE_STEPS = 10;

// Plain memory instead of packed arrays, whose every access is a call into
// the engine.
template <typename Packed, typename Item>
Packed packed(const std::vector<Item> &p_items) {
	Packed out;
	out.resize(int64_t(p_items.size()));
	std::copy(p_items.begin(), p_items.end(), out.ptrw());
	return out;
}

std::vector<Vector2> unpacked(const PackedVector2Array &p_points) {
	return std::vector<Vector2>(p_points.ptr(), p_points.ptr() + p_points.size());
}

Vector2 left_of(const Vector2 &p_along) {
	return Vector2(-p_along.y, p_along.x);
}

Rect2 bounds_of(const std::vector<Vector2> &p_points) {
	Rect2 bounds(p_points[0], Vector2());
	for (const Vector2 &point : p_points) {
		bounds.expand_to(point);
	}
	return bounds;
}

float signed_area(const std::vector<Vector2> &p_points) {
	float area = 0.0f;
	const int count = int(p_points.size());
	for (int i = 0; i < count; i++) {
		area += p_points[i].cross(p_points[(i + 1) % count]);
	}
	return area;
}

using Corners = std::vector<int>;

bool is_convex(const std::vector<Vector2> &p_points, const Corners &p_corners) {
	const size_t count = p_corners.size();
	for (size_t i = 0; i < count; i++) {
		const Vector2 a = p_points[p_corners[i]], b = p_points[p_corners[(i + 1) % count]], c = p_points[p_corners[(i + 2) % count]];
		if ((b - a).cross(c - b) < 0.0f) {
			return false;
		}
	}
	return true;
}

// Joins `p_other` to `r_part` over a common edge if that stays convex.
bool join_convex(const std::vector<Vector2> &p_points, Corners &r_part, const Corners &p_other) {
	const size_t count = r_part.size(), other_count = p_other.size();
	for (size_t i = 0; i < count; i++) {
		for (size_t k = 0; k < other_count; k++) {
			if (r_part[i] != p_other[(k + 1) % other_count] || r_part[(i + 1) % count] != p_other[k]) {
				continue;
			}
			Corners joined(r_part.begin(), r_part.begin() + i + 1);
			for (size_t n = 2; n < other_count; n++) {
				joined.push_back(p_other[(k + n) % other_count]);
			}
			joined.insert(joined.end(), r_part.begin() + i + 1, r_part.end());
			if (!is_convex(p_points, joined)) {
				return false;
			}
			r_part = joined;
			return true;
		}
	}
	return false;
}

// A polygon as few convex parts; none if it crosses itself.
std::vector<Corners> split_convex(const std::vector<Vector2> &p_points) {
	const PackedInt32Array corners = Geometry2D::get_singleton()->triangulate_polygon(packed<PackedVector2Array>(p_points));
	std::vector<Corners> parts;
	for (int c = 0; c + 2 < corners.size(); c += 3) {
		Corners triangle = { corners[c], corners[c + 1], corners[c + 2] };
		const Vector2 a = p_points[triangle[0]];
		if ((p_points[triangle[1]] - a).cross(p_points[triangle[2]] - a) < 0.0f) {
			std::swap(triangle[1], triangle[2]);
		}
		parts.push_back(triangle);
	}
	for (size_t i = 0; i < parts.size(); i++) {
		for (size_t k = i + 1; k < parts.size(); k++) {
			if (join_convex(p_points, parts[i], parts[k])) {
				parts.erase(parts.begin() + k);
				k = i;
			}
		}
	}
	return parts;
}

void add_arc(std::vector<Vector2> &r_points, const Vector2 &p_center, float p_radius, float p_from, float p_to) {
	for (int i = 0; i <= LIMB_ARC_STEPS; i++) {
		const float angle = Math::lerp(p_from, p_to, float(i) / LIMB_ARC_STEPS);
		r_points.push_back(p_center + Vector2(std::cos(angle), std::sin(angle)) * p_radius);
	}
}

void add_curve(std::vector<Vector2> &r_points, const Vector2 &p_from, const Vector2 &p_control, const Vector2 &p_to) {
	for (int i = 1; i < LIMB_SIDE_STEPS; i++) {
		const float t = float(i) / LIMB_SIDE_STEPS;
		r_points.push_back(p_from.lerp(p_control, t).lerp(p_control.lerp(p_to, t), t));
	}
}

} // namespace

void ShapeCanvas::set_feather(float p_feather) {
	feather = p_feather;
}

float ShapeCanvas::get_feather() const {
	return feather;
}

void ShapeCanvas::set_tolerance(float p_tolerance) {
	tolerance = p_tolerance;
}

float ShapeCanvas::get_tolerance() const {
	return tolerance;
}

void ShapeCanvas::set_transform(const Transform2D &p_transform) {
	transform = p_transform;
}

Transform2D ShapeCanvas::get_transform() const {
	return transform;
}

void ShapeCanvas::fill(const PackedVector2Array &p_points, const Color &p_color) {
	const Line outline = thinned(placed(p_points), true);
	if (outline.size() < 3) {
		return;
	}
	if (fill_simple(outline, p_color)) {
		return;
	}
	// It crosses itself: fill the union of its parts.
	Geometry2D *geometry = Geometry2D::get_singleton();
	const TypedArray<PackedVector2Array> parts = geometry->merge_polygons(packed<PackedVector2Array>(outline), PackedVector2Array());
	for (int i = 0; i < parts.size(); i++) {
		const PackedVector2Array part = parts[i];
		if (part.size() >= 3 && !geometry->is_polygon_clockwise(part)) {
			fill_simple(unpacked(part), p_color);
		}
	}
}

// False, and nothing filled, for an outline that crosses itself.
bool ShapeCanvas::fill_simple(const Line &p_outline, const Color &p_color) {
	const PackedInt32Array corners = Geometry2D::get_singleton()->triangulate_polygon(packed<PackedVector2Array>(p_outline));
	const int32_t *corner = corners.ptr();
	const int64_t count = corners.size();
	for (int64_t c = 0; c + 2 < count; c += 3) {
		add_triangle({ p_outline[corner[c]], p_color }, { p_outline[corner[c + 1]], p_color }, { p_outline[corner[c + 2]], p_color });
	}
	if (count > 0) {
		add_ring(p_outline, p_color);
	}
	return count > 0;
}

void ShapeCanvas::fill_strip(const PackedVector2Array &p_left, const PackedVector2Array &p_right, const Color &p_color) {
	ERR_FAIL_COND_MSG(p_left.size() != p_right.size(), vformat("ShapeCanvas: a strip needs two equal edges, got %d and %d points", p_left.size(), p_right.size()));
	Line left = placed(p_left);
	Line right = placed(p_right);
	thin_strip(left, right);
	Line outline = left;
	for (size_t i = 0; i + 1 < left.size(); i++) {
		add_quad({ left[i], p_color }, { left[i + 1], p_color }, { right[i + 1], p_color }, { right[i], p_color });
	}
	outline.insert(outline.end(), right.rbegin(), right.rend());
	// Not thinned any further, or its soft edge would leave the fill's.
	add_ring(outline, p_color);
}

void ShapeCanvas::fill_gradient(const PackedVector2Array &p_points, const Vector2 &p_from, const Vector2 &p_to, const PackedFloat32Array &p_offsets, const PackedColorArray &p_colors) {
	ERR_FAIL_COND_MSG(p_offsets.size() != p_colors.size() || p_offsets.is_empty(), "ShapeCanvas: a gradient needs one colour per offset");
	const Vector2 from = transform.xform(p_from);
	const Vector2 span = transform.xform(p_to) - from;
	const Gradient shades = { from, span / MAX(span.length_squared(), 0.000001f), p_offsets, p_colors };
	gradient = &shades;
	fill(p_points, Color(1, 1, 1, 1));
	gradient = nullptr;
}

void ShapeCanvas::stroke_gradient(const PackedVector2Array &p_points, bool p_closed, float p_width, const Vector2 &p_from, const Vector2 &p_to, const PackedFloat32Array &p_offsets, const PackedColorArray &p_colors) {
	ERR_FAIL_COND_MSG(p_offsets.size() != p_colors.size() || p_offsets.is_empty(), "ShapeCanvas: a gradient needs one colour per offset");
	const Vector2 from = transform.xform(p_from);
	const Vector2 span = transform.xform(p_to) - from;
	const Gradient shades = { from, span / MAX(span.length_squared(), 0.000001f), p_offsets, p_colors };
	gradient = &shades;
	stroke(p_points, p_closed, Color(1, 1, 1, 1), p_width);
	gradient = nullptr;
}

void ShapeCanvas::fill_glow(const Vector2 &p_center, float p_radius, const Color &p_color) {
	const Vector2 center = transform.xform(p_center);
	const Color clear(p_color, 0.0f);
	const int sides = GLOW_SIDES;
	for (int i = 0; i < sides; i++) {
		const Vector2 a = transform.xform(p_center + Vector2(1, 0).rotated(Math::TAU * i / sides) * p_radius);
		const Vector2 b = transform.xform(p_center + Vector2(1, 0).rotated(Math::TAU * (i + 1) / sides) * p_radius);
		add_triangle({ center, p_color }, { a, clear }, { b, clear });
	}
}

void ShapeCanvas::stroke(const PackedVector2Array &p_points, bool p_closed, const Color &p_color, float p_width) {
	add_stroke(p_points, p_closed, p_color, p_width, BOTH_SIDES);
}

void ShapeCanvas::stroke_behind(const PackedVector2Array &p_points, const Color &p_color, float p_width) {
	add_stroke(p_points, true, p_color, p_width, OUTSIDE);
}

void ShapeCanvas::stroke_growing(const PackedVector2Array &p_points, const Color &p_color, float p_width, const Vector2 &p_from, const Vector2 &p_to) {
	const Vector2 from = transform.xform(p_from);
	const Vector2 span = transform.xform(p_to) - from;
	Gradient way;
	way.from = from;
	way.axis = span / MAX(span.length_squared(), 0.000001f);
	growth = &way;
	add_stroke(p_points, true, p_color, p_width, OUTSIDE);
	growth = nullptr;
}

void ShapeCanvas::add_stroke(const PackedVector2Array &p_points, bool p_closed, const Color &p_color, float p_width, SoftSides p_soft) {
	const Line line = thinned(placed(p_points), p_closed);
	// The soft edge lies across the line's border, so thin lines keep their
	// weight.
	const float half = MAX(0.0f, (p_width * transform.get_scale().x - feather) * 0.5f);
	const int count = int(line.size());
	if (count == 1) {
		add_fan(line[0], half, Vector2(1, 0), float(Math::TAU), p_color);
	}
	if (count < 2) {
		return;
	}
	const bool closed = p_closed && count > 2;
	const int segments = closed ? count : count - 1;
	const Color clear(p_color, 0.0f);
	// The cross-section at both ends of a segment: mitred with its
	// neighbour when the turn is gentle, else square with a disc.
	const auto weight_at = [&](const Vector2 &p_at) {
		return growth == nullptr ? 1.0f : CLAMP(float((p_at - growth->from).dot(growth->axis)), 0.0f, 1.0f);
	};
	const auto side_at = [&](int p_segment, int p_point) {
		const Vector2 along = (line[(p_segment + 1) % count] - line[p_segment]).normalized();
		const Vector2 normal = left_of(along);
		const bool is_start = p_point == p_segment;
		if (!closed && ((is_start && p_segment == 0) || (!is_start && p_segment == segments - 1))) {
			return normal;
		}
		const int other = (p_segment + (is_start ? segments - 1 : 1)) % segments;
		const Vector2 other_normal = left_of((line[(other + 1) % count] - line[other]).normalized());
		if (normal.dot(other_normal) < MITER_COSINE) {
			return normal;
		}
		const Vector2 middle = (normal + other_normal).normalized();
		return middle / MAX(middle.dot(normal), 0.5f);
	};
	const bool is_left_out = p_soft == BOTH_SIDES || signed_area(line) < 0.0f;
	const bool is_right_out = p_soft == BOTH_SIDES || !is_left_out;
	for (int i = 0; i < segments; i++) {
		const int next = (i + 1) % count;
		const Vector2 a = line[i], b = line[next];
		const float weight_a = weight_at(a), weight_b = weight_at(b);
		if (weight_a <= 0.0f && weight_b <= 0.0f) {
			continue;
		}
		const Vector2 side_a = side_at(i, i) * weight_a, side_b = side_at(i, i + 1) * weight_b;
		add_quad({ a - side_a * half, p_color }, { b - side_b * half, p_color }, { b + side_b * half, p_color }, { a + side_a * half, p_color });
		const float wide = half + feather;
		if (is_left_out) {
			add_quad({ a + side_a * half, p_color }, { b + side_b * half, p_color }, { b + side_b * wide, clear }, { a + side_a * wide, clear });
		}
		if (is_right_out) {
			add_quad({ a - side_a * half, p_color }, { b - side_b * half, p_color }, { b - side_b * wide, clear }, { a - side_a * wide, clear });
		}
		const int after = closed ? (next + 1) % count : next + 1;
		if (!closed && i + 1 == segments) {
			continue;
		}
		const Vector2 along = (b - a).normalized(), next_along = (line[after] - b).normalized();
		if (along.dot(next_along) < MITER_COSINE) {
			// Only the gap on the outside of the turn is open.
			const float turn = along.angle_to(next_along);
			add_fan(b, half * weight_b, turn > 0.0f ? -left_of(along) : left_of(along), turn, p_color);
		}
	}
	if (!closed) {
		add_fan(line[0], half, left_of((line[1] - line[0]).normalized()), float(Math::PI), p_color);
		add_fan(line[count - 1], half, -left_of((line[count - 1] - line[count - 2]).normalized()), float(Math::PI), p_color);
	}
}

void ShapeCanvas::push_clip(const PackedVector2Array &p_points) {
	clips.push_back(make_clip(p_points, false));
}

void ShapeCanvas::push_cut(const PackedVector2Array &p_points) {
	clips.push_back(make_clip(p_points, true));
}

void ShapeCanvas::pop_clip(int p_count) {
	ERR_FAIL_COND_MSG(p_count < 0 || size_t(p_count) > clips.size(), vformat("ShapeCanvas: cannot pop %d of %d clips", p_count, int(clips.size())));
	clips.resize(clips.size() - p_count);
}

void ShapeCanvas::commit(const RID &p_item) {
	if (!indices.empty()) {
		RenderingServer::get_singleton()->canvas_item_add_triangle_array(p_item, packed<PackedInt32Array>(indices), packed<PackedVector2Array>(points), packed<PackedColorArray>(colors));
	}
	clear();
}

Ref<ArrayMesh> ShapeCanvas::make_mesh() {
	Ref<ArrayMesh> mesh;
	mesh.instantiate();
	if (!indices.empty()) {
		Array arrays;
		arrays.resize(Mesh::ARRAY_MAX);
		arrays[Mesh::ARRAY_VERTEX] = packed<PackedVector2Array>(points);
		arrays[Mesh::ARRAY_COLOR] = packed<PackedColorArray>(colors);
		arrays[Mesh::ARRAY_INDEX] = packed<PackedInt32Array>(indices);
		mesh->add_surface_from_arrays(Mesh::PRIMITIVE_TRIANGLES, arrays);
	}
	clear();
	return mesh;
}

void ShapeCanvas::clear() {
	points.clear();
	colors.clear();
	indices.clear();
	clips.clear();
	transform = Transform2D();
}

int ShapeCanvas::get_triangle_count() const {
	return int(indices.size() / 3);
}

PackedVector2Array ShapeCanvas::get_points() const {
	return packed<PackedVector2Array>(points);
}

PackedInt32Array ShapeCanvas::get_indices() const {
	return packed<PackedInt32Array>(indices);
}

PackedVector2Array ShapeCanvas::limb(const Vector2 &p_a, const Vector2 &p_b, float p_ra, float p_rb, float p_bulge) {
	const float angle = (p_b - p_a).angle();
	const float quarter = Math::PI / 2.0f;
	const Vector2 side = Vector2(std::cos(angle + quarter), std::sin(angle + quarter));
	const Vector2 middle = p_a.lerp(p_b, 0.36f);
	const float thick = MAX(p_ra, p_rb);
	std::vector<Vector2> out;
	add_arc(out, p_a, p_ra, angle + quarter, angle + quarter * 3.0f);
	add_curve(out, p_a - side * p_ra, middle - side * (thick + p_bulge), p_b - side * p_rb);
	add_arc(out, p_b, p_rb, angle - quarter, angle + quarter);
	add_curve(out, p_b + side * p_rb, middle + side * (thick + p_bulge * 0.4f), p_a + side * p_ra);
	return packed<PackedVector2Array>(out);
}

PackedVector2Array ShapeCanvas::smooth(const PackedVector2Array &p_points, int p_steps) {
	const Line line = unpacked(p_points);
	Line out;
	const int count = int(line.size());
	for (int i = 0; i + 1 < count; i++) {
		const Vector2 a = line[MAX(0, i - 1)], b = line[i], c = line[i + 1], d = line[MIN(count - 1, i + 2)];
		for (int k = 0; k < p_steps; k++) {
			const float t = float(k) / p_steps;
			out.push_back((b * 2.0f + (c - a) * t + (a * 2.0f - b * 5.0f + c * 4.0f - d) * t * t + (b * 3.0f - a - c * 3.0f + d) * t * t * t) * 0.5f);
		}
	}
	if (count > 0) {
		out.push_back(line[count - 1]);
	}
	return packed<PackedVector2Array>(out);
}

PackedVector2Array ShapeCanvas::offset(const PackedVector2Array &p_points, const PackedFloat32Array &p_widths) {
	ERR_FAIL_COND_V_MSG(p_points.size() != p_widths.size(), p_points, vformat("ShapeCanvas: %d points but %d widths", p_points.size(), p_widths.size()));
	const Line line = unpacked(p_points);
	const float *widths = p_widths.ptr();
	Line out = line;
	const int count = int(line.size());
	for (int i = 0; i < count; i++) {
		out[i] += left_of((line[MIN(count - 1, i + 1)] - line[MAX(0, i - 1)]).normalized()) * widths[i];
	}
	return packed<PackedVector2Array>(out);
}

ShapeCanvas::Clip ShapeCanvas::make_clip(const PackedVector2Array &p_points, bool p_is_cut) const {
	Clip clip;
	clip.is_cut = p_is_cut;
	Line outline = thinned(placed(p_points), true);
	if (!p_is_cut && outline.size() >= 3) {
		// Half the soft edge of the shape it follows belongs to it, or that
		// shape's colour shows as a hairline around everything clipped to it.
		outline = grown(outline, feather * 0.5f);
	}
	Geometry2D *geometry = Geometry2D::get_singleton();
	const auto add = [&](const Line &p_part) {
		const std::vector<Corners> parts = split_convex(p_part);
		for (const Corners &part : parts) {
			std::vector<Vector2> corners;
			for (const int corner : part) {
				corners.push_back(p_part[corner]);
			}
			clip.part_bounds.push_back(bounds_of(corners));
			clip.parts.push_back(corners);
		}
		for (size_t i = 0; !parts.empty() && i < p_part.size(); i++) {
			clip.edges.push_back(p_part[i]);
			clip.edges.push_back(p_part[(i + 1) % p_part.size()]);
		}
	};
	if (outline.size() >= 3) {
		add(outline);
		if (clip.parts.empty()) {
			const TypedArray<PackedVector2Array> parts = geometry->merge_polygons(packed<PackedVector2Array>(outline), PackedVector2Array());
			for (int i = 0; i < parts.size(); i++) {
				if (!geometry->is_polygon_clockwise(parts[i])) {
					add(unpacked(parts[i]));
				}
			}
		}
		clip.bounds = bounds_of(outline);
	}
	return clip;
}

// A closed outline with every point moved `p_by` out.
ShapeCanvas::Line ShapeCanvas::grown(const Line &p_points, float p_by) {
	const int count = int(p_points.size());
	const float outward = signed_area(p_points) > 0.0f ? -p_by : p_by;
	Line out(count);
	for (int i = 0; i < count; i++) {
		const Vector2 before = left_of((p_points[i] - p_points[(i + count - 1) % count]).normalized());
		const Vector2 after = left_of((p_points[(i + 1) % count] - p_points[i]).normalized());
		out[i] = p_points[i] + (before + after).normalized() * outward;
	}
	return out;
}

// The soft edge around a filled outline.
void ShapeCanvas::add_ring(const Line &p_points, const Color &p_color) {
	const int count = int(p_points.size());
	if (count < 3 || feather <= 0.0f) {
		return;
	}
	const Color clear(p_color, 0.0f);
	const Line outer = grown(p_points, feather);
	for (int i = 0; i < count; i++) {
		const int next = (i + 1) % count;
		add_quad({ p_points[i], p_color }, { p_points[next], p_color }, { outer[next], clear }, { outer[i], clear });
	}
}

// A round corner or end: a slice of a disc turning by `p_span` from the
// direction `p_from`, with as many sides as the tolerance asks for.
void ShapeCanvas::add_fan(const Vector2 &p_center, float p_radius, const Vector2 &p_from, float p_span, const Color &p_color) {
	const Color clear(p_color, 0.0f);
	const float bend = p_radius > tolerance ? std::acos(1.0f - tolerance / p_radius) : float(Math::PI);
	const float step = CLAMP(bend * 2.0f, SMALLEST_FAN_STEP, LARGEST_FAN_STEP);
	const int sides = MAX(1, int(std::ceil(Math::abs(p_span) / step)));
	const float start = p_from.angle();
	Vector2 b = p_from;
	for (int i = 1; i <= sides; i++) {
		const Vector2 a = b;
		const float angle = start + p_span * i / sides;
		b = Vector2(std::cos(angle), std::sin(angle));
		if (p_radius > 0.0f) {
			add_triangle({ p_center, p_color }, { p_center + a * p_radius, p_color }, { p_center + b * p_radius, p_color });
		}
		add_quad({ p_center + a * p_radius, p_color }, { p_center + b * p_radius, p_color }, { p_center + b * (p_radius + feather), clear }, { p_center + a * (p_radius + feather), clear });
	}
}

void ShapeCanvas::add_triangle(const Vertex &p_a, const Vertex &p_b, const Vertex &p_c) {
	emit({ p_a, p_b, p_c }, 0);
}

void ShapeCanvas::add_quad(const Vertex &p_a, const Vertex &p_b, const Vertex &p_c, const Vertex &p_d) {
	if (gradient == nullptr) {
		const Vertex corners[] = { p_a, p_b, p_c, p_d };
		size_t shown = 0;
		while (shown < clips.size()) {
			const Place place = find_place(clips[shown], corners, 4);
			if (place == HIDDEN) {
				return;
			}
			if (place == CROSSING) {
				break;
			}
			shown++;
		}
		if (shown == clips.size()) {
			append(corners, 4);
			return;
		}
	}
	emit({ p_a, p_b, p_c }, 0);
	emit({ p_a, p_c, p_d }, 0);
}

ShapeCanvas::Place ShapeCanvas::find_place(const Clip &p_clip, const Vertex *p_corners, int p_count) {
	const Place outside = p_clip.is_cut ? SHOWN : HIDDEN;
	Rect2 bounds(p_corners[0].at, Vector2());
	// Tested for lying inside; a corner may be on the border itself.
	Vector2 probe = p_corners[0].at / p_count;
	for (int i = 1; i < p_count; i++) {
		bounds.expand_to(p_corners[i].at);
		probe += p_corners[i].at / p_count;
	}
	if (p_clip.edges.empty() || !p_clip.bounds.intersects(bounds, true)) {
		return outside;
	}
	const Vector2 low = bounds.position, high = bounds.get_end();
	bool is_inside = false;
	for (size_t e = 0; e < p_clip.edges.size(); e += 2) {
		const Vector2 &a = p_clip.edges[e], &b = p_clip.edges[e + 1];
		if ((a.y > probe.y) != (b.y > probe.y) && probe.x < a.x + (b.x - a.x) * (probe.y - a.y) / (b.y - a.y)) {
			is_inside = !is_inside;
		}
		if (MAX(a.x, b.x) < low.x || MIN(a.x, b.x) > high.x || MAX(a.y, b.y) < low.y || MIN(a.y, b.y) > high.y) {
			continue;
		}
		// The border misses the shape when all corners are on one side.
		bool has_left = false, has_right = false;
		for (int i = 0; i < p_count; i++) {
			const float side = (b - a).cross(p_corners[i].at - a);
			has_left = has_left || side > 0.0f;
			has_right = has_right || side < 0.0f;
		}
		if (has_left && has_right) {
			return CROSSING;
		}
	}
	return is_inside != p_clip.is_cut ? SHOWN : HIDDEN;
}

// Passes a convex shape through the clips from `p_clip` on.
void ShapeCanvas::emit(const Shape &p_shape, size_t p_clip) {
	if (p_shape.size() < 3) {
		return;
	}
	if (p_clip == clips.size()) {
		emit_shaded(p_shape);
		return;
	}
	const Clip &clip = clips[p_clip];
	const Place place = find_place(clip, p_shape.data(), int(p_shape.size()));
	if (place != CROSSING) {
		if (place == SHOWN) {
			emit(p_shape, p_clip + 1);
		}
		return;
	}
	Rect2 bounds(p_shape[0].at, Vector2());
	for (const Vertex &vertex : p_shape) {
		bounds.expand_to(vertex.at);
	}
	std::vector<Shape> left = { p_shape };
	for (size_t index = 0; index < clip.parts.size(); index++) {
		if (!bounds.intersects(clip.part_bounds[index], true)) {
			continue;
		}
		const std::vector<Vector2> &part = clip.parts[index];
		std::vector<Shape> rest;
		for (const Shape &shape : left) {
			Shape inside = shape;
			std::vector<Shape> outside;
			for (size_t edge = 0; edge < part.size() && inside.size() >= 3; edge++) {
				const Vector2 inward = left_of(part[(edge + 1) % part.size()] - part[edge]);
				bool is_crossed = false;
				for (const Vertex &vertex : inside) {
					is_crossed = is_crossed || (vertex.at - part[edge]).dot(inward) < 0.0f;
				}
				if (!is_crossed) {
					continue;
				}
				if (clip.is_cut) {
					outside.push_back(cut_half(inside, part[edge], -inward));
				}
				inside = cut_half(inside, part[edge], inward);
			}
			if (!clip.is_cut) {
				emit(inside, p_clip + 1);
			} else if (inside.size() < 3) {
				rest.push_back(shape);
			} else {
				for (const Shape &piece : outside) {
					if (piece.size() >= 3) {
						rest.push_back(piece);
					}
				}
			}
		}
		if (clip.is_cut) {
			left = std::move(rest);
		}
	}
	if (clip.is_cut) {
		for (const Shape &shape : left) {
			emit(shape, p_clip + 1);
		}
	}
}

// Splits a shape where the gradient changes, so colours are exact.
void ShapeCanvas::emit_shaded(const Shape &p_shape) {
	if (gradient == nullptr) {
		append(p_shape.data(), int(p_shape.size()));
		return;
	}
	Shape rest = p_shape;
	for (int i = 0; i <= gradient->offsets.size() && rest.size() >= 3; i++) {
		Shape part = rest;
		if (i < gradient->offsets.size()) {
			const Vector2 stop = gradient->from + gradient->axis / MAX(gradient->axis.length_squared(), 1e-12f) * gradient->offsets[i];
			part = cut_half(rest, stop, -gradient->axis);
			rest = cut_half(rest, stop, gradient->axis);
		}
		for (Vertex &vertex : part) {
			const Color shade = sample(vertex.at);
			vertex.color = Color(shade, shade.a * vertex.color.a);
		}
		if (part.size() >= 3) {
			append(part.data(), int(part.size()));
		}
	}
}

void ShapeCanvas::append(const Vertex *p_corners, int p_count) {
	const int base = int(points.size());
	for (int i = 0; i < p_count; i++) {
		points.push_back(p_corners[i].at);
		colors.push_back(p_corners[i].color);
	}
	for (int i = 1; i + 1 < p_count; i++) {
		indices.push_back(base);
		indices.push_back(base + i);
		indices.push_back(base + i + 1);
	}
}

Color ShapeCanvas::sample(const Vector2 &p_at) const {
	const float t = (p_at - gradient->from).dot(gradient->axis);
	const int last = gradient->offsets.size() - 1;
	if (t <= gradient->offsets[0]) {
		return gradient->colors[0];
	}
	for (int i = 1; i <= last; i++) {
		if (t <= gradient->offsets[i]) {
			return gradient->colors[i - 1].lerp(gradient->colors[i], (t - gradient->offsets[i - 1]) / MAX(gradient->offsets[i] - gradient->offsets[i - 1], 0.00001f));
		}
	}
	return gradient->colors[last];
}

ShapeCanvas::Line ShapeCanvas::placed(const PackedVector2Array &p_points) const {
	Line out = unpacked(p_points);
	for (Vector2 &point : out) {
		point = transform.xform(point);
	}
	return out;
}

void ShapeCanvas::thin_strip(Line &p_left, Line &p_right) const {
	const int count = int(p_left.size());
	Line left, right;
	int kept = 0;
	for (int i = 0; i < count; i++) {
		if (i > 0 && i + 1 < count && i - kept < LONGEST_THINNED && lies_between(p_left, kept, i) && lies_between(p_right, kept, i)) {
			continue;
		}
		left.push_back(p_left[i]);
		right.push_back(p_right[i]);
		kept = i;
	}
	p_left = left;
	p_right = right;
}

// Whether all points after `p_kept` up to `p_last` lie close to the line
// from there to the one after `p_last`.
bool ShapeCanvas::lies_between(const Line &p_points, int p_kept, int p_last) const {
	const Vector2 along = p_points[p_last + 1] - p_points[p_kept];
	const float length = along.length();
	bool is_close = length > MERGE_DISTANCE;
	for (int k = p_kept + 1; k <= p_last && is_close; k++) {
		const Vector2 step = p_points[k] - p_points[p_kept];
		is_close = Math::abs(along.cross(step)) <= tolerance * length && along.dot(step) >= 0.0f && step.length_squared() <= length * length;
	}
	return is_close;
}

ShapeCanvas::Line ShapeCanvas::thinned(const Line &p_points, bool p_closed) const {
	Line out;
	const Vector2 *source = p_points.data();
	const int count = int(p_points.size());
	out.reserve(count);
	int kept = 0;
	for (int i = 0; i < count; i++) {
		if (i > 0 && source[i].distance_to(source[kept]) <= MERGE_DISTANCE) {
			continue;
		}
		if (i > 0 && i + 1 < count && i - kept < LONGEST_THINNED && lies_between(p_points, kept, i)) {
			continue;
		}
		out.push_back(source[i]);
		kept = i;
	}
	while (p_closed && out.size() > 1 && out[0].distance_to(out[out.size() - 1]) <= MERGE_DISTANCE) {
		out.pop_back();
	}
	return out;
}

// The part of a convex shape on the side `p_normal` points to.
ShapeCanvas::Shape ShapeCanvas::cut_half(const Shape &p_shape, const Vector2 &p_origin, const Vector2 &p_normal) {
	Shape out;
	for (size_t i = 0; i < p_shape.size(); i++) {
		const Vertex &a = p_shape[i], &b = p_shape[(i + 1) % p_shape.size()];
		const float side_a = (a.at - p_origin).dot(p_normal), side_b = (b.at - p_origin).dot(p_normal);
		if (side_a >= 0.0f) {
			out.push_back(a);
		}
		if ((side_a > 0.0f && side_b < 0.0f) || (side_a < 0.0f && side_b > 0.0f)) {
			const float t = side_a / (side_a - side_b);
			out.push_back({ a.at.lerp(b.at, t), a.color.lerp(b.color, t) });
		}
	}
	return out;
}

void ShapeCanvas::_bind_methods() {
	ClassDB::bind_method(D_METHOD("set_feather", "feather"), &ShapeCanvas::set_feather);
	ClassDB::bind_method(D_METHOD("get_feather"), &ShapeCanvas::get_feather);
	ClassDB::bind_method(D_METHOD("set_tolerance", "tolerance"), &ShapeCanvas::set_tolerance);
	ClassDB::bind_method(D_METHOD("get_tolerance"), &ShapeCanvas::get_tolerance);
	ClassDB::bind_method(D_METHOD("set_transform", "transform"), &ShapeCanvas::set_transform);
	ClassDB::bind_method(D_METHOD("get_transform"), &ShapeCanvas::get_transform);
	ClassDB::bind_method(D_METHOD("fill", "points", "color"), &ShapeCanvas::fill);
	ClassDB::bind_method(D_METHOD("fill_strip", "left", "right", "color"), &ShapeCanvas::fill_strip);
	ClassDB::bind_method(D_METHOD("fill_gradient", "points", "from", "to", "offsets", "colors"), &ShapeCanvas::fill_gradient);
	ClassDB::bind_method(D_METHOD("fill_glow", "center", "radius", "color"), &ShapeCanvas::fill_glow);
	ClassDB::bind_method(D_METHOD("stroke", "points", "closed", "color", "width"), &ShapeCanvas::stroke);
	ClassDB::bind_method(D_METHOD("stroke_behind", "points", "color", "width"), &ShapeCanvas::stroke_behind);
	ClassDB::bind_method(D_METHOD("stroke_growing", "points", "color", "width", "from", "to"), &ShapeCanvas::stroke_growing);
	ClassDB::bind_method(D_METHOD("stroke_gradient", "points", "closed", "width", "from", "to", "offsets", "colors"), &ShapeCanvas::stroke_gradient);
	ClassDB::bind_method(D_METHOD("push_clip", "points"), &ShapeCanvas::push_clip);
	ClassDB::bind_method(D_METHOD("push_cut", "points"), &ShapeCanvas::push_cut);
	ClassDB::bind_method(D_METHOD("pop_clip", "count"), &ShapeCanvas::pop_clip, DEFVAL(1));
	ClassDB::bind_method(D_METHOD("commit", "item"), &ShapeCanvas::commit);
	ClassDB::bind_method(D_METHOD("make_mesh"), &ShapeCanvas::make_mesh);
	ClassDB::bind_method(D_METHOD("clear"), &ShapeCanvas::clear);
	ClassDB::bind_method(D_METHOD("get_triangle_count"), &ShapeCanvas::get_triangle_count);
	ClassDB::bind_method(D_METHOD("get_points"), &ShapeCanvas::get_points);
	ClassDB::bind_method(D_METHOD("get_indices"), &ShapeCanvas::get_indices);
	ClassDB::bind_static_method("ShapeCanvas", D_METHOD("limb", "a", "b", "ra", "rb", "bulge"), &ShapeCanvas::limb, DEFVAL(0.0f));
	ClassDB::bind_static_method("ShapeCanvas", D_METHOD("smooth", "points", "steps"), &ShapeCanvas::smooth, DEFVAL(4));
	ClassDB::bind_static_method("ShapeCanvas", D_METHOD("offset", "points", "widths"), &ShapeCanvas::offset);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "feather"), "set_feather", "get_feather");
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "tolerance"), "set_tolerance", "get_tolerance");
	ADD_PROPERTY(PropertyInfo(Variant::TRANSFORM2D, "transform"), "set_transform", "get_transform");
}

} // namespace godot
