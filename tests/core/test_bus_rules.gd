extends GutTest
## Tests for the lap of the bus in game/core/bus_rules.gd (PES-48, K19-Ok, W43-B, W46-Ok, W55-A).

const STEP := 1.0 / 60.0


func _speed(time: float) -> float:
	return (BusRules.way(time + STEP, BusRules.LEG) - BusRules.way(time, BusRules.LEG)) / STEP


func test_a_leg_takes_about_30_s_and_220_m() -> void:
	assert_almost_eq(BusRules.LEG, 220.0, 2.0)
	assert_almost_eq(BusRules.travel_time(BusRules.LEG), 30.0, 2.0)


func test_a_trip_starts_and_ends_standing() -> void:
	var time := BusRules.travel_time(BusRules.LEG)
	assert_eq(BusRules.way(-3.0, BusRules.LEG), 0.0)
	assert_almost_eq(BusRules.way(time, BusRules.LEG), BusRules.LEG, 0.001)
	assert_almost_eq(BusRules.way(time + 5.0, BusRules.LEG), BusRules.LEG, 0.001)
	assert_lt(_speed(time - 0.1), 0.5)


func test_it_starts_slowly_and_reaches_the_speed_of_a_runner() -> void:
	assert_lt(_speed(1.0), Movement.WALK_SPEED / 2.0)
	assert_almost_eq(_speed(BusRules.START_TIME + 0.5), Movement.RUN_SPEED, 0.01)


func test_a_runner_15_m_behind_catches_it() -> void:
	var closest := INF
	for tick in 600:
		var time := tick * STEP
		var runner := -15.0 + Movement.RUN_SPEED * time
		closest = minf(closest, BusRules.way(time, BusRules.LEG) - runner)
	assert_lt(closest, 0.0)


func test_it_never_jumps_along_the_lap() -> void:
	var step := BusRules.SPEED * STEP
	var before := BusRules.pose(0.0)
	var along := 0.0
	while along < BusRules.LAP + 1.0:
		along += step
		var now := BusRules.pose(along)
		var moved := before.origin.distance_to(now.origin)
		var turned := before.basis.z.angle_to(now.basis.z)
		if moved > step + 0.001 or turned > 0.02:
			fail_test("at %.2f m: %.3f m, %.3f rad" % [along, moved, turned])
			return
		before = now
	pass_test("a whole lap with no jump")


func test_it_moves_to_where_its_front_points() -> void:
	for along: float in [1.0, 97.0, 105.0, 120.0, 219.0, 330.0, 700.0, 870.0]:
		var here := BusRules.pose(along)
		var ahead := BusRules.pose(along + 0.01).origin - here.origin
		assert_almost_eq(ahead.normalized().dot(-here.basis.z), 1.0, 0.001)


func test_each_stop_is_in_the_middle_of_a_side_with_the_doors_outwards() -> void:
	var sides: Array[Vector3] = [Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT, Vector3.BACK]
	for stop in BusRules.STOPS:
		var place := BusRules.pose(stop * BusRules.LEG)
		assert_almost_eq(place.origin, sides[stop] * BusRules.HALF_SIDE, Vector3.ONE * 0.01)
		assert_almost_eq(place.basis.x, sides[stop], Vector3.ONE * 0.001)


func test_inside_and_outside() -> void:
	assert_true(BusRules.is_inside(Vector3(0, 0.08, 0)))
	assert_true(BusRules.is_inside(Vector3(1.4, 0.08, -3.2)))
	assert_true(BusRules.is_inside(Vector3(0, 1.2, 0)), "jumping")
	assert_false(BusRules.is_inside(Vector3(1.6, 0, -3.2)))
	assert_false(BusRules.is_inside(Vector3(0, 0, 4.6)))
	assert_false(BusRules.is_inside(Vector3(0, 2.7, 0)), "on the roof")


func test_only_the_front_reaches_the_panel() -> void:
	assert_true(BusRules.can_use_panel(Vector3(0.3, 0.08, -3.6)))
	assert_false(BusRules.can_use_panel(Vector3(0, 0.08, -2.0)))
	assert_false(BusRules.can_use_panel(Vector3(0, 0, -4.9)), "outside, in front of the bus")


func test_it_runs_over_only_what_it_touches_and_only_when_it_moves() -> void:
	var ahead := Vector3(0, 0, -4.8)
	assert_true(BusRules.runs_over(ahead, BusRules.SPEED))
	assert_false(BusRules.runs_over(ahead, 0.0), "standing")
	assert_false(BusRules.runs_over(Vector3(0, 0, -6.0), BusRules.SPEED), "not there yet")
	assert_false(BusRules.runs_over(Vector3(2.5, 0, 0), BusRules.SPEED), "beside it")
