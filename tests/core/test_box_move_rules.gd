extends GutTest
## Tests for the empty mystery box and its spots, in game/core/box_rules.gd (N315-A, W112-A).


func test_the_first_3_draws_in_a_spot_always_give_a_gun() -> void:  # N315-A
	for draws in 3:
		assert_false(BoxRules.is_empty(draws, 0.0, 5))
	assert_true(BoxRules.is_empty(3, 0.0, 5))


func test_after_them_the_box_is_empty_in_20_of_100_draws() -> void:  # N315-A
	assert_true(BoxRules.is_empty(3, 0.19, 5))
	assert_false(BoxRules.is_empty(3, 0.2, 5))


func test_with_nowhere_to_go_it_is_never_empty() -> void:
	assert_false(BoxRules.is_empty(50, 0.0, 1))
	assert_false(BoxRules.is_empty(50, 0.0, 0))


func test_it_goes_to_any_spot_but_the_one_where_it_is() -> void:  # W112-A
	for current in 5:
		var seen := {}
		for step in 100:
			seen[BoxRules.next_spot(current, 5, step / 100.0)] = true
		assert_eq(seen.size(), 4)
		assert_does_not_have(seen, current)
	assert_between(BoxRules.next_spot(4, 5, 1.0), 0, 3)


func test_a_new_match_may_draw_any_spot() -> void:
	var seen := {}
	for step in 101:
		seen[BoxRules.next_spot(-1, 5, step / 100.0)] = true
	assert_eq(seen.size(), 5)


func test_an_empty_draw_looks_like_the_others_until_the_guns_stop() -> void:
	var nothing := BoxRules.NOTHING
	for step in 20:
		assert_has(BoxRules.PRIZES, BoxRules.shown_weapon(step * 0.1, nothing))
	assert_eq(BoxRules.shown_weapon(BoxRules.ROLL_TIME, nothing), nothing)


func test_the_empty_box_sinks_only_at_the_end() -> void:
	assert_eq(BoxRules.sunk(BoxRules.EMPTY_TIME - BoxRules.SINK_TIME), 0.0)
	assert_eq(BoxRules.sunk(BoxRules.EMPTY_TIME), BoxRules.SINK_DEPTH)


func test_the_empty_box_tells_the_buyer_that_the_money_is_back() -> void:
	var empty := BoxRules.State.EMPTY
	var mine := BoxRules.prompt("E", empty, BoxRules.NOTHING, true, false, false)
	assert_eq(mine, PackedStringArray(["", "Vazia! Seu dinheiro voltou"]))
	var others := BoxRules.prompt("E", empty, BoxRules.NOTHING, false, false, false)
	assert_eq(others, PackedStringArray(["", "Caixa vazia"]))
