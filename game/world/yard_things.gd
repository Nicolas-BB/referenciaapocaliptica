extends StaticBody3D
## The things left in the yard of the gas station (W115-A), each one a scene that uses this script
## with its own [member thing]: only for the looks, but they stop people and shots. Their paint
## rusts like the one of the bus. The origin is on the ground; the front is +Z.

enum Thing { AIR_PUMP, ICE_MACHINE, DRUMS, CAR }

# The alpha of a color is how much the part rusts.
const RED := Color(0.8, 0.16, 0.13, 0.7)
const WHITE := Color(0.88, 0.88, 0.85, 0.75)
const DARK := Color(0.1, 0.1, 0.11, 0.0)
const STEEL := Color(0.55, 0.56, 0.58, 0.6)
const BLUE := Color(0.2, 0.42, 0.72, 0.8)
const GLASS := Color(0.16, 0.2, 0.22, 0.0)
const CAR := Color(0.55, 0.68, 0.66, 1.0)
const RUBBER := Color(0.14, 0.14, 0.15, 0.0)

@export var thing := Thing.AIR_PUMP


func _ready() -> void:
	var tool := SolidTool.new()
	match thing:
		Thing.AIR_PUMP:
			_add_air_pump(tool)
		Thing.ICE_MACHINE:
			_add_ice_machine(tool)
		Thing.DRUMS:
			_add_drums(tool)
		Thing.CAR:
			_add_car(tool)
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(BusLook.paint())
	add_child(picture)


func _add_air_pump(tool: SolidTool) -> void:
	tool.add_box(Vector3.UP * 0.06, Vector3(0.7, 0.12, 0.6), STEEL)
	tool.add_box(Vector3.UP * 0.62, Vector3(0.34, 1.0, 0.28), STEEL)
	tool.add_box(Vector3.UP * 1.4, Vector3(0.56, 0.62, 0.36), RED)
	tool.add_box(Vector3.UP * 1.76, Vector3(0.62, 0.1, 0.42), WHITE)
	tool.add_box(Vector3(0, 1.5, 0.185), Vector3(0.36, 0.2, 0.02), DARK)
	for index in 3:
		tool.add_rod(
			Vector3(-0.13 + index * 0.13, 1.24, 0.17),
			Vector3(-0.13 + index * 0.13, 1.24, 0.205),
			Vector2.ONE * 0.07,
			STEEL,
			8
		)
	# The hose, coiled on its hook, with the end hanging.
	tool.add_box(Vector3(0.33, 1.22, 0), Vector3(0.14, 0.06, 0.08), STEEL)
	for coil in 3:
		var middle := Vector3(0.32 + coil * 0.035, 0.94, 0)
		_add_ring(tool, middle, 0.27 - coil * 0.015)
	tool.add_rod(Vector3(0.4, 0.68, 0.08), Vector3(0.42, 0.24, 0.2), Vector2.ONE * 0.03, DARK, 6)
	tool.add_rod(Vector3(0.42, 0.26, 0.2), Vector3(0.44, 0.12, 0.24), Vector2.ONE * 0.05, STEEL, 6)


static func _add_ring(tool: SolidTool, middle: Vector3, reach: float) -> void:
	for index in 12:
		var from := Vector3(0, cos(index * TAU / 12.0), sin(index * TAU / 12.0))
		var to := Vector3(0, cos((index + 1) * TAU / 12.0), sin((index + 1) * TAU / 12.0))
		tool.add_rod(
			middle + from * reach, middle + to * reach, Vector2.ONE * 0.032, DARK, 6, false
		)


func _add_ice_machine(tool: SolidTool) -> void:
	tool.add_box(Vector3.UP * 0.05, Vector3(1.5, 0.1, 0.7), DARK)
	tool.add_box(Vector3.UP * 0.92, Vector3(1.6, 1.65, 0.8), WHITE)
	tool.add_box(Vector3(0, 1.87, 0.02), Vector3(1.66, 0.42, 0.84), BLUE)
	for side: float in [-1.0, 1.0]:
		var middle := Vector3(side * 0.38, 0.86, 0.42)
		tool.add_box(middle, Vector3(0.7, 1.4, 0.05), STEEL)
		tool.add_box(middle + Vector3(0, 0.1, 0.03), Vector3(0.52, 0.92, 0.02), GLASS)
		tool.add_box(middle + Vector3(-side * 0.29, 0, 0.06), Vector3(0.04, 0.4, 0.05), DARK)
	for index in 5:
		var row := Vector3(0, 0.14 + index * 0.03, 0.41)
		tool.add_box(row, Vector3(1.3, 0.012, 0.03), DARK)


func _add_drums(tool: SolidTool) -> void:
	_add_drum(tool, Transform3D(Basis.IDENTITY, Vector3(-0.35, 0, -0.1)), BLUE)
	_add_drum(tool, Transform3D(Basis.IDENTITY, Vector3(0.32, 0, -0.28)), RED)
	var lying := Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, PI / 2.0)
	_add_drum(tool, Transform3D(lying, Vector3(0.25, 0.29, 0.25)), Color(0.75, 0.6, 0.2, 1.0))


static func _add_drum(tool: SolidTool, place: Transform3D, color: Color) -> void:
	var parts: Array[Vector3] = [
		Vector3(0.0, 0.03, 0.6),
		Vector3(0.03, 0.29, 0.57),
		Vector3(0.29, 0.32, 0.6),
		Vector3(0.32, 0.58, 0.57),
		Vector3(0.58, 0.61, 0.6),
		Vector3(0.61, 0.86, 0.57),
		Vector3(0.86, 0.89, 0.6),
	]
	for part in parts:
		var from := place * (Vector3.UP * part.x)
		tool.add_rod(from, place * (Vector3.UP * part.y), Vector2.ONE * part.z, color, 16)
	var cap := place * Vector3(0.17, 0.89, 0)
	tool.add_rod(cap, cap + place.basis.y * 0.025, Vector2.ONE * 0.07, STEEL, 8)


## A small old car with the hood open and one wheel gone, on bricks.
func _add_car(tool: SolidTool) -> void:
	# In its own space, the front is -Z, like the parked ones.
	_add_slab(tool, [-1.9, 0.62, 0.72], [-0.75, 0.86, 0.79], CAR)
	_add_slab(tool, [-0.75, 0.86, 0.79], [1.45, 0.9, 0.79], CAR)
	_add_slab(tool, [1.45, 0.9, 0.79], [1.9, 0.8, 0.73], CAR)
	# The place of the engine, with the hood up.
	tool.add_box(Vector3(0, 0.79, -1.25), Vector3(1.16, 0.12, 0.86), DARK)
	tool.add_box(Vector3(-0.1, 0.84, -1.25), Vector3(0.6, 0.12, 0.5), STEEL)
	var lifted := Basis(Vector3.RIGHT, 1.05)
	tool.add_box(
		Vector3(0, 0.88, -0.74) + lifted * Vector3(0, 0, -0.52),
		Vector3(1.3, 0.03, 1.04),
		CAR,
		lifted
	)
	tool.add_rod(Vector3(0.5, 0.8, -1.5), Vector3(0.5, 1.5, -1.05), Vector2.ONE * 0.02, STEEL, 5)
	_add_cabin(tool)
	for side: float in [-1.0, 1.0]:
		var wall := side * 0.795
		for z: float in [-0.62, 0.42]:  # the gaps of the door
			tool.add_box(Vector3(wall, 0.6, z), Vector3(0.012, 0.5, 0.014), DARK)
		tool.add_box(Vector3(wall, 0.76, 0.28), Vector3(0.03, 0.035, 0.13), STEEL)
		tool.add_box(Vector3(wall, 0.36, 0), Vector3(0.02, 0.05, 1.7), DARK)
		tool.add_box(Vector3(side * 0.87, 0.98, -0.55), Vector3(0.16, 0.11, 0.05), DARK)
		var lens := GLASS if side < 0.0 else Color(0.8, 0.78, 0.7, 0.0)
		tool.add_rod(
			Vector3(side * 0.52, 0.56, -1.86),
			Vector3(side * 0.52, 0.56, -1.92),
			Vector2.ONE * 0.2,
			lens,
			12
		)
		tool.add_box(
			Vector3(side * 0.58, 0.68, 1.9), Vector3(0.2, 0.18, 0.03), Color(0.5, 0.06, 0.05, 0.1)
		)
		_add_wheel(tool, Vector3(side * 0.68, 0.29, 1.2), side, true)
		_add_wheel(tool, Vector3(side * 0.68, 0.29, -1.22), side, side < 0.0)
	tool.add_box(Vector3(0, 0.55, -1.885), Vector3(0.66, 0.16, 0.03), DARK)
	for z: float in [-1.96, 1.96]:
		tool.add_box(Vector3(0, 0.38, z), Vector3(1.5, 0.13, 0.12), STEEL)
	tool.add_box(Vector3(0, 0.56, 1.92), Vector3(0.4, 0.13, 0.02), Color(0.7, 0.7, 0.68, 0.3))
	for index in 3:
		var brick := Vector3(0.5, 0.05 + index * 0.1, -1.22)
		tool.add_box(brick, Vector3(0.24, 0.09, 0.14), Color(0.55, 0.27, 0.18, 0.0))


## The part of the body from one end to the other: each end is (m along Z, m of its top, half of
## its width).
static func _add_slab(tool: SolidTool, from: Array, to: Array, color: Color) -> void:
	var low: Array[Vector3] = []
	var high: Array[Vector3] = []
	for corner: Array in [[from, -1.0], [from, 1.0], [to, 1.0], [to, -1.0]]:
		var end: Array = corner[0]
		low.append(Vector3(corner[1] * (end[2] - 0.05), 0.3, end[0]))
		high.append(Vector3(corner[1] * end[2], end[1], end[0]))
	tool.add_block(low, high, color)


## Dark windows, with the roof and the pillars in the color of the car.
static func _add_cabin(tool: SolidTool) -> void:
	var low: Array[Vector3] = [
		Vector3(-0.72, 0.86, -0.72),
		Vector3(0.72, 0.86, -0.72),
		Vector3(0.72, 0.86, 1.62),
		Vector3(-0.72, 0.86, 1.62),
	]
	var high: Array[Vector3] = [
		Vector3(-0.58, 1.36, -0.12),
		Vector3(0.58, 1.36, -0.12),
		Vector3(0.58, 1.36, 1.12),
		Vector3(-0.58, 1.36, 1.12),
	]
	tool.add_block(low, high, GLASS)
	tool.add_box(Vector3(0, 1.375, 0.5), Vector3(1.2, 0.05, 1.3), CAR)
	for index in 4:
		tool.add_rod(low[index], high[index], Vector2(0.09, 0.08), CAR, 6)
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * 0.725, 0.86, 0.45)
		tool.add_rod(foot, Vector3(side * 0.585, 1.36, 0.45), Vector2.ONE * 0.08, CAR, 6)


static func _add_wheel(tool: SolidTool, middle: Vector3, side: float, whole: bool) -> void:
	var out := Vector3.RIGHT * side
	var arch := middle + Vector3.UP * 0.06
	tool.add_rod(arch - out * 0.1, arch + out * 0.117, Vector2.ONE * 0.74, DARK, 18)
	if not whole:
		tool.add_rod(middle, middle + out * 0.13, Vector2.ONE * 0.2, STEEL, 10)
		return
	tool.add_rod(middle - out * 0.08, middle + out * 0.13, Vector2.ONE * 0.58, RUBBER, 18)
	tool.add_rod(middle, middle + out * 0.14, Vector2.ONE * 0.34, STEEL, 12)
	tool.add_rod(middle, middle + out * 0.155, Vector2.ONE * 0.12, DARK, 8)
