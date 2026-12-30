class_name DangerSpot
extends MeshInstance3D
## A circle on the ground that warns where something of Fabiano will hurt (N362-A, N363-A): it fills
## up from the middle, and what comes gets there when it is full. A thing thrown is seen on its way;
## the shock rises around the circle at the end. Only a picture on this PC: the server decides who
## it gets.

const SHADER := preload("res://game/world/danger_spot.gdshader")
const LANDS := preload("res://assets/sounds/fabiano_rock.ogg")
const SHOCKS := preload("res://assets/sounds/fabiano_shock.ogg")
const SHOCK_COLOR := Color(0.35, 0.65, 1.0)
const THROWN_COLOR := Color(1.0, 0.5, 0.15)
const LIFT := 0.06  # m over the ground
const AFTER := 0.9  # s it stays after the end, going away
const SOUND_TIME := 2.0  # s after the end, for the sound to finish
const CONCRETE := preload("res://assets/textures/concrete.webp")
const ROCK := Vector3(0.75, 0.55, 0.6)
const RING_TIME := 0.25  # s of the shock before it goes away

static var _chunk: ArrayMesh = null  # shared by all of them

var _time := 0.0
var _seconds := 1.0
var _radius := 1.0
var _from := Vector3.INF
var _done := false
var _material := ShaderMaterial.new()
var _rock: MeshInstance3D = null
var _ring: ElectricRing = null


## One alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	var picture := MeshInstance3D.new()
	picture.mesh = PlaneMesh.new()
	picture.material_override = material
	return picture


## At [param at], on the map, for [param seconds]. With [param from], something flies from there.
func start(at: Vector3, seconds: float, radius: float, from: Vector3) -> void:
	_seconds = seconds
	_radius = radius
	_from = from
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	_material.shader = SHADER
	_material.set_shader_parameter("color", SHOCK_COLOR if from == Vector3.INF else THROWN_COLOR)
	plane.material = _material
	mesh = plane
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	global_position = at + Vector3.UP * LIFT
	if from != Vector3.INF:
		_add_rock()


func _process(delta: float) -> void:
	_time += delta
	var part := clampf(_time / _seconds, 0.0, 1.0)
	if _rock != null:
		_rock.global_position = FabianoRules.arc(_from, global_position, part)
		_rock.rotate_object_local(Vector3(0.6, 0.8, 0.0), 7.0 * delta)
	_material.set_shader_parameter("fill", part)
	if _time < _seconds:
		return
	if not _done:
		_done = true
		_arrive()
	var over := _time - _seconds
	_material.set_shader_parameter("power", maxf(0.0, 1.0 - over / AFTER))
	if _ring != null and over > RING_TIME:
		_ring.lit = false
	if over >= AFTER:
		visible = false
	if over >= SOUND_TIME:
		queue_free()


func _arrive() -> void:
	var sound := AudioStreamPlayer3D.new()
	sound.stream = SHOCKS if _rock == null else LANDS
	sound.pitch_scale = 1.0 if _rock == null else 0.8
	sound.bus = &"Effects"
	sound.unit_size = WorldSoundRules.UNIT_SIZE
	sound.max_distance = WorldSoundRules.RANGE
	add_child(sound)
	sound.play()
	if _rock != null:
		_rock.queue_free()
		_rock = null
	elif Options.flashing:  # else, only the circle goes away
		_ring = ElectricRing.new()
		_ring.fade = 0.15
		add_child(_ring)
		_ring.build(_radius)
		_ring.lit = true


func _add_rock() -> void:
	_rock = make_rock()
	add_child(_rock)
	_rock.global_position = _from


## A chunk of the concrete of the tower, which he also has in his hands before he throws it.
static func make_rock() -> MeshInstance3D:
	if _chunk == null:
		_chunk = _make_chunk()
	var rock := MeshInstance3D.new()
	rock.mesh = _chunk
	return rock


## A ball of few sides, with its corners in and out at random, always the same.
static func _make_chunk() -> ArrayMesh:
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 7
	ball.rings = 3
	var arrays := ball.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		var point := points[index]
		var dent := sin(point.x * 23.0 + point.y * 31.0) * cos(point.z * 27.0)  # same corner, same
		tool.add_vertex(point * ROCK * (1.1 + 0.2 * dent))
	tool.generate_normals()
	var material := StandardMaterial3D.new()
	material.albedo_texture = CONCRETE
	material.uv1_triplanar = true
	material.roughness = 1.0
	tool.set_material(material)
	return tool.commit()
