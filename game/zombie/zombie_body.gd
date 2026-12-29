class_name ZombieBody
extends RefCounted
## Builds the 3D body of each kind of zombie (PES-41): the models made with Meshy (X16-Ok,
## X183-A), all with the same skeleton, and the shapes the shots hit. Only the file of the
## common one has all the clips, and the others borrow them, so every kind hits and falls the
## same way. The tank and the one that bursts walk with the clip of their own file (X246, X197-A),
## and the common one borrows the walk of the one that bursts: its own drags the feet at
## 0.4 m/s, too slow for N226-A. The werewolf (X286-A) has another skeleton, so all of its clips
## are its own: see game/dev/werewolf/build_clips.gd. The dog, with its clips, is all made by
## game/dev/hound/build_hound.mjs (X284-Ok).

const COMMON_SCENE := preload("res://assets/zombie/zombie.glb")

## By kind: the file; the height of the zombie (X42-A, X186-A, X191-A) and of the model in the
## file; how high its hips are in the file compared with the common one: the clips move the
## hips by that much more, or longer legs would sink into the floor; and the capsule of the
## body (X56-A, N156-A) and the ball of the head (X52-A) that the shots hit; and its two eyes in
## the file, a little in front of the face (see [ZombieEyes]). All in m. "feet" is how fast the
## feet of its walk go, in m/s. "shadow" paints the whole body with one color; "eye_color" and
## "eye_reach" change the eyes: the second is how many times farther they show in the fog. "clips"
## are its own ones, in place of the ones of the common one, and "run_feet" is as "feet", for its
## run. "head_end" makes the bone at the end of the head, for the file that has none. With
## "own_clips", all of them are in its own file. "limbs" are the ones of its [ArmArea], when they
## are not the arms.
const MODELS := {
	ZombieKinds.Kind.COMMON:
	{
		"scene": COMMON_SCENE,
		"eyes": [Vector3(-0.029, 1.555, 0.098), Vector3(0.033, 1.555, 0.098)],
		"height": 1.8,
		"file_height": 1.7,
		"hips": 1.0,
		"body_radius": 0.35,
		"body_height": 1.45,
		"head_radius": 0.15,
		"walk_of": ZombieKinds.Kind.BLOATED,
		"feet": 1.35,
	},
	ZombieKinds.Kind.FAST:
	{
		"scene": preload("res://assets/zombie/intern.glb"),
		"eyes": [Vector3(-0.028, 1.549, 0.05), Vector3(0.028, 1.549, 0.05)],
		"height": 1.76,
		"file_height": 1.66,
		"hips": 1.053,
		"body_radius": 0.35,
		"body_height": 1.45,
		"head_radius": 0.15,
		"feet": 0.4,
	},
	ZombieKinds.Kind.TANK:
	{
		"scene": preload("res://assets/zombie/guard.glb"),
		"eyes": [Vector3(-0.027, 1.544, 0.108), Vector3(0.025, 1.544, 0.108)],
		"height": 2.1,
		"file_height": 1.64,
		"hips": 1.04,
		"body_radius": 0.45,
		"body_height": 1.7,
		"head_radius": 0.17,
		"arm_area": 1.0,  # its arms are too far from the capsule (N157-A): how thick it is
		"walk": "Walking",  # its stagger only goes at 0.44 m/s, too slow for N242-A
		"feet": 1.63,
	},
	ZombieKinds.Kind.BLOATED:
	{
		"scene": preload("res://assets/zombie/bloated.glb"),
		"eyes": [Vector3(-0.059, 1.563, 0.025), Vector3(0.017, 1.563, 0.025)],
		"face": {"UpperChest": 0.4, "RightShoulder": 0.4, "Neck": 0.2},  # not on the head
		"height": 1.8,  # X196-A
		"file_height": 1.73,
		"hips": 0.806,
		"body_radius": 0.45,  # N161-A
		"body_height": 1.6,
		"head_radius": 0.15,
		"walk": "Walking",
		"feet": 1.35,
		"stand": 0.77,  # s of its walk, with both feet on the floor
		"arm_area": 0.55,  # thinner than on the tank, or it would cover the head
	},
	ZombieKinds.Kind.NOT_FOUND:  # the body of the common one, as a dark shadow (X237-A)
	{
		"scene": COMMON_SCENE,
		"eyes": [Vector3(-0.029, 1.555, 0.098), Vector3(0.033, 1.555, 0.098)],
		"eye_color": Color(0.75, 0.9, 1.0),
		"eye_reach": 1.8,
		"shadow": Color(0.012, 0.012, 0.016),
		"height": 1.8,
		"file_height": 1.7,
		"hips": 1.0,
		"body_radius": 0.35,
		"body_height": 1.45,
		"head_radius": 0.15,
		"walk_of": ZombieKinds.Kind.BLOATED,
		"feet": 1.35,
	},
	ZombieKinds.Kind.WEREWOLF:
	{
		"scene": preload("res://assets/zombie/werewolf.glb"),
		"clips": preload("res://assets/zombie/werewolf_clips.res"),
		"eyes": [Vector3(-0.039, 1.518, 0.162), Vector3(0.039, 1.518, 0.162)],
		"head_end": Vector3(0.0, 1.43, 0.19),  # the snout: the ball of the head is half way to it
		"height": 2.1,
		"file_height": 1.68,
		"hips": 1.0,
		"body_radius": 0.42,
		"body_height": 1.7,
		"head_radius": 0.19,
		"arm_area": 0.9,
		"walk": "Walking",
		"feet": 1.75,
		"run_feet": 6.2,
	},
	ZombieKinds.Kind.HOUND:
	{
		"scene": preload("res://assets/zombie/hound.glb"),
		"own_clips": true,
		"eyes": [Vector3(-0.05, 0.932, 0.602), Vector3(0.05, 0.932, 0.602)],
		"height": 1.06,
		"file_height": 1.06,
		"hips": 1.0,
		"body_radius": 0.25,  # only the middle of it: the rest is in the limbs below
		"body_height": 0.8,
		"head_radius": 0.14,
		"arm_area": 1.0,
		"limbs":
		[
			["Hips", "Spine", 0.13],
			["Chest", "UpperChest", 0.17],
			["Neck", "Head", 0.1],
			["LeftUpperLeg", "LeftLowerLeg", 0.09],
			["RightUpperLeg", "RightLowerLeg", 0.09],
			["LeftLowerArm", "LeftHand", 0.05],
			["RightLowerArm", "RightHand", 0.05],
		],
		"walk": "Walking",
		"feet": 1.35,
		"run_feet": 6.8,
	},
}
## The bone at the top of the head: Meshy does not always give it the same name.
const HEAD_TOPS: Array[String] = ["head_end", "HeadEnd"]
const RUN_FEET := 4.0  # m/s of the feet in the run, the same clip for all
const OWN_WALK := "own/walk"  # the walk of a kind that has its own, or borrows one
## A kind may also stand in one pose of its walk: the stand of the common one bends the back of
## the one that bursts until its head sinks into the chest.
const OWN_STAND := "own/stand"
const HIPS_TRACK := ^"Armature/Skeleton3D:Hips"  # the hips in the clips, from the model

static var _clips: AnimationLibrary = null  # the clips of the common one, shared by all
static var _own_walks := {}  # kind -> the library with its own walk, shared by that kind
static var _shadow: StandardMaterial3D = null  # of the 404, shared by all of them


## The body of [param kind], ready to be added to a zombie.
static func build(kind: ZombieKinds.Kind) -> Node3D:
	var data: Dictionary = MODELS[kind]
	var model := (data.scene as PackedScene).instantiate() as Node3D
	model.name = "Model"
	model.scale = Vector3.ONE * data.height / data.file_height
	model.rotation.y = PI  # the file faces +Z, and the front of a node is -Z
	var skeleton := model.get_node("Armature/Skeleton3D") as Skeleton3D
	skeleton.motion_scale = data.hips
	if data.has("head_end"):
		_add_head_end(skeleton, data.head_end)
	var player := model.get_node("AnimationPlayer") as AnimationPlayer
	if has_own_walk(kind):
		player.add_animation_library(&"own", _own_walk(data.get("walk_of", kind)))
	if kind != ZombieKinds.Kind.COMMON and not data.has("own_clips"):
		player.remove_animation_library(&"")
		player.add_animation_library(&"", data.clips if data.has("clips") else _common_clips())
	if data.has("shadow"):
		if _shadow == null:
			_shadow = StandardMaterial3D.new()
			_shadow.albedo_color = data.shadow
			_shadow.roughness = 1.0
			_shadow.metallic_specular = 0.0
		for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = _shadow
	return model


## The shape of the body of [param kind] that the shots hit; its bottom is on the floor.
static func body_shape(kind: ZombieKinds.Kind) -> CapsuleShape3D:
	var shape := CapsuleShape3D.new()
	shape.radius = MODELS[kind].body_radius
	shape.height = MODELS[kind].body_height
	return shape


## The ball of the head of [param kind] that the shots hit.
static func head_shape(kind: ZombieKinds.Kind) -> SphereShape3D:
	var shape := SphereShape3D.new()
	shape.radius = MODELS[kind].head_radius
	return shape


## True when [param kind] needs an [ArmArea] for the shots to its arms.
static func has_arm_area(kind: ZombieKinds.Kind) -> bool:
	return MODELS[kind].has("arm_area")


static func has_own_walk(kind: ZombieKinds.Kind) -> bool:
	return MODELS[kind].has("walk") or MODELS[kind].has("walk_of")


static func has_own_stand(kind: ZombieKinds.Kind) -> bool:
	return MODELS[kind].has("stand")


## How fast the feet of [param kind] go in its run, in m/s.
static func run_feet(kind: ZombieKinds.Kind) -> float:
	return MODELS[kind].get("run_feet", RUN_FEET)


## The bone at the top of the head of [param skeleton], or -1.
static func head_top(skeleton: Skeleton3D) -> int:
	for bone_name in HEAD_TOPS:
		var bone := skeleton.find_bone(bone_name)
		if bone != -1:
			return bone
	return -1


## One more bone after the head, at [param point] of the file: it moves nothing, but the ball of the
## head and the body gone limp need it.
static func _add_head_end(skeleton: Skeleton3D, point: Vector3) -> void:
	var head := skeleton.find_bone("Head")
	var bone := skeleton.add_bone(HEAD_TOPS[1])
	skeleton.set_bone_parent(bone, head)
	var place := skeleton.get_bone_global_rest(head).affine_inverse() * point
	skeleton.set_bone_rest(bone, Transform3D(Basis.IDENTITY, place))
	skeleton.set_bone_pose_position(bone, place)


static func _common_clips() -> AnimationLibrary:
	if _clips == null:
		var common := (MODELS[ZombieKinds.Kind.COMMON].scene as PackedScene).instantiate()
		_clips = (common.get_node("AnimationPlayer") as AnimationPlayer).get_animation_library(&"")
		common.free()
	return _clips


## The walk of the file of [param kind], repeating. It was made for these legs, so its hips
## come down by what the skeleton will raise them (see "hips" in [constant MODELS]).
static func _own_walk(kind: ZombieKinds.Kind) -> AnimationLibrary:
	if _own_walks.has(kind):
		return _own_walks[kind]
	var body := (MODELS[kind].scene as PackedScene).instantiate()
	var player := body.get_node("AnimationPlayer") as AnimationPlayer
	var walk := player.get_animation(MODELS[kind].walk).duplicate(true) as Animation
	body.free()
	walk.loop_mode = Animation.LOOP_LINEAR
	var track := walk.find_track(HIPS_TRACK, Animation.TYPE_POSITION_3D)
	for key in walk.track_get_key_count(track):
		var hips: Vector3 = walk.track_get_key_value(track, key)
		walk.track_set_key_value(track, key, hips / MODELS[kind].hips)
	var library := AnimationLibrary.new()
	library.add_animation(&"walk", walk)
	if has_own_stand(kind):
		library.add_animation(&"stand", _pose(walk, MODELS[kind].stand))
	_own_walks[kind] = library
	return library


## A clip that holds [param clip] as it is at [param time].
static func _pose(clip: Animation, time: float) -> Animation:
	var pose := Animation.new()
	pose.loop_mode = Animation.LOOP_LINEAR
	for track in clip.get_track_count():
		var type := clip.track_get_type(track)
		var copy := pose.add_track(type)
		pose.track_set_path(copy, clip.track_get_path(track))
		match type:
			Animation.TYPE_POSITION_3D:
				var place := clip.position_track_interpolate(track, time)
				pose.position_track_insert_key(copy, 0.0, place)
			Animation.TYPE_ROTATION_3D:
				var turn := clip.rotation_track_interpolate(track, time)
				pose.rotation_track_insert_key(copy, 0.0, turn)
			Animation.TYPE_SCALE_3D:
				var size := clip.scale_track_interpolate(track, time)
				pose.scale_track_insert_key(copy, 0.0, size)
	return pose
