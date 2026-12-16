extends GutTest
## Tests for the rules of the objects that move in game/core/prop_rules.gd (N85-B, N86-B, N88-A).


func test_a_body_that_does_not_touch_does_not_push() -> void:
	assert_eq(PropRules.push_speed(1.0, 0.3), 0.0)
	assert_almost_eq(PropRules.push_speed(0.65, 0.3), 0.0, 0.0001)  # just touching


func test_the_deeper_the_body_the_stronger_the_push() -> void:
	assert_almost_eq(PropRules.push_speed(0.6, 0.3), 0.5, 0.0001)
	assert_almost_eq(PropRules.push_speed(0.5, 0.3), 1.5, 0.0001)


func test_a_push_has_a_limit() -> void:
	assert_eq(PropRules.push_speed(0.0, 0.3), PropRules.PUSH_SPEED)


func test_every_gun_pushes_the_same_per_shot() -> void:
	for weapon: int in WeaponRules.STATS:
		var whole := PropRules.pellet_push(weapon) * WeaponRules.pellets(weapon)
		assert_almost_eq(whole, PropRules.SHOT_PUSH, 0.0001)


func test_a_still_object_is_not_sent() -> void:
	var place := Vector3(1, 0, 2)
	var turn := Quaternion(Vector3.UP, 0.5)
	assert_false(PropRules.moved(place, turn, place, turn))
	assert_false(PropRules.moved(place, turn, place + Vector3(0.001, 0, 0), turn))


func test_a_move_or_a_turn_is_sent() -> void:
	var place := Vector3(1, 0, 2)
	var turn := Quaternion(Vector3.UP, 0.5)
	assert_true(PropRules.moved(place, turn, place + Vector3(0.01, 0, 0), turn))
	assert_true(PropRules.moved(place, turn, place, Quaternion(Vector3.UP, 0.52)))


func test_the_others_follow_without_passing_the_place() -> void:
	assert_eq(PropRules.follow(0.0), 0.0)
	assert_between(PropRules.follow(1.0 / 60.0), 0.2, 0.3)
	assert_between(PropRules.follow(10.0), 0.999, 1.0)
