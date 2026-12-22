class_name ZombieBody
extends RefCounted
## Builds the 3D body of each kind of zombie (PES-41): the models made with Meshy (X16-Ok,
## X183-A), all with the same skeleton. Only the file of the common one has the clips, and the
## others borrow them, so every kind walks, hits and falls the same way.

## By kind: the file, the height of the zombie (X42-A), the height of the model in the file,
## in m, and how high its hips are in the file compared with the common one: the clips move the
## hips by that much more, or longer legs would sink into the floor.
const MODELS := {
	ZombieKinds.Kind.COMMON:
	{
		"scene": preload("res://assets/zombie/zombie.glb"),
		"height": 1.8,
		"file_height": 1.7,
		"hips": 1.0,
	},
	ZombieKinds.Kind.FAST:
	{
		"scene": preload("res://assets/zombie/intern.glb"),
		"height": 1.76,
		"file_height": 1.66,
		"hips": 1.053,
	},
}
## The bone at the top of the head: Meshy does not always give it the same name.
const HEAD_TOPS: Array[String] = ["head_end", "HeadEnd"]

static var _clips: AnimationLibrary = null  # the clips of the common one, shared by all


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
		player.remove_animation_library(&"")
		player.add_animation_library(&"", _common_clips())
	return model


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
