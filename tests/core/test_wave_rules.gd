extends GutTest
## Tests for the wave rules in game/core/wave_rules.gd (Z22-A to Z26-A, Z28-A, N227-A, N228-A).


func test_wave_1_has_10_zombies_with_one_player() -> void:
	assert_eq(WaveRules.total(1, 1), 10)


func test_each_wave_adds_5_zombies() -> void:
	assert_eq(WaveRules.total(2, 1), 15)
	assert_eq(WaveRules.total(5, 1), 30)
	assert_eq(WaveRules.total(10, 1), 55)
	assert_eq(WaveRules.total(20, 1), 105)


func test_more_players_multiply_the_total() -> void:
	assert_eq(WaveRules.total(1, 2), 15)  # x1.5
	assert_eq(WaveRules.total(1, 3), 20)  # x2
	assert_eq(WaveRules.total(1, 4), 25)  # x2.5


func test_the_total_rounds_down() -> void:
	assert_eq(WaveRules.total(2, 4), 37)  # 15 x 2.5 = 37.5
	assert_eq(WaveRules.total(10, 4), 137)  # 55 x 2.5 = 137.5


func test_no_players_counts_as_one() -> void:
	assert_eq(WaveRules.total(1, 0), 10)
	assert_eq(WaveRules.alive_limit(0), 14)


func test_alive_limit_grows_with_the_players() -> void:
	assert_eq(WaveRules.alive_limit(1), 14)
	assert_eq(WaveRules.alive_limit(2), 16)
	assert_eq(WaveRules.alive_limit(4), 20)


func test_two_zombies_come_in_each_second() -> void:
	assert_eq(WaveRules.SPAWN_INTERVAL, 0.5)


func test_wave_1_zombie_has_the_first_health() -> void:
	assert_eq(WaveRules.zombie_health(1), WeaponRules.ZOMBIE_HEALTH)


func test_each_wave_adds_10_health() -> void:
	assert_eq(WaveRules.zombie_health(2), 80)
	assert_eq(WaveRules.zombie_health(10), 160)
	assert_eq(WaveRules.zombie_health(20), 260)


func test_every_point_is_free_without_zombies() -> void:
	var points: Array[Vector3] = [Vector3(0, 0, -18), Vector3(0, 0, 18)]
	assert_eq(WaveRules.free_points(points, []), [0, 1])


func test_a_zombie_on_a_point_takes_it() -> void:
	var points: Array[Vector3] = [Vector3(0, 0, -18), Vector3(0, 0, 18), Vector3(18, 0, -8)]
	var zombies: Array[Vector3] = [Vector3(0.5, 0, 18)]
	assert_eq(WaveRules.free_points(points, zombies), [0, 2])


func test_a_zombie_exactly_1_m_away_leaves_the_point_free() -> void:
	var points: Array[Vector3] = [Vector3(0, 0, 18)]
	var zombies: Array[Vector3] = [Vector3(1, 0, 18)]
	assert_eq(WaveRules.free_points(points, zombies), [0])


func test_all_points_taken() -> void:
	var points: Array[Vector3] = [Vector3(0, 0, -18), Vector3(0, 0, 18)]
	var zombies: Array[Vector3] = [Vector3(0, 0, 18), Vector3(0, 0, -18)]
	assert_eq(WaveRules.free_points(points, zombies), [])


func test_reached_wave_while_fighting_is_the_wave() -> void:
	assert_eq(WaveRules.reached_wave(7, true), 7)


func test_reached_wave_during_the_pause_is_the_one_before() -> void:
	assert_eq(WaveRules.reached_wave(7, false), 6)


func test_reached_wave_is_at_least_1() -> void:
	assert_eq(WaveRules.reached_wave(1, false), 1)
