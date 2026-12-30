class_name RoadSign
extends Node3D
## A traffic sign by the road (W117-A), built by code: the speed limit, a curve or the next stop.
## Only for the looks: nobody hits it. The origin is on the ground, and the front looks at +Z.

const FAR := 70.0  # m from the camera
const NAMES: Array[String] = ["Escritório", "Posto", "Central de Dados", "Centro comercial"]
const LIMIT_TEXT := "60"
const TILT := 0.07  # radians, at the most: nobody takes care of them anymore

# The alpha of a color is how much the part rusts.
const STEEL := Color(0.4, 0.4, 0.41, 0.6)
const BACK := Color(0.3, 0.3, 0.31, 0.7)
const RED := Color(0.62, 0.08, 0.07, 0.25)
const WHITE := Color(0.78, 0.78, 0.74, 0.3)
const YELLOW := Color(0.82, 0.58, 0.07, 0.3)
const BLACK := Color(0.04, 0.04, 0.04, 0.0)
const GREEN := Color(0.06, 0.42, 0.22, 0.25)


## Before entering the tree. [param away] is the m of road to the next stop, for the sign of it.
func build(mark: RoadEdgeRules.Mark, away: float) -> void:
	var tool := SolidTool.new()
	match mark.kind:
		RoadEdgeRules.Sign.LIMIT:
			_build_limit(tool)
		RoadEdgeRules.Sign.LEFT:
			_build_curve(tool, -1.0)
		RoadEdgeRules.Sign.RIGHT:
			_build_curve(tool, 1.0)
		RoadEdgeRules.Sign.STOP_AHEAD:
			_build_stop(tool, "%s\n%d m" % [NAMES[mark.stop], roundi(away / 10.0) * 10])
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(BusLook.paint())
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	picture.visibility_range_end = FAR
	add_child(picture)


func _build_limit(tool: SolidTool) -> void:
	_add_post(tool, 0.0, 2.6)
	var middle := Vector3(0, 2.25, 0.05)
	for ring: Array in [[0.0, 0.84, BACK], [0.012, 0.82, RED], [0.024, 0.62, WHITE]]:
		var from: Vector3 = middle + Vector3.BACK * ring[0]
		tool.add_rod(from, from + Vector3.BACK * 0.012, Vector2.ONE * ring[1], ring[2], 20)
	_add_text(LIMIT_TEXT, middle + Vector3.BACK * 0.04, 0.0042, Color(0.03, 0.03, 0.03))


## A yellow sign with an arrow that bends to [param side]: 1 for the right of who reads it.
func _build_curve(tool: SolidTool, side: float) -> void:
	_add_post(tool, 0.0, 2.7)
	var middle := Vector3(0, 2.25, 0.05)
	var corner := Basis(Vector3.BACK, PI / 4.0)
	tool.add_box(middle, Vector3(0.78, 0.78, 0.015), BLACK, corner)
	tool.add_box(middle + Vector3.BACK * 0.008, Vector3(0.72, 0.72, 0.015), YELLOW, corner)
	var front := middle + Vector3.BACK * 0.018
	tool.add_box(front + Vector3(-0.08 * side, -0.13, 0), Vector3(0.09, 0.28, 0.01), BLACK)
	var bend := Basis(Vector3.BACK, -side * PI / 4.0)
	tool.add_box(front + Vector3(0.01 * side, 0.08, 0), Vector3(0.09, 0.27, 0.01), BLACK, bend)
	var head: Array[Vector3] = []
	for point: Vector2 in [Vector2(-0.13, 0), Vector2(0.13, 0), Vector2(0, 0.18)]:
		head.append(front + Vector3(0.08 * side, 0.15, 0.005) + bend * Vector3(point.x, point.y, 0))
	tool.add_face(head, middle + Vector3.FORWARD, BLACK)


func _build_stop(tool: SolidTool, text: String) -> void:
	for side: float in [-0.85, 0.85]:
		_add_post(tool, side, 2.7)
	var middle := Vector3(0, 2.2, 0.05)
	tool.add_box(middle, Vector3(2.6, 1.0, 0.015), WHITE)
	tool.add_box(middle + Vector3.BACK * 0.008, Vector3(2.52, 0.92, 0.015), GREEN)
	_add_text(text, middle + Vector3.BACK * 0.025, 0.0036, Color(0.6, 0.6, 0.57))


func _add_post(tool: SolidTool, side: float, height: float) -> void:
	tool.add_rod(Vector3(side, -0.2, 0), Vector3(side, height, 0), Vector2.ONE * 0.07, STEEL, 6)


func _add_text(text: String, at: Vector3, size: float, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 80
	label.pixel_size = size
	label.outline_size = 0
	label.modulate = color
	label.shaded = false  # the letters of a sign shine back: they can be read in the fog
	label.double_sided = false
	label.position = at
	label.visibility_range_end = FAR
	add_child(label)
