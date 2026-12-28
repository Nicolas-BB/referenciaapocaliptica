extends GutTest
## Tests for the health rules in game/core/health_rules.gd (N262-A, N263-B, Z17-A).


func test_a_hit_takes_more_as_the_waves_go() -> void:
	var damages := range(1, 8).map(HealthRules.zombie_damage)
	assert_eq(damages, [10, 10, 15, 15, 20, 25, 25])
	assert_eq(HealthRules.zombie_damage(0), 10)  # before the first wave
	assert_eq(HealthRules.zombie_damage(40), 25)


func test_only_the_common_zombie_hits_harder_with_the_waves() -> void:
	for kind: ZombieKinds.Kind in ZombieKinds.STATS:
		var grows := ZombieKinds.damage(kind, 20) > ZombieKinds.damage(kind, 1)
		assert_eq(grows, kind == ZombieKinds.Kind.COMMON)


func test_ten_hits_empty_the_health_in_wave_1_and_four_in_wave_6() -> void:
	assert_eq(_hits_to_fall(1), 10)
	assert_eq(_hits_to_fall(6), 4)


func test_health_never_goes_below_zero() -> void:
	assert_eq(HealthRules.after_damage(10.0, 25), 0.0)
	assert_eq(HealthRules.after_damage(0.0, 25), 0.0)


func test_no_regen_before_8_s() -> void:
	assert_eq(HealthRules.regenerated(50.0, 7.9, 0.1), 50.0)


func test_regen_10_per_second_after_8_s() -> void:
	assert_almost_eq(HealthRules.regenerated(50.0, 8.0, 1.0), 60.0, 0.001)
	assert_almost_eq(HealthRules.regenerated(50.0, 12.0, 0.5), 55.0, 0.001)


func test_regen_stops_at_full_health() -> void:
	assert_eq(HealthRules.regenerated(95.0, 9.0, 1.0), 100.0)
	assert_eq(HealthRules.regenerated(100.0, 9.0, 1.0), 100.0)


func test_regen_also_works_from_zero() -> void:
	assert_almost_eq(HealthRules.regenerated(0.0, 8.0, 0.5), 5.0, 0.001)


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


func _hits_to_fall(wave: int) -> int:
	var health := float(HealthRules.PLAYER_HEALTH)
	var hits := 0
	while health > 0.0:
		health = HealthRules.after_damage(health, HealthRules.zombie_damage(wave))
		hits += 1
	return hits
