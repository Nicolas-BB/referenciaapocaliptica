class_name FabianoBody
extends Node3D
## How the ghost of Fabiano looks, on every PC: pale and see-through, with no feet, floating a
## little. It faces +Z, with the ground at the origin. The file has no clip of somebody who only
## stands there, so the pose is made here, from the one with the arms open: arms down, head low,
## eyes ahead, and a slow breath.

const MODEL := preload("res://assets/zombie/fabiano.glb")
const LOOK := preload("res://game/world/fabiano_ghost.gdshader")
const SIZE := 2.0 / 1.68  # m wanted, for the m of the file
const FLOATS := 0.12  # m from the ground
const RISES := 0.5  # m more while it vanishes

const ARM_OUT := 0.16  # radians from straight down
const ELBOW := 0.22  # radians
const FINGERS := 0.35
const HEAD_LOW := 0.3
const HEAD_ASIDE := 0.14

var _look := ShaderMaterial.new()
var _model: Node3D
var _bones: Skeleton3D
var _time := 0.0
var _head := -1
var _head_rest: Quaternion
var _chest := -1
var _chest_rest: Quaternion


func _ready() -> void:
	_look.shader = LOOK
	_model = _make(_look)
	add_child(_model)
	_bones = _model.find_children("*", "Skeleton3D", true, false)[0]
	_model.position.y = FLOATS
	_pose()


## One alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> Node3D:
	var look := ShaderMaterial.new()
	look.shader = LOOK
	return _make(look)


static func _make(look: ShaderMaterial) -> Node3D:
	var model := MODEL.instantiate() as Node3D
	model.scale = Vector3.ONE * SIZE
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var skin := mesh.mesh.surface_get_material(0) as BaseMaterial3D
		look.set_shader_parameter("skin", skin.albedo_texture)
		mesh.material_override = look
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return model


## [param alpha] from 0, gone, to 1. [param leaving]: it goes up while it vanishes.
func fade(alpha: float, leaving: bool) -> void:
	_look.set_shader_parameter("strength", alpha)
	_model.position.y = FLOATS + ((1.0 - alpha) * RISES if leaving else 0.0)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	var aside := sin(_time * 0.7) * HEAD_ASIDE
	_bones.set_bone_pose_rotation(
		_head, _head_rest * Quaternion.from_euler(Vector3(HEAD_LOW, 0.0, aside))
	)
	_bones.set_bone_pose_rotation(
		_chest, _chest_rest * Quaternion.from_euler(Vector3(sin(_time * 1.3) * 0.025, 0, 0))
	)


func _pose() -> void:
	for side: float in [1.0, -1.0]:  # its left is +X
		var arm := "Left" if side > 0.0 else "Right"
		var down := Vector3(side * sin(ARM_OUT), -cos(ARM_OUT), 0.0)
		var upper := _bones.find_bone(arm + "UpperArm")
		var lower := _bones.find_bone(arm + "LowerArm")
		var hand := _bones.find_bone(arm + "Hand")
		_aim(upper, lower, down)
		_aim(lower, hand, down.rotated(Vector3.RIGHT, -ELBOW))
		for finger: String in ["Index", "Middle", "Ring", "Little"]:
			for part: String in ["Proximal", "Intermediate"]:
				var bone := _bones.find_bone(arm + finger + part)
				var next := _bones.get_bone_children(bone)[0]
				var way := _way(bone, next).rotated(Vector3.BACK, -side * FINGERS)
				_aim(bone, next, way)
	_head = _bones.find_bone("Head")
	_head_rest = _bones.get_bone_pose_rotation(_head)
	_chest = _bones.find_bone("Chest")
	_chest_rest = _bones.get_bone_pose_rotation(_chest)


## The way from [param bone] to [param next] now, in the space of the skeleton.
func _way(bone: int, next: int) -> Vector3:
	var from := _bones.get_bone_global_pose(bone).origin
	return from.direction_to(_bones.get_bone_global_pose(next).origin)


## Turns [param bone] so that [param next] is to the side [param way] of it.
func _aim(bone: int, next: int, way: Vector3) -> void:
	var turn := Basis(Quaternion(_way(bone, next), way.normalized()))
	var wanted := turn * _bones.get_bone_global_pose(bone).basis
	var parent := _bones.get_bone_global_pose(_bones.get_bone_parent(bone)).basis
	_bones.set_bone_pose_rotation(bone, (parent.inverse() * wanted).get_rotation_quaternion())
