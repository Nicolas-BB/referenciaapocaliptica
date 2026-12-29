class_name RallyWave
extends Node3D
## The golden wave of the war cry, on this PC (X295-A): a ring on the floor and a low curtain of
## light that leave the player and grow up to the range of the cry, clearer and clearer. It goes
## along with the player, in the bus too.

const SHADER := preload("res://game/player/rally_wave.gdshader")
const HEIGHT := 0.9  # m of the curtain
const LIFT := 0.05  # m over the floor

var _time := RallyRules.WAVE_TIME
var _player: Player = null
var _material: ShaderMaterial = null
var _floor_material: ShaderMaterial = null


func _ready() -> void:
	top_level = true
	_material = _paint(false)
	_floor_material = _paint(true)
	for mesh in _meshes(_material, _floor_material):
		add_child(mesh)
	hide()
	set_process(false)


## Leaves the feet of [param player].
func start(player: Player) -> void:
	_player = player
	_time = 0.0
	_place()
	show()
	set_process(true)


## One for the menu to draw once before the match, for the video card to prepare.
static func sample() -> Node3D:
	var both := Node3D.new()
	for mesh in _meshes(_paint(false), _paint(true)):
		both.add_child(mesh)
	return both


func _process(delta: float) -> void:
	_time += delta
	if _time >= RallyRules.WAVE_TIME or not is_instance_valid(_player):
		hide()
		set_process(false)
		return
	_place()


func _place() -> void:
	global_position = _player.global_position + Vector3.UP * LIFT
	var radius := maxf(0.05, RallyRules.wave_radius(_time))
	scale = Vector3(radius, 1.0, radius)
	var power := 1.0 - _time / RallyRules.WAVE_TIME
	_material.set_shader_parameter("power", power)
	_floor_material.set_shader_parameter("power", power)


## The curtain and the ring, both with a radius of 1 m.
static func _meshes(curtain: Material, ring: Material) -> Array[MeshInstance3D]:
	var tube := CylinderMesh.new()
	tube.top_radius = 1.0
	tube.bottom_radius = 1.0
	tube.height = HEIGHT
	tube.cap_top = false
	tube.cap_bottom = false
	tube.radial_segments = 48
	tube.rings = 0
	tube.material = curtain
	var plane := PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	plane.material = ring
	var meshes: Array[MeshInstance3D] = []
	for mesh: Mesh in [tube, plane]:
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		meshes.append(piece)
	meshes[0].position.y = HEIGHT / 2.0
	return meshes


static func _paint(on_floor: bool) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("on_floor", on_floor)
	return material
