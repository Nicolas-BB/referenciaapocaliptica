extends GutTest
## Tests for the ghost of Fabiano in a match (RF-33, E22-A): alone, it never shows up, and nothing
## in the game may hit it.

const GHOST := preload("res://game/world/fabiano_ghost.tscn")


func test_with_no_player_it_never_shows_up() -> void:
	var ghost := add_child_autofree(GHOST.instantiate()) as FabianoGhost
	ghost.here = true
	await wait_physics_frames(2)
	assert_false(ghost.here)


func test_a_new_match_sends_it_away() -> void:
	var ghost := add_child_autofree(GHOST.instantiate()) as FabianoGhost
	ghost.here = true
	ghost.clear()
	assert_false(ghost.here)


func test_nothing_hits_it() -> void:
	var ghost := add_child_autofree(GHOST.instantiate()) as FabianoGhost
	assert_true(ghost.find_children("*", "CollisionObject3D", true, false).is_empty())


func test_it_stands_with_the_arms_down() -> void:
	var ghost := add_child_autofree(GHOST.instantiate()) as FabianoGhost
	var bones: Skeleton3D = ghost.find_children("*", "Skeleton3D", true, false)[0]
	for arm: String in ["Left", "Right"]:
		var hand := bones.get_bone_global_pose(bones.find_bone(arm + "Hand")).origin
		var shoulder := bones.get_bone_global_pose(bones.find_bone(arm + "UpperArm")).origin
		assert_lt(hand.y, shoulder.y - 0.35, arm)
		assert_almost_eq(hand.x, shoulder.x, 0.2, arm)


func test_the_corn_hides_what_is_behind_it() -> void:
	var corn := Corn.new()
	corn.grow(Rect2(-200, -212, 338.6, 416))
	add_child_autofree(corn)
	var inside := Vector3(40, 1.6, 0)  # the middle of the field
	assert_true(corn.hides(inside, inside + Vector3(12, 0, 0)))
	var high := inside + Vector3.UP * 5.0
	assert_false(corn.hides(high, high + Vector3(12, 0, 0)))
