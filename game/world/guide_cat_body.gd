class_name GuideCatBody
extends Node3D
## How the [GuideCat] looks, on every PC: see-through and bluish, with a weak glow (X268-A). For
## now, a gray-box cat of blocks, until its model arrives (X275-A). It faces +Z.

const SOUL := preload("res://game/world/cat_soul.gdshader")
const STEP_SPEED := 14.0  # rad/s of the legs
const STEP := 0.45  # rad
const SIT_ANGLE := -0.55  # rad of the trunk
const SIT_DROP := 0.05  # m
const POSE_SPEED := 8.0

var _soul := ShaderMaterial.new()
var _legs: Array[Node3D] = []
var _trunk := Node3D.new()
var _mood := GuideRules.Mood.WALKING
var _time := 0.0


func _ready() -> void:
	_soul.shader = SOUL
	add_child(_trunk)
	_trunk.position.y = 0.2
	_block(_trunk, Vector3(0, 0.02, 0), Vector3(0.13, 0.14, 0.38))
	_block(_trunk, Vector3(0, 0.15, 0.24), Vector3(0.14, 0.13, 0.13))
	for side: float in [-1.0, 1.0]:
		_block(_trunk, Vector3(side * 0.045, 0.24, 0.23), Vector3(0.035, 0.06, 0.03))
		_leg(Vector3(side * 0.045, 0.18, 0.15))
		_leg(Vector3(side * 0.045, 0.18, -0.15))
	_block(_trunk, Vector3(0, 0.18, -0.21), Vector3(0.04, 0.32, 0.04))


func act(mood: GuideRules.Mood) -> void:
	_mood = mood


func fade(alpha: float) -> void:
	_soul.set_shader_parameter("strength", alpha)


func _process(delta: float) -> void:
	_time += delta
	var walking := _mood == GuideRules.Mood.WALKING
	for index in _legs.size():
		var swing := sin(_time * STEP_SPEED + (PI if index in [1, 2] else 0.0)) * STEP
		var angle := swing if walking else 0.0
		_legs[index].rotation.x = lerpf(_legs[index].rotation.x, angle, delta * POSE_SPEED * 2.0)
	var sitting := _mood == GuideRules.Mood.SITTING
	var pose := minf(1.0, delta * POSE_SPEED)
	_trunk.rotation.x = lerpf(_trunk.rotation.x, SIT_ANGLE if sitting else 0.0, pose)
	_trunk.position.y = lerpf(_trunk.position.y, 0.2 - (SIT_DROP if sitting else 0.0), pose)


func _leg(at: Vector3) -> void:
	var leg := Node3D.new()
	leg.position = at
	add_child(leg)
	_legs.append(leg)
	_block(leg, Vector3(0, -0.09, 0), Vector3(0.035, 0.18, 0.035))


func _block(parent: Node3D, middle: Vector3, size: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _soul
	var block := MeshInstance3D.new()
	block.mesh = mesh
	block.position = middle
	block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(block)
