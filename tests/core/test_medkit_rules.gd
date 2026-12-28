extends GutTest
## Tests for the medical kit, in game/core/medkit_rules.gd (RF-74, N264-C, N265-A, N266-A).


func test_only_close_to_the_cabinet() -> void:
	assert_true(MedkitRules.can_buy(Vector3.ZERO, Vector3(0, 0, 1.4)))
	assert_false(MedkitRules.can_buy(Vector3.ZERO, Vector3(0, 0, 1.8)))
	assert_true(MedkitRules.can_buy(Vector3.ZERO, Vector3(0, 0, 1.8), 0.5), "the slack")


func test_only_who_is_hurt_and_free_uses_it() -> void:
	assert_true(MedkitRules.can_use(true, 40, 100, false))
	assert_false(MedkitRules.can_use(false, 40, 100, false), "no kit")
	assert_false(MedkitRules.can_use(true, 100, 100, false), "nothing to heal")
	assert_false(MedkitRules.can_use(true, 40, 100, true), "hands busy")
	assert_true(MedkitRules.can_use(true, 100, 150, false), "more health than the others")


func test_the_text_by_the_cabinet() -> void:
	assert_eq(MedkitRules.prompt("E", false, 500), PackedStringArray(["E", "Kit médico · R$ 500"]))
	assert_eq(
		MedkitRules.prompt("E", true, 500), PackedStringArray(["", "Você já tem um kit médico"])
	)


func test_the_kit_comes_up_and_goes_down() -> void:
	assert_eq(MedkitRules.lift(0.0), 0.0)
	assert_eq(MedkitRules.lift(MedkitRules.USE_TIME), 0.0)
	assert_eq(MedkitRules.lift(MedkitRules.USE_TIME / 2.0), 1.0)
