class_name Trails
extends Node3D
## The trodden earth of the trails to the power tower (W78-B), and of the clearing around it. The
## way of each one is in [TowerRules], and the [CornRules] keep it free of corn. It is only a
## picture, on the ground of the [Field]. The origin of the node is on the ground, in the middle
## of the city.

const PIECE := 12  # points of each mesh: it only gets the light of 8 lamps
const ROUGH := 0.35  # m: the edges are not straight
const CIRCLE := 40  # points around the clearing

@export var earth: Material


func _ready() -> void:
	for stop in TowerRules.TRAIL_STOPS:
		var points := TowerRules.trail(stop)
		for first in range(0, points.size() - 1, PIECE):
			_add_strip(points, first, mini(first + PIECE, points.size() - 1))
	_add_clearing()


func _add_strip(points: PackedVector2Array, first: int, last: int) -> void:
	var tool := _begin()
	for index in range(first, last + 1):
		var way := points[mini(index + 1, points.size() - 1)] - points[maxi(index - 1, 0)]
		var side := way.normalized().orthogonal()
		for out: float in [-1.0, 1.0]:
			var width := TowerRules.TRAIL_WIDTH / 2.0 + sin(index * 1.7 + out * 2.0) * ROUGH
			var point := points[index] + side * out * width
			tool.add_vertex(Vector3(point.x, 0.0, point.y))
	for row in last - first:
		for corner: int in [0, 1, 2, 1, 3, 2]:
			tool.add_index(row * 2 + corner)
	_add_picture(tool)


func _add_clearing() -> void:
	var tool := _begin()
	var middle := Vector3(TowerRules.PLACE.x, -0.01, TowerRules.PLACE.y)
	tool.add_vertex(middle)
	for index in CIRCLE:
		var out := Vector2.from_angle(index * TAU / CIRCLE)
		out *= TowerRules.CLEARING - 1.0 + sin(index * 1.7) * ROUGH * 2.0
		tool.add_vertex(middle + Vector3(out.x, 0.0, out.y))
	for index in CIRCLE:
		for corner: int in [0, index + 1, (index + 1) % CIRCLE + 1]:
			tool.add_index(corner)
	_add_picture(tool)


func _begin() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	tool.set_material(earth)
	return tool


func _add_picture(tool: SurfaceTool) -> void:
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit()
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)
