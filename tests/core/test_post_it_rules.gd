extends GutTest
## Tests for the rules of the sticky notes in game/core/post_it_rules.gd (N73-B, N75-A, N77-B,
## N79-A, N80-A).


func test_only_the_sprint_throws_sticky_notes() -> void:
	assert_true(PostItRules.throws(WeaponRules.Weapon.SPRINT))
	assert_false(PostItRules.throws(WeaponRules.Weapon.PISTOL))
	assert_false(PostItRules.throws(WeaponRules.Weapon.DAILY))


func test_the_same_shot_gives_the_same_note() -> void:
	var direction := Vector3(0.1, 0.2, -0.9).normalized()
	assert_eq(PostItRules.look(direction), PostItRules.look(direction))


func test_the_notes_use_every_color() -> void:
	var colors := {}
	for step in 100:
		var direction := Vector3(step * 0.01, 0.0, -1.0).normalized()
		var color := int(PostItRules.look(direction).x)
		assert_between(color, 0, PostItRules.COLORS.size() - 1)
		colors[color] = true
	assert_eq(colors.size(), PostItRules.COLORS.size())


func test_a_note_in_the_air_shows_its_face_to_who_threw_it() -> void:
	for direction: Vector3 in [Vector3.FORWARD, Vector3.RIGHT, Vector3(1.0, 0.5, 1.0)]:
		for time: float in [0.0, 0.05, 0.3]:
			var face := PostItRules.spinning(direction, time).z
			assert_gt(face.y, 0.5, "mostly flat")
			assert_lt(face.dot(direction), 0.0, "leaned back to who threw it")


func test_a_note_spins_in_the_air() -> void:
	var start := PostItRules.spinning(Vector3.FORWARD, 0.0)
	var half_turn := PostItRules.spinning(Vector3.FORWARD, 0.5 / PostItRules.SPIN)
	assert_almost_eq(start.x.dot(half_turn.x), -1.0, 0.001)
	assert_almost_eq(start.z.dot(half_turn.z), 1.0, 0.001)


func test_a_note_thrown_straight_up_has_a_turn_too() -> void:
	assert_true(PostItRules.spinning(Vector3.UP, 0.1).is_finite())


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
