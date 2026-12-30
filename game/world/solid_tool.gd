class_name SolidTool
extends RefCounted
## Builds one mesh out of colored solids, for the models made by code (X303-A): all of it is drawn
## at once, and any material that reads the color of the vertices works, such as the rusty paint of
## [method BusLook.paint], where the alpha of the color is how much it rusts.

var _tool := SurfaceTool.new()


func _init() -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


## A box with its middle at [param middle], turned by [param turn].
func add_box(middle: Vector3, size: Vector3, color: Color, turn := Basis.IDENTITY) -> void:
	var low: Array[Vector3] = []
	var high: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var half := Vector3(corner.x * size.x, -size.y, corner.y * size.z) / 2.0
		low.append(middle + turn * half)
		high.append(middle + turn * (half + Vector3.UP * size.y))
	add_block(low, high, color)


## A solid with six sides, by the corners of its bottom and of its top, in the same order.
func add_block(low: Array[Vector3], high: Array[Vector3], color: Color) -> void:
	var middle := Vector3.ZERO
	for corner: Vector3 in low + high:
		middle += corner / 8.0
	add_face(low, middle, color)
	add_face(high, middle, color)
	for index in 4:
		var next := (index + 1) % 4
		add_face([low[index], low[next], high[next], high[index]], middle, color)


## A flat face with no dents, that faces away from [param inside].
func add_face(corners: Array[Vector3], inside: Vector3, color: Color) -> void:
	var normal := (corners[2] - corners[0]).cross(corners[1] - corners[0]).normalized()
	var flipped := normal.dot(corners[0] - inside) < 0.0
	_tool.set_normal(-normal if flipped else normal)
	_tool.set_color(color)
	for index in range(1, corners.size() - 1):
		_tool.add_vertex(corners[0])
		_tool.add_vertex(corners[index + 1 if flipped else index])
		_tool.add_vertex(corners[index if flipped else index + 1])


## A round bar from one point to the other, with its [param widths] at each end, in m.
func add_rod(
	from: Vector3, to: Vector3, widths: Vector2, color: Color, sides := 8, capped := true
) -> void:
	var turn := Basis(Quaternion(Vector3.UP, from.direction_to(to)))
	_tool.set_color(color)
	var ends: Array[Array] = [[], []]
	var outs: Array[Vector3] = []
	for side in sides:
		var out := turn * Vector3.RIGHT.rotated(Vector3.UP, side * TAU / sides)
		outs.append(out)
		ends[0].append(from + out * widths.x / 2.0)
		ends[1].append(to + out * widths.y / 2.0)
	for side in sides:
		var next := (side + 1) % sides
		for corner: Vector2i in [
			Vector2i(0, side),
			Vector2i(1, side),
			Vector2i(0, next),
			Vector2i(0, next),
			Vector2i(1, side),
			Vector2i(1, next)
		]:
			_tool.set_normal(outs[corner.y])
			_tool.add_vertex(ends[corner.x][corner.y])
	if capped:
		var middle := (from + to) / 2.0
		for end in ends:
			var corners: Array[Vector3] = []
			corners.assign(end)
			add_face(corners, middle, color)


## A round lump, [param size] m wide on each axis, with few sides.
func add_ball(middle: Vector3, size: Vector3, color: Color, sides := 8) -> void:
	var rings := maxi(2, floori(sides / 2.0))
	_tool.set_color(color)
	for ring in rings:
		for side in sides:
			for corner: Vector2i in [
				Vector2i(0, 0),
				Vector2i(1, 0),
				Vector2i(0, 1),
				Vector2i(0, 1),
				Vector2i(1, 0),
				Vector2i(1, 1)
			]:
				var up := (ring + corner.y) * PI / rings - PI / 2.0
				var turn := (side + corner.x) * TAU / sides
				var out := Vector3(cos(up) * cos(turn), sin(up), cos(up) * sin(turn))
				_tool.set_normal((out / size).normalized())
				_tool.add_vertex(middle + out * size / 2.0)


## One loose triangle, with the [param normal] that the light sees.
func add_triangle(a: Vector3, b: Vector3, c: Vector3, normal: Vector3, color: Color) -> void:
	_tool.set_normal(normal)
	_tool.set_color(color)
	for point: Vector3 in [a, b, c]:
		_tool.add_vertex(point)


## All of it, as one more surface of [param mesh] when there is one.
func commit(material: Material, mesh: ArrayMesh = null) -> ArrayMesh:
	_tool.set_material(material)
	return _tool.commit(mesh)
