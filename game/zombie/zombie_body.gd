class_name ZombieBody
extends RefCounted
## Builds the 3D body of each kind of zombie (PES-41): the models made with Meshy (X16-Ok,
## X183-A), all with the same skeleton, and the shapes the shots hit. Only the file of the
## common one has all the clips, and the others borrow them, so every kind hits and falls the
## same way. The tank walks with the clip of its own file (X192-A).

## By kind: the file; the height of the zombie (X42-A, X186-A, X191-A) and of the model in the
## file; how high its hips are in the file compared with the common one: the clips move the
## hips by that much more, or longer legs would sink into the floor; and the capsule of the
## body (X56-A, N156-A) and the ball of the head (X52-A) that the shots hit. All in m.
const MODELS := {
	ZombieKinds.Kind.COMMON:
	{
		"scene": preload("res://assets/zombie/zombie.glb"),
		"height": 1.8,
		"file_height": 1.7,
		"hips": 1.0,
		"body_radius": 0.35,
		"body_height": 1.45,
		"head_radius": 0.15,
	},
	ZombieKinds.Kind.FAST:
	{
		"scene": preload("res://assets/zombie/intern.glb"),
		"height": 1.76,
		"file_height": 1.66,
		"hips": 1.053,
		"body_radius": 0.35,
		"body_height": 1.45,
		"head_radius": 0.15,
	},
	ZombieKinds.Kind.TANK:
	{
		"scene": preload("res://assets/zombie/guard.glb"),
		"height": 2.1,
		"file_height": 1.64,
		"hips": 1.04,
		"body_radius": 0.45,
		"body_height": 1.7,
		"head_radius": 0.17,
		"arm_area": true,  # its arms are too far from the capsule (N157-A)
		"walk": "Mummy_Stagger_inplace",
		"walk_speed": 1.13,  # its feet go at 0.44 m/s, and the tank at 0.5
	},
}
## The bone at the top of the head: Meshy does not always give it the same name.
const HEAD_TOPS: Array[String] = ["head_end", "HeadEnd"]
const OWN_WALK := "own/walk"  # the walk of a kind that has its own
const HIPS_TRACK := ^"Armature/Skeleton3D:Hips"  # the hips in the clips, from the model

static var _clips: AnimationLibrary = null  # the clips of the common one, shared by all
static var _own_walks := {}  # kind -> the library with its own walk, shared by that kind


## The body of [param kind], ready to be added to a zombie.
static func build(kind: ZombieKinds.Kind) -> Node3D:
	var data: Dictionary = MODELS[kind]
	var model := (data.scene as PackedScene).instantiate() as Node3D
	model.name = "Model"
	model.scale = Vector3.ONE * data.height / data.file_height
	model.rotation.y = PI  # the file faces +Z, and the front of a node is -Z
	(model.get_node("Armature/Skeleton3D") as Skeleton3D).motion_scale = data.hips
	if kind != ZombieKinds.Kind.COMMON:
		var player := model.get_node("AnimationPlayer") as AnimationPlayer
		if has_own_walk(kind):
			player.add_animation_library(&"own", _own_walk(kind, player))
		player.remove_animation_library(&"")
		player.add_animation_library(&"", _common_clips())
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
	return MODELS[kind].has("walk")


## The bone at the top of the head of [param skeleton], or -1.
static func head_top(skeleton: Skeleton3D) -> int:
	for bone_name in HEAD_TOPS:
		var bone := skeleton.find_bone(bone_name)
		if bone != -1:
			return bone
	return -1


static func _common_clips() -> AnimationLibrary:
	if _clips == null:
		var common := (MODELS[ZombieKinds.Kind.COMMON].scene as PackedScene).instantiate()
		_clips = (common.get_node("AnimationPlayer") as AnimationPlayer).get_animation_library(&"")
		common.free()
	return _clips


## The walk of the file of [param kind], repeating. It was made for these legs, so its hips
## come down by what the skeleton will raise them (see "hips" in [constant MODELS]).
static func _own_walk(kind: ZombieKinds.Kind, player: AnimationPlayer) -> AnimationLibrary:
	if _own_walks.has(kind):
		return _own_walks[kind]
	var walk := player.get_animation(MODELS[kind].walk).duplicate(true) as Animation
	walk.loop_mode = Animation.LOOP_LINEAR
	var track := walk.find_track(HIPS_TRACK, Animation.TYPE_POSITION_3D)
	for key in walk.track_get_key_count(track):
		var hips: Vector3 = walk.track_get_key_value(track, key)
		walk.track_set_key_value(track, key, hips / MODELS[kind].hips)
	var library := AnimationLibrary.new()
	library.add_animation(&"walk", walk)
	_own_walks[kind] = library
	return library
