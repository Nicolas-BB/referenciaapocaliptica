class_name WireFence
extends Node3D
## The broken wire fence around the power tower (W79-A), built by code. It is open where each trail
## gets there, and a few panels have fallen. The wire stops the players, and the zombies walk
## around it, but the shots go through. The origin is on the ground, in the middle of the circle.

const SHADER := preload("res://game/world/wire.gdshader")
const PANELS := 30
const HEIGHT := 2.2  # m
const POST := 0.08  # m
const FALLEN: Array[int] = [4, 13, 14, 24]
const LAYER_BLOCKERS := 8  # physics layer 4: only the players bump into it
const WIDTH := 0.1  # m of what stops them

@export var iron: Material
@export var wire: Material


func _ready() -> void:
	var posts := SurfaceTool.new()
	posts.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wires := SurfaceTool.new()
	wires.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in PANELS:
		if is_open(index):
			continue
		var from := _post(index)
		var to := _post(index + 1)
		_add_post(posts, from)
		if index in FALLEN:
			add_panel(wires, from, to, from.normalized() * HEIGHT * 0.98 + Vector3.UP * 0.12)
			continue
		if is_open((index + 1) % PANELS):
			_add_post(posts, to)
		add_panel(wires, from, to, Vector3.UP * HEIGHT)
		add_child(make_body(from, to, HEIGHT))
	_add_picture(posts, iron)
	_add_picture(wires, wire)


## A piece of the wire alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	var picture := MeshInstance3D.new()
	picture.mesh = QuadMesh.new()
	picture.material_override = material
	return picture


## True when a trail goes through the panel [param index].
static func is_open(index: int) -> bool:
	var middle := (index + 0.5) * TAU / PANELS
	for stop in TowerRules.TRAIL_STOPS:
		var end := TowerRules.trail(stop)[-1] - TowerRules.PLACE
		if absf(angle_difference(middle, end.angle())) < TAU / PANELS:
			return true
	return false


func _post(index: int) -> Vector3:
	var out := Vector2.from_angle(index * TAU / PANELS) * TowerRules.FENCE
	return Vector3(out.x, 0.0, out.y)


func _add_post(tool: SurfaceTool, foot: Vector3) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(POST, HEIGHT + 0.1, POST)
	tool.append_from(box, 0, Transform3D(Basis(), foot + Vector3.UP * HEIGHT / 2.0))


## A sheet of wire from one post to the next, [param up] from its foot to its top. Also for the
## other fences (see [YardFence]).
static func add_panel(tool: SurfaceTool, from: Vector3, to: Vector3, up: Vector3) -> void:
	var lift := Vector3.UP * 0.04
	var corners: Array[Vector3] = [from + lift, to + lift, from + up, to + up]
	var length := from.distance_to(to)
	var height := up.length()
	var places: Array[Vector2] = [
		Vector2.ZERO, Vector2(length, 0), Vector2(0, height), Vector2(length, height)
	]
	tool.set_normal((to - from).cross(up).normalized())
	for corner: int in [0, 1, 2, 1, 3, 2]:
		tool.set_uv(places[corner])
		tool.add_vertex(corners[corner])


## What stops the players between two points of a fence.
static func make_body(from: Vector3, to: Vector3, height: float) -> StaticBody3D:
	var box := BoxShape3D.new()
	box.size = Vector3(WIDTH, height, from.distance_to(to))
	var shape := CollisionShape3D.new()
	shape.shape = box
	var body := StaticBody3D.new()
	body.collision_layer = LAYER_BLOCKERS
	body.collision_mask = 0
	body.add_to_group(WalkMap.SOURCE_GROUP)
	body.add_child(shape)
	var middle := (from + to) / 2.0 + Vector3.UP * height / 2.0
	body.transform = Transform3D(Basis.looking_at(from.direction_to(to)), middle)
	return body


func _add_picture(tool: SurfaceTool, material: Material) -> void:
	tool.set_material(material)
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit()
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)
