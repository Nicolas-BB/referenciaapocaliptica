extends GutTest
## Tests for the zombie rules in game/core/zombie_rules.gd (Z7-A, Z8-B, Z10-A).

## The 4 spawn points of the grey map (Z6-A).
var points: Array[Vector3] = [
	Vector3(0, 0, -18),
	Vector3(0, 0, 18),
	Vector3(-18, 0, 8),
	Vector3(18, 0, -8),
]


func test_no_target_without_players() -> void:
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, []), -1)


func test_picks_the_nearest_player() -> void:
	var players: Array[Vector3] = [Vector3(10, 0, 0), Vector3(0, 0, 3), Vector3(-6, 0, 0)]
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, players), 1)


func test_counts_the_height_too() -> void:
	var players: Array[Vector3] = [Vector3(0, 5, 0), Vector3(4, 0, 0)]
	assert_eq(ZombieRules.nearest_target(Vector3.ZERO, players), 1)


func test_every_point_is_a_choice_without_players() -> void:
	assert_eq(ZombieRules.spawn_choices(points, []), [0, 1, 2, 3])


func test_avoids_points_near_a_player() -> void:
	var players: Array[Vector3] = [Vector3(0, 0, -15)]  # 3 m from the north point
	assert_eq(ZombieRules.spawn_choices(points, players), [1, 2, 3])


func test_exactly_10_m_is_too_close() -> void:
	var players: Array[Vector3] = [Vector3(0, 0, -8)]  # 10 m from the north point
	assert_does_not_have(ZombieRules.spawn_choices(points, players), 0)


func test_avoids_points_near_any_player() -> void:
	var players: Array[Vector3] = [Vector3(0, 0, -15), Vector3(16, 0, -8)]
	assert_eq(ZombieRules.spawn_choices(points, players), [1, 2])


func test_uses_the_farthest_point_when_all_are_near() -> void:
	var near_points: Array[Vector3] = [Vector3(0, 0, 0), Vector3(6, 0, 0), Vector3(3, 0, 0)]
	var players: Array[Vector3] = [Vector3(-1, 0, 0)]
	assert_eq(ZombieRules.spawn_choices(near_points, players), [1])


func test_no_choice_without_points() -> void:
	var players: Array[Vector3] = [Vector3.ZERO]
	assert_eq(ZombieRules.spawn_choices([], players), [])


func test_start_delays_one_zombie_per_second() -> void:
	assert_eq(ZombieRules.start_delays(), [0.0, 1.0, 2.0, 3.0, 4.0, 5.0])


func test_start_delays_fill_the_alive_count() -> void:
	assert_eq(ZombieRules.start_delays().size(), ZombieRules.ALIVE_COUNT)
