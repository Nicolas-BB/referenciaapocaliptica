extends GutTest
## Tests for how fast the common zombie goes in each wave, and how its legs follow, in
## game/core/zombie_rules.gd (N226-A, N245, N371-Ok).


func test_the_common_one_gets_faster_until_wave_21() -> void:
	assert_eq(ZombieRules.common_speed(1), 1.0)
	assert_almost_eq(ZombieRules.common_speed(3), 1.35, 0.001)
	assert_almost_eq(ZombieRules.common_speed(11), 2.75, 0.001)
	assert_almost_eq(ZombieRules.common_speed(21), 4.5, 0.001)
	assert_almost_eq(ZombieRules.common_speed(30), 4.5, 0.001)


func test_who_walks_always_gets_away_from_the_common_one() -> void:
	assert_lt(ZombieRules.common_speed(30), Movement.WALK_SPEED)


func test_the_legs_follow_the_speed_within_limits() -> void:
	assert_eq(ZombieRules.play_speed(4.0, 4.0), 1.0)
	assert_eq(ZombieRules.play_speed(2.0, 4.0), 0.5)
	assert_eq(ZombieRules.play_speed(0.1, 4.0), 0.5)
	assert_eq(ZombieRules.play_speed(4.0, 0.4), 2.5)
