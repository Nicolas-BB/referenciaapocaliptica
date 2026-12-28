extends GutTest
## Tests for the places of Ivaiporã by the road in game/core/roadside_rules.gd (W107-A).

var _bounds: Rect2
var _cells: PackedByteArray


func before_all() -> void:
	var field := Field.new()
	_bounds = field.bounds
	field.free()
	_cells = CornRules.grid(_bounds)


func test_every_way_between_two_stops_has_one() -> void:
	assert_eq(RoadsideRules.SPOTS.size(), RoadsideRules.Place.size())
	assert_eq(RoadsideRules.REACHES.size(), RoadsideRules.Place.size())
	var stops := RoadsideRules.SPOTS.map(func(spot: Vector3) -> int: return int(spot.x))
	assert_eq(stops, range(BusRoute.STOPS.size()))


func test_no_clearing_touches_the_road_the_trails_or_the_fence() -> void:
	for place: RoadsideRules.Place in RoadsideRules.Place.values():
		var middle := RoadsideRules.middle(place)
		var reach := RoadsideRules.REACHES[place]
		var nearest := INF
		for along in ceili(BusRoute.length()):
			var road := Road.point(along, 0.0)
			nearest = minf(nearest, middle.distance_to(Vector2(road.x, road.z)))
		assert_gt(nearest, reach + Road.WIDTH / 2.0, "road, %d" % place)
		assert_lt(nearest, reach + RoadsideRules.FROM_ROAD + 0.1, "beside it, %d" % place)
		assert_true(_bounds.grow(-reach).has_point(middle), "fence, %d" % place)
		for stop in TowerRules.TRAIL_STOPS:
			for point in TowerRules.trail(stop):
				assert_gt(middle.distance_to(point), reach + TowerRules.TRAIL_WIDTH, "%d" % place)


func test_the_front_looks_at_the_road() -> void:
	for place: RoadsideRules.Place in RoadsideRules.Place.values():
		var spot := RoadsideRules.SPOTS[place]
		var road := Road.point(BusRoute.stop_way(int(spot.x)) + spot.y, 0.0)
		var pose := RoadsideRules.pose(place)
		var way := pose.origin.direction_to(road)
		assert_almost_eq(pose.basis.z.dot(way), 1.0, 0.001, "%d" % place)


func test_no_corn_grows_there_nor_on_the_way_from_the_road() -> void:
	for place: RoadsideRules.Place in RoadsideRules.Place.values():
		var pose := RoadsideRules.pose(place)
		var reach := RoadsideRules.REACHES[place]
		for z in range(-floori(reach) + 1, floori(reach + RoadsideRules.FROM_ROAD)):
			var point := pose * Vector3(0, 0, z)
			assert_false(CornRules.grows_at(_cells, _bounds, Vector2(point.x, point.z)))
		var behind := pose * Vector3(0, 0, -reach - 2.0)
		assert_true(CornRules.grows_at(_cells, _bounds, Vector2(behind.x, behind.z)))


func test_the_fog_is_thinner_there_and_still_of_its_zombie() -> void:
	for place: RoadsideRules.Place in RoadsideRules.Place.values():
		var pose := RoadsideRules.pose(place)
		for z: float in [0.0, RoadsideRules.REACHES[place] + RoadsideRules.FROM_ROAD]:
			var at := pose * Vector3(0, 0, z)
			var point := Vector2(at.x, at.z)
			assert_between(FogRules.sight(point), 15.0, 20.0, "%d" % place)
			assert_true(FogRules.is_thick(point), "%d" % place)
