extends GutTest
## Tests for the rules of the fight against Fabiano (RF-35).


func test_he_and_the_boxes_take_more_with_more_players() -> void:
	assert_eq(FabianoRules.full_health(1), 9000)
	assert_eq(FabianoRules.full_health(4), 27000)
	assert_eq(FabianoRules.box_health(1), 400)
	assert_eq(FabianoRules.box_health(4), 1000)
	assert_eq(FabianoRules.zombies_alive(1), 4)
	assert_eq(FabianoRules.zombies_alive(4), 7)


func test_a_hit_never_takes_from_the_next_phase() -> void:
	assert_eq(FabianoRules.after_hit(9000, 100, 0, 9000), 8900)
	assert_eq(FabianoRules.after_hit(6100, 5000, 0, 9000), 6000)
	assert_eq(FabianoRules.after_hit(100, 5000, 2, 9000), 0)


func test_each_part_of_the_bar_is_one_phase() -> void:
	assert_eq(FabianoRules.share(9000, 0, 9000), 1.0)
	assert_eq(FabianoRules.share(7500, 0, 9000), 0.5)
	assert_eq(FabianoRules.share(7500, 1, 9000), 1.0)
	assert_eq(FabianoRules.share(6000, 0, 9000), 0.0)
	assert_eq(FabianoRules.share(0, 2, 9000), 0.0)


func test_the_moves_add_up_and_never_repeat() -> void:
	assert_eq(FabianoRules.moves(0), [FabianoRules.Move.CHARGE])
	assert_eq(FabianoRules.moves(2).size(), 3)
	assert_eq(FabianoRules.next_move(0, FabianoRules.Move.CHARGE, 0.9), FabianoRules.Move.CHARGE)
	for roll: float in [0.0, 0.5, 1.0]:
		for last in 3:
			assert_ne(FabianoRules.next_move(2, last, roll), last)


func test_the_thing_thrown_leaves_his_hands_and_gets_to_the_place() -> void:
	var from := Vector3(0, 2.3, 0)
	var to := Vector3(9, 0, 0)
	assert_eq(FabianoRules.arc(from, to, 0.0), from)
	assert_eq(FabianoRules.arc(from, to, 1.0), to)
	assert_gt(FabianoRules.arc(from, to, 0.5).y, 1.15)
	assert_almost_eq(FabianoRules.flight(15.0), 1.0, 0.001)
	assert_eq(FabianoRules.flight(1.0), FabianoRules.THROW_LEAST)


func test_a_circle_gets_who_is_in_it_even_jumping() -> void:
	assert_true(FabianoRules.is_hit(Vector3.ZERO, Vector3(2.9, 0, 0), 3.0))
	assert_true(FabianoRules.is_hit(Vector3.ZERO, Vector3(0, 1.1, 0), 3.0))
	assert_false(FabianoRules.is_hit(Vector3.ZERO, Vector3(3.1, 0, 0), 3.0))


## Running from the middle of the circle, there is time to leave it.
func test_a_player_may_run_from_the_shock() -> void:
	assert_gt(FabianoRules.SHOCK_WARNING * 6.0, FabianoRules.SHOCK_RADIUS)


func test_the_boxes_are_far_from_each_other_and_inside_the_fence() -> void:
	for turn: float in [0.0, 1.0, 4.0]:
		for one in FabianoRules.BOXES:
			var next := (one + 1) % FabianoRules.BOXES
			var at := FabianoRules.box_spot(one, turn, 1.0)
			assert_gt(at.distance_to(FabianoRules.box_spot(next, turn, 0.0)), 8.0)
			assert_true(SiegeRules.is_inside(at, TowerRules.FENCE, 2.0))


func test_he_only_crashes_into_what_is_in_front_of_him() -> void:
	assert_true(FabianoRules.crashes(Vector3.BACK, Vector3.FORWARD))
	assert_false(FabianoRules.crashes(Vector3.BACK, Vector3.RIGHT))
	assert_false(FabianoRules.crashes(Vector3.BACK, Vector3.UP))
