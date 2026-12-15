class_name HeldGun
extends Node3D
## What the others see in the hand of a player (PES-36, X21-A): the gun or the knife that her
## Hand node says, and the flash of each shot (N70-A) or the sticky notes of the Daily (N72-C).
## A reload shows nothing (N71-A).
## The clips of the characters have loose arms, so the right arm is raised over them, with the
## hand in front of the chest (X81-C): Godot folds the shoulder and the elbow for the hand to
## reach a point (inverse kinematics, TwoBoneIK3D). The gun goes with the bone of the hand and
## always points to where the player faces.

## The point the hand reaches and the side the elbow folds to, in m from the upper chest of a
## body of [constant BODY_HEIGHT], in the frame of the player (x right, y up, -z front).
const HAND := Vector3(0.14, -0.14, -0.32)
const ELBOW := Vector3(0.5, -0.6, 0.1)
const BODY_HEIGHT := 1.8  # m
const PALM := 0.08  # m from the bone of the hand (the wrist) to the palm, along the bone
const CHEST_BONE := "UpperChest"
const HAND_BONE := "RightHand"

var _player: Player
var _skeleton: Skeleton3D
var _size := 1.0  # the height of the body over BODY_HEIGHT
var _chest := -1
var _hand := -1
var _flash_left := 0.0

@onready var _hand_target: Node3D = $HandTarget
@onready var _elbow_target: Node3D = $ElbowTarget
@onready var _models: Node3D = $Models


func _ready() -> void:
	visible = false
	set_process(false)


## Raises the right arm of [param skeleton], the body of [param player], [param height] m tall,
## and puts what she holds in its hand.
func build(player: Player, skeleton: Skeleton3D, height: float) -> void:
	_player = player
	_skeleton = skeleton
	_size = height / BODY_HEIGHT
	_chest = skeleton.find_bone(CHEST_BONE)
	_hand = skeleton.find_bone(HAND_BONE)
	_place_targets()
	var arm := TwoBoneIK3D.new()
	skeleton.add_child(arm)
	arm.setting_count = 1
	arm.set_root_bone_name(0, "RightUpperArm")
	arm.set_middle_bone_name(0, "RightLowerArm")
	arm.set_end_bone_name(0, HAND_BONE)
	arm.set_target_node(0, arm.get_path_to(_hand_target))
	arm.set_pole_node(0, arm.get_path_to(_elbow_target))
	# The bones only have the raised arm during this signal, after the clip and the arm.
	skeleton.skeleton_updated.connect(_place_gun)
	player.hand.shot_seen.connect(_flash)
	player.hand.post_its_seen.connect(_throw_post_its)
	visible = true
	set_process(true)


func _process(delta: float) -> void:
	_flash_left -= delta
	_place_targets()
	for index in _models.get_child_count():  # in the order of the enum, and then the knife
		var model := _models.get_child(index)
		model.visible = index == _player.hand.held
		var flash := model.get_node_or_null("Flash") as Node3D
		if flash != null:
			flash.visible = _flash_left > 0.0


## The targets follow the chest of the clip, so the arm goes along when the body crouches,
## jumps or lies down.
func _place_targets() -> void:
	var chest := _bone_position(_chest)
	_hand_target.position = chest + HAND * _size
	_elbow_target.position = chest + ELBOW * _size


func _place_gun() -> void:
	if not is_inside_tree() or not _skeleton.is_inside_tree():
		return  # the skeleton still updates once while the player leaves the match
	var hand := _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand)
	var along := hand.basis.y.normalized()  # a bone points along its Y
	_models.position = to_local(hand.origin + along * PALM * _size)


## Where a bone is, in the frame of the player.
func _bone_position(bone: int) -> Vector3:
	return to_local(_skeleton.global_transform * _skeleton.get_bone_global_pose(bone).origin)


func _flash() -> void:
	_flash_left = Gun.FLASH_TIME


## The notes leave the mouth of the Daily in the hand (N72-C).
func _throw_post_its(origin: Vector3, directions: PackedVector3Array) -> void:
	var post_its := get_tree().get_first_node_in_group(PostIts.GROUP) as PostIts
	if post_its != null:
		var mouth := _models.get_child(WeaponRules.Weapon.DAILY).get_node("Flash") as Node3D
		post_its.throw(mouth.global_position, origin, directions)
