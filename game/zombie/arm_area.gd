class_name ArmArea
extends Area3D
## The shoulders and the arms of a wide zombie, for the shots to hit (N157-A): its capsule
## leaves them out. Capsules along the bones that follow the animation, as the ball of the head
## does (X52-A). Only the shots see them: they touch no wall, so the zombie still fits through
## the entries. A shot here counts as one to the body. The dog, long and low, has most of its body
## here (RF-78).

## The two bones each capsule goes along, and its radius in m on the tank.
const LIMBS := [
	["LeftShoulder", "LeftUpperArm", 0.17],
	["LeftUpperArm", "LeftLowerArm", 0.15],
	["LeftLowerArm", "LeftHand", 0.12],
	["RightShoulder", "RightUpperArm", 0.17],
	["RightUpperArm", "RightLowerArm", 0.15],
	["RightLowerArm", "RightHand", 0.12],
]

var _skeleton: Skeleton3D
var _shapes: Array[CollisionShape3D] = []
var _bones: Array[PackedInt32Array] = []  # the two bones of each shape


## Adds the shapes, for the bones of [param skeleton], [param thickness] times as thick as the
## ones of the tank. [param limbs] are other bones, for a body of another shape: in each pair, the
## second one hangs from the first.
func build(skeleton: Skeleton3D, thickness: float, limbs: Array = LIMBS) -> void:
	_skeleton = skeleton
	collision_layer = 4  # the zombies, the layer the shots see (N8-A)
	collision_mask = 0
	monitoring = false
	for limb: Array in limbs:
		_bones.append(PackedInt32Array([skeleton.find_bone(limb[0]), skeleton.find_bone(limb[1])]))
		var node := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		var size := skeleton.global_basis.get_scale().x
		var ends := skeleton.get_bone_rest(_bones[-1][1]).origin.length() * size
		capsule.radius = limb[2] * thickness
		capsule.height = ends + 2.0 * capsule.radius
		node.shape = capsule
		add_child(node)
		_shapes.append(node)


## Puts each capsule along its bones, with the swing of a hit.
func follow() -> void:
	for index in _shapes.size():
		var from := _place(_bones[index][0])
		var to := _place(_bones[index][1])
		var along := (to - from).normalized()
		_shapes[index].global_transform = Transform3D(
			Basis(Quaternion(Vector3.UP, along)), (from + to) / 2.0
		)


## Dead: no shot sees it (N57-B).
func turn_off() -> void:
	for shape in _shapes:
		shape.set_deferred("disabled", true)


func _place(bone: int) -> Vector3:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(bone).origin
