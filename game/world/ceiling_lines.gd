class_name CeilingLines
extends MultiMeshInstance3D
## What hangs from the ceiling of the data center (X258-A): the trays with the cables, over each row
## of cabinets, and the red pipes of the gas, with their nozzles. All of it is one draw for the
## video card, to spare the weak PCs. The origin is on the floor, in the middle of the rows, which
## go along X.

const METAL := Color(0.45, 0.48, 0.52)
const RED := Color(0.7, 0.1, 0.08)
const CABLES: Array[Color] = [
	Color(0.12, 0.35, 0.75), Color(0.8, 0.62, 0.12), Color(0.08, 0.08, 0.1), Color(0.12, 0.35, 0.75)
]
const TRAY_WIDTH := 0.5  # m
const TRAY_HEIGHT := 2.75  # m
const HOLDER_EVERY := 2.5  # m
const NOZZLE_EVERY := 2.4  # m

@export var length := 10.4  # m
@export var ceiling := 3.6  # m
@export var rack_top := 2.2  # m: the cables go down to here
@export var trays: Array[float] = []  # m: the Z of each one
@export var pipes: Array[float] = []  # m: the Z of each one
## Where the pipes come down to the gas cylinders, on the floor.
@export var cylinders := Vector3(-9.4, 1.5, -5.0)

var _places: Array[Transform3D] = []
var _colors: Array[Color] = []


func _ready() -> void:
	for z in trays:
		_add_tray(z)
	for z in pipes:
		_add_pipe(z)
	if not pipes.is_empty():
		_join_pipes()
	var box := BoxMesh.new()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.5
	box.material = material
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.use_colors = true
	all.mesh = box
	all.instance_count = _places.size()
	for index in _places.size():
		all.set_instance_transform(index, _places[index])
		all.set_instance_color(index, _colors[index])
	multimesh = all


func _add_tray(z: float) -> void:
	_add(Vector3(0, TRAY_HEIGHT, z), Vector3(length, 0.03, TRAY_WIDTH), METAL)
	for side: float in [-0.5, 0.5]:
		var edge := Vector3(0, TRAY_HEIGHT + 0.04, z + side * TRAY_WIDTH)
		_add(edge, Vector3(length, 0.1, 0.02), METAL)
	for index in CABLES.size():
		var across := (index + 0.5) / CABLES.size() - 0.5
		var cable_z := z + across * TRAY_WIDTH * 0.8
		_add(Vector3(0, TRAY_HEIGHT + 0.06, cable_z), Vector3(length, 0.07, 0.07), CABLES[index])
		# Each cable goes down into the cabinets somewhere else.
		var down_x := (index + 0.5) / CABLES.size() * length * 0.9 - length * 0.45
		var down := TRAY_HEIGHT + 0.06 - rack_top
		var side := z + signf(across) * (TRAY_WIDTH * 0.5 + 0.05)
		_add(Vector3(down_x, rack_top + down / 2.0, side), Vector3(0.06, down, 0.06), CABLES[index])
	for index in floori(length / HOLDER_EVERY) + 1:
		var x := index * HOLDER_EVERY - length / 2.0 + 0.2
		var tall := ceiling - TRAY_HEIGHT
		_add(Vector3(x, TRAY_HEIGHT + tall / 2.0, z), Vector3(0.03, tall, 0.03), METAL)


func _add_pipe(z: float) -> void:
	var height := ceiling - 0.12
	var start := cylinders.x
	var end := length / 2.0
	_add(Vector3((start + end) / 2.0, height, z), Vector3(end - start, 0.07, 0.07), RED)
	var x := -length / 2.0 + NOZZLE_EVERY / 2.0
	while x < end:
		_add(Vector3(x, height - 0.1, z), Vector3(0.05, 0.14, 0.05), RED)
		_add(Vector3(x, height - 0.19, z), Vector3(0.13, 0.05, 0.13), METAL)
		x += NOZZLE_EVERY


## The pipe across, and the one down to the cylinders.
func _join_pipes() -> void:
	var height := ceiling - 0.12
	var first := minf(pipes.min(), cylinders.z)
	var last := maxf(pipes.max(), cylinders.z)
	var middle := Vector3(cylinders.x, height, (first + last) / 2.0)
	_add(middle, Vector3(0.07, 0.07, last - first + 0.07), RED)
	var tall := height - cylinders.y
	var down := Vector3(cylinders.x, cylinders.y + tall / 2.0, cylinders.z)
	_add(down, Vector3(0.07, tall, 0.07), RED)


func _add(middle: Vector3, size: Vector3, color: Color) -> void:
	_places.append(Transform3D(Basis.from_scale(size), middle))
	_colors.append(color)
