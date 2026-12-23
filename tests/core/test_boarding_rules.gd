extends GutTest
## Tests for the zombies that climb into the bus in game/core/boarding_rules.gd (PES-67).

const TRIP := 31.0  # s


func test_three_with_one_player_and_one_more_for_each_extra_one() -> void:
	assert_eq(BoardingRules.total(1), 3)
	assert_eq(BoardingRules.total(2), 4)
	assert_eq(BoardingRules.total(4), 6)


func test_nobody_comes_at_the_departure() -> void:
	assert_eq(BoardingRules.due(0.0, TRIP, 4), 0)
	assert_eq(BoardingRules.due(BoardingRules.FIRST_AT - 0.1, TRIP, 4), 0)
	assert_eq(BoardingRules.due(BoardingRules.FIRST_AT, TRIP, 4), 1)


func test_they_are_spread_over_the_trip() -> void:
	for riders: int in [1, 2, 4]:
		var before := 0
		var clock := 0.0
		while clock < TRIP:
			var due := BoardingRules.due(clock, TRIP, riders)
			assert_between(due - before, 0, 1)
			before = due
			clock += 0.1
		assert_eq(before, BoardingRules.total(riders))


func test_the_last_one_has_time_to_get_in() -> void:
	var clock := TRIP - BoardingRules.LAST_BEFORE + 0.01
	assert_eq(BoardingRules.due(clock, TRIP, 1), BoardingRules.total(1))
	assert_gt(BoardingRules.LAST_BEFORE, BoardingRules.TIME)


func test_only_the_common_and_the_fast_ones_climb_in() -> void:
	assert_true(BoardingRules.can_board(ZombieKinds.Kind.COMMON))
	assert_true(BoardingRules.can_board(ZombieKinds.Kind.FAST))
	assert_false(BoardingRules.can_board(ZombieKinds.Kind.TANK))
	assert_false(BoardingRules.can_board(ZombieKinds.Kind.BLOATED))


func test_it_starts_outside_and_ends_inside() -> void:
	for door in BoardingRules.DOORS.size():
		var start := BoardingRules.place(door, BoardingRules.TIME)
		assert_false(BusRules.is_inside(start))
		assert_lt(start.y, -1.5)
		assert_true(BusRules.is_inside(BoardingRules.place(door, 0.0)))


func test_it_hangs_from_the_window_for_3_s_then_goes_to_the_door() -> void:
	for door in BoardingRules.DOORS.size():
		var hanging := 0.0
		var left := BoardingRules.TIME
		while left > 0.0:
			var at := BoardingRules.place(door, left)
			if not BoardingRules.is_at_door(left):
				assert_almost_eq(at.x, BoardingRules.OUTSIDE, 0.001)
				assert_eq(BoardingRules.hold(at), 1.0)
			else:
				assert_almost_eq(at.z, BoardingRules.DOORS[door], 0.001)
			var up := absf(at.y - BoardingRules.HANG_HEIGHT) < 0.001
			if up and absf(at.z - BoardingRules.WINDOWS[door]) < 0.001:
				hanging += 0.05
			left -= 0.05
		assert_almost_eq(hanging, BoardingRules.HANG_TIME, 0.2)
		assert_eq(BoardingRules.hold(BoardingRules.place(door, 0.0)), 0.0)


func test_two_of_them_never_hang_from_the_same_window() -> void:
	var nobody: Array[Vector3] = []
	assert_eq(BoardingRules.open_doors(nobody, [0]), [1] as Array[int])
	assert_eq(BoardingRules.open_doors(nobody, [0, 1]), [] as Array[int])


func test_all_of_them_fit_in_the_trip() -> void:
	var for_each := (TRIP - BoardingRules.FIRST_AT) * BoardingRules.DOORS.size()
	assert_gt(for_each, BoardingRules.total(4) * BoardingRules.TIME)


func test_it_comes_by_the_door_with_nobody_in_the_way() -> void:
	var in_front: Array[Vector3] = [Vector3(1.0, 0.1, BoardingRules.DOORS[0])]
	assert_true(BoardingRules.is_taken(0, in_front))
	assert_false(BoardingRules.is_taken(1, in_front))
	assert_eq(BoardingRules.open_doors(in_front), [1] as Array[int])


func test_standing_in_both_doors_does_not_stop_them() -> void:
	var bodies: Array[Vector3] = [
		Vector3(1.0, 0.1, BoardingRules.DOORS[0]), Vector3(1.0, 0.1, BoardingRules.DOORS[1])
	]
	assert_eq(BoardingRules.open_doors(bodies), [0, 1] as Array[int])
