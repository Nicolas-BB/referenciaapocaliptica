extends SceneTree
## Makes the clips of the werewolf that its file does not have (RF-78): the stand, the claws, the
## howl, the crouch and the leap. Its bones rest in another pose, so it cannot borrow the ones of
## the common zombie. Run it after a change, and commit what it saves:
## godot --headless --path . -s res://game/dev/werewolf/build_clips.gd
## A pose says how many degrees each bone turns from its rest, and the bones after it follow.
## Around X, more leans forward, and brings an arm or a leg back; Y turns to its left; Z opens the
## left arm, and closes the right one. The hips go down by themselves until a foot is on the floor.

const MODEL := "res://assets/zombie/werewolf.glb"
const TARGET := "res://assets/zombie/werewolf_clips.res"
const FPS := 30.0
const HIPS := "Hips"
const FEET: Array[String] = ["LeftToes", "RightToes"]

const STAND := {
	"Hips": Vector3(8, 0, 0),
	"Spine": Vector3(6, 0, 0),
	"Neck": Vector3(-8, 0, 0),
	"LeftUpperArm": Vector3(-14, 0, 8),
	"RightUpperArm": Vector3(-14, 0, -8),
	"LeftLowerArm": Vector3(-18, 0, 0),
	"RightLowerArm": Vector3(-18, 0, 0),
	"LeftUpperLeg": Vector3(-24, 0, 4),
	"RightUpperLeg": Vector3(-24, 0, -4),
	"LeftLowerLeg": Vector3(26, 0, 0),
	"RightLowerLeg": Vector3(26, 0, 0),
	"LeftFoot": Vector3(-10, 0, 0),
	"RightFoot": Vector3(-10, 0, 0),
}
const BREATH := {
	"Hips": Vector3(9, 0, 0),
	"Spine": Vector3(9, 0, 0),
	"Chest": Vector3(3, 0, 0),
	"Neck": Vector3(-14, 0, 0),
	"LeftUpperArm": Vector3(-15, 0, 12),
	"RightUpperArm": Vector3(-15, 0, -12),
	"LeftLowerArm": Vector3(-24, 0, 0),
	"RightLowerArm": Vector3(-24, 0, 0),
	"LeftUpperLeg": Vector3(-28, 0, 4),
	"RightUpperLeg": Vector3(-28, 0, -4),
	"LeftLowerLeg": Vector3(32, 0, 0),
	"RightLowerLeg": Vector3(32, 0, 0),
	"LeftFoot": Vector3(-13, 0, 0),
	"RightFoot": Vector3(-13, 0, 0),
}
const RIGHT_UP := {
	"Hips": Vector3(6, -14, 0),
	"Spine": Vector3(-4, -14, 0),
	"Chest": Vector3(-4, -12, 0),
	"Neck": Vector3(-4, 24, 0),
	"RightUpperArm": Vector3(-130, 0, -45),
	"RightLowerArm": Vector3(-55, 0, 0),
	"RightHand": Vector3(20, 0, 0),
	"LeftUpperArm": Vector3(-30, 0, 20),
	"LeftLowerArm": Vector3(-40, 0, 0),
	"LeftUpperLeg": Vector3(-34, 0, 6),
	"LeftLowerLeg": Vector3(34, 0, 0),
	"LeftFoot": Vector3(-6, 0, 0),
	"RightUpperLeg": Vector3(4, 0, -6),
	"RightLowerLeg": Vector3(16, 0, 0),
	"RightFoot": Vector3(-24, 0, 0),
}
const RIGHT_DOWN := {
	"Hips": Vector3(16, 14, 0),
	"Spine": Vector3(12, 14, 0),
	"Chest": Vector3(8, 14, 0),
	"Neck": Vector3(-26, -26, 0),
	"RightUpperArm": Vector3(-62, 0, 34),
	"RightLowerArm": Vector3(-10, 0, 0),
	"RightHand": Vector3(-25, 0, 0),
	"LeftUpperArm": Vector3(-6, 0, 42),
	"LeftLowerArm": Vector3(-60, 0, 0),
	"LeftUpperLeg": Vector3(-46, 0, 6),
	"LeftLowerLeg": Vector3(44, 0, 0),
	"LeftFoot": Vector3(-14, 0, 0),
	"RightUpperLeg": Vector3(-6, 0, -6),
	"RightLowerLeg": Vector3(24, 0, 0),
	"RightFoot": Vector3(-30, 0, 0),
}
const LEFT_UP := {
	"Hips": Vector3(8, 16, 0),
	"Spine": Vector3(0, 16, 0),
	"Chest": Vector3(0, 14, 0),
	"Neck": Vector3(-8, -28, 0),
	"LeftUpperArm": Vector3(-130, 0, 45),
	"LeftLowerArm": Vector3(-55, 0, 0),
	"LeftHand": Vector3(20, 0, 0),
	"RightUpperArm": Vector3(-30, 0, -10),
	"RightLowerArm": Vector3(-40, 0, 0),
	"LeftUpperLeg": Vector3(-34, 0, 6),
	"LeftLowerLeg": Vector3(34, 0, 0),
	"LeftFoot": Vector3(-8, 0, 0),
	"RightUpperLeg": Vector3(-4, 0, -6),
	"RightLowerLeg": Vector3(18, 0, 0),
	"RightFoot": Vector3(-20, 0, 0),
}
const LEFT_DOWN := {
	"Hips": Vector3(16, -14, 0),
	"Spine": Vector3(12, -14, 0),
	"Chest": Vector3(8, -14, 0),
	"Neck": Vector3(-26, 26, 0),
	"LeftUpperArm": Vector3(-62, 0, -34),
	"LeftLowerArm": Vector3(-10, 0, 0),
	"LeftHand": Vector3(-25, 0, 0),
	"RightUpperArm": Vector3(-6, 0, -42),
	"RightLowerArm": Vector3(-60, 0, 0),
	"LeftUpperLeg": Vector3(-40, 0, 6),
	"LeftLowerLeg": Vector3(40, 0, 0),
	"LeftFoot": Vector3(-14, 0, 0),
	"RightUpperLeg": Vector3(-14, 0, -6),
	"RightLowerLeg": Vector3(28, 0, 0),
	"RightFoot": Vector3(-28, 0, 0),
}
const HOWL := {
	"Hips": Vector3(-4, 0, 0),
	"Spine": Vector3(-12, 0, 0),
	"Chest": Vector3(-12, 0, 0),
	"Neck": Vector3(-26, 0, 0),
	"Head": Vector3(-34, 0, 0),
	"LeftUpperArm": Vector3(30, 0, 34),
	"RightUpperArm": Vector3(30, 0, -34),
	"LeftLowerArm": Vector3(-45, 0, 0),
	"RightLowerArm": Vector3(-45, 0, 0),
	"LeftUpperLeg": Vector3(-14, 0, 6),
	"RightUpperLeg": Vector3(-14, 0, -6),
	"LeftLowerLeg": Vector3(28, 0, 0),
	"RightLowerLeg": Vector3(28, 0, 0),
	"LeftFoot": Vector3(-10, 0, 0),
	"RightFoot": Vector3(-10, 0, 0),
}
const CROUCH := {
	"Hips": Vector3(42, 0, 0),
	"Spine": Vector3(10, 0, 0),
	"Chest": Vector3(4, 0, 0),
	"Neck": Vector3(-24, 0, 0),
	"Head": Vector3(-22, 0, 0),
	"LeftUpperArm": Vector3(-74, 0, 22),
	"RightUpperArm": Vector3(-74, 0, -22),
	"LeftLowerArm": Vector3(-16, 0, 0),
	"RightLowerArm": Vector3(-16, 0, 0),
	"LeftUpperLeg": Vector3(-112, 0, 10),
	"RightUpperLeg": Vector3(-96, 0, -10),
	"LeftLowerLeg": Vector3(104, 0, 0),
	"RightLowerLeg": Vector3(96, 0, 0),
	"LeftFoot": Vector3(-34, 0, 0),
	"RightFoot": Vector3(-42, 0, 0),
}
const LEAP := {
	"Hips": Vector3(48, 0, 0),
	"Spine": Vector3(6, 0, 0),
	"Neck": Vector3(-30, 0, 0),
	"Head": Vector3(-26, 0, 0),
	"LeftUpperArm": Vector3(-158, 0, 16),
	"RightUpperArm": Vector3(-150, 0, -16),
	"LeftLowerArm": Vector3(-12, 0, 0),
	"RightLowerArm": Vector3(-16, 0, 0),
	"LeftHand": Vector3(-20, 0, 0),
	"RightHand": Vector3(-20, 0, 0),
	"LeftUpperLeg": Vector3(22, 0, 6),
	"RightUpperLeg": Vector3(-8, 0, -8),
	"LeftLowerLeg": Vector3(10, 0, 0),
	"RightLowerLeg": Vector3(48, 0, 0),
	"LeftFoot": Vector3(34, 0, 0),
	"RightFoot": Vector3(24, 0, 0),
}

## Each clip: s -> the pose, and if it repeats. In between, it goes softly from one to the next.
const CLIPS := {
	"Zombie_idle": [{0.0: STAND, 1.1: BREATH, 2.2: STAND}, true],
	"Zombie_attack":
	[{0.0: RIGHT_UP, 0.16: RIGHT_DOWN, 0.4: LEFT_UP, 0.56: LEFT_DOWN, 1.0: STAND}, false],
	"Howl": [{0.0: CROUCH, 0.35: STAND, 0.7: HOWL, 1.6: HOWL}, false],
	"Crouch": [{0.0: STAND, 0.2: CROUCH, 0.7: CROUCH}, false],
	"Leap": [{0.0: CROUCH, 0.12: LEAP, 1.0: LEAP}, false],
}
const SHAKE := {"Crouch": 1.2, "Howl": 1.5}  # degrees: the neck trembles while it growls or howls

var _skeleton: Skeleton3D


func _initialize() -> void:
	await process_frame
	var model := (load(MODEL) as PackedScene).instantiate()
	root.add_child(model)
	_skeleton = model.get_node("Armature/Skeleton3D") as Skeleton3D
	var player := model.get_node("AnimationPlayer") as AnimationPlayer
	var library := AnimationLibrary.new()
	library.add_animation(&"Running", player.get_animation(&"Running").duplicate(true))
	library.add_animation(&"Zombie_walking", player.get_animation(&"Walking").duplicate(true))
	for clip_name: String in CLIPS:
		library.add_animation(clip_name, _clip(clip_name))
	var error := ResourceSaver.save(library, TARGET, ResourceSaver.FLAG_COMPRESS)
	print("%s: %s" % [TARGET, error_string(error)])
	quit(error)


func _clip(clip_name: String) -> Animation:
	var keys: Dictionary = CLIPS[clip_name][0]
	var times := keys.keys()
	var clip := Animation.new()
	clip.length = times[-1]
	clip.loop_mode = Animation.LOOP_LINEAR if CLIPS[clip_name][1] else Animation.LOOP_NONE
	var hips := _track(clip, HIPS, Animation.TYPE_POSITION_3D)
	var turns := {}
	for bone in _skeleton.get_bone_count():
		turns[bone] = _track(clip, _skeleton.get_bone_name(bone), Animation.TYPE_ROTATION_3D)
	var frames := roundi(clip.length * FPS)
	for frame in frames + 1:
		var time := clip.length * frame / frames
		var next := 1
		while next < times.size() - 1 and time > times[next]:
			next += 1
		var share := smoothstep(times[next - 1], times[next], time)
		_pose(keys[times[next - 1]], keys[times[next]], share, _tremble(clip_name, time))
		clip.position_track_insert_key(hips, time, _skeleton.get_bone_pose_position(0))
		for bone: int in turns:
			var turn := _skeleton.get_bone_pose_rotation(bone)
			clip.rotation_track_insert_key(turns[bone], time, turn)
	return clip


func _track(clip: Animation, bone_name: String, type: Animation.TrackType) -> int:
	var track := clip.add_track(type)
	clip.track_set_path(track, NodePath("Armature/Skeleton3D:" + bone_name))
	return track


func _tremble(clip_name: String, time: float) -> float:
	return sin(time * 75.0) * SHAKE.get(clip_name, 0.0) * smoothstep(0.1, 0.3, time)


## Puts the skeleton in the pose between [param from] and [param to].
func _pose(from: Dictionary, to: Dictionary, share: float, tremble: float) -> void:
	_skeleton.reset_bone_poses()
	var turned := {}  # bone -> how much it and all before it turned
	for bone in _skeleton.get_bone_count():
		var bone_name := _skeleton.get_bone_name(bone)
		var start := _turn(from.get(bone_name, Vector3.ZERO))
		var turn := start.slerp(_turn(to.get(bone_name, Vector3.ZERO)), share)
		if bone_name == "Neck":
			turn = turn * Quaternion(Vector3.RIGHT, deg_to_rad(tremble))
		var parent := _skeleton.get_bone_parent(bone)
		if parent != -1:
			turn = turned[parent] * turn
		turned[bone] = turn
		var rest := _skeleton.get_bone_global_rest(bone).basis.get_rotation_quaternion()
		var whole := (turn * rest).normalized()
		if parent != -1:
			var above := _skeleton.get_bone_global_rest(parent).basis.get_rotation_quaternion()
			whole = (turned[parent] * above).normalized().inverse() * whole
		_skeleton.set_bone_pose_rotation(bone, whole)
	_skeleton.force_update_all_bone_transforms()
	var lift := INF
	for foot in FEET:
		var bone := _skeleton.find_bone(foot)
		var height := _skeleton.get_bone_global_pose(bone).origin.y
		lift = minf(lift, height - _skeleton.get_bone_global_rest(bone).origin.y)
	_skeleton.set_bone_pose_position(0, _skeleton.get_bone_rest(0).origin - Vector3(0, lift, 0))


func _turn(degrees: Vector3) -> Quaternion:
	var turn := degrees * PI / 180.0
	return Quaternion.from_euler(turn)
