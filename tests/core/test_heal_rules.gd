extends GutTest
## Tests for the healing beam of the Support, in game/core/heal_rules.gd (RF-80, E25-A, N317-A to
## N319-A, H64-A, H66-A, H69-A).

const EYES := Vector3(0.0, 1.6, 0.0)


func test_only_the_support_has_the_beam() -> void:
	assert_true(HealRules.has_beam(0))
	for other: int in [1, 2, 3]:
		assert_false(HealRules.has_beam(other))


func test_a_whole_beam_heals_120_and_60_on_herself() -> void:
	assert_eq(HealRules.rate(false) * HealRules.TIME, 120.0)
	assert_eq(HealRules.rate(true) * HealRules.TIME, 60.0)


func test_the_wait_goes_with_the_time_used() -> void:
	assert_eq(HealRules.wait_after(0.0), 0.0)
	assert_eq(HealRules.wait_after(3.0), 12.5)
	assert_eq(HealRules.wait_after(6.0), 25.0)
	assert_eq(HealRules.wait_after(6.1), 25.0)


func test_the_beam_reaches_10_m() -> void:
	assert_true(HealRules.in_range(Vector3.ZERO, Vector3(0, 0, -10)))
	assert_false(HealRules.in_range(Vector3.ZERO, Vector3(0, 0, -10.5)))
	assert_true(HealRules.in_range(Vector3.ZERO, Vector3(0, 0, -10.5), HealRules.RANGE_SLACK))


func test_the_chest_is_lower_when_crouched() -> void:
	assert_lt(HealRules.chest(EYES, true).y, HealRules.chest(EYES, false).y)


func test_picks_the_colleague_closest_to_the_crosshair() -> void:
	var chests: Array[Vector3] = [Vector3(2.5, 1.2, -8), Vector3(0.6, 1.2, -8), Vector3(0, 1.2, 8)]
	assert_eq(HealRules.pick(EYES, Vector3.FORWARD, chests), 1)


func test_picks_nobody_away_from_the_crosshair() -> void:
	var chests: Array[Vector3] = [Vector3(6, 1.2, -4), Vector3(0, 1.2, 5)]
	assert_eq(HealRules.pick(EYES, Vector3.FORWARD, chests), -1)
	assert_eq(HealRules.pick(EYES, Vector3.FORWARD, [] as Array[Vector3]), -1)


func test_the_icon_empties_while_healing_and_fills_during_the_wait() -> void:
	assert_eq(HealRules.shade(false, 0.0, 0.0), 0.0)
	assert_eq(HealRules.shade(true, 3.0, 0.0), 0.5)
	assert_eq(HealRules.shade(false, 6.0, 25.0), 1.0)
	assert_eq(HealRules.shade(false, 6.0, 5.0), 0.2)


func test_the_bar_of_a_colleague_goes_from_green_to_yellow_to_red() -> void:
	assert_eq(HealRules.life_color(1.0), HealRules.LIFE_FULL)
	assert_eq(HealRules.life_color(0.5), HealRules.LIFE_HALF)
	assert_eq(HealRules.life_color(0.0), HealRules.LIFE_LOW)


func test_the_number_fades_at_the_end() -> void:
	assert_eq(HealRules.gain_alpha(HealRules.GAIN_TIME), 1.0)
	assert_almost_eq(HealRules.gain_alpha(HealRules.GAIN_FADE / 2.0), 0.5, 0.001)
	assert_eq(HealRules.gain_alpha(0.0), 0.0)
