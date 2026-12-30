extends GutTest
## Tests for where the corn grows in game/core/corn_rules.gd, and how it rustles (W64-A, W76-A,
## N249-A).

var _bounds: Rect2
var _cells: PackedByteArray


func before_all() -> void:
	var field := Field.new()
	_bounds = field.bounds
	field.free()
	_cells = CornRules.grid(_bounds)


func _grows(point: Vector3) -> bool:
	return CornRules.grows_at(_cells, _bounds, Vector2(point.x, point.z))


## X316-Ok: a light PC only draws the first half of the list.
func test_the_first_half_of_the_plants_is_a_chessboard() -> void:
	for side: int in [6, 11, 12]:
		var used := {}
		for index in side * side:
			var slot := CornRules.slot_of(index, side)
			used[slot] = true
			var white := (index % side + floori(index / float(side))) % 2 == 0
			assert_eq(slot < ceili(side * side / 2.0), white)
		assert_eq(used.size(), side * side, "each plant has its own place")
		assert_eq(used.keys().max(), side * side - 1)


func test_it_covers_most_of_the_field() -> void:
	var share := _cells.count(CornRules.CORN) / float(_cells.size())
	assert_between(share, 0.6, 0.9)
	assert_true(_grows(Vector3(40, 0, 0)), "the middle of the field")


func test_the_road_and_its_sides_are_clear() -> void:
	for along in range(0, 1015, 3):
		for side: float in [-10.5, -7.0, 0.0, 7.0, 10.5]:
			var point := Road.point(along, side)
			if _grows(point):
				fail_test("corn %.1f m from the road, at %d m" % [side, along])
				return
	pass_test("no corn on the road")


func test_it_starts_right_after_the_strip_of_the_road() -> void:
	var out := Road.WIDTH / 2.0 + CornRules.ROAD_STRIP + 1.5
	assert_true(_grows(Road.point(BusRoute.between(0, 1) / 2.0, out)))
	assert_true(_grows(Road.point(BusRoute.between(0, 1) / 2.0, -out)))


func test_the_stops_are_clearings() -> void:
	for stop in BusRules.STOPS:
		for place: Vector3 in [Vector3(4, 0, 0), Vector3(20, 0, -20), Vector3(46, 0, 23)]:
			assert_false(_grows(BusRoute.stop_pose(stop) * place), "stop %d" % stop)


func test_the_trails_to_the_tower_are_open_and_narrow() -> void:
	for stop in TowerRules.TRAIL_STOPS:
		var points := TowerRules.trail(stop)
		for index in range(8, points.size() - 8):
			var side := (points[index + 1] - points[index]).normalized().orthogonal()
			var point := points[index]
			assert_false(CornRules.grows_at(_cells, _bounds, point), "stop %d" % stop)
			for out: float in [-3.5, 3.5]:
				assert_true(CornRules.grows_at(_cells, _bounds, point + side * out))


func test_the_tower_has_a_clearing() -> void:
	for turn in 12:
		var way := Vector2.from_angle(turn * TAU / 12.0)
		var inside := TowerRules.PLACE + way * (TowerRules.CLEARING - 1.0)
		assert_false(CornRules.grows_at(_cells, _bounds, inside))


func test_none_grows_by_the_fence_or_out_of_the_field() -> void:
	assert_false(_grows(Vector3(_bounds.position.x + 2.0, 0, 0)))
	assert_false(_grows(Vector3(_bounds.position.x - 50.0, 0, 0)))
	assert_true(_grows(Vector3(_bounds.position.x + 6.0, 0, -150)))


func test_a_patch_with_any_corn_is_drawn() -> void:
	assert_true(CornRules.grows_in(_cells, _bounds, Rect2(-8, -8, 16, 16)))
	assert_false(CornRules.grows_in(_cells, _bounds, Rect2(107, -8, 16, 16)))


func test_only_who_moves_shakes_it_and_a_runner_shakes_it_more() -> void:
	assert_eq(CornRules.shake(0.0), 0.0)
	assert_gt(CornRules.shake(1.0), 0.0, "the slowest common zombie")
	assert_gt(CornRules.shake(4.5), CornRules.shake(1.0))
	assert_eq(CornRules.shake(9.0), 1.0)
	assert_lt(CornRules.rustle_db(0.1), CornRules.rustle_db(1.0))
