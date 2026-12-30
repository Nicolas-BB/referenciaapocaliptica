class_name Breeze
extends MultiMeshInstance3D
## Dry leaves and dust carried by the wind around the camera of this PC (W86-A), under the open sky
## only. Just for the looks: nothing collides and nothing goes through the network. How they move
## is in breeze.gdshader. The origin of the node is on the ground.

const SHADER := preload("res://game/world/breeze.gdshader")
const COUNT := 240
const SEED := 87
const REACH := 9.0  # m around the camera
const CHECK := 0.25  # s between two looks for a roof
const FADE := 1.0  # s to come and to go
## m over the origin: with the camera higher than this, in the office, there is none.
const HEIGHT := 4.0

var _material := ShaderMaterial.new()
var _amount := 0.0
var _outside := false
var _wait := 0.0


func _ready() -> void:
	_material.shader = SHADER
	_material.set_shader_parameter(&"ground", global_position.y)
	multimesh = _scatter(COUNT, _material)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-REACH, -REACH, -REACH), Vector3.ONE * 2.0 * REACH)
	visible = false


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = CHECK
	var camera := get_viewport().get_camera_3d()
	_outside = camera != null and camera.global_position.y < _ground() + HEIGHT
	if _outside:
		_outside = not OpenArea.is_covered(get_world_3d(), camera.global_position)


func _process(delta: float) -> void:
	var blows := _outside and Options.details  # none on a light PC (X316-Ok)
	_amount = move_toward(_amount, 1.0 if blows else 0.0, delta / FADE)
	visible = _amount > 0.0
	if not visible:
		return
	_material.set_shader_parameter(&"amount", _amount)
	var eye := get_viewport().get_camera_3d().global_position
	global_position = Vector3(eye.x, _ground(), eye.z)  # only to be drawn: the shader does the rest


## One leaf alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MultiMeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	var picture := MultiMeshInstance3D.new()
	picture.multimesh = _scatter(1, material)
	picture.custom_aabb = AABB(-Vector3.ONE, Vector3.ONE * 2.0)
	return picture


func _ground() -> float:
	return (get_parent() as Node3D).global_position.y


## Each one only has its own numbers, from 0 to 1: the shader works out its place from them.
static func _scatter(count: int, material: ShaderMaterial) -> MultiMesh:
	var random := RandomNumberGenerator.new()
	random.seed = SEED
	var leaf := QuadMesh.new()
	leaf.size = Vector2(2.0, 2.0)
	leaf.material = material
	var leaves := MultiMesh.new()
	leaves.transform_format = MultiMesh.TRANSFORM_3D
	leaves.use_custom_data = true
	leaves.mesh = leaf
	leaves.instance_count = count
	for index in count:
		leaves.set_instance_transform(index, Transform3D())
		var draw := Color(random.randf(), random.randf(), random.randf())
		leaves.set_instance_custom_data(index, draw)
	return leaves
