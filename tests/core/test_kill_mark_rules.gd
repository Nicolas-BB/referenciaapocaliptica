extends GutTest
## Tests for the skull of a kill in game/core/kill_mark_rules.gd (PES-60, rounds 101 and 102).


func test_the_skull_is_born_twice_as_big_and_shrinks_in_0_1_s() -> void:
	assert_almost_eq(KillMarkRules.scale_at(0.0), 2.0, 0.001)
	assert_almost_eq(KillMarkRules.scale_at(0.05), 1.5, 0.001)
	assert_almost_eq(KillMarkRules.scale_at(0.1), 1.0, 0.001)
	assert_almost_eq(KillMarkRules.scale_at(0.5), 1.0, 0.001, "it stays at its size")


func test_the_skull_shows_up_while_it_shrinks() -> void:
	assert_almost_eq(KillMarkRules.alpha_at(0.0), 0.0, 0.001)
	assert_almost_eq(KillMarkRules.alpha_at(0.05), 0.5, 0.001)
	assert_almost_eq(KillMarkRules.alpha_at(0.1), 1.0, 0.001)
	assert_almost_eq(KillMarkRules.alpha_at(0.3), 1.0, 0.001)


func test_the_skull_fades_out_in_the_last_0_2_s() -> void:
	assert_almost_eq(KillMarkRules.alpha_at(0.4), 1.0, 0.001)
	assert_almost_eq(KillMarkRules.alpha_at(0.5), 0.5, 0.001)
	assert_almost_eq(KillMarkRules.alpha_at(0.6), 0.0, 0.001)


func test_the_skull_stays_0_6_s() -> void:
	assert_true(KillMarkRules.showing(0.0))
	assert_true(KillMarkRules.showing(0.59))
	assert_false(KillMarkRules.showing(0.6))
	assert_false(KillMarkRules.showing(5.0))
