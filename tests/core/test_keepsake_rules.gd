extends GutTest
## Tests for the rules of the three things of Fabiano (RF-34, N305-A, N352-A to N354-A).


func test_each_thing_is_in_another_place() -> void:
	var rng := RandomNumberGenerator.new()
	for attempt in 20:
		rng.seed = attempt
		var drawn := KeepsakeRules.draw(4, rng)
		assert_eq(drawn.size(), KeepsakeRules.COUNT)
		for index in drawn.size():
			assert_between(drawn[index], 0, 3)
			assert_eq(drawn.count(drawn[index]), 1)


func test_only_what_is_on_the_floor_and_close_is_taken() -> void:
	var places := PackedVector3Array([Vector3.ZERO, Vector3(1, 0, 0), Vector3(9, 0, 0)])
	var holders := PackedInt32Array([0, 0, 0])
	assert_eq(KeepsakeRules.closest(holders, places, Vector3(0.9, 0, 0)), 1)
	holders[1] = 7
	assert_eq(KeepsakeRules.closest(holders, places, Vector3(0.9, 0, 0)), 0)
	assert_eq(KeepsakeRules.closest(holders, places, Vector3(5, 0, 0)), -1)
	assert_eq(KeepsakeRules.closest(PackedInt32Array(), places, Vector3.ZERO), -1)


func test_the_icon_is_lit_with_somebody_and_in_the_box() -> void:
	var holders := PackedInt32Array([0, 7, KeepsakeRules.IN_BOX])
	assert_false(KeepsakeRules.is_found(holders, 0))
	assert_true(KeepsakeRules.is_found(holders, 1))
	assert_true(KeepsakeRules.is_found(holders, 2))
	assert_false(KeepsakeRules.is_found(PackedInt32Array(), 0))


func test_the_box_is_full_only_with_the_three() -> void:
	assert_false(KeepsakeRules.is_full(PackedInt32Array()))
	assert_false(KeepsakeRules.is_full(PackedInt32Array([-1, -1, 5])))
	assert_true(KeepsakeRules.is_full(PackedInt32Array([-1, -1, -1])))


func test_the_text_by_the_box() -> void:
	var holders := PackedInt32Array([-1, 5, 0])
	assert_eq(KeepsakeRules.box_text(holders, 1), "Guardar na caixa")
	assert_string_contains(KeepsakeRules.box_text(holders, 0), "1 de 3")
	assert_eq(KeepsakeRules.NAMES.size(), KeepsakeRules.COUNT)
