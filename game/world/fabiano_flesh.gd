class_name FabianoFlesh
extends Node3D
## How Fabiano looks in the fight (X277-A): the model of his ghost, solid and 2.5 m tall, with
## sparks of the tower going over him. Each state has its clip, which tells what he is about to do:
## see game/dev/fabiano/build_clips.gd. Defeated, he goes limp and falls, like a zombie (see
## [Ragdoll]). It faces +Z, with the feet at the origin.

const MODEL := preload("res://assets/zombie/fabiano.glb")
const CLIPS := preload("res://assets/zombie/fabiano_clips.res")
const SIZE := FabianoRules.TALL / 1.68  # m wanted, for the m of the file
const WALK_FEET := 1.4 * SIZE  # m/s of the feet in the clip
const RUN_FEET := 4.6 * SIZE
const STANDING := 0.3  # m/s: slower than this, he stands
const BLEND := 0.15  # s from one clip to the next
const HEAD_TOP := Vector3(0.0, 1.68, 0.0)  # in the file, at rest
const FACE := 0.55  # of the way from the neck to the top of the head: its middle
const PALM := 0.3  # m over the hands: the middle of what he lifts
const HOLDS_FROM := 0.18  # s of the clips that lift, before there is something in the hands
const FALLS := 2.5  # m/s back, when he is defeated
const SPARK_COLOR := Color(0.55, 0.8, 1.0)

const STATE_CLIPS := {
	FabianoRules.State.RISE: &"Rise",
	FabianoRules.State.READY: &"Ready",
	FabianoRules.State.CHARGE: &"Running",
	FabianoRules.State.DIZZY: &"Dizzy",
	FabianoRules.State.THROW: &"Lift",
	FabianoRules.State.SHOCK: &"Shock",
}

var state := FabianoRules.State.OFF:
	set = _set_state

var _last := Vector3.INF
var _speed := 0.0  # m/s, as he is seen on this PC
var _sent := 0  # things thrown in this state
var _bones: Skeleton3D
var _clips: AnimationPlayer
var _head := -1
var _head_top := -1
var _hands: Array[int] = []
var _limp: Ragdoll = null
var _rock := DangerSpot.make_rock()
var _sparks := CPUParticles3D.new()


func _ready() -> void:
	var model := _make()
	add_child(model)
	_bones = model.find_children("*", "Skeleton3D", true, false)[0]
	_clips = model.find_children("*", "AnimationPlayer", true, false)[0]
	_clips.remove_animation_library(&"")
	_clips.add_animation_library(&"", CLIPS)
	_clips.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_head = _bones.find_bone("Head")
	_head_top = _bones.add_bone("HeadEnd")
	_bones.set_bone_parent(_head_top, _head)
	var top := _bones.get_bone_global_rest(_head).affine_inverse() * HEAD_TOP
	_bones.set_bone_rest(_head_top, Transform3D(Basis.IDENTITY, top))
	_bones.set_bone_pose_position(_head_top, top)
	_hands = [_bones.find_bone("LeftHand"), _bones.find_bone("RightHand")]
	add_child(_rock)
	_rock.visible = false
	_add_sparks()


## One alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> Node3D:
	return _make()


static func _make() -> Node3D:
	var model := MODEL.instantiate() as Node3D
	model.scale = Vector3.ONE * SIZE
	return model


func slap() -> void:
	_clips.play(&"Slap", 0.05)
	_clips.seek(0.0)


## The thing in his hands left them. With more of the [param total] to go, he lifts the next one.
func throw_it(total: int) -> void:
	_sent += 1
	_clips.play(&"Lift_again" if _sent < total else &"Thrown", 0.05)
	_clips.seek(0.0)


## The middle of his head, on the map, for the shots.
func head() -> Vector3:
	return _place(_head).lerp(_place(_head_top), FACE)


## Where the thing he lifts is, on the map.
func hands() -> Vector3:
	return _place(_hands[0]).lerp(_place(_hands[1]), 0.5) + Vector3.UP * PALM


## [param at]: where he is on the map now, for the steps to follow how much he moved. With
## [param still], the photo holds him in the middle of what he was doing.
func work(delta: float, at: Vector3, still: bool) -> void:
	var moved := at.distance_to(_last) if _last != Vector3.INF else 0.0
	_last = at
	_speed = lerpf(_speed, moved / maxf(delta, 0.001), 1.0 - exp(-10.0 * delta))
	_sparks.speed_scale = 0.0 if still else 1.0
	if _limp != null or still:
		return
	var pace := 1.0
	if state == FabianoRules.State.WALK:
		pace = _walk()
	elif state == FabianoRules.State.CHARGE:
		pace = FabianoRules.CHARGE_SPEED / RUN_FEET
	_clips.advance(delta * pace)
	_rock.visible = _holds()
	if _rock.visible:
		_rock.global_position = hands()


## The clip of the walk, and how fast it goes. A slap ends first.
func _walk() -> float:
	if _clips.current_animation == &"Slap":
		return 1.0
	if _speed < STANDING:
		_clips.play(&"Stand", BLEND)
		return 1.0
	_clips.play(&"Walking", BLEND)
	return _speed / WALK_FEET


func _holds() -> bool:
	var clip := _clips.current_animation
	if clip != &"Lift" and clip != &"Lift_again":
		return false
	return _clips.current_animation_position >= HOLDS_FROM


func _set_state(value: FabianoRules.State) -> void:
	state = value
	if not is_node_ready():
		return
	_sent = 0
	_rock.visible = false
	_sparks.emitting = value != FabianoRules.State.OFF and value != FabianoRules.State.DEAD
	if value == FabianoRules.State.DEAD:
		_fall()
		return
	_get_up()
	if STATE_CLIPS.has(value):
		_clips.play(STATE_CLIPS[value], BLEND)
		_clips.seek(0.0)


func _fall() -> void:
	if _limp != null or Network.dedicated:
		return
	_limp = Ragdoll.new()
	_bones.add_child(_limp)
	_limp.start(_head_top, -global_basis.z * FALLS, -INF)


## Whole again, for another match.
func _get_up() -> void:
	if _limp != null:
		_limp.queue_free()
		_limp = null
		_bones.reset_bone_poses()


func _place(bone: int) -> Vector3:
	return _bones.global_transform * _bones.get_bone_global_pose(bone).origin


## Short blue streaks around the body. They are small and at random, not a flash.
func _add_sparks() -> void:
	var streak := QuadMesh.new()
	streak.size = Vector2(0.012, 0.16)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.albedo_color = SPARK_COLOR
	streak.material = material
	_sparks.mesh = streak
	_sparks.amount = 14
	_sparks.lifetime = 0.35
	_sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_sparks.emission_box_extents = Vector3(0.45, 1.0, 0.35)
	_sparks.position.y = 1.25
	_sparks.direction = Vector3.UP
	_sparks.spread = 180.0
	_sparks.gravity = Vector3.ZERO
	_sparks.initial_velocity_min = 0.4
	_sparks.initial_velocity_max = 1.6
	_sparks.angle_max = 180.0
	_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sparks.emitting = false
	add_child(_sparks)
