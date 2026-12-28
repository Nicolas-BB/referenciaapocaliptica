extends GutTest
## Tests for the coffee machine, in game/core/coffee_rules.gd (RF-70, N236-A to N239-A, N251-A,
## N252-A, X253-A).

const LATTE := CoffeeRules.Drink.LATTE
const ESPRESSO := CoffeeRules.Drink.ESPRESSO
const CAPPUCCINO := CoffeeRules.Drink.CAPPUCCINO

const BUTTONS: Array[Vector3] = [Vector3(-0.3, 1.6, 0), Vector3(0, 1.6, 0), Vector3(0.3, 1.6, 0)]
const EYE := Vector3(0, 1.6, 1.2)


func _levels(latte: int, espresso: int, cappuccino: int) -> PackedInt32Array:
	return PackedInt32Array([latte, espresso, cappuccino])


func test_who_never_drank_plays_as_before() -> void:
	assert_eq(CoffeeRules.max_health(CoffeeRules.none()), HealthRules.PLAYER_HEALTH)
	assert_eq(CoffeeRules.speed(CoffeeRules.none()), 1.0)
	assert_eq(CoffeeRules.reload_pace(CoffeeRules.none()), 1.0)


func test_each_level_adds_the_same() -> void:
	assert_eq(CoffeeRules.max_health(_levels(1, 0, 0)), 150)
	assert_eq(CoffeeRules.max_health(_levels(3, 0, 0)), 250)
	assert_almost_eq(CoffeeRules.speed(_levels(0, 1, 0)), 1.05, 0.001)
	assert_almost_eq(CoffeeRules.speed(_levels(0, 3, 0)), 1.15, 0.001)
	assert_almost_eq(CoffeeRules.reload_pace(_levels(0, 0, 1)), 1.15, 0.001)
	assert_almost_eq(CoffeeRules.reload_pace(_levels(0, 0, 3)), 1.45, 0.001)


func test_each_drink_only_changes_its_own() -> void:
	var health_only := _levels(3, 0, 0)
	assert_eq(CoffeeRules.speed(health_only), 1.0)
	assert_eq(CoffeeRules.reload_pace(health_only), 1.0)


func test_the_price_doubles_and_ends_at_level_3() -> void:
	assert_eq(CoffeeRules.price(0), 2000)
	assert_eq(CoffeeRules.price(1), 4000)
	assert_eq(CoffeeRules.price(2), 8000)
	assert_eq(CoffeeRules.price(3), -1)


func test_a_drink_raises_one_level_and_keeps_the_old_list() -> void:
	var before := CoffeeRules.none()
	assert_eq(CoffeeRules.raised(before, ESPRESSO), _levels(0, 1, 0))
	assert_eq(before, CoffeeRules.none())
	assert_eq(CoffeeRules.raised(_levels(0, 0, 3), CAPPUCCINO), _levels(0, 0, 3))


func test_who_is_eliminated_loses_a_level_of_each() -> void:
	assert_eq(CoffeeRules.after_elimination(_levels(3, 1, 0)), _levels(2, 0, 0))


func test_the_machine_is_used_from_up_to_1_5_m_away() -> void:
	assert_true(CoffeeRules.can_use(Vector3.ZERO, Vector3(1.5, 0, 0)))
	assert_false(CoffeeRules.can_use(Vector3.ZERO, Vector3(1.6, 0, 0)))
	assert_true(CoffeeRules.can_use(Vector3.ZERO, Vector3(1.6, 0, 0), 0.5))


func test_looking_at_a_button_picks_it() -> void:
	for index in BUTTONS.size():
		assert_eq(CoffeeRules.pick(EYE, (BUTTONS[index] - EYE).normalized(), BUTTONS), index)


func test_looking_away_picks_none() -> void:
	assert_eq(CoffeeRules.pick(EYE, Vector3.BACK, BUTTONS), -1)
	assert_eq(CoffeeRules.pick(EYE, Vector3.UP, BUTTONS), -1)


func test_the_text_of_a_button() -> void:
	var first := CoffeeRules.prompt("E", LATTE, 0, 2000)
	assert_eq(first, PackedStringArray(["E", "Café com Leite nível 1 · +50 de vida · R$ 2.000"]))
	var last := CoffeeRules.prompt("E", CAPPUCCINO, 2, 8000)
	assert_eq(
		last, PackedStringArray(["E", "Cappuccino nível 3 · recarga 15% mais rápida · R$ 8.000"])
	)
	var full := CoffeeRules.prompt("E", ESPRESSO, 3, -1)
	assert_eq(full, PackedStringArray(["", "Expresso já está no nível 3"]))


func test_the_cup_comes_up_and_goes_down() -> void:
	assert_eq(CoffeeRules.lift(0.0), 0.0)
	assert_eq(CoffeeRules.lift(CoffeeRules.DRINK_TIME), 0.0)
	assert_eq(CoffeeRules.lift(CoffeeRules.DRINK_TIME / 2.0), 1.0)
	assert_between(CoffeeRules.lift(CoffeeRules.LIFT_TIME / 2.0), 0.4, 0.6)


func test_a_player_with_more_health_heals_up_to_it() -> void:
	assert_eq(HealthRules.regenerated(145.0, 9.0, 1.0, 150), 150.0)
	assert_eq(HealthRules.regenerated(100.0, 9.0, 1.0, 150), 110.0)
