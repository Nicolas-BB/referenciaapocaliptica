class_name PowerTower
extends Node3D
## The power tower in the middle of the map (W74-A, W75-A): iron bars built by code, a red light
## that blinks and a hum heard only from close by (X247-A). For now it is only seen: the secret
## boss comes later. All of it is local on each PC, and nothing goes through the network.
## The origin is on the ground, in the middle of the tower.

## The outline of the tower, (m over the ground, m from the middle to each side).
const OUTLINE: Array[Vector2] = [
	Vector2(0, 2.6),
	Vector2(6, 2.15),
	Vector2(12, 1.7),
	Vector2(18, 1.3),
	Vector2(23, 0.95),
	Vector2(28, 0.75),
	Vector2(33, 0.6),
	Vector2(38, 0.35),
]
const LEG := 0.22  # m, the bars of the corners
const BAR := 0.1  # m, the ones between them
## The arms that hold the cables, (m over the ground, m to each side).
const ARMS: Array[Vector2] = [Vector2(23, 6.5), Vector2(28, 5.0), Vector2(33, 3.8)]
const FOOT := Vector3(0.7, 3.0, 0.7)  # m: what stops the players in each corner

@export var iron: Material

var _time := 0.0
var _fogged := 0.0  # from 0 to 1: how thick the fog is on this screen

@onready var _picture: Node3D = $Picture
@onready var _light: OmniLight3D = $Picture/Light
@onready var _full_light := _light.light_energy
@onready var _full_range := _light.omni_range
@onready var _glow: MeshInstance3D = $Picture/Glow
@onready var _bulb: MeshInstance3D = $Picture/Bulb


func _ready() -> void:
	var bars := MeshInstance3D.new()
	bars.mesh = _build_bars()
	bars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_picture.add_child(bars)
	for corner in _corners(OUTLINE[0]):
		_add_foot(corner)


func _process(delta: float) -> void:
	_time += delta
	var fog := get_tree().get_first_node_in_group(Fog.GROUP) as Fog
	_fogged = fog.shown if fog != null else 0.0
	_glow.scale = Vector3.ONE * lerpf(1.0, TowerRules.FOG_SIZE, _fogged)
	# With the flashing lights off in the options, it stays lit, like the lamps (X115-A).
	_show(TowerRules.light(_time) if Options.flashing else 1.0)
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var eye := camera.global_position
	var size := TowerRules.nearer(eye.distance_to(global_position), camera.far)
	_picture.global_position = eye + (global_position - eye) * size
	_picture.scale = Vector3.ONE * size
	_light.omni_range = _full_range * size


func _show(light: float) -> void:
	_light.light_energy = _full_light * light
	_glow.visible = light > 0.0
	_glow.transparency = 1.0 - light * lerpf(1.0, TowerRules.FOG_LIGHT, _fogged)
	_bulb.visible = light > 0.3 and _fogged < 0.5


func _build_bars() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level in OUTLINE.size() - 1:
		var low := _corners(OUTLINE[level])
		var high := _corners(OUTLINE[level + 1])
		for corner in 4:
			var next := (corner + 1) % 4
			add_bar(tool, low[corner], high[corner], LEG)
			add_bar(tool, low[corner], high[next], BAR)
			add_bar(tool, low[next], high[corner], BAR)
			add_bar(tool, high[corner], high[next], BAR)
	for arm in ARMS:
		for side: float in [-1.0, 1.0]:
			var tip := Vector3(arm.y * side, arm.x + 0.3, 0)
			for depth: float in [-0.7, 0.7]:
				add_bar(tool, Vector3(0, arm.x, depth), tip, BAR)
				add_bar(tool, Vector3(0, arm.x + 1.6, depth), tip, BAR)
			add_bar(tool, tip, tip + Vector3.DOWN * 1.2, BAR * 1.6)
	add_bar(tool, Vector3(0, OUTLINE[-1].x, 0), Vector3(0, TowerRules.HEIGHT, 0), BAR)
	tool.set_material(iron)
	return tool.commit()


## The four corners of the tower at one level of the [constant OUTLINE], going round.
func _corners(level: Vector2) -> Array[Vector3]:
	var out := level.y
	return [
		Vector3(-out, level.x, -out),
		Vector3(out, level.x, -out),
		Vector3(out, level.x, out),
		Vector3(-out, level.x, out),
	]


## A bar from one point to the other, also for the other towers made of iron.
static func add_bar(tool: SurfaceTool, from: Vector3, to: Vector3, width: float) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(width, width, from.distance_to(to))
	var way := from.direction_to(to)
	var up := Vector3.RIGHT if absf(way.y) > 0.9 else Vector3.UP
	tool.append_from(box, 0, Transform3D(Basis.looking_at(way, up), (from + to) / 2.0))


func _add_foot(corner: Vector3) -> void:
	var box := BoxShape3D.new()
	box.size = FOOT
	var shape := CollisionShape3D.new()
	shape.shape = box
	var body := StaticBody3D.new()
	body.collision_layer = Field.LAYER_WORLD
	body.collision_mask = 0
	body.position = corner * 0.96 + Vector3.UP * FOOT.y / 2.0
	body.add_to_group(WalkMap.SOURCE_GROUP)
	body.add_child(shape)
	add_child(body)
