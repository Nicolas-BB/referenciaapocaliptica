extends GutTest
## Tests for the money rules in game/core/money_rules.gd (G10-A, G11-A, H10-A).


func test_every_player_starts_with_500() -> void:
	assert_eq(MoneyRules.START, 500)


func test_a_hit_that_does_not_kill_pays_10() -> void:
	assert_eq(MoneyRules.reward(false, false), 10)


func test_a_headshot_that_does_not_kill_pays_like_a_hit() -> void:
	assert_eq(MoneyRules.reward(false, true), 10)


func test_a_kill_pays_50_in_place_of_the_hit() -> void:
	assert_eq(MoneyRules.reward(true, false), 50)


func test_a_kill_with_a_headshot_pays_80() -> void:
	assert_eq(MoneyRules.reward(true, true), 80)


func test_a_zombie_of_wave_1_killed_on_the_body_pays_70() -> void:
	# 70 of health (N228-A) and 25 of damage: 2 hits, then the kill.
	var total := 0
	for shot in 2:
		total += MoneyRules.reward(false, false)
	total += MoneyRules.reward(true, false)
	assert_eq(ceili(WaveRules.zombie_health(1) / float(WeaponRules.DAMAGE)), 3)
	assert_eq(total, 70)


func test_a_zombie_of_wave_10_killed_on_the_body_pays_110() -> void:
	# 160 of health (N228-A) and 25 of damage: 6 hits, then the kill.
	var total := 0
	for shot in 6:
		total += MoneyRules.reward(false, false)
	total += MoneyRules.reward(true, false)
	assert_eq(ceili(WaveRules.zombie_health(10) / float(WeaponRules.DAMAGE)), 7)
	assert_eq(total, 110)


func test_small_amounts_have_no_dot() -> void:
	assert_eq(MoneyRules.format(0), "R$ 0")
	assert_eq(MoneyRules.format(80), "R$ 80")
	assert_eq(MoneyRules.format(500), "R$ 500")
	assert_eq(MoneyRules.format(999), "R$ 999")


func test_a_dot_goes_between_the_thousands() -> void:
	assert_eq(MoneyRules.format(1000), "R$ 1.000")
	assert_eq(MoneyRules.format(1250), "R$ 1.250")
	assert_eq(MoneyRules.format(25050), "R$ 25.050")
	assert_eq(MoneyRules.format(100000), "R$ 100.000")


func test_millions_have_two_dots() -> void:
	assert_eq(MoneyRules.format(1000000), "R$ 1.000.000")
	assert_eq(MoneyRules.format(12345678), "R$ 12.345.678")
