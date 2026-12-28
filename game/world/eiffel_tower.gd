class_name EiffelTower
extends Node3D
## The copy of the Eiffel Tower of Ivaiporã, a bit smaller than the real one of the city (W103-A,
## W104-A): iron bars built by code, with strings of golden lights. It stands on four feet, and
## whoever passes under it finds the stage. Any map may have one. Like the [PowerTower], it is seen
## from afar, and in the fog only as a weak stain. The origin is on the ground, in the middle.

const HEIGHT := 20.0  # m
## The outline over the first floor, (m over the ground, m from the middle to each side).
const OUTLINE: Array[Vector2] = [
	Vector2(3.6, 2.15),
	Vector2(5.2, 1.6),
	Vector2(6.8, 1.2),
	Vector2(8.6, 0.92),
	Vector2(10.6, 0.7),
	Vector2(12.6, 0.54),
	Vector2(14.6, 0.42),
	Vector2(16.4, 0.34),
]
## The four feet, from the ground to the first floor: (m over the ground, m from the middle of the
## tower to the outer side, m of width).
const FEET: Array[Vector3] = [
	Vector3(0.0, 3.6, 0.95),
	Vector3(1.2, 3.02, 0.88),
	Vector3(2.4, 2.54, 0.8),
	Vector3(3.6, 2.15, 0.7)
]
const LEG := 0.1  # m, the bars of the corners
const BAR := 0.05  # m, the ones between them
const ARCH_FROM := 1.5  # m over the ground
const ARCH_TOP := 3.3
const ARCH_PARTS := 10
## m: over the ground, from the middle to each side, and how thick.
const FLOORS: Array[Vector3] = [Vector3(3.6, 2.5, 0.35), Vector3(6.8, 1.45, 0.25)]
const LIGHTS := 0.07  # m, the strings of lights

@export var iron: Material
@export var lights: Material

var _strings := MeshInstance3D.new()

@onready var _picture: Node3D = $Picture
@onready var _glow: MeshInstance3D = $Picture/Glow


func _ready() -> void:
	var bars := MeshInstance3D.new()
	bars.mesh = _build(_add_iron, iron)
	bars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_picture.add_child(bars)
	_strings.mesh = _build(_add_lights, lights)
	_strings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_picture.add_child(_strings)


func _process(_delta: float) -> void:
	var fog := get_tree().get_first_node_in_group(Fog.GROUP) as Fog
	var fogged := fog.shown if fog != null else 0.0
	_glow.scale = Vector3.ONE * lerpf(1.0, TowerRules.FOG_SIZE, fogged)
	_glow.transparency = 1.0 - lerpf(1.0, TowerRules.FOG_LIGHT, fogged)
	_strings.visible = fogged < 0.5
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var eye := camera.global_position
	var size := TowerRules.nearer(eye.distance_to(global_position), camera.far)
	_picture.global_position = eye + (global_position - eye) * size
	_picture.scale = Vector3.ONE * size


func _build(add: Callable, material: Material) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	add.call(tool)
	tool.set_material(material)
	return tool.commit()


func _add_iron(tool: SurfaceTool) -> void:
	for turn in 4:
		for level in FEET.size() - 1:
			_add_lattice(tool, _foot(FEET[level], turn), _foot(FEET[level + 1], turn))
		_add_arch(tool, turn)
	for level in OUTLINE.size() - 1:
		_add_lattice(tool, _square(OUTLINE[level]), _square(OUTLINE[level + 1]))
	for storey in FLOORS:
		_add_block(tool, storey.x, storey.y, storey.z)
	_add_block(tool, OUTLINE[-1].x, 0.55, 0.12)
	_add_block(tool, OUTLINE[-1].x + 0.5, 0.34, 0.9)
	_add_block(tool, OUTLINE[-1].x + 1.05, 0.5, 0.1)
	var top := Vector3(0, OUTLINE[-1].x + 1.1, 0)
	for corner in _square(Vector2(top.y, 0.4)):
		PowerTower.add_bar(tool, corner, top + Vector3.UP * 0.8, LEG)
	PowerTower.add_bar(tool, top, Vector3(0, HEIGHT, 0), LEG)


## Along the outer corners, from the feet to the top.
func _add_lights(tool: SurfaceTool) -> void:
	var points: Array[Vector2] = []
	for foot in FEET:
		points.append(Vector2(foot.x, foot.y))
	points.append_array(OUTLINE.slice(1))  # the first one is where the feet end
	for turn in 4:
		var side := Basis(Vector3.UP, turn * PI / 2.0)
		for index in points.size() - 1:
			var low := points[index]
			var high := points[index + 1]
			var out := Vector2(low.y, high.y) + Vector2.ONE * LEG / 2.0
			var start := side * Vector3(out.x, low.x, out.x)
			PowerTower.add_bar(tool, start, side * Vector3(out.y, high.x, out.y), LIGHTS)
		for storey in FLOORS:
			var edge := storey.y + 0.03
			var from := side * Vector3(-edge, storey.x + storey.z / 2.0, edge)
			var to := side * Vector3(edge, storey.x + storey.z / 2.0, edge)
			PowerTower.add_bar(tool, from, to, LIGHTS)


## The four upright bars from [param low] to [param high], and the crosses between them.
func _add_lattice(tool: SurfaceTool, low: Array[Vector3], high: Array[Vector3]) -> void:
	for corner in 4:
		var next := (corner + 1) % 4
		PowerTower.add_bar(tool, low[corner], high[corner], LEG)
		PowerTower.add_bar(tool, low[corner], high[next], BAR)
		PowerTower.add_bar(tool, low[next], high[corner], BAR)
		PowerTower.add_bar(tool, high[corner], high[next], BAR)


## The round arch between two feet, on one side of the tower.
func _add_arch(tool: SurfaceTool, turn: int) -> void:
	var side := Basis(Vector3.UP, turn * PI / 2.0)
	for deep: float in [0.0, 0.3]:
		var last := Vector3.INF
		for index in ARCH_PARTS + 1:
			var angle := PI * index / ARCH_PARTS
			var height := ARCH_FROM + sin(angle) * (ARCH_TOP - ARCH_FROM)
			var at := side * Vector3(cos(angle) * 2.05, height, 2.5 - deep)
			if last != Vector3.INF:
				PowerTower.add_bar(tool, last, at, LEG)
			last = at


func _add_block(tool: SurfaceTool, height: float, half: float, thick: float) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(half * 2.0, thick, half * 2.0)
	tool.append_from(box, 0, Transform3D(Basis.IDENTITY, Vector3.UP * height))


func _foot(part: Vector3, turn: int) -> Array[Vector3]:
	var side := Basis(Vector3.UP, turn * PI / 2.0)
	var outer := part.y
	var inner := part.y - part.z
	return [
		side * Vector3(inner, part.x, inner),
		side * Vector3(outer, part.x, inner),
		side * Vector3(outer, part.x, outer),
		side * Vector3(inner, part.x, outer),
	]


func _square(level: Vector2) -> Array[Vector3]:
	var out := level.y
	return [
		Vector3(-out, level.x, -out),
		Vector3(out, level.x, -out),
		Vector3(out, level.x, out),
		Vector3(-out, level.x, out),
	]
