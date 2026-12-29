extends RefCounted
## Builds the 3D guns made by code (X284-Ok), for the script build_weapons.gd: outlines cut from a
## block, turned pieces and bent strips, with rounded edges, each one in a material.
## Everything comes in millimetres, and the mesh is in metres. The outline of a side is drawn as
## "forward up, forward up...": forward is -Z in the game, and the thickness goes to both sides of
## the middle, along X.

const MM := 0.001  # m
const SMOOTH_DEG := 42.0  # a softer corner of an outline than this looks round

## The triangles of each material, by its name.
var _tools: Dictionary[StringName, SurfaceTool] = {}


## A block with the side [param outline], [param width] thick, with the edges rounded by
## [param edge] in [param steps] cuts, moved [param shift] to the right. The corners of the outline
## are cut [param softness] times, to look round.
func side(
	material: StringName,
	outline: String,
	width: float,
	edge := 1.0,
	steps := 1,
	shift := 0.0,
	softness := 0
) -> void:
	_side(material, points_of(outline), width, edge, steps, shift, softness)


## A block whose front is [param outline], drawn as "right up", a text or points, that goes from
## [param back] to [param end] forward: the cylinder of a revolver, a handguard.
func front(
	material: StringName,
	outline: Variant,
	back: float,
	end: float,
	edge := 1.0,
	steps := 1,
	softness := 0
) -> void:
	var points: PackedVector2Array = points_of(outline) if outline is String else outline
	var middle := (back + end) / 2.0
	var place := func(point: Vector2, depth: float) -> Vector3:
		return Vector3(point.x, point.y, -(middle + depth))
	_prism(material, points, end - back, edge, steps, softness, place)


## A box from its middle, as (right, up, forward), and its size in the same order.
func box(material: StringName, middle: Vector3, size: Vector3, edge := 1.0) -> void:
	var half := Vector2(size.z, size.y) / 2.0
	var center := Vector2(middle.z, middle.y)
	var outline := PackedVector2Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		outline.append(center + corner * half)
	_side(material, outline, size.x, edge, 1, middle.x, 0)


## A piece turned around a line that goes forward, at [param center] (right, up). The
## [param rings] are drawn as "forward radius".
func turned(material: StringName, center: Vector2, rings: String, sides := 20) -> void:
	var points := points_of(rings)
	for index in points.size() - 1:
		var from := points[index]
		var to := points[index + 1]
		# The way out of the piece, leaning back or forward where it gets thinner or thicker.
		var lean := Vector2(from.y - to.y, to.x - from.x).normalized()
		for step in sides:
			var corners: Array[Vector3] = []
			var normals: Array[Vector3] = []
			for corner: Array in [[from, step], [to, step], [to, step + 1], [from, step + 1]]:
				var ring: Vector2 = corner[0]
				var out := Vector2.from_angle(TAU * corner[1] / sides)
				var spot := center + out * ring.y
				corners.append(Vector3(spot.x, spot.y, -ring.x))
				normals.append(Vector3(out.x * lean.y, out.y * lean.y, -lean.x))
			_quad(material, corners, normals)


## A round pin or screw across the gun, at [param center] (forward, up), [param width] long.
func pin(material: StringName, center: Vector2, radius: float, width: float, shift := 0.0) -> void:
	var outline := PackedVector2Array()
	for step in 14:
		outline.append(center + Vector2.from_angle(TAU * step / 14.0) * radius)
	_side(material, outline, width, radius * 0.15, 1, shift, 0)


## A strip [param thickness] thick that follows a soft [param path], as a trigger guard.
func strip(
	material: StringName, path: String, thickness: float, width: float, shift := 0.0
) -> void:
	_side(material, _along(path, thickness), width, thickness * 0.2, 1, shift, 0)


## A strip lying flat, as the bow of a crossbow: the soft [param path] is drawn as "right forward",
## and it goes from [param bottom] to [param top].
func flat_strip(
	material: StringName, path: String, thickness: float, bottom: float, top: float
) -> void:
	var middle := (bottom + top) / 2.0
	var place := func(point: Vector2, depth: float) -> Vector3:
		return Vector3(point.x, middle + depth, -point.y)
	_prism(material, _along(path, thickness), top - bottom, thickness * 0.2, 1, 0, place)


## The outline of a line [param thickness] thick that follows a soft [param path].
func _along(path: String, thickness: float) -> PackedVector2Array:
	var points := _soften(points_of(path), 2, true)
	var outline := PackedVector2Array()
	var lower := PackedVector2Array()
	for index in points.size():
		var before := points[maxi(index - 1, 0)]
		var after := points[mini(index + 1, points.size() - 1)]
		var across := (after - before).normalized().orthogonal() * thickness / 2.0
		outline.append(points[index] + across)
		lower.append(points[index] - across)
	lower.reverse()
	outline.append_array(lower)
	return outline


## "10 20, 30 40" as points.
static func points_of(text: String) -> PackedVector2Array:
	var points := PackedVector2Array()
	for part in text.split(","):
		var numbers := part.strip_edges().split_floats(" ", false)
		points.append(Vector2(numbers[0], numbers[1]))
	return points


## How many triangles there are; only before [method build].
func triangles() -> int:
	var total := 0
	for tool: SurfaceTool in _tools.values():
		total += floori(tool.commit_to_arrays()[Mesh.ARRAY_VERTEX].size() / 3.0)
	return total


## The gun, with one surface for each of the [param materials] it uses.
func build(materials: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for material in _tools:
		_tools[material].index()
		_tools[material].commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, materials[material])
		mesh.surface_set_name(mesh.get_surface_count() - 1, material)
	return mesh


func _side(
	material: StringName,
	outline: PackedVector2Array,
	width: float,
	edge: float,
	steps: int,
	shift: float,
	softness: int
) -> void:
	var place := func(point: Vector2, depth: float) -> Vector3:
		return Vector3(depth + shift, point.y, -point.x)
	_prism(material, outline, width, edge, steps, softness, place)


## A solid between two equal faces, [param width] apart. [param place] says where a point of the
## outline is, at a depth from the middle.
func _prism(
	material: StringName,
	outline: PackedVector2Array,
	width: float,
	edge: float,
	steps: int,
	softness: int,
	place: Callable
) -> void:
	if Geometry2D.is_polygon_clockwise(outline):
		outline.reverse()
	# Each loop is the outline a little smaller and a little farther, up to the face. The corners
	# are cut after that, or the small ones would cross.
	var loops: Array[PackedVector2Array] = []
	var depths: Array[float] = []
	var leans: Array[float] = []  # of the normals, from the side (0) to the face (90°)
	for step in steps + 1:
		var angle := PI / 2.0 * step / steps
		loops.append(_soften(_shrink(outline, edge * (1.0 - cos(angle))), softness))
		depths.append(width / 2.0 - edge * (1.0 - sin(angle)))
		leans.append(angle)
	for index in loops[0].size():
		_wall(material, [loops[0], loops[0]], [-depths[0], depths[0]], index, [0.0, 0.0], place)
		for step in steps:
			for face: float in [1.0, -1.0]:
				var ends := [depths[step] * face, depths[step + 1] * face]
				var lean := [leans[step] * face, leans[step + 1] * face]
				_wall(material, [loops[step], loops[step + 1]], ends, index, lean, place)
	_caps(material, loops[-1], depths[-1], place)


## One strip of a side of a prism, from the point [param index] of its outline to the next one,
## between two [param loops] at two [param depths], with the normals leaning from the side to the
## face by the two angles of [param lean].
func _wall(
	material: StringName, loops: Array, depths: Array, index: int, lean: Array, place: Callable
) -> void:
	var next: int = (index + 1) % loops[0].size()
	var out := _normals_of(loops[0], index)
	var corners: Array[Vector3] = [
		place.call(loops[0][index], depths[0]),
		place.call(loops[1][index], depths[1]),
		place.call(loops[1][next], depths[1]),
		place.call(loops[0][next], depths[0]),
	]
	var zero: Vector3 = place.call(Vector2.ZERO, 0.0)
	var normals: Array[Vector3] = []
	for corner: Array in [[0, 0], [0, 1], [1, 1], [1, 0]]:
		var angle: float = lean[corner[1]]
		normals.append((place.call(out[corner[0]] * cos(angle), sin(angle)) - zero).normalized())
	_quad(material, corners, normals)


## The two faces of a prism.
func _caps(material: StringName, loop: PackedVector2Array, depth: float, place: Callable) -> void:
	var zero: Vector3 = place.call(Vector2.ZERO, 0.0)
	var picks := Geometry2D.triangulate_polygon(loop)
	assert(not picks.is_empty(), "This outline crosses itself.")
	for face: float in [1.0, -1.0]:
		var normal: Vector3 = (place.call(Vector2.ZERO, face) - zero).normalized()
		for start in range(0, picks.size(), 3):
			var corners: Array[Vector3] = []
			for offset in 3:
				corners.append(place.call(loop[picks[start + offset]], depth * face))
			_triangle(material, corners, [normal, normal, normal] as Array[Vector3])


## The normals at the two ends of the side that starts at [param index]: shared with the side
## before or after it on a soft corner, its own on a hard one.
func _normals_of(outline: PackedVector2Array, index: int) -> Array[Vector2]:
	var count := outline.size()
	var own := _out(outline, index)
	var before := _out(outline, (index - 1 + count) % count)
	var after := _out(outline, (index + 1) % count)
	var limit := deg_to_rad(SMOOTH_DEG)
	return [
		(own + before).normalized() if absf(own.angle_to(before)) < limit else own,
		(own + after).normalized() if absf(own.angle_to(after)) < limit else own,
	]


## The way out of the side that starts at [param index], in an outline drawn anticlockwise.
func _out(outline: PackedVector2Array, index: int) -> Vector2:
	var along := outline[(index + 1) % outline.size()] - outline[index]
	return Vector2(along.y, -along.x).normalized()


## [param outline] with every side moved in by [param amount], with the same number of points.
func _shrink(outline: PackedVector2Array, amount: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for index in outline.size():
		var own := _out(outline, index)
		var before := _out(outline, (index - 1 + outline.size()) % outline.size())
		var middle := (own + before).normalized()
		result.append(outline[index] - middle * amount / maxf(middle.dot(own), 0.5))
	return result


## [param points] with the corners cut [param times] times. An [param open] path keeps its ends.
func _soften(points: PackedVector2Array, times: int, open := false) -> PackedVector2Array:
	var result := points
	for time in times:
		var next := PackedVector2Array()
		var count := result.size()
		for index in count - 1 if open else count:
			next.append(result[index].lerp(result[(index + 1) % count], 0.25))
			next.append(result[index].lerp(result[(index + 1) % count], 0.75))
		if open:
			next[0] = result[0]
			next[-1] = result[-1]
		result = next
	return result


func _quad(material: StringName, corners: Array[Vector3], normals: Array[Vector3]) -> void:
	for pick: Array in [[0, 1, 2], [0, 2, 3]]:
		var points: Array[Vector3] = []
		var ways: Array[Vector3] = []
		for index: int in pick:
			points.append(corners[index])
			ways.append(normals[index])
		_triangle(material, points, ways)


## One triangle, turned to the side its normals point to. A flat one, with no area, is left out.
func _triangle(material: StringName, corners: Array[Vector3], normals: Array[Vector3]) -> void:
	var facing := (corners[2] - corners[0]).cross(corners[1] - corners[0])
	if facing.length() < 1e-4:
		return
	var order := [0, 1, 2] if facing.dot(normals[0] + normals[1] + normals[2]) > 0.0 else [0, 2, 1]
	if not material in _tools:
		_tools[material] = SurfaceTool.new()
		_tools[material].begin(Mesh.PRIMITIVE_TRIANGLES)
	for index: int in order:
		_tools[material].set_normal(normals[index])
		_tools[material].add_vertex(corners[index] * MM)
