class_name BusShelter
extends Node3D
## The shelter of a [BusStop] (W116-A): dark metal posts, curved ribs with blue glass between them
## that rise to the side of the street, frosted glass panels and a bench. The origin is on the
## ground, at the first post; the shelter goes to +Z, and the street is the side -X.
## The metal and the roof stop everything; the panels stop people and zombies, not the shots.

const POSTS := 3
const BAY := 2.4  # m between two posts
const LENGTH := BAY * (POSTS - 1)
const BACK := 0.5  # m, where the posts and the panels behind the bench are
const POST_HEIGHT := 2.4
const POST_FOOT := 0.34  # m of the post along X, on the ground
const POST_HEAD := 0.2
const POST_DEPTH := 0.13

const ROOF := Vector2(0.72, -1.25)  # m along X, from its back to its front
const ROOF_LOW := 2.42  # m, at the back
const ROOF_RISE := 0.5
const ROOF_SIDE := 0.3  # m over the first and the last post
const ROOF_PIECES := 6  # of its curve
const RIBS := 10
const RIB_WIDTH := 0.05

const PANEL := Vector2(0.4, 2.15)  # m, from its bottom to its top
const PANEL_FRONT := -0.4  # m along X, where the panels beside the bench end
const FRAME := 0.05
const SEAT := Vector2(0.36, -0.04)  # m along X, from its back to its front
const SEAT_HEIGHT := 0.46
const GAP := 0.14  # m from the middle of a post to what is between two of them

@export var metal: Material
@export var seat: Material
@export var panel_glass: Material
@export var roof_glass: Material
@export var lamp: Material

var _tool: SurfaceTool

@onready var _solid: StaticBody3D = $Solid
@onready var _panels: StaticBody3D = $Panels


func _ready() -> void:
	_begin()
	for index in POSTS:
		_add_post(index * BAY)
	_add_ribs()
	for index in POSTS:
		var frame := AABB(
			Vector3(PANEL_FRONT, PANEL.x, index * BAY - FRAME / 2.0),
			Vector3(BACK - POST_FOOT / 2.0 - PANEL_FRONT, PANEL.y - PANEL.x, FRAME)
		)
		_add_frame(frame, Vector3.AXIS_X)
		_add_shape(_panels, frame)
	for index in POSTS - 1:
		var frame := _back_panel(index)
		_add_frame(frame, Vector3.AXIS_Z)
		_add_shape(_panels, frame)
		for leg: float in [0.35, BAY - 0.35]:
			var middle := (SEAT.x + SEAT.y) / 2.0
			_add_box(AABB(Vector3(middle - 0.03, 0, index * BAY + leg), Vector3(0.06, 0.42, 0.06)))
	_finish(metal, true)

	_begin()
	for index in POSTS - 1:
		var bench := AABB(
			Vector3(SEAT.y, SEAT_HEIGHT - 0.05, index * BAY + GAP),
			Vector3(SEAT.x - SEAT.y, 0.05, BAY - 2.0 * GAP)
		)
		for plank in 3:
			var wide := bench.size.x / 3.0
			var corner := bench.position + Vector3.RIGHT * wide * plank
			_add_box(AABB(corner, Vector3(wide - 0.015, 0.05, bench.size.z)))
		_add_shape(_solid, AABB(bench.position * Vector3(1, 0, 1), bench.size + Vector3.UP * 0.41))
	_finish(seat, true)

	_begin()
	for index in POSTS:
		_add_sheet(
			Vector3(PANEL_FRONT, PANEL.x, index * BAY),
			Vector3(BACK - POST_FOOT / 2.0 - PANEL_FRONT, 0, 0),
			Vector3(0, PANEL.y - PANEL.x, 0)
		)
	for index in POSTS - 1:
		var frame := _back_panel(index)
		_add_sheet(
			Vector3(BACK, PANEL.x, frame.position.z),
			Vector3(0, 0, frame.size.z),
			Vector3(0, PANEL.y - PANEL.x, 0)
		)
	_finish(panel_glass, false)

	_begin()
	var along := Vector3(0, 0, LENGTH + 2.0 * ROOF_SIDE)
	for piece in ROOF_PIECES:
		var from := _roof_point(float(piece) / ROOF_PIECES)
		var to := _roof_point(float(piece + 1) / ROOF_PIECES)
		_add_sheet(from - Vector3(0, 0.02, ROOF_SIDE), to - from, along)
	_finish(roof_glass, false)
	_add_roof_shape()

	_begin()
	for index in POSTS - 1:
		_add_box(AABB(Vector3(0.06, 2.36, index * BAY + 0.5), Vector3(0.09, 0.05, BAY - 1.0)))
	_finish(lamp, false)


## The panel behind the bench, between two posts.
func _back_panel(index: int) -> AABB:
	return AABB(
		Vector3(BACK - FRAME / 2.0, PANEL.x, index * BAY + GAP),
		Vector3(FRAME, PANEL.y - PANEL.x, BAY - 2.0 * GAP)
	)


## The top of the roof, from 0, at its back, to 1, over the edge of the sidewalk.
static func _roof_point(share: float) -> Vector3:
	var height := ROOF_LOW + ROOF_RISE * (1.0 - pow(1.0 - share, 1.6))
	return Vector3(lerpf(ROOF.x, ROOF.y, share), height, 0.0)


## How tall a rib is there: thick over the post, thin at its ends.
static func _rib_height(share: float) -> float:
	return 0.05 + 0.2 * sin(PI * pow(share, 0.45))


func _add_post(z: float) -> void:
	var foot := Vector3(POST_FOOT, 0, POST_DEPTH) / 2.0
	var head := Vector3(POST_HEAD, 0, POST_DEPTH) / 2.0
	var top := Vector3(BACK, POST_HEIGHT, z)
	_add_block(_floor_corners(Vector3(BACK, 0, z), foot), _floor_corners(top, head))
	_add_box(AABB(Vector3(BACK - 0.23, 0, z - 0.13), Vector3(0.46, 0.03, 0.26)))
	_add_shape(
		_solid,
		AABB(
			Vector3(BACK - POST_FOOT / 2.0, 0, z - POST_DEPTH / 2.0),
			Vector3(POST_FOOT, POST_HEIGHT, POST_DEPTH)
		)
	)


func _add_ribs() -> void:
	var half := Vector3(0, 0, RIB_WIDTH / 2.0)
	for index in RIBS:
		var z := lerpf(-ROOF_SIDE, LENGTH + ROOF_SIDE, float(index) / (RIBS - 1))
		for piece in ROOF_PIECES:
			var share := float(piece) / ROOF_PIECES
			var next := float(piece + 1) / ROOF_PIECES
			var from := _roof_point(share) + Vector3(0, 0, z)
			var to := _roof_point(next) + Vector3(0, 0, z)
			var low := from + Vector3.DOWN * _rib_height(share)
			var next_low := to + Vector3.DOWN * _rib_height(next)
			_add_block(
				[low - half, low + half, next_low + half, next_low - half],
				[from - half, from + half, to + half, to - half]
			)
	for share: float in [0.0, 1.0]:
		var edge := _roof_point(share) - Vector3(0.03, 0.07, ROOF_SIDE + RIB_WIDTH / 2.0)
		_add_box(AABB(edge, Vector3(0.06, 0.08, LENGTH + 2.0 * ROOF_SIDE + RIB_WIDTH)))


## The four bars around a panel that goes along [param axis].
func _add_frame(frame: AABB, axis: Vector3.Axis) -> void:
	var bar := frame.size
	bar.y = FRAME
	_add_box(AABB(frame.position, bar))
	_add_box(AABB(frame.position + Vector3.UP * (frame.size.y - FRAME), bar))
	var side := frame.size
	side[axis] = FRAME
	var across := Vector3.ZERO
	across[axis] = frame.size[axis] - FRAME
	_add_box(AABB(frame.position, side))
	_add_box(AABB(frame.position + across, side))


func _add_roof_shape() -> void:
	var from := _roof_point(0.0)
	var to := _roof_point(1.0)
	var box := BoxShape3D.new()
	box.size = Vector3(from.distance_to(to), 0.08, LENGTH + 2.0 * ROOF_SIDE)
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = (from + to) / 2.0 + Vector3(0, 0, LENGTH / 2.0)
	shape.rotation.z = atan((from.y - to.y) / (from.x - to.x))
	_solid.add_child(shape)


static func _add_shape(body: StaticBody3D, place: AABB) -> void:
	var box := BoxShape3D.new()
	box.size = place.size
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = place.get_center()
	body.add_child(shape)


func _begin() -> void:
	_tool = SurfaceTool.new()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)


func _finish(material: Material, shadow: bool) -> void:
	var picture := MeshInstance3D.new()
	picture.mesh = _tool.commit()
	picture.material_override = material
	if not shadow:
		picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


static func _floor_corners(middle: Vector3, half: Vector3) -> Array[Vector3]:
	return [
		middle + Vector3(-half.x, 0, -half.z),
		middle + Vector3(half.x, 0, -half.z),
		middle + Vector3(half.x, 0, half.z),
		middle + Vector3(-half.x, 0, half.z),
	]


func _add_box(place: AABB) -> void:
	var half := place.size / 2.0
	var low := place.get_center() + Vector3.DOWN * half.y
	_add_block(_floor_corners(low, half), _floor_corners(low + Vector3.UP * place.size.y, half))


## A solid with six sides, by the corners of its bottom and of its top, in the same order.
func _add_block(low: Array[Vector3], high: Array[Vector3]) -> void:
	var middle := Vector3.ZERO
	for corner: Vector3 in low + high:
		middle += corner / 8.0
	_add_side(low, middle)
	_add_side(high, middle)
	for index in 4:
		var next := (index + 1) % 4
		_add_side([low[index], low[next], high[next], high[index]], middle)


## One side of a solid, that faces away from its [param middle].
func _add_side(corners: Array[Vector3], middle: Vector3) -> void:
	var normal := (corners[2] - corners[0]).cross(corners[1] - corners[0]).normalized()
	var order := [0, 1, 2, 0, 2, 3]
	if normal.dot(corners[0] - middle) < 0.0:
		normal = -normal
		order.reverse()
	_tool.set_normal(normal)
	for index: int in order:
		_tool.add_vertex(corners[index])


## A thin sheet of glass, seen from both sides by its material.
func _add_sheet(corner: Vector3, side: Vector3, other: Vector3) -> void:
	_tool.set_normal(other.cross(side).normalized())
	for point: Vector3 in [Vector3.ZERO, side, side + other, Vector3.ZERO, side + other, other]:
		_tool.add_vertex(corner + point)
