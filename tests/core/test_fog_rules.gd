extends GutTest
## Tests for the fog in game/core/fog_rules.gd (W66-A, W88-A, W89-A, X235-A, X236-A).


func test_the_stops_and_the_tower_have_no_fog() -> void:
	for stop in BusRoute.STOPS.size():
		var place := BusRoute.stop_pose(stop)
		for local: Vector3 in [Vector3.ZERO, Vector3(20, 0, 0), Vector3(5, 0, 18)]:
			assert_eq(FogRules.thickness(_flat(place * local)), 0.0, "stop %d" % stop)
	assert_eq(FogRules.thickness(TowerRules.PLACE), 0.0)
	assert_eq(FogRules.sight(TowerRules.PLACE), FogRules.CLEAR_SIGHT)


func test_the_road_between_two_stops_is_in_the_thick_of_it() -> void:
	for stop in BusRoute.STOPS.size() - 1:
		var along := BusRoute.stop_way(stop) + BusRoute.between(stop, 1) / 2.0
		var point := _flat(BusRoute.pose(along))
		assert_almost_eq(FogRules.sight(point), FogRules.SIGHT, 0.01)
		assert_true(FogRules.is_thick(point), "after the stop %d" % stop)


func test_the_middle_of_each_trail_has_fog() -> void:
	for stop in TowerRules.TRAIL_STOPS:
		var trail := TowerRules.trail(stop)
		assert_true(FogRules.is_thick(trail[floori(trail.size() / 2.0)]))


func test_it_closes_little_by_little_on_the_way_out_of_a_stop() -> void:
	var last := INF
	for away in range(20, 60, 4):
		var sight := FogRules.sight(_flat(BusRoute.pose(BusRoute.stop_way(1) + away)))
		assert_true(sight <= last)
		last = sight
	assert_almost_eq(last, FogRules.SIGHT, 0.01)


func test_the_tunnel_has_less_fog_and_no_404() -> void:
	var middle := RoadRules.tunnel_middle()
	assert_almost_eq(FogRules.sight(_flat(BusRoute.pose(middle))), FogRules.TUNNEL_SIGHT, 0.01)
	assert_false(FogRules.is_thick(_flat(BusRoute.pose(middle))))
	var mouth := middle + RoadRules.TUNNEL_LENGTH / 2.0 + 1.0
	assert_true(FogRules.is_thick(_flat(BusRoute.pose(mouth))))


func test_from_the_bus_the_corridor_is_clear() -> void:
	var on_foot := FogRules.reach(FogRules.SIGHT, false)
	var aboard := FogRules.reach(FogRules.SIGHT, true)
	assert_between(FogRules.SIGHT, on_foot.x, on_foot.y)
	assert_gt(aboard.x, 6.0)
	assert_almost_eq(aboard.y - aboard.x, on_foot.y - on_foot.x, 0.001, "the same, only farther")


func test_in_the_rain_the_stops_see_30_to_40_m_and_the_fog_the_same() -> void:
	var stop := _flat(BusRoute.stop_pose(1))
	assert_between(FogRules.reach(FogRules.sight(stop, 1.0), false).y, 30.0, 40.0)
	var road := _flat(BusRoute.pose(BusRoute.stop_way(1) + 60.0))
	assert_almost_eq(FogRules.sight(road, 1.0), FogRules.SIGHT, 0.01)
	var tunnel := _flat(BusRoute.pose(RoadRules.tunnel_middle()))
	assert_almost_eq(FogRules.sight(tunnel, 1.0), FogRules.TUNNEL_SIGHT, 0.01)


func test_the_gas_of_a_trap_hides_the_place_and_never_clears_it() -> void:
	assert_almost_eq(FogRules.sight_in_gas(FogRules.CLEAR_SIGHT, 1.0), FogRules.GAS_SIGHT, 0.01)
	assert_almost_eq(FogRules.sight_in_gas(FogRules.NO_FOG, 1.0), FogRules.GAS_SIGHT, 0.01)
	assert_eq(FogRules.sight_in_gas(FogRules.CLEAR_SIGHT, 0.0), FogRules.CLEAR_SIGHT)
	var half := FogRules.sight_in_gas(FogRules.CLEAR_SIGHT, 0.5)
	assert_between(half, FogRules.GAS_SIGHT, FogRules.CLEAR_SIGHT)
	assert_almost_eq(FogRules.sight_in_gas(5.0, 1.0), 5.0, 0.01, "already darker than the gas")


func _flat(point: Variant) -> Vector2:
	var place: Vector3 = point.origin if point is Transform3D else point
	return Vector2(place.x, place.z)
