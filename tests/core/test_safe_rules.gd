extends GutTest
## Tests for the puzzle of the mall, in game/core/safe_rules.gd (N279-A).


func test_draws_a_code_of_three_numbers() -> void:
	var rng := RandomNumberGenerator.new()
	var seen := {}
	for number in 50:
		rng.seed = number
		var code := SafeRules.draw_code(rng)
		assert_eq(code.size(), 3)
		for digit in code:
			assert_between(digit, 0, 9)
		seen[code] = true
	assert_gt(seen.size(), 30, "it changes between matches")


func test_the_numbers_are_in_shops_far_from_each_other() -> void:
	var rng := RandomNumberGenerator.new()
	var shops := PackedVector2Array()
	for index in 12:
		shops.append(Vector2(index * 5.5, 0.0))
	for number in 50:
		rng.seed = number
		var spots := SafeRules.draw_spots(shops, 5, rng)
		assert_eq(spots.size(), 6)
		for index in 3:
			assert_between(spots[index * 2], 0, 11)
			assert_between(spots[index * 2 + 1], 0, 4)
			var next := spots[(index * 2 + 2) % 6]
			assert_gt(shops[spots[index * 2]].distance_to(shops[next]), SafeRules.APART - 0.01)


func test_with_few_shops_each_number_is_still_in_a_different_one() -> void:
	var rng := RandomNumberGenerator.new()
	var shops := PackedVector2Array([Vector2.ZERO, Vector2(5, 0), Vector2(10, 0)])
	for number in 20:
		rng.seed = number
		var spots := SafeRules.draw_spots(shops, 5, rng)
		assert_eq(spots[0] + spots[2] + spots[4], 3, "the shops 0, 1 and 2")


func test_typing_adds_until_it_is_full() -> void:
	var typed := PackedInt32Array()
	for digit: int in [4, 0, 9]:
		assert_false(SafeRules.is_full(typed))
		typed = SafeRules.type(typed, digit)
	assert_eq(typed, PackedInt32Array([4, 0, 9]))
	assert_true(SafeRules.is_full(typed))
	assert_eq(SafeRules.type(typed, 1), typed, "no fourth number")


func test_typing_refuses_what_is_not_a_digit() -> void:
	assert_eq(SafeRules.type(PackedInt32Array(), 10), PackedInt32Array())
	assert_eq(SafeRules.type(PackedInt32Array(), -1), PackedInt32Array())


func test_typing_makes_a_new_list() -> void:
	var before := PackedInt32Array([1])
	SafeRules.type(before, 2)
	assert_eq(before, PackedInt32Array([1]))


func test_reads_both_rows_of_numbers() -> void:
	assert_eq(SafeRules.digit_of(KEY_0), 0)
	assert_eq(SafeRules.digit_of(KEY_7), 7)
	assert_eq(SafeRules.digit_of(KEY_KP_0), 0)
	assert_eq(SafeRules.digit_of(KEY_KP_9), 9)
	assert_eq(SafeRules.digit_of(KEY_E), -1)


func test_the_display_shows_what_is_missing() -> void:
	assert_eq(SafeRules.display(PackedInt32Array()), "_ _ _")
	assert_eq(SafeRules.display(PackedInt32Array([4, 0])), "4 0 _")


func test_the_prompt_says_what_to_do() -> void:
	assert_eq(SafeRules.prompt("E", false, false, false)[0], "E")
	assert_eq(SafeRules.prompt("E", true, false, false)[0], "0 a 9")
	assert_eq(SafeRules.prompt("E", true, true, false)[0], "")
	assert_eq(SafeRules.prompt("E", false, false, true)[0], "")
