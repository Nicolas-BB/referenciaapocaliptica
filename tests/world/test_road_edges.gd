extends GutTest
## Tests for what stands by the road (W117-A) and for the trees seen from afar (X304-A).

const CITY := preload("res://game/world/city.tscn")
const TREE := preload("res://game/world/street_tree.tscn")
const SOLID := 0.4  # m from the middle of a trunk to its side

var _solid: Array[Vector2] = []  # the trunks and the poles


func before_all() -> void:
	for stop in BusRoute.STOPS.size():
		_solid.append_array(RoadEdgeRules.trees(stop))
		_solid.append_array(RoadEdgeRules.poles(stop))


func _on_ground(place: Vector2) -> Vector2:
	var point := Road.point(place.x, place.y)
	return Vector2(point.x, point.z)


func test_each_way_has_trees_poles_and_signs() -> void:
	for stop in BusRoute.STOPS.size():
		assert_gt(RoadEdgeRules.trees(stop).size(), 5, "trees, %d" % stop)
		assert_gt(RoadEdgeRules.poles(stop).size(), 2, "poles, %d" % stop)
		var kinds := RoadEdgeRules.signs(stop).map(
			func(mark: RoadEdgeRules.Mark) -> int: return mark.kind
		)
		assert_has(kinds, RoadEdgeRules.Sign.LIMIT)
		assert_has(kinds, RoadEdgeRules.Sign.STOP_AHEAD)
		assert_true(RoadEdgeRules.Sign.LEFT in kinds or RoadEdgeRules.Sign.RIGHT in kinds)


func test_nothing_solid_is_on_the_road() -> void:
	var middles: Array[Vector2] = []
	for along in ceili(BusRoute.length()):
		middles.append(_on_ground(Vector2(along, 0.0)))
	for place in _solid:
		var point := _on_ground(place)
		var nearest := INF
		for middle in middles:
			nearest = minf(nearest, middle.distance_to(point))
		assert_gt(nearest, Road.WIDTH / 2.0 + SOLID, str(place))


func test_nothing_solid_is_at_the_stops_on_the_trails_or_in_the_tunnel() -> void:
	for place in _solid:
		var point := Road.point(place.x, place.y)
		assert_false(RoadRules.in_tunnel(place.x, 2.0), str(place))
		for stop in BusRoute.STOPS.size():
			var local := BusRoute.stop_pose(stop).affine_inverse() * point
			assert_false(CornRules.clearing(stop).has_point(Vector2(local.x, local.z)), str(place))
		for stop in TowerRules.TRAIL_STOPS:
			for step in TowerRules.trail(stop):
				var away := step.distance_to(_on_ground(place))
				assert_gt(away, TowerRules.TRAIL_WIDTH / 2.0 + SOLID, str(place))


func test_whoever_is_on_the_bus_sees_the_places_of_ivaipora() -> void:
	for spot: RoadsideRules.Place in RoadsideRules.Place.values():
		var pose := RoadsideRules.pose(spot)
		for place in _solid:
			var local := pose.affine_inverse() * Road.point(place.x, place.y)
			var reach := RoadsideRules.REACHES[spot]
			var before := Rect2(-reach, -reach, 2 * reach, 2 * reach + RoadsideRules.FROM_ROAD)
			assert_false(before.has_point(Vector2(local.x, local.z)), str(place))


func test_everything_is_inside_the_fence() -> void:
	var field := Field.new()
	for place in _solid:
		assert_true(field.bounds.grow(-2.0).has_point(_on_ground(place)), str(place))
	field.free()


func test_no_leaves_cover_the_lamps() -> void:
	for stop in BusRoute.STOPS.size():
		for place in RoadEdgeRules.trees(stop):
			for lamp in Road.lamp_places(stop):
				var away := absf(lamp - place.x)
				assert_true(place.y > 0.0 or away >= RoadEdgeRules.TREE_FROM_LAMP, str(place))


func test_the_places_are_always_the_same() -> void:
	assert_eq(RoadEdgeRules.trees(1), RoadEdgeRules.trees(1))


func test_the_sign_tells_the_stop_that_comes() -> void:
	for stop in BusRoute.STOPS.size():
		for mark in RoadEdgeRules.signs(stop):
			assert_eq(mark.stop, (stop + 1) % BusRoute.STOPS.size())
			assert_lt(RoadEdgeRules.distance_to(mark.stop, mark.place.x), BusRoute.between(stop, 1))
	assert_eq(RoadSign.NAMES.size(), BusRoute.STOPS.size())


func test_the_wires_pass_over_the_bus() -> void:
	assert_gt(RoadEdges.ARM - RoadEdges.SAG, 5.5)


func test_a_tree_is_drawn_once_at_any_distance() -> void:
	var tree := add_child_autofree(TREE.instantiate()) as StreetTree
	var near := 0
	var far := 0
	var boxes: Array[AABB] = []
	for picture: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
		boxes.append(picture.custom_aabb)
		if picture.visibility_range_end > 0.0:
			assert_eq(picture.visibility_range_end, StreetTree.SIMPLE_FROM)
			near += 1
		else:
			assert_eq(picture.visibility_range_begin, StreetTree.SIMPLE_FROM)
			far += picture.mesh.get_faces().size() / 3
	assert_eq(near, 2)
	assert_between(far, 100, 1000)
	assert_eq(boxes[0], boxes[1])
	assert_eq(boxes[0], boxes[2])


func test_the_hills_are_out_of_the_map_on_three_sides() -> void:
	var city := autofree(CITY.instantiate()) as Node3D
	var field := Field.new()
	var outside := field.bounds.grow(FieldEdge.BANK[-1].x)
	field.free()
	for side: String in ["HillsNorth", "HillsWest", "HillsSouth"]:
		var hills := city.get_node("Land/" + side) as HillTown
		for along: float in [-0.5, 0.0, 0.5]:
			var front := hills.transform * Vector3(along * hills.length, 0, 0)
			var back := hills.transform * Vector3(along * hills.length, 0, -HillTown.DEEP)
			assert_false(outside.grow(-0.1).has_point(Vector2(front.x, front.z)), side)
			assert_false(outside.has_point(Vector2(back.x, back.z)), side)
