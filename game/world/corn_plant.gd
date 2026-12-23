class_name CornPlant
extends RefCounted
## The meshes of the dry corn (W64-A), built by code, with no texture: thousands of plants are
## drawn at once, so each one has few triangles. The origin is on the ground.

const HEIGHT := 2.5  # m
const LEAVES := 8
const LEAF_WIDTH := 0.1  # m
const TURN := 2.4  # radians from one leaf to the next one up


## A whole plant, seen from close by: the stalk, leaves that fall to the sides and the tassel.
static func whole() -> ArrayMesh:
	var tool := _begin()
	for side in 3:
		var from := Vector3.RIGHT.rotated(Vector3.UP, side * TAU / 3.0) * 0.022
		var to := Vector3.RIGHT.rotated(Vector3.UP, (side + 1) * TAU / 3.0) * 0.022
		_add_quad(tool, from, to, from * 0.5 + Vector3.UP * HEIGHT, to * 0.5 + Vector3.UP * HEIGHT)
	for leaf in LEAVES:
		var height := lerpf(0.35, HEIGHT - 0.35, leaf / float(LEAVES - 1))
		var length := lerpf(0.75, 0.5, leaf / float(LEAVES - 1))
		_add_leaf(tool, height, leaf * TURN, length, LEAF_WIDTH)
	_add_leaf(tool, HEIGHT - 0.15, 1.0, 0.18, 0.08)
	return tool.commit()


## A few plants in one, seen from further away: thin tips, and wide leaves that fall under them.
static func clump() -> ArrayMesh:
	var tool := _begin()
	for tip in 4:
		var out := Vector3.RIGHT.rotated(Vector3.UP, tip * TURN)
		var across := out.cross(Vector3.UP) * 0.2
		var foot := out * 0.3
		var top := foot + across * 0.5 + Vector3.UP * HEIGHT * (0.88 + 0.05 * tip)
		_add_triangle(tool, foot - across, foot + across, top)
	for leaf in 4:
		var out := Vector3.RIGHT.rotated(Vector3.UP, leaf * TURN + 0.8)
		var across := out.cross(Vector3.UP) * 0.14
		var foot := Vector3.UP * (0.7 + 0.4 * leaf)
		var bend := out * 0.4 + foot + Vector3.UP * 0.35
		var end := out * 0.85 + foot - Vector3.UP * 0.2
		_add_triangle(tool, foot, bend - across, bend + across)
		_add_triangle(tool, bend - across, bend + across, end)
	return tool.commit()


## A piece of the field, seen from afar: two crossed rows of tips.
static func hedge() -> ArrayMesh:
	var tool := _begin()
	for sheet in 2:
		var along := Vector3.RIGHT.rotated(Vector3.UP, sheet * PI / 2.0 + 0.4)
		for tip in 5:
			var middle := along * (tip - 2.0) * 0.5
			var top := (
				middle + along * 0.12 + Vector3.UP * HEIGHT * (0.85 + 0.07 * (tip * 2 % 5) / 2.0)
			)
			_add_triangle(tool, middle - along * 0.42, middle + along * 0.42, top)
	return tool.commit()


static func _begin() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	return tool


## A leaf that goes up from the stalk and falls: two quads and the tip.
static func _add_leaf(
	tool: SurfaceTool, height: float, angle: float, length: float, width: float
) -> void:
	var out := Vector3.RIGHT.rotated(Vector3.UP, angle)
	var across := out.cross(Vector3.UP) * width / 2.0
	var foot := Vector3.UP * height
	var middle := foot + out * length * 0.4 + Vector3.UP * length * 0.35
	var bend := foot + out * length * 0.8 + Vector3.UP * length * 0.15
	var tip := foot + out * length - Vector3.UP * length * 0.35
	_add_quad(tool, foot - across * 0.5, foot + across * 0.5, middle - across, middle + across)
	_add_quad(tool, middle - across, middle + across, bend - across, bend + across)
	_add_triangle(tool, bend - across, bend + across, tip)


static func _add_quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_add_triangle(tool, a, b, c)
	_add_triangle(tool, b, d, c)


static func _add_triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	tool.set_normal((b - a).cross(c - a).normalized())
	for point: Vector3 in [a, b, c]:
		tool.add_vertex(point)
