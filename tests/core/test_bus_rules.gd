extends GutTest
## Tests for the rules of the bus in game/core/bus_rules.gd (PES-49, K19-Ok, W43-B, W46-Ok).

const STEP := 1.0 / 60.0


func _speed(clock: float) -> float:
	return (BusRules.distance(clock + STEP) - BusRules.distance(clock)) / STEP


func test_the_bus_stands_at_the_stop() -> void:
	assert_eq(BusRules.distance(0.0), 0.0)
	assert_eq(BusRules.distance(BusRules.STOP_TIME), 0.0)
	assert_gt(BusRules.distance(BusRules.STOP_TIME + 0.5), 0.0)


func test_there_are_two_stops_half_a_lap_apart() -> void:
	assert_almost_eq(BusRules.distance(BusRules.LEG_TIME), BusRules.LAP / 2.0, 0.001)
	assert_almost_eq(_speed(BusRules.LEG_TIME + 1.0), 0.0, 0.001)


func test_it_starts_slowly_and_reaches_the_speed_of_a_runner() -> void:
	assert_lt(_speed(BusRules.STOP_TIME + 1.0), Movement.WALK_SPEED / 2.0)
	var full := _speed(BusRules.STOP_TIME + BusRules.START_TIME + 0.5)
	assert_almost_eq(full, Movement.RUN_SPEED, 0.01)


func test_a_runner_15_m_behind_catches_it() -> void:
	var closest := INF
	for tick in 600:
		var time := tick * STEP
		var runner := -15.0 + Movement.RUN_SPEED * time
		closest = minf(closest, BusRules.distance(BusRules.STOP_TIME + time) - runner)
	assert_lt(closest, 0.0)


func test_it_never_jumps_along_the_lap() -> void:
	var before := BusRules.pose(BusRules.distance(0.0))
	var clock := 0.0
	while clock < BusRules.LAP_TIME + 1.0:
		clock += STEP
		var now := BusRules.pose(BusRules.distance(clock))
		var moved := before.origin.distance_to(now.origin)
		var turned := before.basis.z.angle_to(now.basis.z)
		if moved > BusRules.SPEED * STEP + 0.001 or turned > 0.02:
			fail_test("at %.2f s: %.3f m, %.3f rad" % [clock, moved, turned])
			return
		before = now
	pass_test("a whole lap with no jump")


func test_it_moves_to_where_its_front_points() -> void:
	for way: float in [1.0, 8.0, 15.0, 22.0, 40.0, 60.0, 80.0]:
		var here := BusRules.pose(way)
		var ahead := BusRules.pose(way + 0.01).origin - here.origin
		assert_almost_eq(ahead.normalized().dot(-here.basis.z), 1.0, 0.001)


func test_the_doors_face_outwards() -> void:
	var stop := BusRules.pose(0.0)
	assert_gt(stop.basis.x.dot(stop.origin), 0.0)


func test_inside_and_outside() -> void:
	assert_true(BusRules.is_inside(Vector3(0, 0.08, 0)))
	assert_true(BusRules.is_inside(Vector3(1.4, 0.08, -3.2)))
	assert_true(BusRules.is_inside(Vector3(0, 1.2, 0)), "jumping")
	assert_false(BusRules.is_inside(Vector3(1.6, 0, -3.2)))
	assert_false(BusRules.is_inside(Vector3(0, 0, 4.6)))
	assert_false(BusRules.is_inside(Vector3(0, 2.7, 0)), "on the roof")


func test_the_clock_gets_near_the_one_of_the_server() -> void:
	var near := BusRules.follow_clock(10.0, 10.2, STEP)
	assert_between(near, 10.001, 10.199)
	assert_eq(BusRules.follow_clock(10.0, 20.0, STEP), 20.0)


func test_the_clock_goes_the_short_way_round_the_end_of_the_lap() -> void:
	var mine := BusRules.LAP_TIME - 0.1
	var next := BusRules.follow_clock(mine, 0.1, STEP)
	assert_gt(next, mine)


func test_only_the_command_opens_the_test() -> void:
	assert_true(BusRules.test_requested(PackedStringArray(["--onibus"])))
	assert_false(BusRules.test_requested(PackedStringArray()))


func test_the_test_only_plays_with_the_test() -> void:
	assert_false(VersionRules.versions_match(BusRules.test_version("0.4.0"), "0.4.0"))
	assert_false(VersionRules.versions_match(BusRules.test_version(""), ""))
