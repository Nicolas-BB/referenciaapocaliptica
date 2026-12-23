extends GutTest
## Tests for the dirt road, the tunnel and the lamps in game/core/road_rules.gd (W80-A, W81-A,
## W84-A).

const CITY := preload("res://game/world/city.tscn")


func test_the_stops_and_most_of_the_road_have_asphalt() -> void:
	for stop in BusRoute.STOPS.size():
		for away: float in [-20.0, 0.0, 20.0]:
			assert_eq(RoadRules.asphalt(BusRoute.stop_way(stop) + away), 1.0, "stop %d" % stop)


func test_the_asphalt_ends_little_by_little_and_comes_back() -> void:
	var start := BusRoute.stop_way(RoadRules.DIRT_STOP)
	var leg := BusRoute.between(RoadRules.DIRT_STOP, 1)
	assert_eq(RoadRules.asphalt(start + leg / 2.0), 0.0)
	assert_between(RoadRules.asphalt(start + RoadRules.DIRT_AWAY + 10.0), 0.1, 0.9)
	assert_between(RoadRules.asphalt(start + leg - RoadRules.DIRT_AWAY - 10.0), 0.1, 0.9)


func test_the_tunnel_of_the_city_is_on_the_road_and_straight() -> void:
	var city: Node3D = autofree(CITY.instantiate())
	var tunnel := city.get_node("Land/Tunnel") as Node3D
	var middle := RoadRules.tunnel_middle()
	assert_lt(tunnel.position.distance_to(Road.point(middle, 0.0)), 0.1)
	for away: float in [-20.0, 20.0]:
		var there := tunnel.position + Vector3(0, 0, -away)
		assert_lt(there.distance_to(Road.point(middle + away, 0.0)), 0.1, "%d m" % away)
		assert_true(RoadRules.in_tunnel(middle + away * 0.99))
		assert_false(RoadRules.in_tunnel(middle + away * 1.1))


func test_the_dirt_road_and_the_tunnel_have_no_lamps_of_the_road() -> void:
	assert_false(RoadRules.has_lamp(RoadRules.tunnel_middle()))
	var start := BusRoute.stop_way(RoadRules.DIRT_STOP)
	assert_false(RoadRules.has_lamp(start + BusRoute.between(RoadRules.DIRT_STOP, 1) / 2.0))
	assert_true(RoadRules.has_lamp(BusRoute.between(0, 1) / 2.0))


## Two lamps failing side by side could flash more than is safe (see [LampRules]).
func test_the_lamps_that_fail_are_far_from_each_other() -> void:
	var road := Road.new()
	add_child_autofree(road)
	var states := {}
	var faulty: Array[Vector3] = [Road.point(RoadRules.tunnel_middle(), 0.0)]
	for lamp: Node3D in road.find_children("*", "StaticBody3D", false, false):
		var state := (lamp.get_node("Failure") as LampFailure).state
		states[state] = states.get(state, 0) + 1
		if state == LampFailure.State.FAULTY:
			faulty.append(lamp.position)
	for state: LampFailure.State in LampFailure.State.values():
		assert_gt(states.get(state, 0), 1, "lamps with the state %d" % state)
	for first in faulty.size():
		for second in range(first + 1, faulty.size()):
			assert_gt(faulty[first].distance_to(faulty[second]), 60.0)
