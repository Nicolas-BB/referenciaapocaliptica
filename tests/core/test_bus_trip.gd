extends GutTest
## Tests for the trips of the bus in game/core/bus_trip.gd (PES-48, N199-C, N205-A to N207-A).

const STEP := 1.0 / 60.0
const TITLES: PackedStringArray = ["escritório", "posto", "data center", "shopping"]


func _trip(stop: int, legs: int, clock: float) -> BusTrip:
	var trip := BusTrip.new()
	trip.unpack(Vector3(stop, legs, clock))
	return trip


func test_it_stands_until_somebody_tells_it_to_leave() -> void:
	var trip := BusTrip.new()
	trip.advance(500.0)
	assert_eq(trip.stop, 0)
	assert_eq(trip.distance(), 0.0)


func test_it_waits_for_the_horn_then_goes_to_the_next_stop() -> void:
	var trip := BusTrip.new()
	trip.start(1, BusRules.DEPART_WAIT)
	trip.advance(BusRules.DEPART_WAIT - 0.1)
	assert_true(trip.is_waiting())
	assert_eq(trip.distance(), 0.0)
	trip.advance(1.0)
	assert_true(trip.is_moving())
	assert_gt(trip.distance(), 0.0)
	trip.advance(BusRules.travel_time(BusRules.LEG))
	assert_eq(trip.stop, 1)
	assert_eq(trip.legs, 0)
	assert_almost_eq(trip.distance(), BusRules.LEG, 0.001)


func test_after_the_last_stop_comes_the_first() -> void:
	var trip := _trip(3, 1, 0.0)
	trip.advance(BusRules.travel_time(BusRules.LEG) + 0.1)
	assert_eq(trip.stop, 0)


func test_a_call_goes_round_with_no_stop_on_the_way() -> void:
	var trip := _trip(1, 0, 20.0)
	assert_eq(trip.legs_to(0), 3)
	assert_eq(trip.legs_to(1), 0)
	trip.start(trip.legs_to(0), BusRules.CALL_WAIT)
	trip.advance(BusRules.CALL_WAIT + BusRules.travel_time(BusRules.LEG))
	assert_true(trip.is_moving(), "it does not stop at the second one")
	assert_almost_eq(trip.seconds_left(), 2.0 * BusRules.LEG / BusRules.SPEED, 0.01)


func test_a_pc_gets_near_the_server_little_by_little() -> void:
	var mine := _trip(0, 1, 10.0)
	mine.follow(_trip(0, 1, 10.2), STEP)
	assert_between(mine.clock, 10.001, 10.199)
	mine.follow(_trip(0, 1, 15.0), STEP)
	assert_eq(mine.clock, 15.0)


func test_a_pc_follows_the_server_to_another_trip_and_out_of_it() -> void:
	var mine := _trip(2, 0, 30.0)
	mine.follow(_trip(2, 1, -5.0), STEP)
	assert_true(mine.is_waiting())
	mine.follow(_trip(2, 0, 0.0), STEP)
	assert_eq(mine.legs, 0, "somebody gave it up")


func test_getting_there_a_moment_before_or_after_is_the_same_trip() -> void:
	var end := BusRules.travel_time(BusRules.LEG)
	var late := _trip(0, 1, end - 0.1)
	late.follow(_trip(1, 0, 0.0), STEP)
	assert_eq(late.legs, 1, "it finishes its way")
	var early := _trip(1, 0, 0.1)
	early.follow(_trip(0, 1, end - 0.1), STEP)
	assert_eq(early.legs, 0, "it does not go back")


func test_the_panel_leaves_or_gives_it_up() -> void:
	assert_eq(
		_trip(0, 0, 9.0).panel_prompt("E", TITLES), PackedStringArray(["E", "Partir · posto"])
	)
	assert_eq(
		_trip(0, 1, -2.0).panel_prompt("E", TITLES), PackedStringArray(["E", "Cancelar a partida"])
	)
	assert_true(_trip(0, 1, 2.0).panel_prompt("E", TITLES).is_empty())


func test_the_button_of_a_stop_calls_or_tells_when_it_comes() -> void:
	assert_true(_trip(1, 0, 9.0).stop_prompt("E", 1).is_empty(), "it is here")
	assert_eq(_trip(1, 0, 9.0).stop_prompt("E", 3), PackedStringArray(["E", "Chamar o ônibus"]))
	var coming := _trip(1, 2, -10.0)
	var left := ceili(10.0 + BusRules.travel_time(2.0 * BusRules.LEG))
	assert_eq(coming.stop_prompt("E", 3), PackedStringArray(["", "O ônibus chega em %d s" % left]))
	assert_eq(coming.stop_prompt("E", 0), PackedStringArray(["", "O ônibus está em viagem"]))


func test_the_notice_tells_the_next_stop() -> void:
	assert_eq(_trip(0, 0, 9.0).notice(TITLES), "")
	assert_eq(_trip(0, 1, -4.2).notice(TITLES), "Saindo em 5 · próxima parada: posto")
	assert_eq(_trip(0, 1, 2.0).notice(TITLES), "Próxima parada: posto")
	assert_eq(_trip(0, 1, 15.0).notice(TITLES), "")
	var end := BusRules.travel_time(BusRules.LEG)
	assert_eq(_trip(0, 1, end - 2.0).notice(TITLES), "Chegando: posto")
