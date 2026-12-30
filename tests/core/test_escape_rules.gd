extends GutTest
## Tests for the escape in game/core/escape_rules.gd and its ways in game/core/turned_way.gd
## (RF-36, E24-A, N303-A, N313-A).

const HALF := BusRules.WIDTH / 2.0


func _routes() -> Array[TurnedWay]:
	var routes: Array[TurnedWay] = [EscapeRules.leaving()]
	for stop in BusRoute.STOPS.size():
		routes.append(EscapeRules.coming(stop))
	return routes


func test_a_way_with_one_corner_turns_and_ends_at_its_last_point() -> void:
	var points: Array[Vector2] = [Vector2(0, 0), Vector2(0, -40), Vector2(40, -40)]
	var way := TurnedWay.new(points, 10.0)
	assert_almost_eq(way.length, 60.0 + 10.0 * PI / 2.0, 0.01)
	assert_almost_eq(way.pose(10.0).origin, Vector3(0, 0, -10), Vector3.ONE * 0.01)
	assert_almost_eq(way.pose(way.length).origin, Vector3(40, 0, -40), Vector3.ONE * 0.01)
	assert_almost_eq(-way.pose(way.length).basis.z, Vector3.RIGHT, Vector3.ONE * 0.01)


func test_the_bus_never_jumps_nor_turns_at_once() -> void:
	for route in _routes():
		assert_gt(route.tightest(), 0.0)
		var before := route.pose(0.0)
		for step in range(1, ceili(route.length)):
			var now := route.pose(step)
			assert_almost_eq(before.origin.distance_to(now.origin), 1.0, 0.02)
			assert_lt(before.basis.z.angle_to(now.basis.z), 0.1)
			before = now


func test_it_leaves_each_stop_as_it_stood_there() -> void:
	for stop in BusRoute.STOPS.size():
		var stood := BusRoute.stop_pose(stop)
		var start := EscapeRules.coming(stop).pose(0.0)
		assert_almost_eq(start.origin, stood.origin, Vector3.ONE * 0.05, "stop %d" % stop)
		assert_lt(start.basis.z.angle_to(stood.basis.z), 0.03, "stop %d" % stop)


func test_it_waits_out_of_the_fence_with_the_doors_to_the_tower() -> void:
	var tower := Vector3(TowerRules.PLACE.x, 0, TowerRules.PLACE.y)
	for stop in BusRoute.STOPS.size():
		var route := EscapeRules.coming(stop)
		var place := route.pose(route.length)
		assert_gt((place.affine_inverse() * tower).x, TowerRules.FENCE + HALF)
		assert_almost_eq(place.origin, EscapeRules.leaving().pose(0.0).origin, Vector3.ONE * 0.01)
		for along in range(0, ceili(route.length), 2):
			var away := route.pose(along).origin.distance_to(tower)
			assert_gt(away, TowerRules.FENCE + HALF, "stop %d" % stop)


## The places of the road edges are along the road; the bus only goes over the corn.
func test_nothing_of_the_road_is_on_its_way() -> void:
	var things: Array[Vector3] = []
	for stop in BusRoute.STOPS.size():
		var places := RoadEdgeRules.trees(stop)
		places.append_array(RoadEdgeRules.poles(stop))
		places.append_array(RoadEdgeRules.places_of(RoadEdgeRules.signs(stop)))
		for along in Road.lamp_places(stop):
			places.append(Vector2(along, -Road.LAMP_SIDE))
		for place in places:
			things.append(Road.point(place.x, place.y))
	for route in _routes():
		for along in ceili(route.length):
			var into := route.pose(along).affine_inverse()
			for thing in things:
				var local := into * thing
				if absf(local.x) < HALF + 0.4 and absf(local.z) < BusRules.LENGTH / 2.0:
					fail_test("something at %s, %d m along" % [thing, along])
					return
	pass_test("the way is free")


func test_it_goes_out_by_the_gate_and_into_the_tunnel() -> void:
	var route := EscapeRules.leaving()
	var end := route.pose(route.length)
	assert_almost_eq(end.origin.x, BusRoute.stop_pose(0).origin.x, 0.01)
	assert_gt(-end.basis.z.z, 0.99, "to the south")
	var tunnel := BusRoute.pose(RoadRules.tunnel_middle()).origin
	assert_lt(end.origin.distance_to(tunnel), RoadRules.TUNNEL_LENGTH / 2.0)


func test_it_gets_there_about_20_s_after_the_victory() -> void:
	for stop in BusRoute.STOPS.size():
		assert_lt(EscapeRules.coming_time(stop), EscapeRules.ARRIVES_AT + 0.5, "stop %d" % stop)


func test_it_stops_at_the_tower_and_not_in_the_tunnel() -> void:
	var coming := EscapeRules.coming(1).length
	var time := EscapeRules.coming_time(1)
	assert_almost_eq(EscapeRules.way(EscapeRules.Stage.COMING, 1, time), coming, 0.01)
	assert_eq(EscapeRules.way(EscapeRules.Stage.WAITING, 1, 500.0), coming)
	var end := EscapeRules.leaving().length
	var reached := EscapeRules.way(EscapeRules.Stage.LEAVING, 1, 30.0)
	assert_eq(reached, end)
	var last := end / BusRules.SPEED + BusRules.START_TIME / 2.0
	var before := EscapeRules.way(EscapeRules.Stage.LEAVING, 1, last - 0.5)
	assert_almost_eq(end - before, BusRules.SPEED * 0.5, 0.01, "at full speed to the end")


func test_it_leaves_only_with_everybody_in() -> void:
	assert_false(EscapeRules.may_leave([]))
	assert_false(EscapeRules.may_leave([true, false]))
	assert_true(EscapeRules.may_leave([true]))
	assert_true(EscapeRules.may_leave([true, true, true]))


func test_the_screen_goes_black_at_the_end() -> void:
	assert_eq(EscapeRules.fade(100.0), 0.0)
	assert_eq(EscapeRules.fade(0.0), 1.0)
	assert_almost_eq(EscapeRules.fade(BusRules.SPEED), 0.5, 0.01)


func test_the_line_on_the_screen_counts_who_is_in() -> void:
	assert_false(EscapeRules.waiting_text(0, 1).contains("de 1"))
	assert_true(EscapeRules.waiting_text(1, 3).ends_with("1 de 3"))
