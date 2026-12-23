extends GutTest
## Tests for the power tower in game/core/tower_rules.gd: its trails, its fence and its light
## (W74-A, W75-A, W77-A, W78-B, W79-A).

const CITY := preload("res://game/world/city.tscn")


func test_the_tower_of_the_city_is_where_the_corn_opens() -> void:
	var city: Node3D = autofree(CITY.instantiate())
	var place := (city.get_node("Land/PowerTower") as Node3D).position
	assert_eq(Vector2(place.x, place.z), TowerRules.PLACE)


func test_each_trail_goes_from_the_road_to_the_clearing() -> void:
	for stop in TowerRules.TRAIL_STOPS:
		var points := TowerRules.trail(stop)
		var bus := BusRoute.stop_pose(stop).origin
		assert_lt(points[0].distance_to(Vector2(bus.x, bus.z)), 12.0, "stop %d" % stop)
		assert_lt(points[-1].distance_to(TowerRules.PLACE), TowerRules.FENCE)


func test_no_trail_crosses_the_road() -> void:
	for stop in TowerRules.TRAIL_STOPS:
		for point in TowerRules.trail(stop).slice(3):
			for along in range(0, ceili(BusRoute.length()), 4):
				var road := Road.point(along, 0.0)
				if point.distance_to(Vector2(road.x, road.z)) < Road.WIDTH / 2.0:
					fail_test("the trail of the stop %d is on the road" % stop)
					return
	pass_test("the trails stay in the corn")


func test_the_fence_opens_once_for_each_trail() -> void:
	var gaps := 0
	for index in WireFence.PANELS:
		var before := posmod(index - 1, WireFence.PANELS)
		if WireFence.is_open(index) and not WireFence.is_open(before):
			gaps += 1
	assert_eq(gaps, TowerRules.TRAIL_STOPS.size())


func test_the_light_blinks_slowly_and_once_each_time() -> void:
	var lit := 0
	var before := 0.0
	for step in 1000:
		var light := TowerRules.light(step * 0.01)
		assert_between(light, 0.0, 1.0)
		if light > 0.5 and before <= 0.5:
			lit += 1
		before = light
	assert_eq(lit, 5, "in 10 s")


func test_from_afar_its_picture_comes_closer() -> void:
	assert_eq(TowerRules.nearer(0.0), 1.0)
	assert_eq(TowerRules.nearer(100.0), 1.0)
	assert_almost_eq(TowerRules.nearer(260.0) * 260.0, TowerRules.DRAWN_AT, 0.01)
