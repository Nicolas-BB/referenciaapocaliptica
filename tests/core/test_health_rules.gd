extends GutTest
## Tests for the health rules in game/core/health_rules.gd (B3-A, Z16-A, Z17-A).


func test_a_hit_takes_25() -> void:
	assert_eq(HealthRules.after_damage(100.0, HealthRules.ZOMBIE_DAMAGE), 75.0)


func test_four_hits_empty_the_health() -> void:
	var health := float(HealthRules.PLAYER_HEALTH)
	for i in 3:
		health = HealthRules.after_damage(health, HealthRules.ZOMBIE_DAMAGE)
	assert_gt(health, 0.0)
	assert_eq(HealthRules.after_damage(health, HealthRules.ZOMBIE_DAMAGE), 0.0)


func test_health_never_goes_below_zero() -> void:
	assert_eq(HealthRules.after_damage(10.0, 25), 0.0)
	assert_eq(HealthRules.after_damage(0.0, 25), 0.0)


func test_no_regen_before_4_s() -> void:
	assert_eq(HealthRules.regenerated(50.0, 3.9, 0.1), 50.0)


func test_regen_25_per_second_after_4_s() -> void:
	assert_almost_eq(HealthRules.regenerated(50.0, 4.0, 1.0), 75.0, 0.001)
	assert_almost_eq(HealthRules.regenerated(50.0, 10.0, 0.5), 62.5, 0.001)


func test_regen_stops_at_full_health() -> void:
	assert_eq(HealthRules.regenerated(95.0, 5.0, 1.0), 100.0)
	assert_eq(HealthRules.regenerated(100.0, 5.0, 1.0), 100.0)


func test_regen_also_works_from_zero() -> void:
	assert_almost_eq(HealthRules.regenerated(0.0, 4.0, 0.2), 5.0, 0.001)


func test_reaches_a_player_close_by() -> void:
	assert_true(HealthRules.can_reach(Vector3.ZERO, Vector3(1.0, 0, 0)))
	assert_true(HealthRules.can_reach(Vector3.ZERO, Vector3(0.9, 0, 1.2)))  # 1.5 m


func test_does_not_reach_farther_than_1_5_m() -> void:
	assert_false(HealthRules.can_reach(Vector3.ZERO, Vector3(1.6, 0, 0)))


func test_reaches_a_player_on_the_1_m_box() -> void:
	assert_true(HealthRules.can_reach(Vector3.ZERO, Vector3(1.0, 1.0, 0)))


func test_does_not_reach_the_1_5_m_box_or_the_platform() -> void:
	assert_false(HealthRules.can_reach(Vector3.ZERO, Vector3(1.0, 1.5, 0)))
	assert_false(HealthRules.can_reach(Vector3.ZERO, Vector3(1.0, 2.0, 0)))


func test_the_bar_turns_red_only_below_30() -> void:
	assert_false(HealthRules.is_low(100))
	assert_false(HealthRules.is_low(30))
	assert_true(HealthRules.is_low(29))
	assert_true(HealthRules.is_low(0))
