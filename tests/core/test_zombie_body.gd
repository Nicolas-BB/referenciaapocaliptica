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


func test_the_werewolf_has_the_clips_of_its_leap() -> void:
	var model: Node3D = autofree(ZombieBody.build(ZombieKinds.Kind.WEREWOLF))
	var player := model.get_node("AnimationPlayer") as AnimationPlayer
	for clip_name: String in Leaper.CLIP_NAMES.values():
		assert_true(player.has_animation(clip_name), clip_name)
	assert_almost_eq(player.get_animation("Crouch").length, LeapRules.TIMES[1], 0.01)


func test_all_but_the_fast_one_walk_with_another_clip() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		var model: Node3D = autofree(ZombieBody.build(kind))
		var player := model.get_node("AnimationPlayer") as AnimationPlayer
		var own := kind != ZombieKinds.Kind.FAST  # it only runs
		assert_eq(ZombieBody.has_own_walk(kind), own, "kind %d" % kind)
		assert_eq(player.has_animation(ZombieBody.OWN_WALK), own, "kind %d" % kind)


func test_every_body_has_the_bones_the_game_uses() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		var model: Node3D = autofree(ZombieBody.build(kind))
		var skeleton := model.get_node("Armature/Skeleton3D") as Skeleton3D
		assert_ne(skeleton.find_bone("Head"), -1, "kind %d, the head" % kind)
		assert_ne(ZombieBody.head_top(skeleton), -1, "kind %d, the top of the head" % kind)
		for limb: Array in Flinch.LIMBS:
			for bone_name: String in [limb[1], limb[2]]:
				assert_ne(skeleton.find_bone(bone_name), -1, "kind %d, %s" % [kind, bone_name])


func test_the_shots_find_a_wider_and_taller_tank() -> void:
	var common := ZombieBody.body_shape(ZombieKinds.Kind.COMMON)
	assert_almost_eq(common.radius, 0.35, 0.001)
	assert_almost_eq(common.height, 1.45, 0.001)
	assert_almost_eq(ZombieBody.head_shape(ZombieKinds.Kind.COMMON).radius, 0.15, 0.001)
	var tank := ZombieBody.body_shape(ZombieKinds.Kind.TANK)
	assert_almost_eq(tank.radius, 0.45, 0.001)
	assert_almost_eq(tank.height, 1.7, 0.001)
	assert_almost_eq(ZombieBody.head_shape(ZombieKinds.Kind.TANK).radius, 0.17, 0.001)


func test_a_shot_to_the_arms_hits_the_tank_but_not_its_head() -> void:
	var tank := Zombie.new()
	var arms := ArmArea.new()
	var head := Area3D.new()
	tank.add_child(arms)
	tank.add_child(head)
	assert_eq(Zombie.hit_by(arms), tank)
	assert_false(Zombie.is_head(arms))
	assert_true(Zombie.is_head(head))
	tank._flinch.free()  # outside the tree, no skeleton holds it
	tank.free()


func test_only_the_wide_ones_and_the_dog_need_the_area_of_the_arms() -> void:
	var wide := [
		ZombieKinds.Kind.TANK,
		ZombieKinds.Kind.BLOATED,
		ZombieKinds.Kind.WEREWOLF,
		ZombieKinds.Kind.HOUND,
	]
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		assert_eq(ZombieBody.has_arm_area(kind), kind in wide, "kind %d" % kind)


func test_each_limb_of_the_dog_goes_from_a_bone_to_one_that_hangs_from_it() -> void:
	var model: Node3D = autofree(ZombieBody.build(ZombieKinds.Kind.HOUND))
	var skeleton := model.get_node("Armature/Skeleton3D") as Skeleton3D
	for limb: Array in ZombieBody.MODELS[ZombieKinds.Kind.HOUND].limbs:
		var end := skeleton.find_bone(limb[1])
		assert_ne(end, -1, limb[1])
		assert_eq(skeleton.get_bone_parent(end), skeleton.find_bone(limb[0]), limb[1])


func test_the_bloated_one_stands_in_a_pose_of_its_walk() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.Kind.values():
		var own := kind == ZombieKinds.Kind.BLOATED
		assert_eq(ZombieBody.has_own_stand(kind), own, "kind %d" % kind)
	var model: Node3D = autofree(ZombieBody.build(ZombieKinds.Kind.BLOATED))
	var player := model.get_node("AnimationPlayer") as AnimationPlayer
	assert_true(player.has_animation(ZombieBody.OWN_STAND))


func test_the_shots_find_a_belly_90_cm_wide() -> void:
	var bloated := ZombieBody.body_shape(ZombieKinds.Kind.BLOATED)
	assert_almost_eq(bloated.radius, 0.45, 0.001)


func test_every_zombie_fits_through_every_entry() -> void:
	for zombie: ZombieKinds.Kind in ZombieKinds.Kind.values():
		var width := ZombieBody.body_shape(zombie).radius * 2.0
		for entry: BarricadeRules.Kind in BarricadeRules.Kind.values():
			assert_lt(width, BarricadeRules.width(entry), "kind %d" % zombie)
		assert_lt(ZombieBody.MODELS[zombie].height, BarricadeRules.HEIGHT, "kind %d" % zombie)
