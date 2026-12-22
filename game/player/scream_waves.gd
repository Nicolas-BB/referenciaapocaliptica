class_name ScreamWaves
extends Node3D
## The waves of the scream of the Deploy, on this PC (X207-A): orange rings that leave the mouth
## of the megaphone, along -Z, and grow up to the end of the cone, clearer and clearer. They go
## with the megaphone, as the cone goes with the crosshair. They only show: the server finds who
## the scream hurts.

const COLOR := Color(1.0, 0.5, 0.1, 0.55)
const COUNT := 5  # rings at once
const TRAVEL_TIME := 0.5  # s of a ring from the mouth to the end of the cone
const MOUTH_RADIUS := 0.09  # m
const THICKNESS := 0.06  # of the radius

var _left := 0.0  # s of the scream still to come: no new ring after it
var _rings: Array[MeshInstance3D] = []
var _ages: Array[float] = []  # s since each ring left the mouth; TRAVEL_TIME: it is not going


func _ready() -> void:
	var mesh := TorusMesh.new()
	mesh.outer_radius = 1.0
	mesh.inner_radius = 1.0 - THICKNESS
	mesh.rings = 32
	mesh.ring_segments = 4
	for index in COUNT:
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = COLOR
		var ring := MeshInstance3D.new()
		ring.mesh = mesh
		ring.material_override = material
		ring.rotation.x = PI / 2.0  # a torus lies on the floor: stand it, facing -Z
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)
		_rings.append(ring)
		_ages.append(TRAVEL_TIME)
	stop()


## Sends rings for [param time] s.
func start(time: float) -> void:
	_left = time
	for index in COUNT:
		_ages[index] = -TRAVEL_TIME * index / COUNT  # one after the other
	set_process(not Network.dedicated)  # nobody sees the screen of a dedicated server


## No more rings, at once (N177-A).
func stop() -> void:
	_left = 0.0
	for index in COUNT:
		_ages[index] = TRAVEL_TIME
		_rings[index].hide()
	set_process(false)


func _process(delta: float) -> void:
	_left -= delta
	var going := false
	for index in COUNT:
		if _ages[index] < TRAVEL_TIME:
			_ages[index] += delta
			if _ages[index] >= TRAVEL_TIME and _left > 0.0:
				_ages[index] -= TRAVEL_TIME
		going = going or _ages[index] < TRAVEL_TIME
		_place(index)
	if not going:
		set_process(false)


func _place(index: int) -> void:
	var ring := _rings[index]
	var way := _ages[index] / TRAVEL_TIME
	ring.visible = way >= 0.0 and way < 1.0
	if not ring.visible:
		return
	var distance := DeployRules.RANGE * way
	ring.position = Vector3.FORWARD * distance
	ring.scale = Vector3.ONE * (MOUTH_RADIUS + DeployRules.cone_radius(distance))
	var material := ring.material_override as StandardMaterial3D
	material.albedo_color = Color(COLOR, COLOR.a * (1.0 - way))
