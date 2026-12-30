class_name PowerBoxModel
extends Node3D
## How a [PowerBox] looks (X308-A): an old electric cabinet on a concrete foot, with vents, a coil
## and insulators on top and a door that hangs open when it breaks. The origin is on the ground,
## and the door is on +Z. The lamp is not here, because each box has its own light.

const PAINT := Color(0.46, 0.57, 0.52, 0.45)  # the alpha is how much it rusts
const DOOR := Color(0.52, 0.64, 0.58, 0.45)
const IRON := Color(0.16, 0.17, 0.18, 0.5)
const CONCRETE := Color(0.42, 0.41, 0.39, 0.0)
const CHINA := Color(0.72, 0.66, 0.58, 0.0)
const COPPER := Color(0.6, 0.32, 0.17, 0.2)
const YELLOW := Color(0.9, 0.7, 0.1, 0.3)
const HINGE := Vector3(-0.42, 0.0, 0.33)
const HANGS := -1.9  # radians of the door of a broken one

static var _case: ArrayMesh = null  # shared by all of them, like the one below
static var _leaf: ArrayMesh = null

var broken := false:
	set(value):
		broken = value
		_door.rotation.y = HANGS if broken else 0.0

var _door := MeshInstance3D.new()


func _ready() -> void:
	if _case == null:
		_case = _make_case()
		_leaf = _make_door()
	var picture := MeshInstance3D.new()
	picture.mesh = _case
	add_child(picture)
	_door.mesh = _leaf
	_door.position = HINGE
	add_child(_door)


static func _make_case() -> ArrayMesh:
	var tool := SolidTool.new()
	tool.add_box(Vector3(0, 0.07, 0), Vector3(1.1, 0.14, 0.8), CONCRETE)
	# The walls, with the inside showing when the door is open.
	tool.add_box(Vector3(0, 0.62, -0.28), Vector3(0.94, 0.96, 0.05), PAINT)
	for side: float in [-1.0, 1.0]:
		tool.add_box(Vector3(side * 0.45, 0.62, 0), Vector3(0.05, 0.96, 0.6), PAINT)
		for slot in 5:
			var vent := Vector3(side * 0.48, 0.72 + slot * 0.07, 0)
			tool.add_box(vent, Vector3(0.02, 0.03, 0.4), IRON, Basis(Vector3.BACK, side * -0.5))
	tool.add_box(Vector3(0, 0.17, 0), Vector3(0.94, 0.06, 0.6), PAINT)
	tool.add_box(Vector3(0, 1.24, 0), Vector3(1.02, 0.3, 0.7), PAINT)
	tool.add_box(Vector3(0, 1.41, 0), Vector3(1.08, 0.05, 0.76), IRON)
	# What is inside: a dark board with fuses and a coil.
	tool.add_box(Vector3(0, 0.62, -0.22), Vector3(0.8, 0.8, 0.04), IRON)
	for fuse in 4:
		var at := Vector3(-0.27 + fuse * 0.18, 0.92, -0.16)
		tool.add_box(at, Vector3(0.09, 0.2, 0.1), CHINA)
		tool.add_box(at + Vector3.UP * 0.02, Vector3(0.03, 0.26, 0.06), COPPER)
	for turn in 6:
		var low := Vector3(-0.27 + turn * 0.108, 0.5, -0.02)
		tool.add_rod(low, low + Vector3.RIGHT * 0.07, Vector2.ONE * 0.34, COPPER, 10)
	tool.add_rod(Vector3(-0.36, 0.5, -0.02), Vector3(0.38, 0.5, -0.02), Vector2.ONE * 0.12, IRON)
	# The insulators on top, and the cable from one to the other.
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * 0.28, 1.43, -0.1)
		tool.add_rod(foot, foot + Vector3.UP * 0.3, Vector2(0.07, 0.06), CHINA)
		for ring in 3:
			var at := foot + Vector3.UP * (0.05 + ring * 0.08)
			tool.add_rod(at, at + Vector3.UP * 0.035, Vector2(0.17, 0.1), CHINA)
		tool.add_ball(foot + Vector3.UP * 0.32, Vector3.ONE * 0.08, COPPER)
		tool.add_rod(foot + Vector3.UP * 0.32, Vector3(0, 1.62, -0.1), Vector2.ONE * 0.025, IRON, 6)
		tool.add_rod(
			Vector3(side * 0.5, 0.35, -0.2),
			Vector3(side * 0.62, 0.02, -0.3),
			Vector2.ONE * 0.06,
			IRON
		)
	return tool.commit(BusLook.paint())


## From its hinge, closed along +X.
static func _make_door() -> ArrayMesh:
	var tool := SolidTool.new()
	tool.add_box(Vector3(0.42, 0.64, 0), Vector3(0.84, 0.88, 0.04), DOOR)
	tool.add_box(Vector3(0.42, 0.64, 0.02), Vector3(0.7, 0.74, 0.03), PAINT)
	tool.add_box(Vector3(0.75, 0.62, 0.05), Vector3(0.04, 0.2, 0.05), IRON)
	for height: float in [0.34, 0.94]:
		tool.add_rod(
			Vector3(0, height, 0.02), Vector3(0, height + 0.1, 0.02), Vector2.ONE * 0.05, IRON
		)
	# The sign: a yellow triangle with a dark bolt.
	var middle := Vector3(0.4, 0.68, 0.04)
	var sign_points: Array[Vector3] = []
	for corner in 3:
		sign_points.append(middle + Vector3.UP.rotated(Vector3.BACK, corner * TAU / 3.0) * 0.2)
	tool.add_face(sign_points, Vector3(0.4, 0.68, 0), YELLOW)
	var lift := Vector3.BACK * 0.004
	for part: Array in [
		[Vector2(0.03, 0.1), Vector2(-0.05, -0.02), Vector2(0.02, 0.0)],
		[Vector2(-0.02, 0.0), Vector2(0.05, 0.02), Vector2(-0.03, -0.09)]
	]:
		var bolt: Array[Vector3] = []
		for point: Vector2 in part:
			bolt.append(middle + lift + Vector3(point.x, point.y, 0))
		tool.add_face(bolt, Vector3(0.4, 0.68, 0), IRON)
	return tool.commit(BusLook.paint())
