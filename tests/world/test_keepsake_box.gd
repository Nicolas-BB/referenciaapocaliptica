extends GutTest
## Tests for the secret puzzle in a map (RF-34, E23-A): it waits for the internet, shows the
## places on the screens and starts over with the match.

const BOX := preload("res://game/world/keepsake_box.tscn")
const RACK := preload("res://game/world/internet_rack.tscn")
const SCREEN := preload("res://game/world/clue_screen.tscn")
const PLACES: Array[PackedScene] = [
	preload("res://game/world/torii.tscn"),
	preload("res://game/world/lake.tscn"),
	preload("res://game/world/araucaria.tscn"),
	preload("res://game/world/church.tscn"),
]


func test_it_only_starts_with_the_internet_back() -> void:
	var rack := add_child_autofree(RACK.instantiate()) as InternetRack
	var box := _with_places()
	await wait_physics_frames(3)
	assert_true(box.holders.is_empty())
	rack.solved = true
	await wait_physics_frames(3)
	assert_eq(box.holders, PackedInt32Array([0, 0, 0]))
	assert_eq(box.where.size(), KeepsakeRules.COUNT)


func test_who_leaves_the_match_does_not_take_a_thing_away() -> void:
	var rack := add_child_autofree(RACK.instantiate()) as InternetRack
	var box := _with_places()
	rack.solved = true
	await wait_physics_frames(3)
	var before := box.places.duplicate()
	box.holders = PackedInt32Array([5, KeepsakeRules.IN_BOX, 0])  # nobody here is the 5
	await wait_physics_frames(3)
	assert_eq(box.holders, PackedInt32Array([0, KeepsakeRules.IN_BOX, 0]))
	assert_eq(box.places, before, "with no floor under it, back to its first place")


func test_a_map_with_no_rack_never_starts_it() -> void:
	var box := _with_places()
	await wait_physics_frames(3)
	assert_true(box.holders.is_empty())


func test_the_screens_show_the_places_and_go_dark_in_a_new_match() -> void:
	var box := _with_places()
	var screens: Array[ClueScreen] = []
	for order in KeepsakeRules.COUNT:
		var screen := SCREEN.instantiate() as ClueScreen
		screen.order = order
		screens.append(add_child_autofree(screen))
	box.where = PackedInt32Array([3, 0, 2])
	for screen in screens:
		assert_true(screen.visible)
	var shown := (screens[0].material_override as StandardMaterial3D).albedo_texture
	assert_eq(shown, KeepsakePlace.numbered(get_tree(), 3).picture)
	box.clear()
	for screen in screens:
		assert_false(screen.visible)


func test_the_icons_are_a_secret_until_the_first_one() -> void:
	var box := _with_places()
	var icons := box.get_node("Hud/Icons") as Control
	box.places = PackedVector3Array([Vector3.ZERO, Vector3.ONE, Vector3.UP])
	box.holders = PackedInt32Array([0, 0, 0])
	assert_false(icons.visible)
	box.holders = PackedInt32Array([0, 5, 0])
	assert_true(icons.visible)
	assert_false((box.get_node("Things/Mug") as Node3D).visible, "in the pocket")


func test_the_places_have_other_numbers_and_points_in_their_clearings() -> void:
	_with_places()
	var all := KeepsakePlace.all(get_tree())
	assert_eq(all.size(), PLACES.size())
	for index in all.size():
		assert_eq(all[index].number, index)
		assert_not_null(all[index].picture)
		assert_gt(all[index].get_child_count(), 1)
		for point: Node3D in all[index].get_children():
			var away := Vector2(point.position.x, point.position.z).length()
			assert_lt(away, RoadsideRules.REACHES[index], str(point.get_path()))


func test_nobody_has_to_walk_through_something_solid_to_take_it() -> void:
	for scene in PLACES:
		var place := add_child_autofree(scene.instantiate()) as Node3D
		await wait_physics_frames(2)
		var around := SphereShape3D.new()
		around.radius = 0.5
		for point: Node3D in place.get_node("Keepsake").get_children():
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = around
			query.transform.origin = point.global_position + Vector3.UP * 0.7
			query.collision_mask = 1 | Lake.LAYER_BLOCKERS
			var hits := place.get_world_3d().direct_space_state.intersect_shape(query)
			assert_true(hits.is_empty(), str(point.get_path()))
		place.free()


func _with_places() -> KeepsakeBox:
	for scene in PLACES:
		add_child_autofree(scene.instantiate())
	return add_child_autofree(BOX.instantiate()) as KeepsakeBox
