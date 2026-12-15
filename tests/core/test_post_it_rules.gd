extends GutTest
## Tests for the rules of the sticky notes in game/core/post_it_rules.gd (N72-C, N73-B, N75-A,
## N77-B).


func test_only_the_daily_throws_sticky_notes() -> void:
	assert_true(PostItRules.throws(WeaponRules.Weapon.DAILY))
	assert_false(PostItRules.throws(WeaponRules.Weapon.PISTOL))
	assert_false(PostItRules.throws(WeaponRules.Weapon.SPRINT))


func test_a_note_crosses_10_m_in_an_eighth_of_a_second() -> void:
	assert_almost_eq(PostItRules.flight(0.0, 10.0), 0.0, 0.001)
	assert_almost_eq(PostItRules.flight(0.0625, 10.0), 0.5, 0.001)
	assert_almost_eq(PostItRules.flight(0.125, 10.0), 1.0, 0.001)
	assert_almost_eq(PostItRules.flight(3.0, 10.0), 1.0, 0.001)


func test_a_note_shot_against_the_wall_is_already_there() -> void:
	assert_eq(PostItRules.flight(0.0, 0.0), 1.0)


func test_a_note_fades_only_in_the_last_half_second() -> void:
	assert_eq(PostItRules.opacity(0.0), 1.0)
	assert_eq(PostItRules.opacity(4.5), 1.0)
	assert_almost_eq(PostItRules.opacity(4.75), 0.5, 0.001)
	assert_eq(PostItRules.opacity(5.0), 0.0)
	assert_eq(PostItRules.opacity(9.0), 0.0)


func test_past_200_notes_the_oldest_go_away() -> void:
	assert_eq(PostItRules.surplus(0), 0)
	assert_eq(PostItRules.surplus(200), 0)
	assert_eq(PostItRules.surplus(208), 8)
