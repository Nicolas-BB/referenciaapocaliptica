extends GutTest
## Tests for the puzzle of the data center, in game/core/sequence_rules.gd (N278-A).

const IDLE := SequenceRules.Phase.IDLE
const SHOWING := SequenceRules.Phase.SHOWING
const LISTENING := SequenceRules.Phase.LISTENING

const ORDER: PackedInt32Array = [2, 0, 3, 0, 1]


func test_draws_a_sequence_with_no_symbol_twice_in_a_row() -> void:
	var rng := RandomNumberGenerator.new()
	var seen := {}
	for number in 60:
		rng.seed = number
		var order := SequenceRules.draw(rng)
		seen[order] = true
		assert_eq(order.size(), SequenceRules.STEPS)
		for step in order.size():
			assert_between(order[step], 0, SequenceRules.SYMBOLS.size() - 1)
			if step > 0:
				assert_ne(order[step], order[step - 1])
	assert_gt(seen.size(), 30, "it changes between matches")


func test_shows_each_light_in_its_turn() -> void:
	var seen := PackedInt32Array()
	var last := -1
	var time := 0.0
	while time < SequenceRules.show_time():
		var now := SequenceRules.lit(ORDER, time)
		if now != last and now >= 0:
			seen.append(now)
		last = now
		time += 0.05
	assert_eq(seen, ORDER)


func test_dark_before_the_first_and_after_the_last() -> void:
	assert_eq(SequenceRules.lit(ORDER, 0.0), -1)
	assert_eq(SequenceRules.lit(ORDER, SequenceRules.show_time() + 0.1), -1)


func test_never_more_than_three_lights_a_second() -> void:
	assert_lt(1.0 / (SequenceRules.ON_TIME + SequenceRules.OFF_TIME), 3.0)


func test_the_right_symbols_get_to_the_end() -> void:
	var entered := 0
	for symbol in ORDER:
		assert_false(SequenceRules.is_done(entered))
		entered = SequenceRules.press(ORDER, entered, symbol)
	assert_true(SequenceRules.is_done(entered))


func test_a_wrong_symbol_is_a_mistake() -> void:
	assert_eq(SequenceRules.press(ORDER, 0, 1), -1)
	assert_eq(SequenceRules.press(ORDER, 1, 2), -1)


func test_the_key_only_shows_when_there_is_something_to_press() -> void:
	assert_eq(SequenceRules.desk_prompt("E", IDLE, false)[0], "E")
	assert_eq(SequenceRules.desk_prompt("E", SHOWING, false)[0], "")
	assert_eq(SequenceRules.desk_prompt("E", LISTENING, false)[0], "E")
	assert_eq(SequenceRules.desk_prompt("E", IDLE, true)[0], "")
	assert_eq(SequenceRules.panel_prompt("E", IDLE, 0)[0], "")
	assert_eq(SequenceRules.panel_prompt("E", SHOWING, 0)[0], "")
	assert_eq(
		SequenceRules.panel_prompt("E", LISTENING, 1), PackedStringArray(["E", "Apertar: círculo"])
	)
