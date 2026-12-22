extends GutTest
## Each kind of zombie needs a body that works with the clips, the hits and the head shots.


func test_every_kind_has_a_body() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		assert_true(ZombieBody.MODELS.has(kind), "kind %d" % kind)


func test_every_body_has_every_clip() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		var model: Node3D = autofree(ZombieBody.build(kind))
		var player := model.get_node("AnimationPlayer") as AnimationPlayer
		for clip_name: String in Zombie.CLIP_NAMES.values():
			assert_true(player.has_animation(clip_name), "kind %d, %s" % [kind, clip_name])


func test_every_body_has_the_bones_the_game_uses() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		var model: Node3D = autofree(ZombieBody.build(kind))
		var skeleton := model.get_node("Armature/Skeleton3D") as Skeleton3D
		assert_ne(skeleton.find_bone("Head"), -1, "kind %d, the head" % kind)
		assert_ne(ZombieBody.head_top(skeleton), -1, "kind %d, the top of the head" % kind)
		for limb: Array in Flinch.LIMBS:
			for bone_name: String in [limb[1], limb[2]]:
				assert_ne(skeleton.find_bone(bone_name), -1, "kind %d, %s" % [kind, bone_name])
