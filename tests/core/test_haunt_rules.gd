extends GutTest
## Tests for when and where the ghost of Fabiano shows up (N296-A, N304-A).


func test_it_comes_more_with_each_puzzle_and_never_all_the_time() -> void:
	assert_eq(HauntRules.gap(0), 240.0)
	assert_eq(HauntRules.gap(1), 180.0)
	assert_eq(HauntRules.gap(3), 60.0)
	assert_eq(HauntRules.gap(4), 60.0)


func test_the_place_is_ahead_and_far() -> void:
	var from := Vector3(5, 1, -3)
	for side: float in [0.0, 0.5, 1.0]:
		for away: float in [0.0, 1.0]:
			var way := HauntRules.spot(from, 0.6, side, away) - from
			var ahead := Vector3.FORWARD.rotated(Vector3.UP, 0.6)
			assert_between(way.length(), HauntRules.NEAREST - 0.01, HauntRules.FARTHEST + 0.01)
			assert_lt(way.angle_to(ahead), 0.71, "in the view of the player")


func test_it_goes_when_somebody_comes_close_or_after_a_while() -> void:
	var place := Vector3.ZERO
	var far: Array[Vector3] = [Vector3(20, 0, 0), Vector3(0, 0, 11)]
	var close: Array[Vector3] = [Vector3(20, 0, 0), Vector3(0, 0, 9.5)]
	assert_false(HauntRules.must_go(place, far, 5.9))
	assert_true(HauntRules.must_go(place, far, 6.0))
	assert_true(HauntRules.must_go(place, close, 0.1))


func test_it_never_comes_where_it_would_go_at_once() -> void:
	assert_gt(HauntRules.NEAREST - HauntRules.MOVED, HauntRules.SHY)
	assert_false(HauntRules.is_far(Vector3.ZERO, [Vector3(30, 0, 0), Vector3(8, 0, 0)]))
	assert_true(HauntRules.is_far(Vector3.ZERO, [Vector3(30, 0, 0), Vector3(14, 0, 0)]))


func test_a_floor_too_far_from_the_place_is_another_place() -> void:
	assert_true(HauntRules.is_there(Vector3(1, 1.5, 0), Vector3(0, 0, 0)))
	assert_false(HauntRules.is_there(Vector3(2, 0, 0), Vector3(0, 0, 0)))


func test_it_never_comes_on_another_floor_of_the_building() -> void:
	assert_false(HauntRules.is_there(Vector3(0, 0.1, 0), Vector3(0, -4.5, 0)))
