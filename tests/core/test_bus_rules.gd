extends GutTest
## Tests for the bus in game/core/bus_rules.gd (PES-48, K19-Ok, W43-B, W46-Ok). Its way round the
## city is in test_bus_route.gd.

const STEP := 1.0 / 60.0
const LEG := 220.0  # m


func _speed(time: float) -> float:
	return (BusRules.way(time + STEP, LEG) - BusRules.way(time, LEG)) / STEP


func test_220_m_take_about_30_s() -> void:
	assert_almost_eq(BusRules.travel_time(LEG), 30.0, 2.0)


func test_a_trip_starts_and_ends_standing() -> void:
	var time := BusRules.travel_time(LEG)
	assert_eq(BusRules.way(-3.0, LEG), 0.0)
	assert_almost_eq(BusRules.way(time, LEG), LEG, 0.001)
	assert_almost_eq(BusRules.way(time + 5.0, LEG), LEG, 0.001)
	assert_lt(_speed(time - 0.1), 0.5)


func test_it_starts_slowly_and_reaches_the_speed_of_a_runner() -> void:
	assert_lt(_speed(1.0), Movement.WALK_SPEED / 2.0)
	assert_almost_eq(_speed(BusRules.START_TIME + 0.5), Movement.RUN_SPEED, 0.01)


func test_a_runner_15_m_behind_catches_it() -> void:
	var closest := INF
	for tick in 600:
		var time := tick * STEP
		var runner := -15.0 + Movement.RUN_SPEED * time
		closest = minf(closest, BusRules.way(time, LEG) - runner)
	assert_lt(closest, 0.0)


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
