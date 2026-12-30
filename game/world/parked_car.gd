class_name ParkedCar
extends StaticBody3D
## An old car that somebody left (X305-A), built by code in three kinds. It stops people, zombies
## and shots, and nobody climbs on it: the zombies could not reach them there. The origin is on the
## ground, in the middle of the car, and the front is -Z.

enum Kind { SMALL, WAGON, PICKUP }

const LAYER_BLOCKERS := 8  # only the players hit it; the shots go through
const BLOCKER_HEIGHT := 6.0  # m
const WIDTH := 1.7  # m
const LENGTHS: Array[float] = [3.8, 4.3, 4.5]  # m of each kind
const BELT := 0.9  # m from the ground to the windows
const FLOOR := 0.28  # m from the ground to the body
const WHEEL := 0.6  # m wide

## The body of each kind, from the front to the back: m along Z, m of its top, half of its width.
const BODIES: Array[Array] = [
	[
		[-1.86, 0.64, 0.68],
		[-1.68, 0.76, 0.77],
		[-0.9, 0.88, 0.81],
		[1.6, 0.92, 0.81],
		[1.86, 0.8, 0.75]
	],
	[
		[-2.11, 0.62, 0.68],
		[-1.93, 0.74, 0.77],
		[-1.0, 0.87, 0.82],
		[1.85, 0.93, 0.82],
		[2.11, 0.84, 0.77]
	],
	[[-2.2, 0.68, 0.72], [-2.04, 0.82, 0.8], [-1.0, 0.92, 0.83], [0.82, 0.94, 0.83]],
]
## The windows of each kind: m along Z where they begin and end, below and then on the roof, and m
## of the roof from the ground.
const CABINS: Array[Array] = [
	[-0.98, 1.78, -0.26, 1.36, 1.4],
	[-1.08, 2.02, -0.34, 1.78, 1.42],
	[-1.06, 0.8, -0.36, 0.62, 1.52],
]
const MIDDLE_PILLARS: Array[Array] = [[0.5], [0.4, 1.25], []]  # m along Z
const AXLES: Array[Vector2] = [Vector2(-1.2, 1.2), Vector2(-1.36, 1.32), Vector2(-1.4, 1.36)]
const BED := Vector3(0.82, 2.2, 0.56)  # m of the back of the pickup: from, to and its floor

# The alpha of a color is how much the part rusts.
const DARK := Color(0.09, 0.09, 0.1, 0.0)
const GLASS := Color(0.15, 0.19, 0.22, 0.0)
const STEEL := Color(0.52, 0.53, 0.55, 0.6)
const RUBBER := Color(0.13, 0.13, 0.14, 0.0)
const LENS := Color(0.8, 0.79, 0.72, 0.0)
const TAIL := Color(0.55, 0.06, 0.05, 0.1)
const AMBER := Color(0.75, 0.38, 0.06, 0.1)
const PLATE := Color(0.72, 0.72, 0.7, 0.3)

static var _meshes: Dictionary[String, ArrayMesh] = {}

@export var kind := Kind.SMALL
@export var paint := Color(0.62, 0.66, 0.64, 0.9)


func _ready() -> void:
	var picture := MeshInstance3D.new()
	picture.mesh = _car(kind, paint)
	add_child(picture)
	var length := LENGTHS[kind]
	var cabin: Array = CABINS[kind]
	add_child(_box(Vector3(0, BELT / 2.0, 0), Vector3(WIDTH, BELT, length)))
	add_child(
		_box(
			Vector3(0, (BELT + cabin[4]) / 2.0, (cabin[2] + cabin[3]) / 2.0),
			Vector3(WIDTH - 0.35, cabin[4] - BELT, cabin[3] - cabin[2] + 0.35)
		)
	)
	var blocker := StaticBody3D.new()
	blocker.collision_layer = LAYER_BLOCKERS
	blocker.collision_mask = 0
	blocker.add_child(
		_box(Vector3.UP * BLOCKER_HEIGHT / 2.0, Vector3(WIDTH, BLOCKER_HEIGHT, length))
	)
	add_child(blocker)


static func _box(middle: Vector3, size: Vector3) -> CollisionShape3D:
	var box := BoxShape3D.new()
	box.size = size
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = middle
	return shape


## The cars that look the same share one mesh.
static func _car(car_kind: Kind, color: Color) -> ArrayMesh:
	var key := "%d %s" % [car_kind, color]
	if not _meshes.has(key):
		var tool := SolidTool.new()
		_add_body(tool, car_kind, color)
		_add_cabin(tool, car_kind, color)
		_add_details(tool, car_kind, color)
		var axles := AXLES[car_kind]
		for side: float in [-1.0, 1.0]:
			_add_wheel(tool, Vector3(side * 0.7, WHEEL / 2.0, axles.x), side)
			_add_wheel(tool, Vector3(side * 0.7, WHEEL / 2.0, axles.y), side)
		_meshes[key] = tool.commit(BusLook.paint())
	return _meshes[key]


## The sides bend: narrower at the bottom and near the windows.
static func _add_body(tool: SolidTool, car_kind: Kind, color: Color) -> void:
	var parts: Array = BODIES[car_kind]
	for index in parts.size() - 1:
		_add_part(tool, parts[index], parts[index + 1], color)
	if car_kind != Kind.PICKUP:
		return
	_add_part(tool, [BED.x, BED.z, 0.83], [BED.y, BED.z, 0.81], color)
	tool.add_box(
		Vector3(0, BED.z + 0.01, (BED.x + BED.y) / 2.0), Vector3(1.5, 0.02, BED.y - BED.x), DARK
	)
	for side: float in [-1.0, 1.0]:
		tool.add_box(
			Vector3(side * 0.79, (BED.z + 0.95) / 2.0, (BED.x + BED.y) / 2.0),
			Vector3(0.07, 0.95 - BED.z, BED.y - BED.x),
			color
		)
	tool.add_box(Vector3(0, (BED.z + 0.95) / 2.0, BED.y - 0.03), Vector3(1.6, 0.39, 0.06), color)


static func _add_part(tool: SolidTool, from: Array, to: Array, color: Color) -> void:
	var rows: Array[Array] = []
	for end: Array in [from, to]:
		var row: Array[Vector3] = []
		for corner: Vector2 in [
			Vector2(end[2] - 0.08, FLOOR),
			Vector2(end[2], lerpf(FLOOR, end[1], 0.5)),
			Vector2(end[2] - 0.05, end[1]),
		]:
			row.append(Vector3(corner.x, corner.y, end[0]))
		rows.append(row)
	var middle := Vector3(0, 0.5, (from[0] + to[0]) / 2.0)
	var across := Vector3(-1, 1, 1)
	for index in 2:
		var side: Array[Vector3] = [
			rows[0][index], rows[0][index + 1], rows[1][index + 1], rows[1][index]
		]
		var other: Array[Vector3] = []
		for corner in side:
			other.append(corner * across)
		tool.add_face(side, middle, color)
		tool.add_face(other, middle, color)
	for index in [0, 2]:  # below and on top
		var flat: Array[Vector3] = [
			rows[0][index], rows[0][index] * across, rows[1][index] * across, rows[1][index]
		]
		tool.add_face(flat, middle, DARK if index == 0 else color)
	for row in rows:
		var end: Array[Vector3] = [
			row[0], row[1], row[2], row[2] * across, row[1] * across, row[0] * across
		]
		tool.add_face(end, middle, color)


## Dark windows, with the roof and the pillars in the color of the car.
static func _add_cabin(tool: SolidTool, car_kind: Kind, color: Color) -> void:
	var cabin: Array = CABINS[car_kind]
	var wide := WIDTH / 2.0 - 0.1
	var narrow := wide - 0.14
	var top: float = cabin[4]
	var low: Array[Vector3] = [
		Vector3(-wide, 0.88, cabin[0]),
		Vector3(wide, 0.88, cabin[0]),
		Vector3(wide, 0.88, cabin[1]),
		Vector3(-wide, 0.88, cabin[1]),
	]
	var high: Array[Vector3] = [
		Vector3(-narrow, top - 0.04, cabin[2]),
		Vector3(narrow, top - 0.04, cabin[2]),
		Vector3(narrow, top - 0.04, cabin[3]),
		Vector3(-narrow, top - 0.04, cabin[3]),
	]
	tool.add_block(low, high, GLASS)
	var eaves: Array[Vector3] = []
	var roof: Array[Vector3] = []
	for corner in high:
		eaves.append(corner * Vector3(1.05, 1, 1) + Vector3.DOWN * 0.01)
		var inner := Vector3(
			corner.x * 0.88, top, lerpf(corner.z, (cabin[2] + cabin[3]) / 2.0, 0.1)
		)
		roof.append(inner)
	tool.add_block(eaves, roof, color)
	for index in 4:
		tool.add_rod(low[index], high[index], Vector2(0.1, 0.085), color, 6)
	for along: float in MIDDLE_PILLARS[car_kind]:
		for side: float in [-1.0, 1.0]:
			tool.add_rod(
				Vector3(side * wide, 0.88, along),
				Vector3(side * narrow, top - 0.04, along),
				Vector2.ONE * 0.085,
				color,
				6
			)


static func _add_details(tool: SolidTool, car_kind: Kind, color: Color) -> void:
	var half := LENGTHS[car_kind] / 2.0
	var doors: Array[float] = [-0.72, 0.5]
	var back := half if car_kind != Kind.PICKUP else half - 0.02
	for side: float in [-1.0, 1.0]:
		var wall := side * 0.795
		for along in doors:
			tool.add_box(Vector3(wall, 0.62, along), Vector3(0.04, 0.5, 0.014), DARK)
		tool.add_box(Vector3(wall, 0.79, 0.36), Vector3(0.05, 0.035, 0.14), STEEL)
		tool.add_box(Vector3(side * 0.79, 0.58, 0), Vector3(0.05, 0.05, half * 1.2), DARK)
		tool.add_box(Vector3(side * 0.88, 0.99, -0.72), Vector3(0.18, 0.12, 0.06), DARK)
		tool.add_box(Vector3(side * 0.5, 0.57, -half + 0.03), Vector3(0.3, 0.16, 0.06), LENS)
		tool.add_box(Vector3(side * 0.68, 0.57, -half + 0.06), Vector3(0.07, 0.14, 0.06), AMBER)
		tool.add_box(Vector3(side * 0.62, 0.68, back - 0.02), Vector3(0.17, 0.2, 0.05), TAIL)
		tool.add_box(Vector3(side * 0.62, 0.55, back - 0.02), Vector3(0.17, 0.06, 0.05), AMBER)
	tool.add_box(Vector3(0, 0.56, -half + 0.03), Vector3(0.66, 0.13, 0.05), DARK)
	for index in 3:
		var row := Vector3(0, 0.52 + index * 0.04, -half + 0.003)
		tool.add_box(row, Vector3(0.64, 0.012, 0.02), STEEL)
	for end: float in [-1.0, 1.0]:
		tool.add_box(Vector3(0, 0.38, end * (half - 0.02)), Vector3(1.52, 0.15, 0.14), DARK)
	tool.add_box(Vector3(0, 0.62, back), Vector3(0.4, 0.13, 0.02), PLATE)
	tool.add_box(Vector3(0, 0.38, -half - 0.055), Vector3(0.4, 0.13, 0.02), PLATE)
	# The gap of the hood.
	var hood := Vector3(0, 0.885, CABINS[car_kind][0] - 0.06)
	tool.add_box(hood, Vector3(1.36, 0.02, 0.02), color.darkened(0.7))


static func _add_wheel(tool: SolidTool, middle: Vector3, side: float) -> void:
	var out := Vector3.RIGHT * side
	var arch := middle + Vector3.UP * 0.05
	tool.add_rod(arch - out * 0.1, arch + out * 0.125, Vector2.ONE * 0.74, DARK, 14)
	tool.add_rod(middle - out * 0.08, middle + out * 0.14, Vector2.ONE * WHEEL, RUBBER, 14)
	tool.add_rod(middle, middle + out * 0.15, Vector2.ONE * 0.36, STEEL, 10)
	tool.add_rod(middle, middle + out * 0.165, Vector2.ONE * 0.13, DARK, 8)
