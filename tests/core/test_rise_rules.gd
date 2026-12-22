extends GutTest
## Tests for the zombies that come out of the ground, in game/core/rise_rules.gd (N208-A).

const SIZE := Vector2(15, 40)

var nobody: Array[Vector3] = []


func test_the_places_are_around_the_player() -> void:
	var player := Vector3(3, -4, 7)
	for side in [0.0, 0.25, 0.6, 1.0]:
		var near := RiseRules.candidate(player, side, 0.0)
		var far := RiseRules.candidate(player, side, 1.0)
		assert_almost_eq(near.distance_to(player), RiseRules.NEAR, 0.001)
		assert_almost_eq(far.distance_to(player), RiseRules.FAR, 0.001)
		assert_almost_eq(near.y, player.y, 0.001)


func test_the_area_is_a_rectangle_on_the_floor() -> void:
	assert_true(RiseRules.inside(Vector3(7, 0, -19), SIZE))
	assert_false(RiseRules.inside(Vector3(8, 0, 0), SIZE))
	assert_false(RiseRules.inside(Vector3(0, 0, 21), SIZE))


func test_jumping_does_not_leave_the_area() -> void:
	assert_true(RiseRules.inside(Vector3(0, 1.1, 0), SIZE))


func test_the_floor_above_is_not_the_area() -> void:
	assert_false(RiseRules.inside(Vector3(0, 4, 0), SIZE))


func test_never_too_close_to_any_player() -> void:
	var players: Array[Vector3] = [Vector3(20, 0, 0), Vector3(4, 0, 0)]
	assert_false(RiseRules.can_rise(Vector3.ZERO, players, nobody))
	assert_true(RiseRules.can_rise(Vector3(10, 0, 0), players, nobody))


func test_never_under_another_zombie() -> void:
	var zombies: Array[Vector3] = [Vector3(0.5, 0, 0)]
	assert_false(RiseRules.can_rise(Vector3.ZERO, nobody, zombies))
	assert_true(RiseRules.can_rise(Vector3(3, 0, 0), nobody, zombies))


func test_comes_up_little_by_little() -> void:
	assert_almost_eq(RiseRules.depth(RiseRules.TIME), RiseRules.DEPTH, 0.001)
	assert_almost_eq(RiseRules.depth(RiseRules.TIME / 2.0), RiseRules.DEPTH / 2.0, 0.001)
	assert_eq(RiseRules.depth(0.0), 0.0)
