class_name Church
extends StaticBody3D
## The brick church by the road, like the one of Ivaiporã (W107-A): its roof bends up from the back
## to a narrow and tall front, with a cross on the top. It is closed, with the lights on inside. The
## origin is on the ground, in the middle of the place, with the front to +Z.

const BACK := -8.5  # m from the origin, along Z
const FRONT := 6.5
const HALF := Vector2(4.6, 2.1)  # m from the middle to each side, at the back and at the front
const TOP := Vector2(4.4, 13.5)  # m over the ground, at the back and at the front
const BEND := 2.3  # how much the roof bends
const PARTS := 18
## m: higher than this, nothing is solid. It is lower than what an [OpenArea] takes for a roof, or a
## zombie would come out of the ground inside.
const SOLID := 6.5
## The windows of each side: (part of the way to the front, m over the ground, panes).
const WINDOWS: Array[Vector3] = [
	Vector3(0.3, 1.4, 5), Vector3(0.5, 1.6, 7), Vector3(0.68, 1.8, 11), Vector3(0.84, 2.0, 16)
]
const PANE := 0.46  # m
const YARD_CROSS := Vector3(-4.6, 0, 8.6)

const CONCRETE := Color(0.5, 0.49, 0.46)
const WHITE := Color(0.72, 0.71, 0.67)
const DOOR := Color(0.13, 0.075, 0.05)
const IRON := Color(0.12, 0.12, 0.13)
const PANES: Array[Color] = [
	Color(1.0, 0.72, 0.32), Color(0.95, 0.5, 0.2), Color(0.35, 0.5, 0.85), Color(1.0, 0.8, 0.45)
]

@export var brick: Material
@export var roof: Material
@export var glass: Material


func _ready() -> void:
	_add_walls()
	_add_solid()
	var boxes := BlockArt.new()
	var lights := BlockArt.new()
	for side: float in [-1.0, 1.0]:
		_add_side(boxes, lights, side)
	_add_front(boxes, lights)
	_add_yard_cross(boxes)
	boxes.build()
	lights.build()
	lights.material_override = glass
	add_child(boxes)
	add_child(lights)


## m from the middle to the wall, [param part] of the way from the back, 0, to the front, 1.
static func half(part: float) -> float:
	return lerpf(HALF.x, HALF.y, part)


## m from the ground to the roof there.
static func top(part: float) -> float:
	return lerpf(TOP.x, TOP.y, pow(part, BEND))


func _add_walls() -> void:
	var walls := _begin(brick)
	var cover := _begin(roof)
	for index in PARTS:
		var from := index / float(PARTS)
		var to := (index + 1.0) / PARTS
		for side: float in [-1.0, 1.0]:
			var out := Vector3(side, 0, 0)
			var foot := _point(from, side, 0.0)
			var next := _point(to, side, 0.0)
			_add_quad(walls, [foot, next, _point(to, side, 1.0), _point(from, side, 1.0)], out)
		var left := _point(from, -1.0, 1.0)
		var right := _point(from, 1.0, 1.0)
		_add_quad(cover, [left, right, _point(to, 1.0, 1.0), _point(to, -1.0, 1.0)], Vector3.UP)
	for end: float in [0.0, 1.0]:
		var foot := _point(end, -1.0, 0.0)
		var next := _point(end, 1.0, 0.0)
		var out := Vector3.FORWARD if end == 0.0 else Vector3.BACK
		_add_quad(walls, [foot, next, _point(end, 1.0, 1.0), _point(end, -1.0, 1.0)], out)
	for tool: SurfaceTool in [walls, cover]:
		var picture := MeshInstance3D.new()
		picture.mesh = tool.commit()
		add_child(picture)


static func _point(part: float, side: float, height: float) -> Vector3:
	return Vector3(side * half(part), top(part) * height, lerpf(BACK, FRONT, part))


func _begin(material: Material) -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	return tool


## The [param corners] go round; the side seen is the one to [param out].
func _add_quad(tool: SurfaceTool, corners: Array[Vector3], out: Vector3) -> void:
	var normal := (corners[2] - corners[0]).cross(corners[1] - corners[0]).normalized()
	if normal.dot(out) < 0.0:
		normal = -normal
		corners.reverse()
	tool.set_normal(normal)
	for corner: int in [0, 1, 2, 0, 2, 3]:
		tool.add_vertex(corners[corner])


func _add_solid() -> void:
	var points := PackedVector3Array()
	for end: float in [0.0, 1.0]:
		for side: float in [-1.0, 1.0]:
			for height: float in [0.0, SOLID]:
				points.append(Vector3(side * half(end), height, lerpf(BACK, FRONT, end)))
	var prism := ConvexPolygonShape3D.new()
	prism.points = points
	var shape := CollisionShape3D.new()
	shape.shape = prism
	add_child(shape)


func _add_side(boxes: BlockArt, lights: BlockArt, side: float) -> void:
	var from := _point(0.0, side, 0.0)
	var to := _point(1.0, side, 0.0)
	var turn := Basis(Vector3.UP, atan2(to.x - from.x, to.z - from.z))
	var band := Vector3(0.24, 0.9, from.distance_to(to) + 0.1)
	boxes.add((from + to) / 2.0 + Vector3.UP * 0.45, band, CONCRETE, turn)
	for window in WINDOWS:
		var foot := _point(window.x, side, 0.0) + Vector3.UP * window.y
		var height := window.z * PANE
		var middle := foot + Vector3.UP * height / 2.0
		boxes.add(middle, Vector3(0.14, height + 0.2, 0.72), WHITE, turn)
		for pane in int(window.z):
			var at := foot + Vector3.UP * (pane + 0.5) * PANE
			lights.add(at, Vector3(0.2, PANE - 0.06, 0.5), PANES[(pane * 3) % 4], turn)


func _add_front(boxes: BlockArt, lights: BlockArt) -> void:
	var tilted := Basis(Vector3.BACK, PI / 4.0)
	# The frame and the door: a box with a square on its corner on the top makes the pointed arch.
	for layer: Array in [[1.1, 2.4, 0.2, CONCRETE], [0.8, 2.3, 0.28, DOOR]]:
		var wide: float = layer[0]
		var tall: float = layer[1]
		var deep: float = layer[2]
		boxes.add(Vector3(0, tall / 2.0, FRONT), Vector3(wide * 2.0, tall, deep), layer[3])
		var edge := wide * sqrt(2.0)
		boxes.add(Vector3(0, tall, FRONT), Vector3(edge, edge, deep), layer[3], tilted)
	boxes.add(Vector3(0, 1.15, FRONT), Vector3(0.04, 2.3, 0.3), IRON)
	boxes.add(Vector3(0, 0.0, FRONT + 1.0), Vector3(3.6, 0.08, 2.2), CONCRETE.darkened(0.2))
	# The strip of glass over the door, with the cross in front of it.
	boxes.add(Vector3(0, 8.2, FRONT), Vector3(0.95, 7.2, 0.14), WHITE)
	for pane in 14:
		var at := Vector3(0, 4.95 + pane * 0.5, FRONT)
		lights.add(at, Vector3(0.7, 0.44, 0.2), PANES[pane % 4])
	boxes.add(Vector3(0, 9.4, FRONT + 0.12), Vector3(0.12, 2.8, 0.1), IRON)
	boxes.add(Vector3(0, 10.1, FRONT + 0.12), Vector3(1.3, 0.12, 0.1), IRON)
	var peak := Vector3(0, TOP.y, FRONT - 0.5)
	boxes.add(peak + Vector3.UP * 1.0, Vector3(0.14, 2.0, 0.14), IRON)
	boxes.add(peak + Vector3.UP * 1.45, Vector3(1.0, 0.14, 0.14), IRON)


func _add_yard_cross(boxes: BlockArt) -> void:
	boxes.add(YARD_CROSS + Vector3.UP * 0.2, Vector3(1.1, 0.4, 1.1), WHITE)
	boxes.add(YARD_CROSS + Vector3.UP * 2.0, Vector3(0.3, 3.4, 0.3), WHITE)
	boxes.add(YARD_CROSS + Vector3.UP * 2.8, Vector3(1.7, 0.3, 0.28), WHITE)
