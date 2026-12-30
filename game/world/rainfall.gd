class_name Rainfall
extends MultiMeshInstance3D
## The rain in the street (RF-57, W68-A): the drops around the camera of this PC and their sound,
## all around in the open and muffled under a roof (X250-A). As strong as it rains in the [Storm];
## how the drops fall is in rainfall.gdshader. Nothing here goes through the network. In the office
## upstairs there is none: there, the rain is on the balcony (see [Rain]).
##
## The drops need to know where the roofs are: a few rays at each frame measure the map around the
## camera, one for each square meter. The origin of the node is on the ground.

const SHADER := preload("res://game/world/rainfall.gdshader")
const COUNT := 2400
const SEED := 57
const CELLS := 20  # m to each side of the picture of the roofs: more than the box of the shader
const RAYS := 12  # at each frame, at most
const SKY := 20.0  # m over the ground: over every roof
const REACH := 10.0  # m around the camera
const CHECK := 0.25  # s between two looks for a roof over the camera
const SOUND_FADE := 0.6  # s from the sound of the open to the one under a roof
## m over the origin: with the camera higher than this, in the office, there is no rain.
const HEIGHT := 4.0

## The sound in the open, and the one under a roof.
@export var open_sound: AudioStreamPlayer
@export var roof_sound: AudioStreamPlayer

var _material := ShaderMaterial.new()
var _roofs := Image.create_empty(CELLS, CELLS, false, Image.FORMAT_RF)
var _picture: ImageTexture
var _measured: Dictionary[Vector2i, Vector2i] = {}  # place in the picture -> square of the map
var _around: Array[Vector2i] = []  # the squares around the camera, the closest first
var _next := 0  # of them, the next one to check
var _middle := Vector2i.MAX  # the square of the camera
var _in_street := false
var _covered := 0.0  # from 0, in the open, to 1, under a roof
var _under_roof := false
var _wait := 0.0

@onready var _open_volume := open_sound.volume_linear
@onready var _roof_volume := roof_sound.volume_linear


func _ready() -> void:
	for x in CELLS:
		for z in CELLS:
			_around.append(Vector2i(x, z) - Vector2i.ONE * floori(CELLS / 2.0))
	_around.sort_custom(
		func(a: Vector2i, b: Vector2i) -> bool: return a.length_squared() < b.length_squared()
	)
	_picture = ImageTexture.create_from_image(_roofs)
	_material.shader = SHADER
	_material.set_shader_parameter(&"ground", global_position.y)
	_material.set_shader_parameter(&"roofs", _picture)
	multimesh = _scatter(COUNT, _material)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(-Vector3.ONE * REACH, Vector3.ONE * 2.0 * REACH)
	visible = false
	Options.changed.connect(_apply_options)
	_apply_options()


## A light PC draws half of the drops (X316-Ok).
func _apply_options() -> void:
	multimesh.visible_instance_count = -1 if Options.details else floori(COUNT / 2.0)


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	_in_street = camera != null and camera.global_position.y < _ground() + HEIGHT
	if not _in_street or Storm.rain_in(get_tree()) == 0.0:
		return
	_measure(camera.global_position)
	_wait -= delta
	if _wait <= 0.0:
		_wait = CHECK
		_under_roof = OpenArea.is_covered(get_world_3d(), camera.global_position)


func _process(delta: float) -> void:
	var amount := Storm.rain_in(get_tree()) if _in_street else 0.0
	visible = amount > 0.0
	_covered = move_toward(_covered, 1.0 if _under_roof else 0.0, delta / SOUND_FADE)
	_play(open_sound, _open_volume * amount * (1.0 - _covered))
	_play(roof_sound, _roof_volume * amount * _covered)
	if not visible:
		return
	_material.set_shader_parameter(&"amount", amount)
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if bus != null:
		var half := Vector3(BusRules.WIDTH, BusRules.HEIGHT, BusRules.LENGTH) / 2.0
		_material.set_shader_parameter(&"into_bus", bus.global_transform.affine_inverse())
		_material.set_shader_parameter(&"bus_half", half)
	var eye := get_viewport().get_camera_3d().global_position
	global_position = Vector3(eye.x, _ground(), eye.z)  # only to be drawn: the shader does the rest


## One drop alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MultiMeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	var picture := MultiMeshInstance3D.new()
	picture.multimesh = _scatter(1, material)
	picture.custom_aabb = AABB(-Vector3.ONE, Vector3.ONE * 2.0)
	return picture


func _ground() -> float:
	return (get_parent() as Node3D).global_position.y


static func _play(sound: AudioStreamPlayer, volume: float) -> void:
	sound.volume_linear = volume
	if volume > 0.0 and not sound.playing:
		sound.play()
	elif volume == 0.0 and sound.playing:
		sound.stop()


## Measures the squares near [param eye] not measured yet, the closest first.
func _measure(eye: Vector3) -> void:
	var middle := Vector2i(floori(eye.x), floori(eye.z))
	if middle != _middle:
		_middle = middle
		_next = 0
	var rays := 0
	while _next < _around.size() and rays < RAYS:
		var square := _middle + _around[_next]
		var place := Vector2i(posmod(square.x, CELLS), posmod(square.y, CELLS))
		_next += 1
		if _measured.get(place, Vector2i.MAX) == square:
			continue
		_measured[place] = square
		_roofs.set_pixelv(place, Color(_height_at(square), 0.0, 0.0))
		rays += 1
	if rays > 0:
		_picture.update(_roofs)


## m from the ground to the highest thing of the map in the middle of [param square]. The bus does
## not count.
func _height_at(square: Vector2i) -> float:
	var top := Vector3(square.x + 0.5, _ground() + SKY, square.y + 0.5)
	var query := PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * (SKY + 1.0), 1)
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if bus != null:
		query.exclude = [bus.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return maxf(0.0, hit.position.y - _ground()) if not hit.is_empty() else 0.0


## Each one only has its own numbers, from 0 to 1: the shader works out its place from them.
static func _scatter(count: int, material: ShaderMaterial) -> MultiMesh:
	var random := RandomNumberGenerator.new()
	random.seed = SEED
	var quad := QuadMesh.new()
	quad.material = material
	var drops := MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.use_custom_data = true
	drops.mesh = quad
	drops.instance_count = count
	for index in count:
		drops.set_instance_transform(index, Transform3D())
		var draw := Color(random.randf(), random.randf(), random.randf())
		drops.set_instance_custom_data(index, draw)
	return drops
