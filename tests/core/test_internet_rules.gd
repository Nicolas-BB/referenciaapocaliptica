extends GutTest
## Tests for turning the internet back on, in game/core/internet_rules.gd (RF-53, N281-A to N284-A).


func test_the_values_the_group_chose() -> void:
	assert_eq(InternetRules.KEYS, 10)
	assert_eq(InternetRules.KEY_TIME, 1.5)
	assert_eq(InternetRules.PRIZE, 5000)


func test_never_asks_for_the_same_key_twice_in_a_row() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var last := 0
	var seen := {}
	for number in 200:
		var letter := InternetRules.draw(rng, last)
		assert_ne(letter, last)
		assert_has(InternetRules.LETTERS, letter)
		seen[letter] = true
		last = letter
	assert_eq(seen.size(), InternetRules.LETTERS.size(), "all of them come up")


func test_a_mistake_goes_back_two_keys() -> void:
	assert_eq(InternetRules.after_mistake(7), 5)
	assert_eq(InternetRules.after_mistake(1), 0)
	assert_eq(InternetRules.after_mistake(0), 0)


func test_the_tenth_key_ends_it() -> void:
	assert_false(InternetRules.is_done(9))
	assert_true(InternetRules.is_done(10))


func test_only_the_keys_it_asks_for_count() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Q
	assert_eq(InternetRules.letter_of(key), KEY_Q)
	key.physical_keycode = KEY_SHIFT
	assert_eq(InternetRules.letter_of(key), 0)


func test_the_text_by_the_cabinet() -> void:
	var free := InternetRules.prompt("E", false, 0, false)
	assert_eq(free, PackedStringArray(["E", "Religar a internet"]))
	var again := InternetRules.prompt("E", false, 4, false)
	assert_eq(again, PackedStringArray(["E", "Continuar a religar a internet · 4 de 10"]))
	var busy := InternetRules.prompt("E", true, 4, false)
	assert_eq(busy, PackedStringArray(["", "Proteja quem está religando"]))
	var solved := InternetRules.prompt("E", false, 10, true)
	assert_eq(solved, PackedStringArray(["", "Internet religada"]))
