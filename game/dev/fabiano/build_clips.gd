extends SceneTree
## Makes the clips of Fabiano that his file does not have (RF-35): the stand, the rise of each
## phase, the slap, and what he does before each move. The walk and the run are from his file.
## Run it after a change, and commit what it saves:
## godot --headless --path . -s res://game/dev/fabiano/build_clips.gd
## A pose says how many degrees each bone turns from its rest, with the arms open to the sides, and
## the bones after it follow. In the arms, Z goes first: it brings them down along the body, minus
## in the left one; then X, less of which takes them ahead and up. Y bends the elbows: minus in the
## left one. In the rest of the body, more X leans forward and Y turns to his left. The hips go
## down by themselves until a foot is on the floor.

const MODEL := "res://assets/zombie/fabiano.glb"
const TARGET := "res://assets/zombie/fabiano_clips.res"
const PATH := "SmartRigArmature/Skeleton3D"
const FPS := 30.0
const FEET: Array[String] = ["LeftToes", "RightToes"]
const FINGERS: Array[String] = ["Index", "Middle", "Ring", "Little"]
const JOINTS: Array[String] = ["Proximal", "Intermediate", "Distal"]

const STAND := {
	"Spine": Vector3(6, 0, 0),
	"Neck": Vector3(6, 0, 0),
	"LeftUpperArm": Vector3(-6, 0, -68),
	"RightUpperArm": Vector3(-6, 0, 68),
	"LeftLowerArm": Vector3(0, -22, 0),
	"RightLowerArm": Vector3(0, 22, 0),
	"LeftUpperLeg": Vector3(-10, 0, 5),
	"RightUpperLeg": Vector3(-10, 0, -5),
	"LeftLowerLeg": Vector3(16, 0, 0),
	"RightLowerLeg": Vector3(16, 0, 0),
	"LeftFoot": Vector3(-6, 0, 0),
	"RightFoot": Vector3(-6, 0, 0),
	"fist": 35.0,
}
const BREATH := {
	"Spine": Vector3(9, 0, 0),
	"Chest": Vector3(3, 0, 0),
	"Neck": Vector3(3, 0, 0),
	"LeftUpperArm": Vector3(-6, 0, -62),
	"RightUpperArm": Vector3(-6, 0, 62),
	"LeftLowerArm": Vector3(0, -28, 0),
	"RightLowerArm": Vector3(0, 28, 0),
	"LeftUpperLeg": Vector3(-14, 0, 5),
	"RightUpperLeg": Vector3(-14, 0, -5),
	"LeftLowerLeg": Vector3(22, 0, 0),
	"RightLowerLeg": Vector3(22, 0, 0),
	"LeftFoot": Vector3(-8, 0, 0),
	"RightFoot": Vector3(-8, 0, 0),
	"fist": 45.0,
}
const BENT := {  # over himself, before he opens up
	"Hips": Vector3(16, 0, 0),
	"Spine": Vector3(26, 0, 0),
	"Chest": Vector3(20, 0, 0),
	"Neck": Vector3(24, 0, 0),
	"LeftUpperArm": Vector3(-44, 0, -52),
	"RightUpperArm": Vector3(-44, 0, 52),
	"LeftLowerArm": Vector3(0, -100, 0),
	"RightLowerArm": Vector3(0, 100, 0),
	"LeftUpperLeg": Vector3(-44, 0, 6),
	"RightUpperLeg": Vector3(-44, 0, -6),
	"LeftLowerLeg": Vector3(50, 0, 0),
	"RightLowerLeg": Vector3(50, 0, 0),
	"LeftFoot": Vector3(-22, 0, 0),
	"RightFoot": Vector3(-22, 0, 0),
	"fist": 75.0,
}
const OPEN := {  # the electricity goes through him
	"Hips": Vector3(-4, 0, 0),
	"Spine": Vector3(-12, 0, 0),
	"Chest": Vector3(-14, 0, 0),
	"Neck": Vector3(-14, 0, 0),
	"Head": Vector3(-16, 0, 0),
	"LeftUpperArm": Vector3(10, 0, -18),
	"RightUpperArm": Vector3(10, 0, 18),
	"LeftLowerArm": Vector3(0, -30, 30),
	"RightLowerArm": Vector3(0, 30, -30),
	"LeftUpperLeg": Vector3(-8, 0, 10),
	"RightUpperLeg": Vector3(-8, 0, -10),
	"LeftLowerLeg": Vector3(18, 0, 0),
	"RightLowerLeg": Vector3(18, 0, 0),
	"LeftFoot": Vector3(-6, 0, 0),
	"RightFoot": Vector3(-6, 0, 0),
	"fist": 10.0,
}
const BRACE := {  # like a bull about to run
	"Hips": Vector3(34, 0, 0),
	"Spine": Vector3(14, 0, 0),
	"Chest": Vector3(8, 0, 0),
	"Neck": Vector3(-20, 0, 0),
	"Head": Vector3(-20, 0, 0),
	"LeftUpperArm": Vector3(14, 0, -52),
	"RightUpperArm": Vector3(14, 0, 52),
	"LeftLowerArm": Vector3(0, -62, 0),
	"RightLowerArm": Vector3(0, 62, 0),
	"LeftUpperLeg": Vector3(-92, 0, 8),
	"RightUpperLeg": Vector3(-24, 0, -8),
	"LeftLowerLeg": Vector3(74, 0, 0),
	"RightLowerLeg": Vector3(42, 0, 0),
	"LeftFoot": Vector3(-16, 0, 0),
	"RightFoot": Vector3(-30, 0, 0),
	"fist": 80.0,
}
const OVERHEAD := {  # with something heavy in the hands
	"Hips": Vector3(-6, 0, 0),
	"Spine": Vector3(-12, 0, 0),
	"Chest": Vector3(-10, 0, 0),
	"Neck": Vector3(10, 0, 0),
	"LeftUpperArm": Vector3(-160, 0, -66),
	"RightUpperArm": Vector3(-160, 0, 66),
	"LeftLowerArm": Vector3(0, -34, 0),
	"RightLowerArm": Vector3(0, 34, 0),
	"LeftUpperLeg": Vector3(-34, 0, 5),
	"RightUpperLeg": Vector3(12, 0, -5),
	"LeftLowerLeg": Vector3(30, 0, 0),
	"RightLowerLeg": Vector3(20, 0, 0),
	"LeftFoot": Vector3(2, 0, 0),
	"RightFoot": Vector3(-24, 0, 0),
	"fist": 30.0,
}
const THROWN := {
	"Hips": Vector3(18, 0, 0),
	"Spine": Vector3(18, 0, 0),
	"Chest": Vector3(12, 0, 0),
	"Neck": Vector3(-20, 0, 0),
	"Head": Vector3(-12, 0, 0),
	"LeftUpperArm": Vector3(-82, 0, -76),
	"RightUpperArm": Vector3(-82, 0, 76),
	"LeftLowerArm": Vector3(0, -8, 0),
	"RightLowerArm": Vector3(0, 8, 0),
	"LeftUpperLeg": Vector3(-56, 0, 5),
	"RightUpperLeg": Vector3(2, 0, -5),
	"LeftLowerLeg": Vector3(44, 0, 0),
	"RightLowerLeg": Vector3(20, 0, 0),
	"LeftFoot": Vector3(-6, 0, 0),
	"RightFoot": Vector3(-38, 0, 0),
	"fist": 5.0,
}
const SLAM := {  # both hands on the ground
	"Hips": Vector3(58, 0, 0),
	"Spine": Vector3(18, 0, 0),
	"Chest": Vector3(12, 0, 0),
	"Neck": Vector3(-30, 0, 0),
	"Head": Vector3(-26, 0, 0),
	"LeftUpperArm": Vector3(-88, 0, -70),
	"RightUpperArm": Vector3(-88, 0, 70),
	"LeftLowerArm": Vector3(0, -6, 0),
	"RightLowerArm": Vector3(0, 6, 0),
	"LeftUpperLeg": Vector3(-138, 0, 14),
	"RightUpperLeg": Vector3(-100, 0, -10),
	"LeftLowerLeg": Vector3(112, 0, 0),
	"RightLowerLeg": Vector3(120, 0, 0),
	"LeftFoot": Vector3(-32, 0, 0),
	"RightFoot": Vector3(-34, 0, 0),
	"fist": 0.0,
}
const DIZZY_LEFT := {
	"Hips": Vector3(10, 0, 9),
	"Spine": Vector3(14, 0, 8),
	"Chest": Vector3(8, 0, 6),
	"Neck": Vector3(22, 0, 14),
	"LeftUpperArm": Vector3(-20, 0, -48),
	"RightUpperArm": Vector3(-34, 0, 60),
	"LeftLowerArm": Vector3(0, -26, 0),
	"RightLowerArm": Vector3(0, 74, 0),
	"LeftUpperLeg": Vector3(-20, 0, 2),
	"RightUpperLeg": Vector3(-32, 0, -16),
	"LeftLowerLeg": Vector3(26, 0, 0),
	"RightLowerLeg": Vector3(40, 0, 0),
	"LeftFoot": Vector3(-14, 0, -8),
	"RightFoot": Vector3(-18, 0, 0),
	"fist": 25.0,
}
const DIZZY_RIGHT := {
	"Hips": Vector3(10, 0, -9),
	"Spine": Vector3(14, 0, -8),
	"Chest": Vector3(8, 0, -6),
	"Neck": Vector3(22, 0, -14),
	"LeftUpperArm": Vector3(-34, 0, -60),
	"RightUpperArm": Vector3(-20, 0, 48),
	"LeftLowerArm": Vector3(0, -74, 0),
	"RightLowerArm": Vector3(0, 26, 0),
	"LeftUpperLeg": Vector3(-32, 0, 16),
	"RightUpperLeg": Vector3(-20, 0, -2),
	"LeftLowerLeg": Vector3(40, 0, 0),
	"RightLowerLeg": Vector3(26, 0, 0),
	"LeftFoot": Vector3(-18, 0, 0),
	"RightFoot": Vector3(-14, 0, 8),
	"fist": 25.0,
}
const RIGHT_BACK := {  # the right arm goes back, and then across
	"Hips": Vector3(2, -16, 0),
	"Spine": Vector3(2, -18, 0),
	"Chest": Vector3(0, -16, 0),
	"Neck": Vector3(0, 30, 0),
	"LeftUpperArm": Vector3(-34, 0, -56),
	"RightUpperArm": Vector3(-30, -50, 6),
	"LeftLowerArm": Vector3(0, -60, 0),
	"RightLowerArm": Vector3(0, 40, 0),
	"LeftUpperLeg": Vector3(-34, 0, 5),
	"RightUpperLeg": Vector3(4, 0, -8),
	"LeftLowerLeg": Vector3(32, 0, 0),
	"RightLowerLeg": Vector3(18, 0, 0),
	"LeftFoot": Vector3(-2, 0, 0),
	"RightFoot": Vector3(-22, 0, 0),
	"fist": 10.0,
}
const RIGHT_ACROSS := {
	"Hips": Vector3(10, 18, 0),
	"Spine": Vector3(10, 20, 0),
	"Chest": Vector3(6, 20, 0),
	"Neck": Vector3(-6, -34, 0),
	"LeftUpperArm": Vector3(10, 0, -54),
	"RightUpperArm": Vector3(-10, 84, 16),
	"LeftLowerArm": Vector3(0, -50, 0),
	"RightLowerArm": Vector3(0, 20, 0),
	"LeftUpperLeg": Vector3(-46, 0, 5),
	"RightUpperLeg": Vector3(-2, 0, -8),
	"LeftLowerLeg": Vector3(44, 0, 0),
	"RightLowerLeg": Vector3(22, 0, 0),
	"LeftFoot": Vector3(-8, 0, 0),
	"RightFoot": Vector3(-28, 0, 0),
	"fist": 5.0,
}

## Each clip: s -> the pose, and if it repeats. In between, it goes softly from one to the next.
## The times follow the ones of [FabianoRules].
const CLIPS := {
	"Stand": [{0.0: STAND, 1.4: BREATH, 2.8: STAND}, true],
	"Rise": [{0.0: BENT, 0.6: BENT, 1.0: OPEN, 2.5: OPEN, 3.0: STAND}, false],
	"Ready": [{0.0: STAND, 0.3: BRACE, 1.0: BRACE}, false],
	"Dizzy": [{0.0: DIZZY_LEFT, 0.7: DIZZY_RIGHT, 1.4: DIZZY_LEFT}, true],
	"Lift": [{0.0: BENT, 0.5: OVERHEAD, 0.62: OVERHEAD, 0.7: THROWN}, false],
	"Lift_again": [{0.0: THROWN, 0.36: OVERHEAD, 0.52: OVERHEAD, 0.6: THROWN}, false],
	"Thrown": [{0.0: THROWN, 0.12: THROWN, 0.6: STAND}, false],
	"Shock": [{0.0: STAND, 0.25: OVERHEAD, 0.4: SLAM, 0.8: SLAM}, false],
	"Slap": [{0.0: RIGHT_BACK, 0.13: RIGHT_ACROSS, 0.25: RIGHT_ACROSS, 0.6: STAND}, false],
}
const SHAKE := {"Rise": 2.5, "Ready": 1.2}  # degrees: the neck trembles

var _skeleton: Skeleton3D


func _initialize() -> void:
	await process_frame
	var model := (load(MODEL) as PackedScene).instantiate()
	root.add_child(model)
	_skeleton = model.get_node(PATH) as Skeleton3D
	var player := model.find_children("*", "AnimationPlayer")[0] as AnimationPlayer
	var library := AnimationLibrary.new()
	for clip_name: StringName in [&"Walking", &"Running"]:
		var clip := player.get_animation(clip_name).duplicate(true) as Animation
		clip.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(clip_name, clip)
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
	var hips := _track(clip, "Hips", Animation.TYPE_POSITION_3D)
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
	clip.track_set_path(track, NodePath(PATH + ":" + bone_name))
	return track


func _tremble(clip_name: String, time: float) -> float:
	return sin(time * 75.0) * SHAKE.get(clip_name, 0.0) * smoothstep(0.1, 0.3, time)


## Puts the skeleton in the pose between [param from] and [param to].
func _pose(from: Dictionary, to: Dictionary, share: float, tremble: float) -> void:
	_skeleton.reset_bone_poses()
	var turned := {}  # bone -> how much it and all before it turned
	for bone in _skeleton.get_bone_count():
		var bone_name := _skeleton.get_bone_name(bone)
		var turn := _turn(from, bone_name).slerp(_turn(to, bone_name), share)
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


## How much [param bone_name] turns in [param pose]; "fist" is for each joint of the fingers.
func _turn(pose: Dictionary, bone_name: String) -> Quaternion:
	var degrees: Vector3 = pose.get(bone_name, Vector3.ZERO)
	for finger in FINGERS:
		for joint in JOINTS:
			if bone_name.ends_with(finger + joint):
				var side := -1.0 if bone_name.begins_with("Left") else 1.0
				degrees = Vector3(0, 0, side * pose.get("fist", 0.0))
	return Quaternion.from_euler(degrees * PI / 180.0)
