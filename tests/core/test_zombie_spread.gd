extends GutTest
## Tests for how the zombies open to the side without holding each other back, in
## game/core/zombie_rules.gd (N314).

const FRONT := Vector3.FORWARD


func test_alone_it_goes_straight() -> void:
	assert_true(ZombieRules.spread([Vector3.ZERO], 0, FRONT).is_zero_approx())


func test_far_from_the_others_it_goes_straight() -> void:
	var places: Array[Vector3] = [Vector3.ZERO, Vector3(ZombieRules.SPREAD_DISTANCE, 0.0, 0.0)]
	assert_true(ZombieRules.spread(places, 0, FRONT).is_zero_approx())


func test_two_side_by_side_open_away_from_each_other() -> void:
	var places: Array[Vector3] = [Vector3.ZERO, Vector3(0.3, 0.0, 0.0)]
	assert_lt(ZombieRules.spread(places, 0, FRONT).x, 0.0)
	assert_gt(ZombieRules.spread(places, 1, FRONT).x, 0.0)


func test_two_in_the_same_place_take_opposite_sides() -> void:
	var places: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var first := ZombieRules.spread(places, 0, FRONT)
	assert_almost_eq(first.length(), ZombieRules.SPREAD_SPEED, 0.001)
	assert_almost_eq(ZombieRules.spread(places, 1, FRONT), -first, Vector3.ONE * 0.001)


func test_it_never_pushes_forwards_or_backwards() -> void:
	var places: Array[Vector3] = [Vector3.ZERO, Vector3(0.1, 0.0, -0.4), Vector3(0.2, 0.0, 0.3)]
	for own in places.size():
		assert_almost_eq(ZombieRules.spread(places, own, FRONT).dot(FRONT), 0.0, 0.001)


func test_a_crowd_does_not_push_faster_than_the_limit() -> void:
	var places: Array[Vector3] = [Vector3.ZERO]
	for index in 10:
		places.append(Vector3(0.1, 0.0, 0.0))
	var push := ZombieRules.spread(places, 0, FRONT)
	assert_almost_eq(push.length(), ZombieRules.SPREAD_SPEED, 0.001)


func test_one_on_another_floor_does_not_count() -> void:
	var places: Array[Vector3] = [Vector3.ZERO, Vector3(0.1, 3.5, 0.0)]
	assert_true(ZombieRules.spread(places, 0, FRONT).is_zero_approx())


func test_the_zombies_do_not_collide_with_each_other() -> void:
	var state := (load("res://game/zombie/zombie.tscn") as PackedScene).get_state()
	var mask := 0
	for index in state.get_node_property_count(0):
		if state.get_node_property_name(0, index) == &"collision_mask":
			mask = state.get_node_property_value(0, index)
	assert_eq(mask, 19)  # the map, the players and the boards
