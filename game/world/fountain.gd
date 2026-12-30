extends StaticBody3D
## The fountain of the square (W105-A), with its jets of water going up and down on each PC. The
## origin is on the ground, in the middle.

const RADIUS := 1.7  # m
const RIM := 0.52  # m from the ground to the top of the edge
const WATER := 0.42
const STONES := 28  # of the edge
const JETS := 6  # around the one in the middle
const JET_AWAY := 0.85  # m
const MOVED_WITHIN := 40.0  # m from the camera
const STONE := Color(0.44, 0.5, 0.42)

@export var water: Material

var _time := 0.0
var _jets: Array[MeshInstance3D] = []


func _ready() -> void:
	var rods := BlockArt.new()
	rods.add(Vector3.UP * 0.19, Vector3(RADIUS * 1.96, 0.38, RADIUS * 1.96), STONE.darkened(0.2))
	rods.add(
		Vector3.UP * (WATER - 0.02),
		Vector3(RADIUS * 1.86, 0.04, RADIUS * 1.86),
		Color(0.1, 0.22, 0.28)
	)
	rods.add(Vector3.UP * 0.5, Vector3(0.7, 0.3, 0.7), STONE)
	rods.build(BlockArt.rod())
	add_child(rods)
	var edge := BlockArt.new()
	for index in STONES:
		var turn := Basis(Vector3.UP, index * TAU / STONES)
		var paint := STONE.lightened(0.08 * (index % 2))
		var size := Vector3(TAU * RADIUS / STONES * 1.04, RIM, 0.24)
		edge.add(turn * Vector3(0, RIM / 2.0, RADIUS - 0.12), size, paint, turn)
	edge.build()
	add_child(edge)
	_add_jet(Vector3.ZERO, 2.0)
	for index in JETS:
		var turn := Basis(Vector3.UP, index * TAU / JETS)
		_add_jet(turn * Vector3(0, 0, JET_AWAY), 1.1)


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_3d()
	if camera == null or camera.global_position.distance_to(global_position) > MOVED_WITHIN:
		return
	for index in _jets.size():
		_jets[index].scale.y = (
			1.0 + 0.16 * sin(_time * 3.1 + index * 1.7) + 0.05 * sin(_time * 11.0)
		)


func _add_jet(place: Vector3, height: float) -> void:
	var drop := CylinderMesh.new()
	drop.top_radius = 0.02
	drop.bottom_radius = 0.075
	drop.height = height
	drop.radial_segments = 7
	drop.rings = 1
	drop.material = water
	# The scale moves it from the ground up.
	var picture := MeshInstance3D.new()
	picture.mesh = drop
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	picture.position = Vector3.UP * height / 2.0
	var jet := MeshInstance3D.new()
	jet.position = place + Vector3.UP * WATER
	jet.add_child(picture)
	add_child(jet)
	_jets.append(jet)
