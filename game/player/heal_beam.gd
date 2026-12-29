class_name HealBeam
extends Node3D
## The beam of the healing device on this PC (X291-A): a light green ribbon that leaves this node,
## at the mouth of the device, and bends until the chest of who is healed. It always faces the
## camera, and the tip of the device lights up with it.

const MATERIAL := preload("res://game/player/heal_beam.tres")
const STEPS := 18
const WIDTH := 0.16  # m, with the glow
const BEND := 0.45  # share of the way it goes straight ahead before it bends
const WALL_SHARE := 0.7  # of the way to a wall in front

var _mesh := ImmediateMesh.new()
var _ribbon := MeshInstance3D.new()


func _ready() -> void:
	_ribbon.mesh = _mesh
	_ribbon.material_override = MATERIAL
	_ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ribbon.top_level = true  # drawn in the world, wherever the device is
	add_child(_ribbon)
	turn_off()


## One for the menu, which shows it for a moment.
static func sample() -> Node3D:
	var quad := MeshInstance3D.new()
	quad.mesh = QuadMesh.new()
	quad.material_override = MATERIAL
	return quad


## Goes on, up to [param end], in the world, leaving the device along [param forward].
func reach(end: Vector3, forward: Vector3) -> void:
	show()
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	_ribbon.global_transform = Transform3D.IDENTITY
	var start := global_position
	var middle := _before_wall(start, start + forward * start.distance_to(end) * BEND)
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var before := start
	var length := 0.0
	for step in STEPS + 1:
		var share := float(step) / STEPS
		var point := _at(start, middle, end, share)
		var along := _at(start, middle, end, share + 0.01) - point
		var side := along.cross(camera.global_position - point).normalized() * WIDTH / 2.0
		length += before.distance_to(point)
		before = point
		for edge: float in [0.0, 1.0]:
			_mesh.surface_set_uv(Vector2(edge, length))
			_mesh.surface_add_vertex(point + side * (edge * 2.0 - 1.0))
	_mesh.surface_end()


func turn_off() -> void:
	hide()


## [param to], or a point short of the wall on the way there: the bend stays out of the walls.
func _before_wall(from: Vector3, to: Vector3) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(from, to, Gun.WALL_MASK)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return to if hit.is_empty() else from.lerp(hit.position, WALL_SHARE)


func _at(start: Vector3, middle: Vector3, end: Vector3, share: float) -> Vector3:
	return start.lerp(middle, share).lerp(middle.lerp(end, share), share)
