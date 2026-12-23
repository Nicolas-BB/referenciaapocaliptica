extends GutTest
## Tests for the way of the bus in game/core/bus_route.gd (PES-48, W51-B, W52-A, W72-A), and for the
## places of the regions of the city along it.

const STEP := 0.15  # m: one physics frame at full speed


func test_the_stops_are_150_to_300_m_apart() -> void:
	assert_eq(BusRoute.STOPS.size(), BusRules.STOPS)
	var lap := 0.0
	for stop in BusRules.STOPS:
		assert_between(BusRoute.between(stop, 1), 150.0, 300.0)
		lap += BusRoute.between(stop, 1)
	assert_almost_eq(lap, BusRoute.length(), 0.01)


func test_several_legs_add_up() -> void:
	var two := BusRoute.between(3, 1) + BusRoute.between(0, 1)
	assert_almost_eq(BusRoute.between(3, 2), two, 0.01)
	assert_eq(BusRoute.between(2, 0), 0.0)


func test_it_never_jumps_along_the_lap() -> void:
	var before := BusRoute.pose(0.0)
	var along := 0.0
	while along < BusRoute.length() + 1.0:
		along += STEP
		var now := BusRoute.pose(along)
		var moved := before.origin.distance_to(now.origin)
		var turned := before.basis.z.angle_to(now.basis.z)
		if absf(moved - STEP) > 0.002 or turned > 0.01:
			fail_test("at %.2f m: %.3f m, %.3f rad" % [along, moved, turned])
			return
		before = now
	pass_test("a whole lap with no jump")


func test_it_moves_to_where_its_front_points() -> void:
	for along in range(5, 1010, 15):
		var here := BusRoute.pose(along)
		var ahead := BusRoute.pose(along + 0.1).origin - here.origin
		assert_almost_eq(ahead.normalized().dot(-here.basis.z), 1.0, 0.001)


func test_the_curves_fit_between_the_corners() -> void:
	for piece: BusRoute.Piece in BusRoute._pieces:
		assert_gt(piece.straight, 0.0)
		assert_gte(piece.radius, 30.0, "wide curves")


func test_the_road_is_straight_at_the_stops() -> void:
	for stop in BusRules.STOPS:
		var way := BusRoute.stop_way(stop)
		for side: float in [-20.0, 20.0]:
			var there := BusRoute.stop_pose(stop).affine_inverse() * BusRoute.pose(way + side)
			assert_almost_eq(there.origin, Vector3(0, 0, -side), Vector3.ONE * 0.01)


func test_the_first_stop_is_on_the_street_of_the_office() -> void:
	var place := BusRoute.stop_pose(0)
	assert_almost_eq(place.origin, Vector3(113, 0, 0), Vector3.ONE * 0.01)
	assert_almost_eq(place.basis.x, Vector3.RIGHT, Vector3.ONE * 0.001)


func test_each_region_of_the_city_is_at_its_stop_with_the_doors_to_it() -> void:
	var city := (load("res://game/world/city.tscn") as PackedScene).instantiate()
	var names: PackedStringArray = ["", "GasStation", "DataCenter", "Mall"]
	for stop in range(1, BusRules.STOPS):
		var region := city.get_node(names[stop]) as Node3D
		assert_eq((region.get_node("Stop") as BusStop).number, stop)
		var bus := region.transform * Vector3(Road.LANE, 0, 0)
		assert_almost_eq(bus, BusRoute.stop_pose(stop).origin, Vector3.ONE * 0.01)
		assert_almost_eq(
			region.transform.basis.x, BusRoute.stop_pose(stop).basis.x, Vector3.ONE * 0.001
		)
	city.free()


func test_the_road_and_the_regions_fit_in_the_field() -> void:
	var field := Field.new()
	var road := field.bounds.grow(-Road.WIDTH)
	for along in range(0, 1015, 5):
		var place := BusRoute.pose(along).origin
		assert_true(road.has_point(Vector2(place.x, place.z)), "at %d m" % along)
	for stop in range(1, BusRules.STOPS):
		for side: float in [-20.0, 20.0]:
			var corner := BusRoute.stop_pose(stop) * Vector3(47.5 - Road.LANE, 0, side)
			assert_true(field.bounds.has_point(Vector2(corner.x, corner.z)), "stop %d" % stop)
	field.free()
