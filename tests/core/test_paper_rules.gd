extends GutTest
## Tests for what the sticky notes and the paper balls share, in game/core/paper_rules.gd
## (N73-B, N75-A, N77-B, N79-A, N82-Ok).


func test_the_daily_and_the_sprint_throw_papers() -> void:
	assert_true(PaperRules.throws(WeaponRules.Weapon.DAILY))
	assert_true(PaperRules.throws(WeaponRules.Weapon.SPRINT))
	assert_false(PaperRules.throws(WeaponRules.Weapon.PISTOL))
	assert_false(PaperRules.throws(WeaponRules.Weapon.DEPLOY))
	assert_false(PaperRules.throws(WeaponRules.Weapon.DEADLINE))


func test_a_paper_crosses_10_m_in_an_eighth_of_a_second() -> void:
	assert_almost_eq(PaperRules.flight(0.0, 10.0), 0.0, 0.001)
	assert_almost_eq(PaperRules.flight(0.0625, 10.0), 0.5, 0.001)
	assert_almost_eq(PaperRules.flight(0.125, 10.0), 1.0, 0.001)
	assert_almost_eq(PaperRules.flight(3.0, 10.0), 1.0, 0.001)


func test_a_paper_shot_against_the_wall_is_already_there() -> void:
	assert_eq(PaperRules.flight(0.0, 0.0), 1.0)


func test_a_note_fades_only_in_the_last_half_second() -> void:
	var stay := PostItRules.STICK_TIME
	assert_eq(PaperRules.opacity(0.0, stay), 1.0)
	assert_eq(PaperRules.opacity(4.5, stay), 1.0)
	assert_almost_eq(PaperRules.opacity(4.75, stay), 0.5, 0.001)
	assert_eq(PaperRules.opacity(5.0, stay), 0.0)
	assert_eq(PaperRules.opacity(9.0, stay), 0.0)


func test_a_ball_fades_in_the_last_half_second_on_the_floor() -> void:
	var stay := PaperBallRules.FLOOR_TIME
	assert_eq(PaperRules.opacity(2.5, stay), 1.0)
	assert_almost_eq(PaperRules.opacity(2.75, stay), 0.5, 0.001)
	assert_eq(PaperRules.opacity(3.0, stay), 0.0)


func test_past_200_papers_the_oldest_go_away() -> void:
	assert_eq(PaperRules.surplus(0), 0)
	assert_eq(PaperRules.surplus(200), 0)
	assert_eq(PaperRules.surplus(208), 8)
